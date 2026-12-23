# Contributing to LegacyLLM

Contributions, hardware experiments, bug reports and
performance improvements are welcome.

## Reporting an issue

Please include:

- GPU model and VRAM
- CPU and system RAM
- Operating system
- GPU driver and CUDA or ROCm version
- Model and quantization
- Engine commit
- Runtime configuration
- Relevant sanitized error logs

## Submitting benchmarks

Distinguish cold inference from cached inference.

Include prompt length, generated tokens, timing,
hardware configuration and cache state.

## Submitting patches

Keep changes focused and reproducible.

Include validation results and describe any limitations.

Preserve all applicable upstream copyright and license notices.

## Privacy and security

Do not submit:

- API keys or access tokens
- Private conversation checkpoints
- Personal information
- Model weights
- Unnecessary compiled binaries
- Machine-specific configuration files

Experimental results should not be presented as guaranteed
performance or universal hardware compatibility.
