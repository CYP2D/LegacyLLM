# OpenCode autonomous agent benchmark

Date: 2026-12-23

## Hardware

- NVIDIA GTX 1080, 8 GB VRAM
- Intel Core i7-8700K
- 64 GB DDR4 RAM
- Samsung 990 EVO NVMe
- Windows 11
- Observed PCIe link: Gen3 x4

## Model and engine

- DeepSeek V4.1 Flash 1214
- IQ2_XXS-Engram-Q3_K
- Model size: approximately 222.9 GB
- LegacyLLM patched PolyStrata engine
- Configured context: 131072 tokens

## Results

- OpenCode Desktop integration: PASS
- Autonomous coding task: PASS (independently verified)
- Tool operations: 5
- Python files created: 2
- Unit tests reported passed: 6/6
- Initial successful prompt: 7856 tokens
- Reported generation speed: 1.6 tokens/s
- Total client-reported duration: 135 min 17 sec

## Limitations

- Initial request encountered an engine silence timeout.
- Engine restarted and the task subsequently completed.
- Cold prefill is extremely slow.
- Full 128K context inference is not yet validated.
- Independent verification completed: all 6 unit tests passed.
- PCIe x4 performance impact has not been isolated.


## Independent verification

- Generated calculator.py: 563 bytes
- Generated test_calculator.py: 1508 bytes
- Independent unittest execution: PASS
- Tests passed: 6/6
- Test execution time: 0.001 seconds
- Type annotations and docstrings: present
- Division-by-zero handling: verified

## Engine performance diagnostics

- Initial prompt: 7856 tokens
- Prefill duration: 6715.719 seconds
- Effective prefill speed: 1.17 tokens/s
- Total expert accesses: 98462
- SSD expert accesses: 8778
- RAM expert accesses: 36179
- Layer cache accesses: 53505
- Combined expert cache hit rate: 91.08%
- SSD expert data: 74.9 GB
- RAM expert data: 281.0 GB
- Explicit read wait: 117.456 seconds
- GPU DMA bandwidth: 1.4-2.7 GB/s

The precise GPU-side bottleneck remains under investigation.
