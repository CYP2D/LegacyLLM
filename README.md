# LegacyLLM

**Old hardware. Modern intelligence.**

![Status](https://img.shields.io/badge/status-alpha-orange)
![Platform](https://img.shields.io/badge/platform-Windows-blue)
![GPU](https://img.shields.io/badge/GPU-GTX%201080-76B900)
![CUDA](https://img.shields.io/badge/CUDA-12.9-green)
![License](https://img.shields.io/badge/license-MIT-blue)

LegacyLLM is an experimental inference project exploring how
modern large language models can run on older consumer hardware
through GPU acceleration, system RAM caching and SSD-backed
expert streaming.

## Proof of concept

A 222.9 GB DeepSeek V4.1 Flash model running locally on a
2016 NVIDIA GTX 1080 with only 8 GB of VRAM.

No cloud inference. No model API subscription.
No requirement to fit the entire model into GPU memory.

## Validated hardware

| Component | Configuration |
|---|---|
| GPU | NVIDIA GTX 1080 8 GB |
| Architecture | Pascal SM 6.1 |
| CPU | Intel Core i7-8700K |
| System RAM | 64 GB DDR4 |
| Storage | Samsung 990 EVO 2 TB NVMe |
| Operating system | Windows 11 |
| CUDA toolkit | 12.9 |
| Python | 3.12.10 |
| Observed PCIe link | Gen3 x4 |

## Validated capabilities

- [x] Pascal-compatible CUDA compilation
- [x] Q3_K Engram support
- [x] SSD-backed expert streaming
- [x] RAM expert caching
- [x] Persistent conversation checkpoints
- [x] OpenAI-compatible chat completions
- [x] Streaming responses
- [x] Native function calling
- [x] Complete tool execution loops
- [x] OpenCode Desktop integration
- [x] Autonomous Python coding
- [x] Independently verified unit tests
- [x] Initialization with 131072-token context capacity
- [ ] Full 128K context inference validation
- [ ] AMD Instinct MI50 support
- [ ] Multi-GPU inference
- [ ] Linux validation

## Architecture

```mermaid
flowchart TD
    A[OpenCode / AI applications] --> B[OpenAI-compatible API]
    B --> C[LegacyLLM launcher]
    C --> D[Patched PolyStrata engine]
    D --> E[GPU - 8 GB VRAM]
    D --> F[System RAM - 64 GB]
    D --> G[NVMe SSD - Model weights]
    D --> H[Persistent conversation cache]
```

LegacyLLM builds upon a historical PolyStrata engine
with targeted compatibility patches for Pascal GPUs
and Q3_K Engram embeddings.

The project does not distribute model weights.

## Supported model

- Model: DeepSeek V4.1 Flash 1214
- Quantization: IQ2_XXS-Engram-Q3_K
- Download size: approximately 222.9 GB
- Routed experts: 384 per layer
- Active experts: 6
- Layers: 40

Model repository:

https://huggingface.co/AtomicChat/DeepSeek-V4.1-Flash-1214-Uncensored-GSQ-RCO-GGUF

Other models and quantizations have not been validated.

## Benchmark results

| Benchmark | Observed result |
|---|---:|
| Warm code generation | 2.4 tokens/s |
| Short API decode smoke test | 2.9 tokens/s |
| Repeated prompt cache reuse | 95.2% |
| Repeated prompt prefill reduction | 19.3x |
| Tool-result conversation reuse | 95.7% |
| Long-prompt expert cache hit rate | 91.1% |
| Cold OpenCode prefill | 1.17 tokens/s |
| Independently verified unit tests | 6/6 |

These are individual experimental measurements, not guaranteed
throughput figures. Performance depends on cache state,
prompt length, hardware and expert routing.

See [standalone API results](benchmarks/GTX1080/standalone-api.md) for detailed measurements.

## Real autonomous coding

LegacyLLM completed an autonomous coding task in OpenCode Desktop.

The agent was asked to:

1. Create a Python calculator module.
2. Implement four arithmetic operations.
3. Handle division by zero.
4. Generate unit tests.
5. Execute the tests and report the results.

Results:

- Two Python files generated.
- Five tool operations.
- Six unit tests passed.
- Independent test execution confirmed all six results.
- Initial successful prompt: 7856 tokens.
- Total client-reported duration: 135 minutes and 17 seconds.

The task was completed successfully, but the runtime demonstrates
that substantial performance optimization is still required.

See [agent benchmark](benchmarks/GTX1080/opencode-agent.md)
and [generated code](benchmarks/GTX1080/agent-output/).

## Installation

### Prerequisites

- Windows 11
- Git
- Python 3.12
- CUDA Toolkit 12.9
- Compatible NVIDIA driver
- MSVC C++ compiler and Windows SDK
- CMake and Ninja
- Hugging Face CLI
- Sufficient SSD capacity for the model
- 64 GB RAM recommended for the validated configuration

The compiler environment must be configured before building.

### Clone LegacyLLM

```powershell
git clone https://github.com/CYP2D/LegacyLLM.git
cd LegacyLLM
```

### Install

From a PowerShell environment with the required compiler tools:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/install.ps1 `
    -SourceDir "D:\AI\PolyStrata-Legacy" `
    -ModelDir "D:\AI\Models\DeepSeek" `
    -CudaPath "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.9"
```

For existing compatible installations, the installer also
supports -SkipDownload and -SkipBuild.

The installer reuse workflow has been validated.
A completely fresh end-to-end installation remains unverified.

### Start the server

Stable 2048-token profile:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/start-server.ps1
```

Experimental 128K profile:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/start-server.ps1 `
    -Profile 128k-experimental
```

The API is available locally at:

http://127.0.0.1:18859/v1

### Stop the server

Press Ctrl+C once and wait for graceful shutdown.

Persistent conversation checkpoints may be saved to disk
and reused during subsequent sessions.

## OpenCode integration

A provider configuration example is available in:

[integrations/opencode](integrations/opencode/)

Use the experimental context profile when testing agentic
workloads that exceed the stable 2048-token context.

The provider context limit must match the running server.

## Repository structure

| Directory | Purpose |
|---|---|
| patches | Engine compatibility modifications |
| scripts | Installation, compilation and launch automation |
| configs | Portable hardware configuration templates |
| benchmarks | Experimental results and generated code |
| tests | Numerical formula validation |
| integrations | Client integration examples |
| licenses | Third-party license notices |

## Known limitations

LegacyLLM is an experimental research project, not a
production-ready inference engine.

- Cold prompt processing is extremely slow on the tested GPU.
- Full 128K context inference has not been validated.
- Only one GPU and model configuration have been tested.
- Direct CUDA numerical validation of the new Q3_K kernel
  remains pending.
- The first OpenCode request encountered an engine timeout
  before a subsequent attempt succeeded.
- The tested GPU operates at PCIe Gen3 x4.
- The precise impact of PCIe bandwidth remains unisolated.
- Fresh installation and broader hardware compatibility
  require additional testing.

## Roadmap

- Improve cold prefill performance.
- Investigate Pascal quantization kernel efficiency.
- Profile PCIe transfers and Windows memory pressure.
- Improve installation reproducibility.
- Investigate AMD Instinct MI50 compatibility.
- Explore heterogeneous and multi-GPU inference.
- Expand supported models and quantizations.
- Validate longer context workloads.

## Credits

LegacyLLM builds upon the work of:

- [PolyStrata](https://github.com/VecSzn/PolyStrata)
- [Project Maya](https://github.com/mw00/project-maya)
- [GGML](https://github.com/ggml-org/ggml)
- [llama.cpp](https://github.com/ggml-org/llama.cpp)
- [DeepSeek](https://huggingface.co/deepseek-ai)
- [AtomicChat](https://huggingface.co/AtomicChat)

LegacyLLM is an independent experimental project and is
not an official release of these upstream projects.

See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)
for attribution and licensing information.

## Project authorship and AI collaboration

LegacyLLM is a human-led, AI-assisted research project.

- **CYP2D** - Project creator and maintainer, research direction,
  hardware experimentation, implementation, testing and validation.
- **ChatGPT (OpenAI)** - AI research and engineering assistant,
  contributing to technical investigation, CUDA compatibility
  patches, Q3_K Engram implementation, debugging, numerical
  validation, benchmark analysis, automation scripts and
  project documentation.

This project demonstrates how human expertise and AI-assisted
engineering can work together to extend the capabilities of
older computing hardware.

All upstream authors retain their respective credits and
copyright notices. AI assistance does not imply official
endorsement by OpenAI.

## License

MIT. See [LICENSE](LICENSE).

Model weights are distributed separately and remain subject
to their respective licensing terms.

---

**LegacyLLM - Exploring the limits of existing hardware.**
