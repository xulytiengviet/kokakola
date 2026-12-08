# KokaKola (KK) — CVNSS4.0 native front-end preview

**v0.2 Vietnamese AI / LLM Core:** [data pipeline, typed native kernels, and training smoke test](ai/README.md). The v0.1 compiler foundation below is retained.

KK is an opt-in surface language of Koka, implemented in Haskell. It is not a new type system, a new runtime, or a Rust clone. Upstream baseline: `a73c1c107e6371bcc7afa1167e0c50a75bc1df40` (Koka development version 3.3.0). Apache-2.0; retain upstream notices.

## Build and run

Install the upstream Stack/GHC/Alex and native C toolchain as described in the root README. From the repository root:

```sh
stack build
stack exec koka -- -e test/kk/basic.kk
stack exec koka -- -e -O2 test/kk/parallel.kk
stack test --test-arguments="--match /kk/"
```

KK source uses the existing `.kk` extension and **exact first-line marker** `// kk:cvnss4.0` (LF or CRLF). No marker means original Koka. Do not put a documentation comment immediately after the marker without a blank line. The command remains `koka` to preserve the upstream build; KK is the language name. For the initial release, ASCII CVNSS4.0 spellings are authoritative; direct Unicode Quốc ngữ code is not yet supported.

```
// kk:cvnss4.0

haml gapb-doiy(x: sob-wyly): sob-wyly
  x * 2

cogy-kai haml chihj()
  jaj-trir cetb-qaz = gapb-doiy(21)
  xadb-zogl(cetb-qaz)
  xadb-zogl("haml chihj()")
```

Expected output: 42 followed by the unchanged literal. The regression fixtures specify expected output, not proof of a passing compiler build.

## Native pipeline

Koka lexer -> KK token map (only marked sources) -> Koka layout -> parser -> kind/type/effect inference -> Core -> Perceus -> existing code generation. The map is before layout because layout uses canonical keywords. Original token ranges are preserved. The module is included in both the existing Hpack source-discovery path and Cabal file. No changes to Type, Kind, Core, Backend, kklib or standard libraries.

Keywords and aliases are explicit, deterministic, case-sensitive and reserved in KK mode; no probabilistic decoding or text replacement. Unqualified names and constructors only; qualified module paths and references stay native Koka. Ordinary identifiers are their exact ASCII spelling, not their inferred CQN equivalent. If two CQN words collapse to one spelling, authors must choose distinct ASCII identifiers; no claim of lossless CQN recovery. Aliases map to existing Koka identifiers, so e.g. declaring both `chihj` and `main` does not create separate identifiers. Standard name resolution/type checking applies. Name aliases may be used only where the canonical name is valid. Koka's lexical rules still apply. No new syntax or effects are invented.

## Frozen vocabulary

Generated from the supplied CVNSS4.0 converter 5.0.0-audit-safe; spaces replaced with hyphens, constructor initial case capitalized. The full converter is intentionally not loaded in the compiler. Verify using the supplied converter locally:

```sh
node kk/check-vocabulary.cjs /absolute/path/to/converter.js
```

| Quốc ngữ | KK | Koka | Class |
|---|---|---|---|
| hàm | haml | fun | keyword |
| giá trị | jaj-trir | val | keyword |
| biến | bilb | var | keyword |
| nếu | neub | if | keyword |
| thì | thil | then | keyword |
| khác | kac | else | keyword |
| so khớp | so-kopx | match | keyword |
| kiểu | ciwq | type | keyword |
| hiệu ứng | hiwf-ugx | effect | keyword |
| nhập | nhapf | import | keyword |
| công khai | cogy-kai | pub | keyword |
| trả về | traz-ved | return | keyword |
| với | voix | with | keyword |
| điều khiển | diwd-kilq | ctl | keyword |
| mô đun | moy-dun | module | keyword |
| hàm ẩn | haml-anq | fn | keyword |
| như | nhuo | as | keyword |
| xử lý | xuv-lij | handler | keyword |
| trong | trogp | in | keyword |
| cấu trúc | caub-truc | struct | keyword |
| bí danh | bij-zahp | alias | keyword |
| ngoại | wojr | extern | keyword |
| chính | chihj | main | name |
| xuất dòng | xadb-zogl | println | name |
| số nguyên | sob-wyly | int | name |
| chuỗi | chujg | string | name |
| song song | sogp-sogp | parallel | name |
| tác vụ | tac-vur | task | name |
| chờ | chok | await | name |
| đặt số luồng | dath-sob-luzd | task-set-default-concurrency | name |
| đúng | Dugj | True | constructor |
| sai | Sai | False | constructor |

