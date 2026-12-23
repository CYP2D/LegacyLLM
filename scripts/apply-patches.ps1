param(
    [Parameter(Mandatory=$true)]
    [string]$SourceDir
)

$ErrorActionPreference = "Stop"

$root = Split-Path $PSScriptRoot -Parent
$manifest = Get-Content "$root\upstream.json" -Raw |
    ConvertFrom-Json

$SourceDir = (Resolve-Path $SourceDir).Path

$head = git -C $SourceDir rev-parse HEAD

if ($LASTEXITCODE -ne 0) {
    throw "Invalid Git repository"
}

if ($head -ne $manifest.commit) {
    throw "Unsupported upstream commit: $head"
}

$status = git -C $SourceDir status --porcelain

if ($LASTEXITCODE -ne 0) {
    throw "Unable to inspect Git repository"
}

if ($status) {
    throw "Source directory must be clean."
}

foreach ($patch in $manifest.patches) {
    $path = Join-Path $root $patch

    git -C $SourceDir apply --check $path

    if ($LASTEXITCODE -ne 0) {
        throw "Patch validation failed: $patch"
    }
}

foreach ($patch in $manifest.patches) {
    $path = Join-Path $root $patch

    git -C $SourceDir apply $path

    if ($LASTEXITCODE -ne 0) {
        throw "Patch application failed: $patch"
    }

    Write-Host "Applied: $patch" -ForegroundColor Green
}

git -C $SourceDir diff --check

if ($LASTEXITCODE -ne 0) {
    throw "Patch whitespace validation failed"
}

git -C $SourceDir diff --stat

Write-Host "All patches applied successfully."
