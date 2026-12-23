param(
    [ValidateSet("stable", "128k-experimental")]
    [string]$Profile = "stable",

    [ValidateRange(1024, 65535)]
    [int]$Port = 18859,

    [switch]$NoCache
)

$ErrorActionPreference = "Stop"

$root = Split-Path $PSScriptRoot -Parent
$python = Join-Path $root ".venv\Scripts\python.exe"
$config = Join-Path $root "local\$Profile.json"

foreach ($path in @($python, $config)) {
    if (-not (Test-Path $path)) {
        throw "Required file missing: $path"
    }
}

$c = Get-Content $config -Raw | ConvertFrom-Json

if (-not (Test-Path $c.exe)) {
    throw "Engine executable not found: $($c.exe)"
}

if (Get-NetTCPConnection -LocalPort $Port -State Listen `
        -ErrorAction SilentlyContinue) {
    throw "Port $Port is already in use."
}

$env:PATH = ($c.lib_dirs -join ";") + ";" + $env:PATH

$env:PYTHONUTF8 = "1"
$env:PYTHONDONTWRITEBYTECODE = "1"

$env:STRATA_DS4_NO_TC = "1"
$env:DS4_STREAM = "0"
$env:DS4_CPU_SMT = "0"
$env:STRATA_DS4_CPU_LANE = "cores"

$env:DS4_READERS = "8"
$env:DS4_ATTN_SLAB = "256"

Remove-Item Env:DS4_DBG_EG -ErrorAction SilentlyContinue

if ($Profile -eq "128k-experimental") {
    $env:DS4_CHUNK = "512"
} else {
    $env:DS4_CHUNK = "256"
}

if ($NoCache) {
    $env:STRATA_DS4_SLOT_KEEP = "0"
    $env:STRATA_DS4_PREFIX_KEEP = "0"
    $env:STRATA_DS4_AUTO_PIN = "0"
} else {
    $cache = Join-Path $root "local\cache\$Profile"

    New-Item -ItemType Directory -Force -Path $cache |
        Out-Null

    $env:STRATA_DS4_SLOT_KEEP = "1"
    $env:STRATA_DS4_SLOT_GB = "8"
    $env:STRATA_DS4_SLOT_CAP = "1"
    $env:STRATA_DS4_SLOT_MIN = "256"
    $env:STRATA_DS4_SLOT_DAYS = "30"
    $env:STRATA_DS4_SLOT_DIR = $cache
    $env:STRATA_DS4_AUTO_PIN = "1"

    $env:STRATA_DS4_PREFIX_KEEP = "2"
    $env:STRATA_DS4_PREFIX_GB = "2"
    $env:STRATA_DS4_PREFIX_MIN = "1024"
}

Write-Host ""
Write-Host "LegacyLLM - Old hardware. Modern intelligence."
Write-Host "Profile: $Profile"
Write-Host "Model: $($c.model_name)"
Write-Host "API: http://127.0.0.1:$Port/v1"
Write-Host "Press Ctrl+C once for graceful shutdown."
Write-Host ""

Push-Location $c.cwd

try {
    & $python -m serve.server `
        --engine strata `
        --config $config `
        --host 127.0.0.1 `
        --port $Port `
        --offline

    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Server exited with code $LASTEXITCODE"
    }
}
finally {
    Pop-Location
}
