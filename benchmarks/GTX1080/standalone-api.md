# Standalone API validation

Date: 2026-12-23

- GPU: NVIDIA GTX 1080 8 GB
- System RAM: 64 GB
- Model: DeepSeek V4.1 Flash 1214
- Quantization: IQ2_XXS-Engram-Q3_K
- Model size: approximately 222.9 GB
- Python: 3.12.10
- Context: 2048 tokens

## Results

- Independent Python environment: PASS
- Automated model packing: PASS
- Configuration generation: PASS
- Standalone server launcher: PASS
- Health endpoint: PASS
- Model discovery endpoint: PASS
- Chat completion endpoint: PASS
- Arithmetic test: PASS (17 * 23 = 391)

## Initial performance

- Prompt tokens: 16
- Completion tokens: 2
- Prefill speed: 1.6 tokens/s
- Decode speed: 2.9 tokens/s
- Prefill duration: 10.0016 seconds

This short smoke test is not a sustained throughput benchmark.

## Extended API validation

| Test | Prompt tokens | Cached tokens | Output tokens | Prefill seconds | Decode tokens/s |
|---|---:|---:|---:|---:|---:|
| Python code - cold | 21 | 0 | 83 | 7.7389 | 2.0 |
| Python code - warm | 21 | 20 | 83 | 0.4001 | 2.4 |
| Native tool call | 274 | 0 | 40 | 367.4343 | 1.9 |
| SSE streaming | 11 | 0 | 54 | 5.0245 | 1.5 |

- Code generation: PASS
- Identical repeated output: PASS
- Prompt cache reuse: PASS (20/21 tokens)
- Prefill duration reduction: 19.3x through cache reuse
- Native function calling: PASS
- Structured tool arguments: PASS
- SSE streaming: PASS
- Stream termination with [DONE]: PASS

## Known performance limitations

- Cold tool-schema prefill remains very slow.
- GPU PCIe link observed at Gen3 x4 instead of x16.
- The performance impact of the PCIe limitation is not isolated.
- Full 128K inference has not been validated.
- These results are smoke tests, not comprehensive benchmarks.

## Complete tool-calling loop

- Native tool request: PASS
- Tool result ingestion: PASS
- Final answer: PASS (44323)
- Prompt tokens: 327
- Cached tokens: 313
- New prompt tokens: 14
- Cache reuse: 95.72%
- Prefill duration: 4.0158 seconds
- Generation duration: 6.1686 seconds
- Generation tokens: 11
- Decode speed: 1.8 tokens/s

Conversation reuse substantially reduces repeated prompt processing.