## Concurrency and memory safety

Compiler executable already uses GHC -threaded and -N8; this is separate from parallelism in a compiled program. Native programs can use existing experimental std/os/task (task, await, parallel), including task-set-default-concurrency. std/async provides async effects, channels and promises; asynchronous I/O is not automatically CPU parallelism. The upstream JS task implementation is sequential, and the task test is excluded for WASM. The native task runtime uses thread-sharing and atomic reference counting; its unsafe FFI and experimental status are inherited. KK does not provide a Rust Send/Sync or borrow-checker guarantee. Do not use experimental LVar/unsafe FFI for a production safety claim. Keep state isolated, prefer pure tasks, explicitly test publication, sharing, cancellation and races. Existing upstream task-publish and task-shared tests are retained. KK parallel.kk is adapted from upstream task-shared.kk (upstream copyright retained in that original file).

## Acceptance gates

- Existing upstream CI and all golden fixtures must pass.
- KK differential tests: marked and unmarked programs, source ranges, literal/qualified-name preservation, canonical name collision, type/effect errors.
- Before production claims: C backend ASan/UBSan, supported TSan runs and stress tests; document limitations and review FFI boundaries.
- Rust comparison: same algorithm, data, native compiler optimization, CPU, thread counts 1/2/4/8, wall time median and p95, peak RSS, speedup and confidence intervals. No measured Rust parity or guaranteed race freedom in v0.1.
- Future: KK CLI alias, localized diagnostics, editor mode, formal collision-aware CQN editor, verified native concurrency SDK and Base27/Trit library.

## Status

Source-level preview. CI/build and benchmark outcomes must be reported separately; no release-quality or production-safety claim.

## Unified CVNSS4.0 ecosystem — contract v1

CVNSS4.0 là DNA ngôn ngữ; Base27 và Trit là nền tảng toán học; TinyKk là lõi trí tuệ cấu trúc; ViNano là nhà máy huấn luyện và chưng cất mô hình sinh; KiFa là cơ chế suy luận; Vcorplus là nền tảng dữ liệu; KokaKola là hướng phát triển compiler và native execution.

**Vai trò của kho này:** Compiler và native execution. Giữ Koka Haskell/type/effect/Perceus; tái sử dụng ABI ngôn ngữ và typed trit kernels qua adapter có kiểm thử. Native ML/FFI parity chưa được chứng nhận.

[Hợp đồng máy đọc v1.0.0 (immutable revision)](https://github.com/xulytiengviet/TinyKk/blob/322d3dea0b97df5a0da448cdecf4a9a5ebca7b6c/specs/unified-ecosystem.v1.json) · [Registry hiện hành](https://github.com/xulytiengviet/TinyKk/blob/main/specs/unified-ecosystem.v1.json) · [Verifier](https://github.com/xulytiengviet/TinyKk/blob/main/scripts/verify_unified_ecosystem.py).

Trao đổi nguyên văn CQN/UTF-8 và feature IDs có fingerprint; token IDs, trọng số, model ABI, wire formats và native ABI vẫn độc lập. Các pin và giấy phép hiện hữu giữ nguyên. Hợp đồng kiến trúc không phải bằng chứng CI, huấn luyện, hiệu năng hay tương thích runtime hoàn chỉnh.
