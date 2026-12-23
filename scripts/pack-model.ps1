param(
    [Parameter(Mandatory = $true)]
    [string]$SourceDir,

    [Parameter(Mandatory = $true)]
    [string]$ModelDir,

    [string]$Python = "python",

    [string]$PackDir = ""
)

$ErrorActionPreference = "Stop"

$SourceDir = (Resolve-Path $SourceDir).Path
$ModelDir = (Resolve-Path $ModelDir).Path

if (-not $PackDir) {
    $PackDir = Join-Path $ModelDir "maya-ds4-legacyllm"
}

$packer = Join-Path $SourceDir "tools\dsv41\pack_gguf.py"

if (-not (Test-Path $packer)) {
    throw "Model packer not found: $packer"
}

$files = @(Get-ChildItem $ModelDir -Filter "*.gguf" -File)

if ($files.Count -eq 0) {
    throw "No GGUF files found."
}

if (Test-Path $PackDir) {
    throw "Pack destination already exists: $PackDir"
}

& $Python $packer --model $ModelDir --out $PackDir

if ($LASTEXITCODE -ne 0) {
    throw "Model packing failed."
}

foreach ($file in @(
    "ds4.txt",
    "tensors.txt",
    "engram.bin",
    "tokenizer"
)) {
    if (-not (Test-Path (Join-Path $PackDir $file))) {
        throw "Missing pack component: $file"
    }
}

Write-Host "Model packing successful."
Write-Host "Pack directory: $PackDir"
