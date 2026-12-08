# KK v0.2 — Vietnamese AI / LLM Core (developer preview)

Architecture: CVNSS4.0 syntax (Haskell front-end v0.1, unchanged) + Koka type/effect/Perceus core (unchanged) + native KK library reference kernels + host-side dataset/training reference tooling. This is a foundation, not a transformer training framework or a performance claim.

## Run today (Node.js 22+; no npm dependencies)

Use the exact user-supplied CVNSS4.0 Converter 5.0.0-audit-safe JS file; it is not copied into this repository. It must be a trusted local CommonJS-compatible module. Its SHA-256 is recorded. From the repo root:
```sh
node kk/ai/cli.mjs test
node kk/ai/cli.mjs prepare kk/ai/demo.jsonl kk-data /path/to/converter.js cvss 128 16
node kk/ai/cli.mjs train-smoke kk-data kk-bigram.json 10
```
For CQN comparison, use a different new output directory and select cqn. Do not interpret loss comparisons between different token vocabularies as comparable perplexity. The smoke trainer uses masked next-token cross-entropy, dense bigram softmax and deterministic SGD; no attention, embeddings, autograd, GPU or transformer. Its vocabulary must be <=512. It saves a JSON model, not GGUF/safetensors. The demo is synthetic, intentionally tiny and unsuitable for scientific generalization.

## Input / output contract

UTF-8 JSONL: each document requires unique id, text, source, license, optional group (e.g. book/article/thread ID). Rights metadata is asserted by the data provider, not independently verified. Keep all variants/editions/segments of a source in the same group. Group hash split is deterministic approximately 80/10/10; small corpora may have empty held-out partitions. Exact NFC + whitespace-normalized duplicates are rejected across all splits. Near duplicates and benchmark contamination require a separate audit. Vocabulary fit on train only; frequency descending, tie by deterministic string order. Four fixed special IDs: PAD 0, UNK 1, BOS 2, EOS 3; ordinary keys are prefixed t:. Non-overlapping next-token windows respect document boundaries, shifted targets and padding masks.

Tokenization is Unicode lexical segmentation (letter runs, number runs, whitespace, other characters). Not a trained word segmenter/BPE and not a complete Vietnamese syllable validity checker. Whitespace runs collapse to one space token; each alphabetic run in CVSS mode is converted by the supplied converter. The exact raw source and normalized token pairs are kept in provenance.jsonl. CVNSS4.0 can merge distinct forms (lý/lí); do not claim token IDs alone recover CQN. Raw source may contain personal data; only process licensed, approved data and keep provenance private. The tool loads input and output in memory; use only small datasets until streaming/sharding is implemented.

## Native library

- lib/kk/ai/trit.kk: closed trit ADT, checked conversion and integer dot product.
- lib/kk/ai/tensor.kk: float64 dot reference with shape rejection; list-based, not SIMD/GPU.
- lib/kk/ai/sequence.kk: typed next-token window, invalid widths rejected.
- Existing std/os/task is experimental native CPU parallelism, JS sequential. Do not use unsafe FFI or shared mutable state for production claims.
- Test fixture test/kk/ai-core.kk checks ternary dot, shape errors and next-window. Native compiler CI required; not executed in the authoring environment.

Base27 utility: digit 0..26 <-> 3 balanced trits, lexicographic order (-1,0,+1). This defines digit order only, not a new CVNSS alphabet or an assertion of compatibility with all existing Base27 serialization schemes.

## Ecosystem roadmap / interfaces (not implemented adapters)

Vcorplus and CVNSS4.0-Data -> licensed JSONL provenance -> KK data preparation -> paired CQN/CVSS IDs -> future native streaming/sharding + vector kernels -> PyTorch/ONNX/BitNet adapter -> verified transformer training / inference. B27-G2P, TriNet and CIRhub are candidate integrations after schema and license validation. Do not mix language IDs with trit weight quantization; train full-precision baseline before ternary quantization-aware training.

Metrics for real experiments: normalized corpus dedup and split integrity, OOV, bytes/token, tokens/document, loss and character-normalized bits per byte, throughput, peak RAM, native vs Python/C/Rust comparison on identical data; held-out Vietnamese tasks and leakage audit. Evaluate CQN and CVSS under identical splits and model budgets. Preserve original text for scoring. No claim of 20M-token ingestion, GPU acceleration, Rust parity, or LLM quality yet.

## Verification

Host reference self-test uses a mock converter to isolate algorithm checks (real converter self-test is required by prepare); verify actual dataset with the CLI. Run upstream Koka CI, stack test --test-arguments="--match /kk/", and explicitly compile tensor.kk before promoting. Add streaming corpus loader, parallel bounded worker pool, native tensor memory/shape checks, GPU bridge, autograd and Transformer in later versions.
