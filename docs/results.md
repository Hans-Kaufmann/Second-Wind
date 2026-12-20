# Results

All numbers are tokens per second, measured on 20 December 2026 on one PC, after a restart, with nothing else using the cards.

## Setup

| | |
| --- | --- |
| Cards | 2x EVGA GTX 1080 Ti (one SC, one SC2), each on PCIe 3.0 x16, with an SLI HB bridge fitted and SLI switched on in the driver (the bridge carries none of this data) |
| Clocks | overclocked, locked at about 2.0 GHz, memory at 1400 MHz on both cards (stock is 1376; `nvidia-smi` shows it as 5602 MHz) |
| Cooling | phase-change thermal pads and thermal putty, good airflow |
| Processor | Intel Xeon E5-2690 v4, 14 cores |
| Board | ASUS X99-A |
| Memory | 64 GB DDR4-2400 in eight 8 GB sticks (four channels), of which WSL2 may use 32 GB |
| System | Windows 11, WSL2 with Ubuntu 22.04, NVIDIA driver 582.78 |
| Built with | CUDA 12.8, GCC 11.4, without NCCL |
| llama.cpp | b13448 (3ea58b1) with the patches |
| Model | Gemma 4 12B, Q6_K (9.1 GiB), and its MTP helper file |

"graphs" is patch 2, "Q6_K" is patch 3. "Generic" is the way GTX 10 cards add up the two halves today, "internal" is patch 1.

## llama-bench

`-p 512,2048 -n 128 -r 3`, two rounds, the second one in reverse order.

| mode | reading 512 | reading 2048 | writing |
| --- | ---: | ---: | ---: |
| first card | 635 / 624 | 572 / 564 | 24.7 / 23.9 |
| first card, graphs | 626 / 625 | 568 / 566 | 25.5 / 25.4 |
| second card | 632 / 618 | 571 / 567 | 24.5 / 24.5 |
| second card, graphs | 627 / 632 | 568 / 571 | 25.4 / 25.0 |
| half the layers each (`-sm layer`) | 628 / 626 | 848 / 848 | 23.8 / 23.7 |
| half the layers each, graphs | 625 / 626 | 846 / 849 | 24.9 / 24.8 |
| every layer on both (`-sm tensor`), generic | 633 | 582 | 8.0 |
| every layer on both, generic, graphs | 641 | 586 | 12.3 |
| every layer on both, internal | 980 / 971 | 868 / 859 | 18.3 / 18.6 |
| every layer on both, internal, graphs | 981 / 974 | 872 / 859 | 37.6 / 37.3 |

With patch 3, measured later the same night:

| mode | without Q6_K | with Q6_K |
| --- | ---: | ---: |
| one card, graphs | 25.2 | 29.6 |
| every layer on both, internal, graphs (12 runs each, alternating) | 35.5 to 37.0 | 39.4 to 41.4 |

## Real chats (llama-server)

Temperature 0, best of 2. Three questions: a fact, some Python code, a short story.

| mode | fact | code | story |
| --- | ---: | ---: | ---: |
| one card | 23.7 | 23.6 | 23.6 |
| one card, graphs | 24.6 | 24.5 | 24.5 |
| one card, graphs, Q6_K | 28.4 | 28.4 | 28.4 |
| two cards, internal | 17.3 | 17.7 | 17.8 |
| two cards, internal, graphs | 35.2 | 35.4 | 35.4 |
| two cards, internal, graphs, Q6_K | 39.3 | 37.0 | 39.0 |
| one card + helper file | 35.1 | 55.4 | 35.3 |
| one card + helper file, graphs | 37.4 | 59.4 | 37.2 |
| one card + helper file, graphs, Q6_K | 37.0 | 58.8 | 36.9 |
| two cards + helper file, internal, graph reuse off | 23.8 | 38.9 | 23.9 |
| two cards + helper file, internal, graphs | 47.4 | 73.8 | 46.6 |
| two cards + helper file, internal, graphs, Q6_K | 46.7 | 72.7 | 45.8 |

Four chats at once, added up: one card 72.3, one card with graphs 73.2, two cards internal 64.0, two cards internal with graphs 99.6, the same with Q6_K 96.5.

## Comparing the answers

`llama-perplexity`, one token at a time (`-ub 1`), 512 tokens per chunk, full-size sums between the cards. The reference of each row is the same mode without the patch in question.

| run | chunks | mean KLD | maximum KLD | same top token |
| --- | ---: | ---: | ---: | ---: |
| Gemma, two cards, graphs | 3 | -0.000000 | 0.000051 | 100 % |
| Gemma, one card, graphs | 2 | -0.000001 | 0.000060 | 100 % |
| Qwen4-35B-A3B, first 20 of 41 layers, two cards, graphs | 2 | 0.000000 | 0.000004 | 100 % |
| Gemma, two cards, graphs, Q6_K | 2 | -0.000000 | 0.000051 | 100 % |
| Gemma, one card, graphs, Q6_K | 2 | -0.000001 | 0.000060 | 100 % |
| Qwen4-35B-A3B, first 20 of 41 layers, two cards, graphs, Q6_K | 2 | 0.000000 | 0.000004 | 100 % |

Patch 1 against the generic way, reading 512 tokens at a time, measured the day before at lower clocks. The reference is one card:

| run | mean KLD | same top token |
| --- | ---: | ---: |
| one card, reading 256 at a time instead | 0.050005 | 95.294 % |
| two cards, generic | 0.085134 | 94.510 % |
| two cards, internal, full-size sums | 0.085134 | 94.510 % |
| two cards, internal, default (16-bit sums) | 0.111609 | 93.211 % |

So patch 1 changes nothing compared with the generic way. The difference from one card comes from splitting the work, and is of the same kind as the one you get from reading in smaller pieces.

## The parts on their own

| | before | after |
| --- | ---: | ---: |
| adding up 4,096 numbers across the cards (`test-backend-allreduce perf`) | 494 us | 45.5 us |
| 1,300 tiny jobs on each card, started one by one / as graphs of 13 | 53 to 99 ms | 6 to 12 ms |
| Q6_K matrix of 15,360 x 3,840, model data read per second | 267 to 297 GB/s | 329 to 359 GB/s |

The last row varied with the memory clock, which was raised during the night. For small matrices the new calculation is about even, and slower for very small ones.

## Power

About 270 W for a card working alone, about 200 W each when both share every layer, because they spend part of the time waiting for each other. The limit is 300 W.
