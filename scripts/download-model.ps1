param(
    [Parameter(Mandatory = $true)]
    [string]$ModelDir
)

$ErrorActionPreference = "Stop"

$repo = "AtomicChat/DeepSeek-V4.1-Flash-1214-Uncensored-GSQ-RCO-GGUF"
$pattern = "*IQ2_XXS-Engram-Q3_K-*.gguf"

Get-Command hf -ErrorAction Stop | Out-Null

New-Item -ItemType Directory -Force -Path $ModelDir |
    Out-Null

& hf download $repo `
    --include $pattern `
    --local-dir $ModelDir

if ($LASTEXITCODE -ne 0) {
    throw "Model download failed."
}

$files = @(Get-ChildItem $ModelDir -Filter $pattern -File)

if ($files.Count -ne 7) {
    throw "Expected 7 GGUF shards, found $($files.Count)."
}

$size = ($files | Measure-Object Length -Sum).Sum

Write-Host "Model download complete."
Write-Host "Shards: $($files.Count)"
Write-Host "Size: $([math]::Round($size / 1e9, 2)) GB"
