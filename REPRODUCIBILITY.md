# Reproducibility

## Validated environment

- Windows 11
- NVIDIA GTX 1080 8 GB, Pascal SM 6.1
- Intel Core i7-8700K
- 64 GB DDR4 RAM
- Samsung 990 EVO 2 TB NVMe
- NVIDIA driver 582.78
- CUDA Toolkit 12.9.86
- MSVC 19.44.35230
- Windows SDK 10.0.26100.0
- Python 3.12.10

## Upstream source

Repository:
https://github.com/VecSzn/PolyStrata.git

Commit:
e4309aaf325176f90a844ad7833b58552b6ef5e1

Engine version: strata-dsv41 0.1.59.1

The exact upstream commit is recorded in upstream.json.

## Engine modifications

1. Pascal SM 6.1 compatibility.
2. Disable unsupported tensor-core execution paths.
3. Q3_K Engram row decoding.
4. Format-aware Engram diagnostics.

The final patches modify six upstream source files.

- Insertions: 77
- Deletions: 17

Patch application was independently reproduced.

## Numerical validation

Run:

    python tests/test-q3k-engram.py

Expected result:

    Q3_K FORMULA VALIDATION PASSED
    Values tested: 2481664
    Maximum absolute error: 0.0

This validates the CPU decoding formula against a reference
implementation. It does not constitute direct CUDA kernel
numerical validation.

## Model preparation

Use the IQ2_XXS-Engram-Q3_K quantization of DeepSeek
V4.1 Flash 1214.

The model consists of seven GGUF shards, approximately
222.9 GB in total.

Model weights are not included in this repository.

The packer generates metadata referencing the original
GGUF files without duplicating the full model.

## Runtime profiles

| Setting | Stable | Experimental |
|---|---:|---:|
| Context capacity | 2048 | 131072 |
| Prefill chunk | 256 | 512 |
| Attention slab | 256 | 256 |
| CPU threads | 6 | 6 |
| Expert RAM cache | 40 GB | 40 GB |
| Active experts | 6 | 6 |
| GPU-resident experts | 0 | 0 |
| Vision | Off | Off |

## Benchmark methodology

Cold and cached prompts must be measured separately.

Record:

- Prompt tokens
- Cached tokens
- Completion tokens
- Prefill duration
- Decode duration
- Expert cache hit rate
- GPU memory usage
- PCIe link width
- SSD traffic

Cache reuse improvements must not be reported as raw
cold-prefill throughput improvements.

## Independent agent verification

    cd benchmarks/GTX1080/agent-output
    python -m unittest -v test_calculator

Expected result: six passing tests.

## Validation boundaries

- Fresh end-to-end installation remains unverified.
- Full 128K context inference remains unverified.
- Direct CUDA numerical validation remains pending.
- AMD and multi-GPU support are not validated.
- Model shard cryptographic integrity was not independently checked.
- The observed PCIe Gen3 x4 limitation remains unresolved.
