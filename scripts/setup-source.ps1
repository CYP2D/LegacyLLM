param(
    [Parameter(Mandatory = $true)]
    [string]$SourceDir
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path $PSScriptRoot -Parent
$upstream = Get-Content "$repoRoot\upstream.json" -Raw |
    ConvertFrom-Json

function Invoke-Checked {
    param([string]$Command, [string[]]$Arguments)

    & $Command @Arguments

    if ($LASTEXITCODE -ne 0) {
        throw "$Command failed with exit code $LASTEXITCODE"
    }
}

if (Test-Path $SourceDir) {
    throw "Destination already exists: $SourceDir"
}

Get-Command git -ErrorAction Stop | Out-Null

Invoke-Checked git @(
    "clone",
    "--no-checkout",
    $upstream.repository,
    $SourceDir
)

Invoke-Checked git @(
    "-C", $SourceDir,
    "checkout", "--detach",
    $upstream.commit
)

& "$PSScriptRoot\apply-patches.ps1" -SourceDir $SourceDir

Write-Host "LegacyLLM source preparation complete."
Write-Host "Source directory: $SourceDir"
