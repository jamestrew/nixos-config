# Stream dictation cleanup on the NixOS desktop

December 21, 2026 · [Issue #8](https://github.com/jamestrew/nixos-config/issues/8) · [Reproduction instructions](../../benchmarks/stream/README.md)
**Keep Hex as the default.** Mini on Vulkan is the best trial candidate. It fixed all 15 controlled corrections for about 58 ms of extra median wait on real dictations. The private-history review could not establish a reliable real-world error rate.


## What you would wait for

Warm cleanup only, in milliseconds, median / p95. Each model saw the same 408 raw Hex entries once, including three duplicates. All had a saved final result. All used Cohere Transcribe 2 and the Clean up what I say profile. No audio, recognition or paste time is included.

| Raw words | Entries | Hex headless | Mini Vulkan | Stream-1 Vulkan |
|---|---:|---:|---:|---:|
| All | 408 | 7.8 / 24.6 | 65.8 / 198.8 | 144.0 / 415.0 |
| 1–20 | 216 | 5.6 / 9.1 | 40.0 / 68.0 | 94.9 / 149.4 |
| 21–80 | 177 | 12.9 / 24.5 | 107.4 / 195.6 | 220.0 / 403.2 |
| 81+ | 15 | 28.2 / 76.1 | 289.9 / 756.1 | 575.2 / 1405.9 |

Subtracting Hex time **within each pair** gives a median / p95 penalty of **58 / 176 ms for Mini** and **137 / 391 ms for Stream-1**. Mini exceeded 250 ms on 9 entries and 500 ms on one. Full Stream-1 exceeded those thresholds on 83 and 10 entries respectively, including two over a second. With only 15 long entries, nearest-rank p95 is the maximum. Six dictations exceeded 120 words. Both models processed those in consecutive 120-word chunks with times summed, so corrections spanning a boundary could be missed.

Hex 3.8.0 used a persistent headless evaluator and its default qwen3 policy for punctuated input. It has no Cohere option. Timing includes the local pipe round trip. Only 89/408 replay results exactly matched saved text, so the baseline estimates the cost of the tagger. The quality comparison uses the actual saved Hex text. Stream timings include the loopback HTTP round trip and response parsing. All Stream requests completed without empty or truncated generations.

## Controlled latency

Each cell reports warm median / p95 milliseconds and then median prompt / generation tokens per second. Each has 100 observations, from 20 examples repeated in five shuffled passes. The three bands extend the same 20 openings with fixed text. Length and output size therefore vary less than in the history. One slot, one request at a time, shared prefix caching, no consecutive identical synthetic inputs.

| Model and device | Short | Medium | Long |
|---|---:|---:|---:|
| Mini CPU | 217 / 252 · 184 / 68 | 512 / 569 · 438 / 68 | 1565 / 1661 · 1205 / 66 |
| Mini Vulkan | 37 / 49 · 1369 / 365 | 91 / 115 · 2434 / 402 | 257 / 294 · 6260 / 414 |
| Stream-1 CPU | 390 / 440 · 148 / 40 | 927 / 973 · 247 / 40 | 2669 / 2776 · 574 / 40 |
| Stream-1 Vulkan | 96 / 115 · 519 / 202 | 200 / 216 · 817 / 213 | 515 / 537 · 1659 / 222 |

Mini Vulkan won every band. Process launch to readiness plus the first short request measured 507 + 439 ms for Mini CPU, 677 + 329 ms for Mini Vulkan, 572 + 907 ms for full CPU and 1074 + 337 ms for full Vulkan. These are single process starts with uncontrolled filesystem and shader caches.

Intel i7-12700KF, Radeon RX 6800 XT (RADV), llama.cpp 1.1.1 b12977 (1579b02), six threads, batch 256, context 4096. Logs verified 0 vs 29/29 layers for Mini and 0 vs 26/26 for full. Mini verification used a separate CPU startup and the GPU replay because its first runs used quieter logging. Both used checksum-verified vocabulary Q4_K_M weights, Chat prompts, empty vocabulary, greedy decoding, no thinking and 512 output tokens per chunk. [Mini](https://huggingface.co/whisperstream/stream-1-mini) used its supplied template and [Stream-1](https://huggingface.co/whisperstream/stream-1) used embedded Jinja with reasoning off.

## Controlled correctness

Five distinct self-corrections at three lengths yielded 15 tests. Hex missed 7/15, keeping both ticket counts and both ports at every length, plus both names once. Both Stream models resolved all 15 on both devices in every pass. For example, “Use port 8080, actually use port 9090” became “Use port 9090” with both models. Hex kept the entire phrase.

On the other 45 cases, including intentional “like”, negations, false starts and clean speech, all three matched the reference words. Scoring ignores case, punctuation and equivalent number formats. Mini sometimes left a stray comma in “Ask Nora, to review it.” These are narrow tests with repeated openings. They establish a capability, not its frequency in daily use.

## What changed in the 408 saved dictations

These checks count observable changes. A removed word might be a successful correction or a mistake.

| Check | Hex | Mini | Stream-1 |
|---|---:|---:|---:|
| Changed words from raw, ignoring case and punctuation | 186/408 | 217/408 | 235/408 |
| Still contained um, uh or erm | 1/74 | 3/74 | 0/74 |
| Reduced count of “like” | 121/205 | 166/205 | 182/205 |
| Reduced likely intentional “like” phrases | 0/23 | 0/23 | 2/23 |
| Reduced count of negations | 0/124 | 1/124 | 3/124 |
| Lost a distinct digit sequence | 0/32 | 0/32 | 0/32 |

The [word checks](../../benchmarks/stream/audit.py) cover common phrases such as “would like”, “looks like” and “something like”. They cannot tell whether the negation was retracted or whether a name was recognized correctly.

### Blinded automated review

A local Qwen3-8B Q4_K_M judge saw each raw transcript and three anonymous candidates in shuffled order. It excluded two ambiguous cases. No human or audio review was performed. The following numbers measure **judge flags**, with substantial uncertainty about actual correctness.

| Judge flag | Saved Hex | Mini | Stream-1 |
|---|---:|---:|---:|
| Any cleanup error | 104/406 (25.6%) | 54/406 (13.3%) | 34/406 (8.4%) |
| Meaning change or dropped content | 23/406 (5.7%) | 18/406 (4.4%) | 17/406 (4.2%) |
| Missed correction | 2/125 (1.6%) | 1/125 (0.8%) | 0/125 (0%) |
| Unnecessary rewrite of clean speech | 0/184 | 0/184 | 0/184 |

**Do not use these percentages as measured error rates.** An initial numeric rubric performed poorly and was discarded. The revised judge detected only 3 of 7 known Hex misses, labeled those as meaning changes and flagged two word-equivalent answers per Stream model. It also accepted every output on supposedly clean speech even though the word sequences changed in 23, 24 and 25 cases respectively. Formatting can account for some changes.

A separate local check looked for an explicit old and new phrase without seeing candidates. It found all 15 synthetic corrections plus two false positives. Of 36 history entries with possible correction cues, it proposed 17 replacements. Each system retained the old phrase or lacked the exact new phrase on 16/17. This check can mistake ordinary uses of “actually” for corrections and miss paraphrases. Neither method provides a trustworthy denominator for actual self-corrections. Transcription mistakes and cleanup mistakes cannot be reliably separated from the available labels.

## Decision

Keep Hex as the default. If missed corrections are the main frustration, **trial Mini on Vulkan**. Its controlled correction advantage cost about 58 ms extra on a typical dictation, and it preserved the likely intentional “like” phrases. Full Stream-1 took roughly twice as long, changed wording more often, and did not improve on Mini in the controlled tests. The automated review suggests fewer residual disfluencies with full Stream-1, but gives little reliable evidence of a meaning-preservation advantage. A blinded human review of confirmed corrections and changed negations would be the most useful evidence before switching.
