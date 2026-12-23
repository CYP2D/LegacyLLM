# LegacyLLM Roadmap

## v0.1.0-alpha - Proof of concept

- [x] Pascal SM 6.1 compatibility
- [x] Q3_K Engram implementation
- [x] Reproducible source patches
- [x] Automated engine compilation
- [x] Standalone API server
- [x] Persistent conversation caching
- [x] OpenCode integration
- [x] Independently verified autonomous coding
- [ ] Public alpha release

## v0.2 - Performance

- [ ] Investigate PCIe bandwidth limitations
- [ ] Profile GPU kernels
- [ ] Optimize cold prefill
- [ ] Improve expert streaming
- [ ] Benchmark different prefill chunk sizes
- [ ] Reduce agent prompt overhead
- [ ] Validate persistent agent checkpoint restoration
- [ ] Improve timeout handling

## v0.3 - AMD compatibility

- [ ] Investigate AMD Instinct MI50 support
- [ ] Evaluate HIP and ROCm compatibility
- [ ] Validate single MI50 inference
- [ ] Compare Pascal and Vega performance

## v0.4 - Multi-GPU research

- [ ] Dual MI50 inference
- [ ] Expert distribution across GPUs
- [ ] Investigate heterogeneous NVIDIA/AMD execution
- [ ] Optimize VRAM allocation

## Future research

- [ ] Linux support
- [ ] Additional legacy GPU architectures
- [ ] Additional model families
- [ ] Full 128K context validation
- [ ] Automated performance regression tests
- [ ] Simplified installation

Version targets are provisional and depend on technical feasibility.
