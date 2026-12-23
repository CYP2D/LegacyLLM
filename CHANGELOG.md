# Changelog

## v0.1.0-alpha - Unreleased

### Added

- Experimental Pascal SM 6.1 compatibility patches.
- Q3_K Engram row decoding.
- CPU numerical formula validation.
- Automated upstream source preparation.
- Automated Pascal compilation.
- Model download and metadata packing scripts.
- Independent Python environment.
- Portable configuration templates.
- Unified installation script.
- Standalone API launcher.
- Persistent conversation caching.
- OpenCode provider example.
- Hardware benchmarks and autonomous coding evidence.

### Validated

- NVIDIA GTX 1080 with 8 GB VRAM.
- DeepSeek V4.1 Flash 1214, approximately 222.9 GB.
- 2481664 CPU numerical comparisons with zero absolute error.
- Native tool calling and streaming.
- Autonomous coding with six independently verified unit tests.
- Initialization with 131072-token context capacity.

### Known issues

- Slow cold prefill.
- Engine silence timeout during an initial agent request.
- Full 128K inference remains unvalidated.
- Direct CUDA numerical validation remains pending.
- Fresh end-to-end installation remains unverified.
- PCIe bandwidth limitation remains unresolved.
