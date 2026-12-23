param(
    [Parameter(Mandatory = $true)]
    [string]$SourceDir,

    [Parameter(Mandatory = $true)]
    [string]$ModelDir,

    [Parameter(Mandatory = $true)]
    [string]$CudaPath,

    [string]$Python = "python",

    [int]$Jobs = 4,

    [switch]$SkipDownload,

    [switch]$SkipBuild
)

$ErrorActionPreference = "Stop"

$root = Split-Path $PSScriptRoot -Parent

function Invoke-Step {
    param([string]$Name, [scriptblock]$Action)

    Write-Host "`n=== $Name ===" -ForegroundColor Cyan

    & $Action
}

Invoke-Step "Prepare upstream source" {
    if (-not (Test-Path $SourceDir)) {
        & "$PSScriptRoot\setup-source.ps1" `
            -SourceDir $SourceDir
    } else {
        $upstream = Get-Content "$root\upstream.json" -Raw |
            ConvertFrom-Json

        $head = & git -C $SourceDir rev-parse HEAD

        if ($LASTEXITCODE -ne 0 -or
            $head -ne $upstream.commit) {
            throw "Existing source has an unexpected commit."
        }

        foreach ($patch in $upstream.patches) {
            $path = Join-Path $root $patch

            & git -C $SourceDir apply --reverse --check $path

            if ($LASTEXITCODE -ne 0) {
                throw "Required patch not verified: $patch"
            }
        }

        Write-Host "Existing patched source verified."
    }
}

Invoke-Step "Install Python dependencies" {
    & "$PSScriptRoot\setup-python.ps1" -Python $Python
}

$venvPython = Join-Path $root ".venv\Scripts\python.exe"

Invoke-Step "Compile Pascal engine" {
    if (-not $SkipBuild) {
        & "$PSScriptRoot\build-pascal.ps1" `
            -SourceDir $SourceDir `
            -CudaPath $CudaPath `
            -Jobs $Jobs
    } else {
        Write-Host "Using existing engine build."
    }
}

Invoke-Step "Prepare model weights" {
    if (-not $SkipDownload) {
        & "$PSScriptRoot\download-model.ps1" `
            -ModelDir $ModelDir
    } else {
        Write-Host "Using existing model weights."
    }
}

$ModelDir = (Resolve-Path $ModelDir).Path
$pack = Join-Path $ModelDir "maya-ds4-legacyllm"

Invoke-Step "Prepare model metadata" {
    if (-not (Test-Path $pack)) {
        & "$PSScriptRoot\pack-model.ps1" `
            -SourceDir $SourceDir `
            -ModelDir $ModelDir `
            -Python $venvPython
    } else {
        foreach ($name in @(
            "ds4.txt",
            "tensors.txt",
            "engram.bin",
            "tokenizer"
        )) {
            if (-not (Test-Path (Join-Path $pack $name))) {
                throw "Incomplete existing model pack."
            }
        }

        Write-Host "Existing model pack found."
    }
}

Invoke-Step "Generate configurations" {
    foreach ($profile in @("stable", "128k-experimental")) {
        & "$PSScriptRoot\configure.ps1" `
            -SourceDir $SourceDir `
            -PackDir $pack `
            -CudaPath $CudaPath `
            -Profile $profile
    }
}

Write-Host "`nLegacyLLM installation complete." `
    -ForegroundColor Green

Write-Host "Launch using:"
Write-Host "powershell -ExecutionPolicy Bypass -File scripts/start-server.ps1"
