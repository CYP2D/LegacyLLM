# Clean-build inference validation

Date: 2026-12-23
GPU: NVIDIA GTX 1080 8 GB
Engine: strata-dsv41 0.1.59.1
Build: e4309aaf3

Model: DeepSeek V4.1 Flash 1214
Quantization: IQ2_XXS-Engram-Q3_K
Model size: 222.9 GB

Results:
- Model pack validation: PASS
- Model initialization: PASS
- Token generation: PASS
- Failed expert reads: 0

Configuration:
- Context: 2048
- CPU threads: 6
- Expert RAM cache: 40 GB
- GPU-resident routed experts: 0
- Active experts: 6
- Tensor cores: disabled
- Vision: disabled
- DSpark: disabled

Measurements:
- Startup: 26.9 seconds
- GPU weights: 5.86 GB
- Hot expert preload: 30.2 GB
- Expert RAM cache hit rate: 63.0%
- Reported decode speed: 1.28 tokens/second
- Generated tokens: 8

Output token IDs:
5,223,445,37,5,525,303,4382

Limitations:
This is an inference smoke test, not a model quality benchmark.
Direct CUDA numerical validation remains pending.

## Final release regression

- Automated patch installation: PASS
- Clean upstream checkout: PASS
- Modified source files: 6
- Insertions: 77
- Deletions: 17
- Source reproduction: 6/6 identical after LF normalization
- Git diff check: PASS
- Incremental compilation: PASS
- Inference with Engram debugging enabled: PASS
- Output token agreement: 8/8
- Failed expert reads: 0
- Startup time: 26.6 seconds
- Reported decode speed: 1.28 tokens/second
- Expert RAM cache hit rate: 63.2%

The IQ4_NL diagnostic branch itself has not been runtime-tested.
