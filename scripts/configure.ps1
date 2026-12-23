param(
    [Parameter(Mandatory = $true)]
    [string]$SourceDir,

    [Parameter(Mandatory = $true)]
    [string]$PackDir,

    [Parameter(Mandatory = $true)]
    [string]$CudaPath,

    [ValidateSet("stable", "128k-experimental")]
    [string]$Profile = "stable",

    [string]$BuildDirectory = "build-legacyllm"
)

$ErrorActionPreference = "Stop"

$root = Split-Path $PSScriptRoot -Parent

$SourceDir = (Resolve-Path $SourceDir).Path
$PackDir = (Resolve-Path $PackDir).Path
$CudaPath = (Resolve-Path $CudaPath).Path

$build = Join-Path $SourceDir $BuildDirectory
$exe = Join-Path $build "strata-dsv41.exe"
$tokenizer = Join-Path $PackDir "tokenizer"
$cudaBin = Join-Path $CudaPath "bin"

foreach ($path in @($exe, $tokenizer, $cudaBin)) {
    if (-not (Test-Path $path)) {
        throw "Required path missing: $path"
    }
}

$local = Join-Path $root "local"

New-Item -ItemType Directory -Force -Path $local |
    Out-Null

$template = Join-Path $root `
    "configs\gtx1080-$Profile.template.json"

$c = Get-Content $template -Raw | ConvertFrom-Json

$c.exe = $exe
$c.cwd = $SourceDir
$c.tokenizer = $tokenizer
$c.log = Join-Path $local "$Profile.log"
$c.lib_dirs = @($cudaBin, $build)

for ($i = 0; $i -lt $c.args.Count; $i++) {
    if ($c.args[$i] -eq "__MODEL_PACK__") {
        $c.args[$i] = $PackDir
    }
}

$output = Join-Path $local "$Profile.json"

[IO.File]::WriteAllText($output, ($c | ConvertTo-Json -Depth 10), (New-Object System.Text.UTF8Encoding($false)))

Write-Host "Configuration generated: $output"
