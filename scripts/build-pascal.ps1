param(
    [Parameter(Mandatory=$true)]
    [string]$SourceDir,

    [Parameter(Mandatory=$true)]
    [string]$CudaPath,

    [string]$Architecture = "61",
    [string]$BuildDirectory = "build-legacyllm",
    [int]$Jobs = 4
)

$ErrorActionPreference = "Stop"

function Invoke-Checked {
    param(
        [string]$Program,
        [string[]]$Arguments
    )

    & $Program @Arguments

    if ($LASTEXITCODE -ne 0) {
        throw "$Program failed with exit code $LASTEXITCODE"
    }
}

$SourceDir = (Resolve-Path $SourceDir).Path
$CudaPath = (Resolve-Path $CudaPath).Path
$nvcc = Join-Path $CudaPath "bin\nvcc.exe"

if (-not (Test-Path $nvcc)) {
    throw "CUDA compiler not found: $nvcc"
}

foreach ($tool in @("cmake", "ninja", "cl")) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        throw "Required build tool not found: $tool"
    }
}

$env:CUDA_PATH = $CudaPath
$env:CUDA_ROOT = $CudaPath
$env:PATH = "$CudaPath\bin;$env:PATH"

$build = Join-Path $SourceDir $BuildDirectory

Write-Host "LegacyLLM experimental Pascal build"
Write-Host "Source: $SourceDir"
Write-Host "CUDA: $CudaPath"
Write-Host "Architecture: SM $Architecture"

Invoke-Checked -Program $nvcc -Arguments @("--version")

$cmakeArgs = @(
    "-S", $SourceDir,
    "-B", $build,
    "-G", "Ninja",
    "-DCMAKE_BUILD_TYPE=Release",
    "-DSTRATA_ENABLE_CUDA=ON",
    "-DSTRATA_BUILD_TESTS=OFF",
    "-DSTRATA_BUILD_DSV41=ON",
    "-DSTRATA_NATIVE_EXPERTS=ON",
    "-DSTRATA_PORTABLE=ON",
    "-DCMAKE_CUDA_ARCHITECTURES=$Architecture-real",
    "-DSTRATA_EXPERIMENTAL_SM60=ON",
    "-DCMAKE_CUDA_COMPILER=$nvcc",
    "-DCUDAToolkit_ROOT=$CudaPath"
)

Invoke-Checked -Program "cmake" -Arguments $cmakeArgs

Invoke-Checked -Program "cmake" -Arguments @(
    "--build", $build,
    "--target", "strata-dsv41",
    "-j", "$Jobs"
)

$exe = Join-Path $build "strata-dsv41.exe"

if (-not (Test-Path $exe)) {
    throw "Build finished but executable was not found."
}

Write-Host "BUILD SUCCESSFUL" -ForegroundColor Green
Write-Host $exe

Invoke-Checked -Program $exe -Arguments @("--version")
