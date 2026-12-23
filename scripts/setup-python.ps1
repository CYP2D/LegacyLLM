param(
    [string]$Python = "python"
)

$ErrorActionPreference = "Stop"

$root = Split-Path $PSScriptRoot -Parent
$venv = Join-Path $root ".venv"
$exe = Join-Path $venv "Scripts\python.exe"

if (-not (Test-Path $exe)) {
    & $Python -m venv $venv

    if ($LASTEXITCODE -ne 0) {
        throw "Python environment creation failed."
    }
}

& $exe -m pip install -r "$root\requirements.txt"

if ($LASTEXITCODE -ne 0) {
    throw "Dependency installation failed."
}

& $exe -m pip check

if ($LASTEXITCODE -ne 0) {
    throw "Python dependency validation failed."
}

Write-Host "LegacyLLM Python environment ready."
Write-Host $exe
