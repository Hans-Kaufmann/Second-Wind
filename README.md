<p align="center">
  <img src="images/banner.svg" alt="Second Wind" width="100%">
</p>

<h3 align="center">To all my Pascal friends, it is still NOT safe to upgrade.</h3>

<p align="center">
  <b>Pascal's apparent inability to perform efficient multi-GPU inference is, at least for these workloads, substantially a consequence of software optimisation paths that were never properly enabled or implemented for the architecture. Second Wind demonstrates that removing those restrictions allows the existing hardware to deliver considerably better performance without changing its physical capabilities.</b>
</p>

<p align="center">
  <a href="#try-it">Try it</a> &nbsp;&bull;&nbsp;
  <a href="#the-patches">The patches</a> &nbsp;&bull;&nbsp;
  <a href="#under-windows-with-wsl2">Windows with WSL2</a> &nbsp;&bull;&nbsp;
  <a href="#on-native-linux">Native Linux</a> &nbsp;&bull;&nbsp;
  <a href="docs/results.md">All results</a> &nbsp;&bull;&nbsp;
  <a href="docs/what-we-learned.md">What went wrong</a> &nbsp;&bull;&nbsp;
  <a href="docs/sli-bridge.md">The SLI bridge</a> &nbsp;&bull;&nbsp;
  <a href="docs/open-questions.md">Open questions</a>
</p>

---

[llama.cpp](https://github.com/ggml-org/llama.cpp) can already split a model over two GTX 1080 Ti's. Under Windows with WSL2, a single chat just doesn't get any faster from it. These patches change that, and the answers stay [as right as before](#are-the-answers-still-right). Compared with llama.cpp in its fastest mode, Second.Wind writes [1.4 to 2.4 times as fast under WSL2](#under-windows-with-wsl2). In the same mode it is up to 7 times as fast there. On native Linux llama.cpp already gets part of the way by itself, and the patches [add another 8 to 46 %](#on-native-linux) for most models.

**All 17 models on native Linux,** the faster of the two systems for nearly all of them. [Windows with WSL2](#under-windows-with-wsl2) has its own chart below. Writing is how fast the answer appears. Reading, further down, is how fast the model takes in what you give it.

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="images/models/head-dark.svg"><img src="images/models/head-light.svg" alt="Tokens per second while writing on native Linux" width="860" align="top"></picture>
<a href="https://huggingface.co/prithivMLmods/Q3.5-4B-OpusGLM-MAX-0731-ablated-GGUF/blob/main/Q3.5-4B-OpusGLM-MAX-0731-ablated.Q6_K.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/qwen-3.5-4b-q6_k-dark.svg"><img src="images/models/qwen-3.5-4b-q6_k-light.svg" alt="Qwen 3.5 4B, Q6_K, native Linux: llama.cpp 83.9, Second.Wind 117.4" width="860" align="top"></picture></a>
<a href="https://huggingface.co/unsloth/gemma-4-12b-it-GGUF/blob/main/gemma-4-12b-it-Q4_K_M.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/gemma-4-12b-q4_k_m-dark.svg"><img src="images/models/gemma-4-12b-q4_k_m-light.svg" alt="Gemma 4 12B, Q4_K_M, native Linux: llama.cpp 40.3, Second.Wind 57.5" width="860" align="top"></picture></a>
<a href="https://huggingface.co/culturerevolt/gemma-4-12b-heretic-abliterated-GGUF/blob/main/gemma-4-12b-heretic-Q6_K.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/gemma-4-12b-q6_k-dark.svg"><img src="images/models/gemma-4-12b-q6_k-light.svg" alt="Gemma 4 12B, Q6_K, native Linux: llama.cpp 35.8, Second.Wind 52.4" width="860" align="top"></picture></a>
<a href="https://huggingface.co/bartowski/NousResearch_Hermes-4-14B-GGUF/blob/main/NousResearch_Hermes-4-14B-Q6_K.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/hermes-4-14b-q6_k-dark.svg"><img src="images/models/hermes-4-14b-q6_k-light.svg" alt="Hermes 4 14B, Q6_K, native Linux: llama.cpp 36.9, Second.Wind 50.0" width="860" align="top"></picture></a>
<a href="https://huggingface.co/ggml-org/gpt-oss-20b-GGUF/blob/main/gpt-oss-20b-MXFP4.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/gpt-oss-20b-mxfp4-dark.svg"><img src="images/models/gpt-oss-20b-mxfp4-light.svg" alt="GPT-OSS 20B, MXFP4, native Linux: llama.cpp 113.2, Second.Wind 141.3" width="860" align="top"></picture></a>
<a href="https://huggingface.co/ngxson/Relic-Y2K-20B-Chat-GGUF/blob/main/Relic-Y2K-20B-Chat-Q4_K_M.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/relic-y2k-20b-q4_k_m-dark.svg"><img src="images/models/relic-y2k-20b-q4_k_m-light.svg" alt="Relic-Y2K 20B, Q4_K_M, native Linux: llama.cpp 30.2, Second.Wind 34.3" width="860" align="top"></picture></a>
<a href="https://huggingface.co/bartowski/p-e-w_phi-4-heretic-GGUF/blob/main/p-e-w_phi-4-heretic-Q8_0.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/phi-4-14b-q8_0-dark.svg"><img src="images/models/phi-4-14b-q8_0-light.svg" alt="Phi-4 14B, Q8_0, native Linux: llama.cpp 33.1, Second.Wind 38.4" width="860" align="top"></picture></a>
<a href="https://huggingface.co/AtomicChat/Muse-Glimmer-1.5-30B-Uncensored-GGUF/blob/main/Muse-Glimmer-1.5-30B-Uncensored-Q4_K_M.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/muse-glimmer-1.5-30b-q4_k_m-dark.svg"><img src="images/models/muse-glimmer-1.5-30b-q4_k_m-light.svg" alt="Muse Glimmer 1.5 30B, Q4_K_M, native Linux: llama.cpp 25.0, Second.Wind 31.8" width="860" align="top"></picture></a>
<a href="https://huggingface.co/bartowski/BAAI_AREX-2-GGUF/blob/main/BAAI_AREX-2-Q4_K_M.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/arex-2-27b-q4_k_m-dark.svg"><img src="images/models/arex-2-27b-q4_k_m-light.svg" alt="AREX-2 27B, Q4_K_M, native Linux: llama.cpp 24.1, Second.Wind 30.6" width="860" align="top"></picture></a>
<a href="https://huggingface.co/mradermacher/Inkling-2-Mini-26B-The-DECKARD-Heretic-Uncensored-Turbo-Brilliance-V2.0-50X-i1-GGUF/blob/main/Inkling-2-Mini-26B-The-DECKARD-Heretic-Uncensored-Turbo-Brilliance-V2.0-50X.i1-Q4_K_M.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/inkling-2-mini-26b-q4_k_m-dark.svg"><img src="images/models/inkling-2-mini-26b-q4_k_m-light.svg" alt="Inkling 2 Mini 26B, Q4_K_M, native Linux, with an open pull request: llama.cpp 43.4, Second.Wind 47.4" width="860" align="top"></picture></a>
<a href="https://huggingface.co/unsloth/Nemotron-3-Nano-30B-A3B-GGUF/blob/main/Nemotron-3-Nano-30B-A3B-Q4_0.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/nemotron-3-nano-30b-q4_0-dark.svg"><img src="images/models/nemotron-3-nano-30b-q4_0-light.svg" alt="Nemotron 3 Nano 30B, Q4_0, native Linux, with an open pull request: llama.cpp 104.6, Second.Wind 140.7" width="860" align="top"></picture></a>
<a href="https://huggingface.co/DavidAU/Qwen3.5-9B-The-Defiant-Fable-Uncensored-Heretic-NEO-IMATRIX-MAX-MTP-GGUF/blob/main/Qwen3.5-9B-The-Defiant-Fable-Uncnr-Heretic-plusIQ-NEO-MAX-MTP-bf16.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/qwen-3.5-9b-bf16-dark.svg"><img src="images/models/qwen-3.5-9b-bf16-light.svg" alt="Qwen 3.5 9B, BF16, native Linux: llama.cpp 37.2, Second.Wind 40.0" width="860" align="top"></picture></a>
<a href="https://huggingface.co/bartowski/mistralai_Devstral-Small-2-24B-Instruct-2512-GGUF/blob/main/mistralai_Devstral-Small-2-24B-Instruct-2512-Q6_K.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/devstral-small-2-24b-q6_k-dark.svg"><img src="images/models/devstral-small-2-24b-q6_k-light.svg" alt="Devstral Small 2 24B, Q6_K, native Linux: llama.cpp 22.6, Second.Wind 29.4" width="860" align="top"></picture></a>
<a href="https://huggingface.co/DavidAU/Llama-3.2-8X3B-GATED-MOE-Reasoning-Dark-Champion-Instruct-uncensored-abliterated-18.4B-GGUF/blob/main/L3.2-8X3B-GATED-MOE-RSN-Dark-Champion-Inst-18.4B-uncen-ablit_D_AU-Q8_0.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/dark-champion-8x3b-q8_0-dark.svg"><img src="images/models/dark-champion-8x3b-q8_0-light.svg" alt="Dark Champion 8X3B, Q8_0, native Linux: llama.cpp 71.9, Second.Wind 83.3" width="860" align="top"></picture></a>
<a href="https://huggingface.co/bartowski/GrootTeam_Groot-19B-A3B-261023-GGUF/blob/main/GrootTeam_Groot-19B-A3B-261023-Q8_0.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/groot-19b-a3b-q8_0-dark.svg"><img src="images/models/groot-19b-a3b-q8_0-light.svg" alt="Groot 19B-A3B, Q8_0, native Linux: llama.cpp 68.2, Second.Wind 88.0" width="860" align="top"></picture></a>
<a href="https://huggingface.co/llmfan46/Qwen3.6-35B-A3B-uncensored-heretic-Native-MTP-Preserved-GGUF/blob/main/Qwen3.6-35B-A3B-uncensored-heretic-Native-MTP-Preserved-Q4_K_S.gguf"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/qwen-3.6-35b-a3b-q4_k_s-dark.svg"><img src="images/models/qwen-3.6-35b-a3b-q4_k_s-light.svg" alt="Qwen 3.6 35B-A3B, Q4_K_S, native Linux: llama.cpp 80.8, Second.Wind 91.5" width="860" align="top"></picture></a>
<a href="https://huggingface.co/huihui-ai/Huihui-Qwen4-35B-A3B-abliterated-GGUF/tree/main/unsloth/UD-Q6_K_XL"><picture><source media="(prefers-color-scheme: dark)" srcset="images/models/qwen-4-35b-a3b-q4_k_s-dark.svg"><img src="images/models/qwen-4-35b-a3b-q4_k_s-light.svg" alt="Qwen 4 35B-A3B, Q4_K_S, native Linux: llama.cpp 63.6, Second.Wind 67.5" width="860" align="top"></picture></a>
<picture><source media="(prefers-color-scheme: dark)" srcset="images/models/foot-dark.svg"><img src="images/models/foot-light.svg" alt="" width="860" align="top"></picture>
</p>

**Both cards' memory works as one pool.** llama.cpp normally gives each card half the layers. Both memories get filled, but for one chat the cards take turns, so only one of them is read at a time. When both work on every layer, each card holds half of everything and both read at once, so their speeds add up. With Devstral Small 2 24B that took our PC from 13.7 to 27.2 tokens per second under WSL2. Together the cards then read about 500 GB of the model per second, and one GTX 1080 Ti alone manages about 405. The mode is llama.cpp's own `-sm tensor`, but under WSL2 it was too slow on these cards to be worth using: 7.5 tokens per second with Gemma before the patches, 48.9 with them. It needs no NVLink and no RTX card.

**These numbers are new, and three gains are much smaller than before.** Until 1 January, Muse Glimmer, AREX-2 and Inkling stood here with their numbers from WSL2, with gains of 118, 113 and 78 %. Plain llama.cpp is very slow with them there. On native Linux they are now as fast or faster, and the gains are 27, 27 and 9 %. In the night to 1 January fifteen of the 17 ran there, fourteen of them again and Inkling for the first time, against a newer llama.cpp. [The new round](docs/results.md#fifth-round-fourteen-models-in-one-night).

**† Nemotron 3 Nano works on both cards thanks to other people.** llama.cpp refuses to share its Mamba-2 layers between two cards. The open pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220) by MrNicolass and cwozny adds that, and it is included in both numbers. With both cards on every layer, but without our patches, it writes 14.0 tokens per second under WSL2 and 104.6 on native Linux. [The three steps side by side](docs/results.md#a-model-with-mamba-2-layers).

**¶ Inkling 2 Mini is new, and different.** It sends every word through 12 of its 24 layers three times, so the cards have to start about 6,000 small jobs per word. It needs a newer llama.cpp than the others, b13735. Plain llama.cpp writes 4.0 tokens per second under WSL2 and 31.0 on native Linux. The open pull request [#33058](https://github.com/ggml-org/llama.cpp/pull/33058) by NoahOksuz brings that to 20.6 and 43.4, and our patches on top to 36.7 and 47.4. The pull request is in both bars, so only the last step is our work. Our patches for this newer llama.cpp are not in the repo yet. [All of it](docs/results.md#a-model-that-loops).

**The names in the chart link to the files.** Nine of them are community versions with the refusals removed: Inkling, both Qwen 3.5, the Q6_K Gemma, Phi-4, Muse Glimmer, Dark Champion, Qwen 3.6 and Qwen 4. The Q4_K_M Gemma and the Qwen 4 we converted ourselves from a 6-bit version, so the tested files can't be downloaded. Their links go to Unsloth's ready-made Q4_K_M, which is not quite the same, and to the 6-bit Qwen 4 we started from. [Exact files and fingerprints](docs/results.md#the-files).

Both programs run in their fastest mode for that model: on one card, with half the layers on each, or with both cards on every layer.

**Speeds vary from run to run.** The Linux numbers are the middle of six measurements, for Groot and Qwen 4 of nine, and for Inkling from two runs. [How the WSL2 numbers were made](docs/results.md#three-programs-sixteen-models).

<details>
<summary><b>What exactly was compared</b></summary>

<br>

- **llama.cpp** is unchanged, with CUDA. On native Linux it is b13735, under WSL2 b13448. Exceptions: Groot and Qwen 4 on native Linux are b13448, Inkling is b13735 everywhere. Others have [measured its Vulkan version faster](https://github.com/ggml-org/llama.cpp/issues/34604) at writing than CUDA on a GTX 1080 Ti. WSL2 has no Vulkan for these cards, so we tested it on [native Linux](#on-native-linux): 1 to 9 % faster than CUDA without the patches.
- **‡** In the WSL2 chart: llama.cpp b13448 stops on GTX 10 cards with these models. We measured it with a workaround that costs about 6 %. A fix was merged into llama.cpp on 20 December 2026, after b13448. The [results](docs/results.md#every-mode-before-patch-5) have the details.
- **Second.Wind** is llama.cpp b13448 with the patches below, for Inkling b13735. On native Linux with the first thirteen, Groot with the first six and Qwen 4 with the first twelve. Under WSL2 the numbers are from several days, some from before the later patches, and Devstral has all fourteen.
- **Without NCCL.** On Linux, llama.cpp can also use NVIDIA's NCCL library for the adding up. The numbers here are without it, [and this is why it matters](#nccl).
- Same files, same commands, same cards. 20 GiB of Qwen 4 is a lookup table that stays off the cards.

</details>

With an MTP helper file, or with several chats at once. These are real chats with `llama-server`, the chart above is from `llama-bench`, so the plain chat differs a little:

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="images/speed-dark.svg">
    <img src="images/speed-light.svg" alt="Gemma 4 12B Q6_K under WSL2, tokens per second, llama.cpp on one card against Second.Wind on two cards. Plain chat 24.6 and 48.6, with the helper file 36 and 68 for text, 56 and 102 for code, four chats at once 72 and 131." width="860">
  </picture>
</p>

> [!IMPORTANT]
> **Who did what, and how I work.** I have two 1080 Ti's, and the second one was mostly just sitting there, so i did something about it. I set the goal, pick the direction, do the overall project management and manual approvals for the repo. **The rest of this repository is written and developed with the help of a network of frontier AI models.** Credits are provided in a transparent manner. The reality is that I do physics for a living, not CUDA, so as far as I am aware nobody who does this professionally has fully checked or assessed the entire codebase yet. 

## Under Windows with WSL2

Here plain llama.cpp loses the most. Starting a job on a card takes the processor about nine times as long as on native Linux, so without the patches two cards hardly help with one chat.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="images/wsl2-dark.svg">
    <img src="images/wsl2-light.svg" alt="Writing tokens per second under Windows with WSL2, two GTX 1080 Ti, SLI on, fastest mode for each program. Qwen 3.5 4B Q6_K: llama.cpp 62.2, Second.Wind 93.0; Gemma 4 12B Q4_K_M: llama.cpp 29.9, Second.Wind 54.3; Gemma 4 12B Q6_K: llama.cpp 25.4, Second.Wind 48.9; Hermes 4 14B Q6_K: llama.cpp 21.0, Second.Wind 48.9; GPT-OSS 20B MXFP4: llama.cpp 67.9, Second.Wind 107.2; Relic-Y2K 20B Q4_K_M: llama.cpp 17.4, Second.Wind 32.2; Phi-4 14B Q8_0: llama.cpp 19.6, Second.Wind 38.4; Muse Glimmer 1.5 30B Q4_K_M: llama.cpp 14.6, Second.Wind 31.8; AREX-2 27B Q4_K_M: llama.cpp 14.1, Second.Wind 30.0; Inkling 2 Mini 26B Q4_K_M: llama.cpp 20.6, Second.Wind 36.7; Nemotron 3 Nano 30B Q4_0: llama.cpp 67.3, Second.Wind 99.3; Qwen 3.5 9B BF16: llama.cpp 21.8, Second.Wind 38.5; Devstral Small 2 24B Q6_K: llama.cpp 13.7, Second.Wind 33.5; Dark Champion 8X3B Q8_0: llama.cpp 45.5, Second.Wind 82.0; Groot 19B-A3B Q8_0: llama.cpp 23.9, Second.Wind 57.3; Qwen 3.6 35B-A3B Q4_K_S: llama.cpp 38.7, Second.Wind 54.7; Qwen 4 35B-A3B Q4_K_S: llama.cpp 16.5, Second.Wind 36.3." width="860">
  </picture>
</p>

<details>
<summary><b>The same numbers as a table</b></summary>

<br>

| Writing, tokens per second | GiB | llama.cpp | Second.Wind | gain |
| --- | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B, Q6_K | 3.2 | 62.2 | **93.0** | + 50 % |
| Gemma 4 12B, Q4_K_M | 6.9 | 29.9 | **54.3** | + 82 % |
| Gemma 4 12B, Q6_K | 9.1 | 25.4 | **48.9** | + 93 % |
| Hermes 4 14B, Q6_K ‡ | 11.3 | 21.0 | **48.9** | + 133 % |
| GPT-OSS 20B, MXFP4 | 11.3 | 67.9 | **107.2** | + 58 % |
| Relic-Y2K 20B, Q4_K_M ‡ | 13.9 | 17.4 | **32.2** | + 85 % |
| Phi-4 14B, Q8_0 ‡ | 14.5 | 19.6 | **38.4** | + 96 % |
| Muse Glimmer 1.5 30B, Q4_K_M ‡ | 15.8 | 14.6 | **31.8** | + 118 % |
| AREX-2 27B, Q4_K_M ‡ | 16.0 | 14.1 | **30.0** | + 113 % |
| Inkling 2 Mini 26B, Q4_K_M ¶ | 16.3 | 20.6 | **36.7** | + 78 % |
| Nemotron 3 Nano 30B, Q4_0 † | 17.0 | 67.3 | **99.3** | + 48 % |
| Qwen 3.5 9B, BF16 | 17.1 | 21.8 | **38.5** | + 77 % |
| Devstral Small 2 24B, Q6_K ‡ | 18.0 | 13.7 | **33.5** | + 145 % |
| Dark Champion 8X3B, Q8_0 | 18.6 | 45.5 | **82.0** | + 80 % |
| Groot 19B-A3B, Q8_0 | 18.8 | 23.9 | **57.3** | + 140 % |
| Qwen 3.6 35B-A3B, Q4_K_S | 19.0 | 38.7 | **54.7** | + 41 % |
| Qwen 4 35B-A3B, Q4_K_S | 39.5 | 16.5 | **36.3** | + 120 % |

</details>

Devstral is faster here than on native Linux for now, because patch 14 has only run under WSL2. llama.cpp was fastest on one card for the three smallest, and with half the layers on each card for the others. ‡ With a workaround that costs about 6 %, because llama.cpp b13448 stops with these models. † With the pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220) and ¶ with [#33058](https://github.com/ggml-org/llama.cpp/pull/33058), in both numbers.

**SLI was switched on in the Windows driver for all the WSL2 numbers, and that matters when both cards work on every layer.** With it off, three models wrote 12 to 18 % slower, and a fourth one 6 %. [On and off, side by side](docs/results.md#sli-on-or-off). We have [a prototype](#next-a-faster-sum) that wins most of that back.

## On native Linux

The same PC and the same files, started with Zorin OS instead of Windows. The chart at the top shows these numbers.

<details>
<summary><b>The same numbers as a table</b></summary>

<br>

| Writing, tokens per second | GiB | llama.cpp | Second.Wind | gain |
| --- | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B, Q6_K | 3.2 | 83.9 | **117.4** | + 40 % |
| Gemma 4 12B, Q4_K_M | 6.9 | 40.3 | **57.5** | + 43 % |
| Gemma 4 12B, Q6_K | 9.1 | 35.8 | **52.4** | + 46 % |
| Hermes 4 14B, Q6_K | 11.3 | 36.9 | **50.0** | + 36 % |
| GPT-OSS 20B, MXFP4 | 11.3 | 113.2 | **141.3** | + 25 % |
| Relic-Y2K 20B, Q4_K_M | 13.9 | 30.2 | **34.3** | + 14 % |
| Phi-4 14B, Q8_0 | 14.5 | 33.1 | **38.4** | + 16 % |
| Muse Glimmer 1.5 30B, Q4_K_M | 15.8 | 25.0 | **31.8** | + 27 % |
| AREX-2 27B, Q4_K_M | 16.0 | 24.1 | **30.6** | + 27 % |
| Inkling 2 Mini 26B, Q4_K_M ¶ | 16.3 | 43.4 | **47.4** | + 9 % |
| Nemotron 3 Nano 30B, Q4_0 † | 17.0 | 104.6 | **140.7** | + 35 % |
| Qwen 3.5 9B, BF16 | 17.1 | 37.2 | **40.0** | + 8 % |
| Devstral Small 2 24B, Q6_K | 18.0 | 22.6 | **29.4** | + 30 % |
| Dark Champion 8X3B, Q8_0 | 18.6 | 71.9 | **83.3** | + 16 % |
| Groot 19B-A3B, Q8_0 | 18.8 | 68.2 | **88.0** | + 29 % |
| Qwen 3.6 35B-A3B, Q4_K_S | 19.0 | 80.8 | **91.5** | + 13 % |
| Qwen 4 35B-A3B, Q4_K_S | 39.5 | 63.6 | **67.5** | + 6 % ◊ |

◊ The two numbers are within the spread of the nine runs, so this gain may be chance.

</details>

llama.cpp was fastest with both cards on every layer, except for Groot, Inkling, Qwen 3.6 and Qwen 4 (half the layers on each card).

- **Plain llama.cpp is far better here than under WSL2,** if you start it with `-sm tensor`: 104.6 instead of 14.0 for Nemotron, 35.8 instead of 7.5 for Gemma. Starting one job on a card costs the processor about 1.6 microseconds here, and about 14 under WSL2.
- **llama.cpp with NVIDIA's NCCL library comes closer.** We tried that with four models: 107.7 for Nemotron, 116.1 for GPT-OSS, 24.5 for AREX-2 and 86.5 for Qwen 3.5 4B. With patches 1 to 5, Second.Wind was 12 to 22 % ahead of that. The charts and tables on this page have llama.cpp without it, and [it needs some care](#nccl).
- **Patch 1 helped all five models we tried it with here,** Gemma included, by 10 to 20 %. Patches 3 and 5 add another 8 to 15 % for the three of them in the Q4_K and Q6_K formats.
- **Patch 2 depends on the model.** On top of patch 1 it adds 11 to 17 % for Nemotron and 3 % for GPT-OSS, and nothing we could measure for AREX-2, Qwen 3.5 4B and Gemma. By itself it made Qwen 3.5 4B 4 % slower. hschougaard measured 25 % more from CUDA graphs on native Linux, with another model with experts on a P102-100 ([#27721](https://github.com/ggml-org/llama.cpp/pull/27721)).
- **Patch 6 adds 7 % for GPT-OSS, 6 % for Phi-4, 3 % for Dark Champion and 2 % for Nemotron.** For Groot we could not measure a gain. With overclocked cards GPT-OSS then wrote 143.6 tokens per second and Nemotron 142.6.
- **Patches 7 to 12 add 17 % for Qwen 3.5 4B, 16 % for Gemma in Q6_K, 11 % in Q4_K_M, and 6 % for Hermes and Devstral.** For the other ten it was 1 % at most, or nothing we could be sure of. In real chats with its helper file, Gemma went from 68.9 to 99.4 tokens per second. [All of it](docs/results.md#what-patches-7-to-12-bring).
- **Vulkan** was a little faster than plain CUDA and slower than Second.Wind. For Gemma on two cards it wrote 37.1, plain CUDA 35.5 that day, and patches 1 to 5 brought 45.6.
- [All the numbers](docs/results.md#native-linux), also [patch by patch](docs/results.md#second-round-four-models).

## On other GTX 10 cards

> [!NOTE]
> **We are faster now than most of this section shows.** The first chart is from 22 and 23 December, nearly all of it with patches 1 to 5. Two kinds of cards ran again later with all twelve, the GTX 1070 Ti with its smaller GP104 chip and our own with the GP102. Over both cards and the two Q6_K models, the average gain went from 23 to 43 %.
>
> The full test on the other cards is still to come. We expect about the same there, but we haven't measured it yet. The exception is the Tesla P100, because patches 3, 6, 11 and 12 leave it out.

On 22 and 23 December we rented nine PCs on [vast.ai](https://vast.ai), each with two cards of the GTX 10 generation, and ran the same tests on all of them. Native Linux in a container. Writing in tokens per second, llama.cpp in its fastest way / Second.Wind:

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="images/other-cards-dark.svg">
    <img src="images/other-cards-light.svg" alt="Native Linux, two cards per system; writing tokens per second, fastest tested mode. Titan Xp, 12 GB, limited to 150 of 250 W: Qwen 3.5 4B, Q6_K llama.cpp 78.2, Second.Wind 95.3, gain +22%, Gemma 4 12B, Q6_K llama.cpp 34.5, Second.Wind 41.1, gain +19%, GPT-OSS 20B, MXFP4 llama.cpp 109.6, Second.Wind 125.9, gain +15%; Tesla P100, 16 GB, limited to 175 of 250 W: Qwen 3.5 4B, Q6_K llama.cpp 60.1, Second.Wind 74.5, gain +24% §, Gemma 4 12B, Q6_K llama.cpp 29.3, Second.Wind 32.7, gain +12% §, GPT-OSS 20B, MXFP4 llama.cpp 90.9, Second.Wind 106.8, gain +17% §; Tesla P40, 24 GB, on two processors: Qwen 3.5 4B, Q6_K llama.cpp 61.5, Second.Wind 72.0, gain +17%, Gemma 4 12B, Q6_K llama.cpp 26.7, Second.Wind 32.0, gain +20%, GPT-OSS 20B, MXFP4 llama.cpp 89.4, Second.Wind 102.6, gain +15%; GTX 1080, 8 GB, limited to 130 of 180 W, on two processors: Qwen 3.5 4B, Q6_K llama.cpp 60.1, Second.Wind 72.5, gain +21%, Gemma 4 12B, Q6_K llama.cpp 25.2, Second.Wind 32.0, gain +27%, GPT-OSS 20B, MXFP4 llama.cpp 78.0, Second.Wind 107.3, gain +38% ‡; GTX 1070 Ti, 8 GB, limited to 130 of 180 W: Qwen 3.5 4B, Q6_K llama.cpp 58.9, Second.Wind 69.0, gain +17%, Gemma 4 12B, Q6_K llama.cpp 24.9, Second.Wind 30.1, gain +21%, GPT-OSS 20B, MXFP4 llama.cpp 83.1, Second.Wind 102.6, gain +23% ‡; GTX 1070, 8 GB: Qwen 3.5 4B, Q6_K llama.cpp 55.6, Second.Wind 67.7, gain +22%, Gemma 4 12B, Q6_K llama.cpp 23.7, Second.Wind 29.6, gain +25%, GPT-OSS 20B, MXFP4 llama.cpp 79.6, Second.Wind 90.3, gain +13%; Quadro P4000, 8 GB: Qwen 3.5 4B, Q6_K llama.cpp 53.7, Second.Wind 64.6, gain +20%, Gemma 4 12B, Q6_K llama.cpp 22.0, Second.Wind 24.9, gain +13%, GPT-OSS 20B, MXFP4 llama.cpp 75.5, Second.Wind 94.5, gain +25% ‡; GTX 1060, 6 GB, on two processors: Qwen 3.5 4B, Q6_K llama.cpp 42.4, Second.Wind 50.4, gain +19%, Gemma 4 12B, Q6_K llama.cpp 17.5, Second.Wind 21.9, gain +25%, GPT-OSS 20B, MXFP4 too big; GTX 1060, 3 GB: Qwen 3.5 4B, Q6_K llama.cpp 42.5, Second.Wind 50.9, gain +20%, Gemma 4 12B, Q6_K too big, GPT-OSS 20B, MXFP4 too big; our own GTX 1080 Ti, 11 GB: Qwen 3.5 4B, Q6_K llama.cpp 80.5, Second.Wind 100.3, gain +25%, Gemma 4 12B, Q6_K llama.cpp 35.5, Second.Wind 45.6, gain +28%, GPT-OSS 20B, MXFP4 llama.cpp 109.8, Second.Wind 134.6, gain +23%. Patches 1–5 unless ‡ patch 6, or § P100 patches 1, 2, 5; with patch 6 own 1080 Ti GPT-OSS writes 143.6 in a separate run." width="860">
  </picture>
</p>

<details>
<summary><b>The same numbers as a table</b></summary>

<br>

| two of these | Qwen 3.5 4B, Q6_K | Gemma 4 12B, Q6_K | GPT-OSS 20B, MXFP4 |
| --- | ---: | ---: | ---: |
| Titan Xp, 12 GB, limited to 150 of 250 W | 78.2 / **95.3** (+ 22 %) | 34.5 / **41.1** (+ 19 %) | 109.6 / **125.9** (+ 15 %) |
| Tesla P100, 16 GB, limited to 175 of 250 W | 60.1 / **74.5** (+ 24 %) § | 29.3 / **32.7** (+ 12 %) § | 90.9 / **106.8** (+ 17 %) § |
| Tesla P40, 24 GB, on two processors | 61.5 / **72.0** (+ 17 %) | 26.7 / **32.0** (+ 20 %) | 89.4 / **102.6** (+ 15 %) |
| GTX 1080, 8 GB, limited to 130 of 180 W, on two processors | 60.1 / **72.5** (+ 21 %) | 25.2 / **32.0** (+ 27 %) | 78.0 / **107.3** (+ 38 %) ‡ |
| GTX 1070 Ti, 8 GB, limited to 130 of 180 W | 58.9 / **69.0** (+ 17 %) | 24.9 / **30.1** (+ 21 %) | 83.1 / **102.6** (+ 23 %) ‡ |
| GTX 1070, 8 GB | 55.6 / **67.7** (+ 22 %) | 23.7 / **29.6** (+ 25 %) | 79.6 / **90.3** (+ 13 %) |
| Quadro P4000, 8 GB | 53.7 / **64.6** (+ 20 %) | 22.0 / **24.9** (+ 13 %) | 75.5 / **94.5** (+ 25 %) ‡ |
| GTX 1060, 6 GB, on two processors | 42.4 / **50.4** (+ 19 %) | 17.5 / **21.9** (+ 25 %) | too big |
| GTX 1060, 3 GB | 42.5 / **50.9** (+ 20 %) | too big | too big |
| our own GTX 1080 Ti, 11 GB | 80.5 / **100.3** (+ 25 %) | 35.5 / **45.6** (+ 28 %) | 109.8 / **134.6** (+ 23 %) |

‡ With patch 6, which is made for this format. All the others are the work of patches 1 to 5. With patch 6 our own cards wrote 143.6.<br>
§ The Tesla P100 has a different chip. Patches 3 and 6 leave it out, so this is the work of patches 1, 2 and 5.

</details>

**With all twelve patches** we rented two more pairs on 24 December. Again llama.cpp in its fastest way / Second.Wind:

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="images/other-12-dark.svg">
    <img src="images/other-12-light.svg" alt="Native Linux, two cards per system; writing tokens per second, fastest tested mode. GTX 1080 Ti, limited to 150 of 250 W: Qwen 3.5 4B, Q6_K llama.cpp 71.7, Second.Wind 107.3, gain +50%, Gemma 4 12B, Q6_K llama.cpp 32.1, Second.Wind 49.5, gain +54%; GTX 1070 Ti, limited to 130 of 180 W: Qwen 3.5 4B, Q6_K llama.cpp 60.4, Second.Wind 83.2, gain +38%, Gemma 4 12B, Q6_K llama.cpp 25.6, Second.Wind 36.1, gain +41%; our own GTX 1080 Ti, limited to 300 W: Qwen 3.5 4B, Q6_K llama.cpp 81.0, Second.Wind 118.5, gain +46%, Gemma 4 12B, Q6_K llama.cpp 35.7, Second.Wind 52.7, gain +48%. For rented pairs patch 8 is in both runs." width="860">
  </picture>
</p>

<details>
<summary><b>The same numbers as a table</b></summary>

<br>

| two of these | Qwen 3.5 4B, Q6_K | Gemma 4 12B, Q6_K |
| --- | ---: | ---: |
| GTX 1080 Ti, limited to 150 of 250 W | 71.7 / **107.3** (+ 50 %) | 32.1 / **49.5** (+ 54 %) |
| GTX 1070 Ti, limited to 130 of 180 W | 60.4 / **83.2** (+ 38 %) | 25.6 / **36.1** (+ 41 %) |
| our own GTX 1080 Ti, limited to 300 W | 81.0 / **118.5** (+ 46 %) | 35.7 / **52.7** (+ 48 %) |

</details>

For the two rented pairs, llama.cpp is our build with everything switched off. Patch 8 has no switch, so it is in both numbers.

Patch 11 needs less power for the same work. A card that is held down by its power limit can then run at a higher clock, 9 to 11 % higher with Gemma on the rented GTX 1080 Ti.

About the nine pairs in the first chart:

- **It helped on all nine,** by 12 to 38 %, mostly a little less than on our own cards. GPT-OSS on the GTX 1080 gained the most, and we don't know why.
- **An ordinary PC is enough.** The two GTX 1070 Ti sat in one with a Core i3 from 2014, 16 GB of memory, and 8 and 4 lanes for the cards.
- **Against llama.cpp's default it is 31 to 94 %.** With two cards it puts half the layers on each, unless you tell it otherwise. Part of that gain is llama.cpp's own `-sm tensor`.
- **Two small cards run models that do not fit on one of them:** two with 8 GB hold GPT-OSS with 11.3 GiB, two with 6 GB hold Gemma with 9.1 GiB, and two with 3 GB hold Qwen 3.5 4B with 3.2 GiB.
- **SLI is not needed.** The GTX 1060 never had it, and its driver does not let the two cards reach each other's memory. The patches helped there as much as elsewhere.
- **The answers stayed the same** on all nine with patches 1 to 6, measured with Qwen 3.5 4B: mean KLD 0.000001 at most and the same most likely token in 100 %. On the P100 it was 99.8 %, one token of 510, and [that comes from the test, not from the patches](docs/results.md#rented-cards).
- One run of three repetitions per number, on PCs we could not look into. [All modes, and the setup of each PC](docs/results.md#rented-cards).

### The first independent results

[jtablerd](https://github.com/jtablerd) tested nine models on two 1080 Ti's under native Linux and [sent us the numbers](https://github.com/Hans-Kaufmann/Second-Wind/issues/1) on 30 December. One run per model, its fastest way:

| Writing, tokens per second | GiB | llama.cpp | Second.Wind | gain |
| --- | ---: | ---: | ---: | ---: |
| Qwen 3 VL 8B, Q4_K_M | 4.8 | 63.8 | **83.7** | + 31 % |
| Qwen 3 8B, Q4_K_M | 4.9 | 64.3 | **85.6** | + 33 % |
| Qwen 3.5 9B, Q4_K_M | 5.5 | 60.7 | **76.2** | + 26 % |
| Gemma 4 12B, Q4_K_M | 6.8 | 38.6 | **52.9** | + 37 % |
| Groot 19B-A3B, Q4_K_M | 10.8 | 79.9 | **88.4** | + 11 % |
| GPT-OSS 20B, MXFP4 | 11.3 | 97.4 | **137.6** | + 41 % |
| Muse Glimmer 30B, Q4_K_S | 14.6 | 24.8 | **32.0** | + 29 % |
| Gemma 4 26B-A4B, Q4_K_M | 15.8 | 65.4 | **85.3** | + 30 % |
| Nemotron 3 Nano 30B, Q4_0 † | 17.0 | 101.4 | **135.3** | + 33 % |

† With the pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220), in both numbers.

[The full table is here](docs/results.md#somebody-elses-cards).

### Long runs

**Three hours at full power** on our own cards, four chats at once, patches 1 to 13: 8,388 chats, no errors, as fast in the third hour as in the first, 68.5 C at the hottest.

**55 minutes each on four rented pairs** (two pairs of GTX 1080 Ti, Titan Xp, Tesla P100, with lowered power limits): 8,314 chats, no errors, nothing drifted.

The few wrong code words also come up without our patches. [All the numbers](docs/results.md#the-longest-run).

### Next: a faster sum

We have a prototype that writes **21 to 22 % faster with SLI off** and 10 to 18 % faster with SLI on, under WSL2 and on top of the other patches, with GPT-OSS 20B and Qwen 3.6 35B. The words stay the same. **On native Linux it does not help, it costs about 1 %.** The jam that it gets around hardly ever happens there. So if it becomes a patch, it will be one for WSL2. [How it works, and what we still don't know](docs/sli-and-the-sums.md).

### Four cards in one PC

We also rented PCs with four cards each. **Patch 1 only knows two cards,** so there only the others are at work, here patches 2 to 6. Writing in tokens per second, again llama.cpp in its fastest way:

| four of these | model | llama.cpp | Second.Wind | gain |
| --- | --- | ---: | ---: | ---: |
| Quadro P4000, 8 GB | Qwen 3.6 35B-A3B, UD-Q6_K, 27.3 GiB | 37.0 | **45.3** | + 22 % |
| GTX 1070, 8 GB | Qwen 3.6 35B-A3B, UD-Q6_K, 27.3 GiB | 42.6 | **45.3** | + 6 % |
| Quadro P4000, 8 GB | GPT-OSS 20B, MXFP4, 11.3 GiB | 52.3 | **87.5** | + 67 % |
| GTX 1070, 8 GB | GPT-OSS 20B, MXFP4, 11.3 GiB | 54.0 | **85.4** | + 58 % |
| GTX 1080 Ti, 11 GB | GPT-OSS 20B, MXFP4, 11.3 GiB | 81.1 | **102.4** | + 26 % |

- **Four cards are for models that do not fit on two.** With GPT-OSS, two Quadros wrote 94.5 and four 87.5, two GTX 1070 wrote 90.3 and four 85.4.
- **The gain depends a lot on the model and the PC.** With a Gemma in BF16 there was none.
- **The answers stayed the same** with Qwen 3.6 and GPT-OSS: mean KLD 0.000001 at most and the same most likely token in 100 %. The four GTX 1080 Ti were not checked. [All numbers](docs/results.md#four-cards).

## The patches

| | What it does | Switch |
| --- | --- | --- |
| **[1. Faster adding up](patches/1-allreduce-on-pascal.patch)** | When both cards work on every layer, they have to add up their halves about a hundred times per token. llama.cpp has a fast way to do that, but not for GTX 10 cards, because its waiting loop uses an instruction they don't have. This one waits in a plain loop instead. For exactly two cards. | on by itself with `-sm tensor`, unless llama.cpp was built [with NCCL](#nccl) |
| **[2. Fewer starts](patches/2-cuda-graphs-on-pascal.patch)** | One token takes about 2,650 small jobs on two cards, started one by one. CUDA graphs record them and start them in piles. llama.cpp has this too, but not for GTX 10 cards. A big step under WSL2. On [native Linux](#on-native-linux) it added 11 to 17 % for one model, 3 % for another, and nothing we could measure for three more. | `GGML_CUDA_GRAPHS_PASCAL=1` |
| **[3. Bigger bites](patches/3-faster-q4k-and-q6k-on-gtx10.patch)** | A new version of the main calculation for models in the Q4_K and Q6_K formats. Eight rows share one copy of the input, and the model is read in bigger pieces. Helps plain chat only. | `GGML_CUDA_STAGED_MATVEC=1` |
| **[4. No more crash](patches/4-helper-file-crash.patch)** | Two cards sharing every layer, plus an MTP helper file: stock llama.cpp stops on the second chat. This fixes it and keeps the speed. [Others found the cause first](docs/what-we-learned.md#a-crash-in-stock-llamacpp). | always on |
| **[5. Convert it once](patches/5-convert-the-input-once.patch)** | Before each big calculation, its input is converted to a compact format. Several calculations in a row often read the same input. On one card llama.cpp already converts it only once, but that step is [skipped when two cards share every layer](docs/what-we-learned.md#the-same-input-converted-again-and-again). This one remembers the last input. | on by itself, `GGML_CUDA_SRC1_REUSE=0` turns it off |
| **[6. More bigger bites](patches/6-faster-q4_0-mxfp4-q8_0-on-gtx10.patch)** | The idea of patch 3 for the formats Q4_0, MXFP4 and Q8_0, also for models with experts. Their numbers rarely line up with the pieces a card reads best, so this one reads ahead and cuts them out afterwards. It added [2 to 7 %](docs/results.md#what-patch-6-brings) for four of the five models we tried. | `GGML_CUDA_STAGED_MATVEC=1`, the same as patch 3 |
| **[7. Share the last matrix too](patches/7-share-the-last-matrix.patch)** | Some models use their word table a second time at the very end, to score every word they know. llama.cpp then lets both cards calculate all of it. This one gives each card half. Of the models here that is Gemma 4 and Qwen 3.5 4B. | `LLAMA_TIED_SPLIT=1` |
| **[8. Packed attention](patches/8-packed-attention.patch)** | When the model looks back over the chat, the card now keeps what it reads there in half the space and unpacks it at the last moment. Hermes gains most, about 1.5 ms per token or 6 % with 8,000 tokens in the chat. Gemma on one card gets 0.2 to 0.4 ms with 16,000. Phi-4, Devstral, Relic, Muse Glimmer, GPT-OSS and Qwen 3.5 4B gain next to nothing. In a new chat it changes nothing. | always on |
| **[9. Share the wide layers](patches/9-share-the-wide-layers.patch)** | In 8 of Gemma's 48 layers llama.cpp can't cut the attention in two, so one card does it alone while the other one waits. Now each does half. Both cards then keep the whole chat memory of these layers. | `LLAMA_SHARE_KV=1` |
| **[10. Pick the next word faster](patches/10-pick-the-next-word-faster.patch)** | For every token, llama.cpp lists all the words the model knows, 262,144 for Gemma, and looks for the best 40. This one only lists those that were among the best when it got to them, and picks the same word. That saves the processor about 0.5 ms per word, and more with a helper file. It has nothing to do with the cards, so it may help on other PCs too. | on by itself, `LLAMA_QUICK_PICK=0` turns it off |
| **[11. Q6_K in a better order](patches/11-q6_k-in-planes.patch)** | Q6_K keeps its numbers in blocks of 210 bytes, and a card reads best in pieces of 16. The first time a matrix is used, this one rearranges it inside the card's memory so that the pieces line up. The size and the numbers stay the same. It also needs less power. | `GGML_CUDA_Q6K_PLANES=1` |
| **[12. Same input, one start](patches/12-same-input-same-start.patch)** | Up to four matrices that read the same input are calculated in one go instead of one after the other. Works only together with patch 11. | on with patch 11, `GGML_CUDA_Q6K_MERGE=0` turns it off |
| **[13. Switch chats faster](patches/13-switch-chats-faster.patch)** | When a chat ends and another one starts, llama.cpp copies the old one to the PC's memory, and back again if you return to it. After two chats at once on two cards that is thousands of small pieces. It moved them one by one, and all writing stopped, with Gemma for 2.5 seconds and more. Now each card gets and sends its pieces in one go. [With several short chats at once](docs/results.md#what-patch-13-brings) that made Gemma 41 % faster. A single answer doesn't get any faster. It only matters when all chats share one memory. `llama-server` does that by itself, unless you set the number of chats with `-np`: then add `-kvu`. | on by itself, `GGML_META_BUNDLE=0` turns it off |
| **[14. Keep the plan](patches/14-keep-the-plan.patch)** | Before every word, llama.cpp makes a plan of all its small jobs. Most models keep that plan for the next word. For Devstral and others of the Mistral 3 kind, llama.cpp throws it away each time and makes a new one. This lets them keep it too. Under WSL2 that made Devstral [17 % faster](docs/results.md#what-patch-14-brings), with exactly the same scores. Almost all of that comes with both cards on every layer and our other patches. In plain llama.cpp with half the layers on each card it was only about 2 %. | on by itself, `LLAMA_KEEP_PLAN=0` turns it off |

**The simplest version is patch 2 alone.** With half the layers on each card (`-sm layer`) under WSL2, it took Nemotron from 64 to 95 tokens per second and GPT-OSS from 67 to 87. Both cards on every layer with patches 1 and 2 gave 97 and 106, and read about 55 % faster. With SLI off, the simple version wrote about as fast or faster. On native Linux it made no difference with any of the four models we tried. [Side by side](docs/results.md#patch-2-alone-and-nccl).

When both cards work on every layer under WSL2, patches 1 and 2 need each other. With Gemma, two cards write 8 tokens per second without them, 18 with only the first, 12 with only the second, and 37 with both. Patch 3 makes it 40. Patch 5 helps small models most: the 4B model went from 67 to 83, the others gained a few percent or nothing.

**Using Unsloth's engine?** Patches 1 to 4 fit there too, as [one file](patches/unsloth). With them it is about as fast as Second.Wind, and still a little faster on the small 4B model. The [results](docs/results.md#what-patch-5-brings) have the details.

### NCCL

Instead of patch 1, llama.cpp can also add up with NVIDIA's own library, NCCL. **On Linux and under WSL2 it does so by itself if NCCL was installed when llama.cpp was built. Patch 1 is then not used.**

- **On our PC NCCL works.** Under WSL2 it was [about as fast](docs/results.md#patch-2-alone-and-nccl) as patch 1. On native Linux patch 1 was 2 to 9 % faster. The answers are the same either way.
- **On the rented PCs it did not.** We tried it on eight of them, where NCCL was already installed. On seven, every run that used it stopped with an error when the cards were to add up for the first time. On the eighth it did not start, because the driver was too old for it. With patch 1 everything ran.
- **The likely reason is the edition.** On the PC where we looked, NCCL was made for CUDA 13, which dropped these cards. Ours is the same version made for CUDA 12. [The details](docs/results.md#rented-cards).

The build command below leaves NCCL out. If your llama.cpp already has it, `GGML_CUDA_ALLREDUCE=internal` picks patch 1.

## Try it

You need two GTX 10 cards and CUDA 12.x, because newer versions dropped these cards. [Four cards](#four-cards-in-one-pc) work too with patches 1 to 6, then use `-ts 1,1,1,1` below. For two Tesla P100, use `-DCMAKE_CUDA_ARCHITECTURES=60`. The patches are made for llama.cpp **b13448**.

The steps are for Linux, or for WSL2 under Windows. You also need git, CMake, a C++ compiler, and a model as a GGUF file. The code was written by Claude, an AI, and has had [limited testing](#before-you-get-excited).

```sh
git clone https://github.com/Hans-Kaufmann/Second-Wind
git clone --depth 1 --branch b13448 https://github.com/ggml-org/llama.cpp
cd llama.cpp
git apply $(ls -v ../Second-Wind/patches/*.patch)
cmake -B build -DCMAKE_BUILD_TYPE=Release -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES=61 -DGGML_CUDA_NCCL=OFF
cmake --build build -j 8 --target llama-server llama-bench
```

Then start it with everything on:

```sh
GGML_CUDA_GRAPHS_PASCAL=1 GGML_CUDA_STAGED_MATVEC=1 \
LLAMA_TIED_SPLIT=1 LLAMA_SHARE_KV=1 GGML_CUDA_Q6K_PLANES=1 \
build/bin/llama-server -m model.gguf -ngl 99 -sm tensor -ts 1,1
```

When it says `listening on http://localhost:9931`, open that address in your browser and start to chat. Each word in capitals switches on [one or two of the patches](#the-patches). Leave one out to go without it.

**If it stops with `out of memory`,** add `-c 8192`. That is how much text the chats can hold together, about 6,000 words. Without it, llama.cpp makes room for the longest chat the model allows. With Devstral, for example, that does not fit.

> [!TIP]
> If your model has an MTP helper file, use it: `-md helper.gguf --spec-type draft-mtp --spec-draft-n-max 3 -ngld 99`. That was the fastest way to chat here.
>
> **If the model edits code or text that you gave it,** add `--spec-type ngram-simple`. It guesses ahead from what is already in the chat, and the model checks the guesses. With our patches, edits were [4 to 9 times faster](docs/results.md#guessing-ahead) with the two bigger models we tried. It needs no helper file. For new text it brought nothing here, or cost a little.
>
> **You have a helper file and edit a lot?** Then use both, with both `--spec-type` on the same line. With Gemma, every job was then [about as fast as with the better one of the two, or faster](docs/results.md#both-ways-of-guessing-together). Guessing ahead can change the wording of an answer, also without our patches.
>
> Guessing from the chat is llama.cpp's own work, not ours, and it helps without our patches too.
>
> **For a long list of separate questions,** add `--cache-ram 0`. Finished chats are then thrown away instead of copied to the PC's memory. With Gemma that was a little faster still, 75 instead of 72 tokens per second with two chats at once. If you go back to an older chat, the model has to read it again.

### Windows without WSL2: can you be the first?

**Nobody has tried this yet, and neither have we.** We only use Linux and WSL2. The steps below are put together from the documentation of llama.cpp and NVIDIA. If it fails on your PC, the error message alone already helps us.

You need, installed in this order:

1. [Git for Windows](https://git-scm.com/download/win)
2. Visual Studio 2022, with "Desktop development with C++"
3. A [CUDA toolkit 12.x](https://developer.nvidia.com/cuda-toolkit-archive), for example 12.9. Not 13, it can't build for these cards any more.

Open "Developer PowerShell for VS 2022" from the start menu:

```powershell
git clone https://github.com/Hans-Kaufmann/Second-Wind
git clone --depth 1 --branch b13448 https://github.com/ggml-org/llama.cpp
cd llama.cpp
Get-ChildItem ..\Second-Wind\patches\*.patch | Sort-Object { [int]$_.Name.Split('-')[0] } | ForEach-Object { git apply $_.FullName }
cmake -B build -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES=61 -DGGML_CUDA_NCCL=OFF
cmake --build build --config Release -j 8 --target llama-server llama-bench
cd build\bin\Release
```

Then measure the usual way of sharing a model between two cards, and ours after it. Put in the path of your own model:

```powershell
$model = 'C:\Models\model.gguf'
.\llama-bench.exe -m $model -ngl 99 -p 512 -n 128 -sm layer -ts 1/1

$env:GGML_CUDA_GRAPHS_PASCAL = '1'; $env:GGML_CUDA_STAGED_MATVEC = '1'
$env:LLAMA_TIED_SPLIT = '1'; $env:LLAMA_SHARE_KV = '1'; $env:GGML_CUDA_Q6K_PLANES = '1'
.\llama-bench.exe -m $model -ngl 99 -p 512 -n 128 -sm tensor -ts 1/1
```

Please send us both tables in a [new issue](../../issues/new/choose), with your two cards, the Windows version, the driver, the CUDA version, and whether SLI is on. Look through the text first and take out names and folders you don't want to show.

**What we don't know:**

- Whether two GeForce cards may read each other's memory directly under plain Windows. We found nothing about it in NVIDIA's documentation. If they can't, sharing every layer could be much slower than under Linux.
- Whether the Windows compiler accepts all of our code.
- Windows 11 has a protection called Smart App Control, and it may refuse to start programs that you built yourself. Please don't switch it off for this. Use WSL2 instead.

## Tried it? Show us

One command tests a model before and after the patches and prints a block that you can paste into a [new issue](../../issues/new/choose). It names your cards, driver and system, and nothing personal.

```sh
LLAMA_BIN=build/bin bash ../Second-Wind/tests/share.sh model.gguf
```

We own two 1080 Ti, and [the other cards](#on-other-gtx-10-cards) were rented. [jtablerd](https://github.com/jtablerd) was the first to [send us results](#the-first-independent-results). What we would love to see most: two cards that do not match, and Windows without WSL2. "It did nothing" is a result too.

## Are the answers still right?

Yes, as far as we could test it. With patches 1 to 7 and 12 the most likely next token was the same in 100 % of the cases, except for one near tie with Devstral, where plain llama.cpp does not match itself either. Patch 10 picked the same words, patch 13 copies finished chats without changing a single byte, and patch 14 gives exactly the same scores. Real questions to Gemma also gave the same text with and without patches 1 to 6.

**Patches 8, 9 and 11 can add up numbers in another order.** That changes the last decimals, so an answer can come out worded differently. Plain llama.cpp does that too: its own two ways of using both cards differ from each other by about as much. [Model by model](docs/results.md#with-patches-7-to-12).

**Does that cost right answers?** Not in this test. Gemma 4 12B Q6_K got 300 school maths questions from [GSM8K](https://huggingface.co/datasets/openai/gsm8k) and all 164 programming tasks from [HumanEval](https://huggingface.co/datasets/openai/openai_humaneval), two standard tests for language models:

| Right answers | Maths (300) | Programming (164) | Together (464) |
| --- | ---: | ---: | ---: |
| Plain llama.cpp | 289 | 158 | 447 |
| Plain llama.cpp, a second time | 287 | 159 | 446 |
| All twelve patches | 287 | 158 | 445 |

No clear difference in these 464 questions: plain llama.cpp does not score the same twice either. [How it was done, and what it can't show](docs/results.md#two-standard-tests).

<details>
<summary><b>How that was checked</b></summary>

<br>

- **Number by number:** writing one token at a time, the mean KL divergence against the same mode without the patches is 0.000000, for Gemma 4 12B on one and two cards, and for 20 layers of Qwen 4 35B-A3B on two cards.
- **The three big models:** Devstral, Muse Glimmer and Qwen 3.6 on two cards, without and with patches 2, 3 and 5: 0.000000, and the same most likely token in 100 %.
- **GPT-OSS and Nemotron** on two cards, against the same mode without our patches, with the sums sent in full: the same numbers to the last digit for GPT-OSS, and 0.000000 with the same most likely token in 100 % for Nemotron.
- **Patch 5 on its own:** the same comparison for two models, on one and two cards: 0.000000 to 0.000001 either way, and the same most likely token in 100 %.
- **The new calculation on its own:** identical to the last bit, for 118 matrix shapes each in Q4_K and Q6_K, and for 200 each in Q4_0, MXFP4 and Q8_0.
- **Text:** three questions in four modes gave the same text with and without patches 2 and 3, and on two cards also with and without patch 5.
- **llama.cpp's own tests:** `test-backend-allreduce` 162 of 162. `test-llama-archs` with all twelve patches on: 1,674 cases passed, none failed, 714 skipped. `test-backend-ops` for matrix multiplication with the new calculations on: 3,151 of 3,151, and 2,044 of 2,044 for models with experts, including cases with the sizes of real models that patches 3 and 6 add.
- **Patch 6,** off and on, with GPT-OSS, Nemotron, Phi-4, Dark Champion and Groot on two cards under native Linux: 0.000000, and the same most likely token in 100 %. The same for Qwen 3.6, the whole Qwen 4 and Gemma Q4_K_M, with all patches against none.
- **On the rented cards:** Qwen 3.5 4B on one card and on two, on all ten PCs with two cards: 0.000001 at most, and the same most likely token in 100 %, on the Tesla P100 in 99.8 %, where [the reference does not match itself any better](docs/results.md#rented-cards). The GTX 1060 with 3 GB only with two cards. Qwen 3.6 and GPT-OSS on four GTX 1070 and four Quadro P4000: the same.
- **Qwen 3.5 9B at full size:** 0.000000 on two cards, and the same most likely token in 100 %.
- **Patches 1 to 12** on native Linux, fifteen models, 1,024 tokens each: 0.000000 and the same most likely token in 100 % for GPT-OSS, Nemotron, Dark Champion, Qwen 4 and Qwen 3.5 9B. The others differ a little, [as listed here](docs/results.md#with-patches-7-to-12). Groot was not tested with patches 7 to 13.
- **Gemma in its own chat format:** it read 6,000 tokens and repeated 600 of them. Patches 7 to 9 against without, and patches 11 and 12 against without: the same word in 600 of 600 both times, on rented cards.
- **Patch 13:** chats were copied the old way and the new way and compared byte by byte. To the PC with five models, 639,292 pieces, and back with four of them, 132,656 pieces. On the way back we compared the whole chat memory of both cards, so that no other chat gets damaged. No byte was different.
- **Patch 14:** Devstral on two cards, with and without it: every score of 2,272 words was the same to the last bit, across the place where the value in question changes, with two chats at once, and after cutting off, restoring and shifting a chat. [The cases](docs/results.md#what-patch-14-brings).
- **AREX-2:** 0.000000 to 0.000001 on two cards, and the same most likely token in 100 %.
- **On native Linux too:** Gemma 4 12B on one and two cards, and Nemotron, GPT-OSS and AREX-2 on two: 0.000000 to 0.000001 either way, and the same most likely token in 100 %. The crash with the helper file shows up there in plain llama.cpp as well, and patch 4 fixes it.
- **Three hours of four chats at once** on our own cards with patches 1 to 13: 8,388 chats, no errors, and [two questions that llama.cpp gets wrong without the patches too](docs/results.md#three-hours-on-our-own-cards).
- **55 minutes of four chats at once** on a rented pair with all twelve patches: 2,511 chats, no errors, no wrong code word. On three more pairs with patches 1 to 6: 5,803 chats, no errors, and [one question that Gemma gets wrong without the patches too](docs/results.md#the-longest-run).
- **Thirteen minutes of four chats at once** on our own cards, with patches 1 to 5: 492 chats, no errors, no broken answers. Before that, nine minutes with patches 1 and 2: 348 chats, no errors.

Splitting a model over two cards adds up numbers in a different order than one card does. So one card and two cards can word an answer differently, and so can guessing ahead, with a helper file or from the chat. With several chats at once, the same question can also come back worded differently from one time to the next. All of this happens without the patches too, and the last one even on one card. By default llama.cpp also shortens big sums to 16 bits when it sends them between the cards. `GGML_CUDA_AR_BF16_THRESHOLD=0` turns that off, and the comparisons above were made that way, except for Muse Glimmer and Qwen 3.6, which ran with the default on both sides. The speeds are measured with the default.

</details>

## Before you get excited

> [!WARNING]
> **These results come from limited testing,** under Windows 11 with WSL2 and under Zorin OS. About twenty rented PCs, most of them with [other GTX 10 cards](#on-other-gtx-10-cards), ran a short version of it. Windows without WSL2 and two cards that do not match are not tested.

- **On native Linux you gain less,** because llama.cpp is already better there. Try it with `-sm tensor` and no patches first.
- **Patch 11 was renewed on 27 December.** The first one made reading a little slower, 2 to 5 % with some models. Under WSL2 [that is gone now](docs/results.md#what-patches-7-to-12-bring). On native Linux the same three models [read a little faster than with the first one](docs/results.md#fifth-round-fourteen-models-in-one-night), but we have not compared it with patch 11 switched off there.
- **Patches 7 to 14 are the newest** and have only run on two equal cards. Patch 13 has only run under WSL2, with up to four chats at once. Patch 14 has only run under WSL2 too, with Devstral.
- **LoRA files don't work with both cards on every layer.** llama.cpp b13448 stops when it starts, with and without our patches. With half the layers on each card (`-sm layer`) or on one card they work, [also with the patches](docs/results.md#lora-files-and-very-long-chats).
- **Patch 2 with a part of the model on the processor is not tested here.** On one GTX 1070, with the experts on the processor and a helper model, kaswani29 [measured the same idea](https://github.com/ggml-org/llama.cpp/pull/27721#issuecomment-7979378141) 10 to 50 % slower for Qwen 4, and about level or a little faster for two other models. If you run it that way, compare with and without `GGML_CUDA_GRAPHS_PASCAL=1`.
- **Three hours is the longest run,** once, with one model, on our own cards. On [four rented pairs](docs/results.md#the-longest-run) with lowered power limits it is 55 minutes. The cards' memory stayed flat, within about 10 MB. Whole days are not tested yet.

## Standing on other people's shoulders

[**Kmic-68/llama.cpp**](https://github.com/Kmic-68/llama.cpp/tree/p100-optimizations) did this kind of work earlier, for two Tesla P100 on native Linux, and documented it very well. It tried the same ideas as patches 1 and 2, where neither helped plain writing. On native Linux patch 2 made little or no difference for us either, apart from Nemotron. The idea behind patch 3 comes from there, and so does the reading ahead in patch 6. The code here is new, for a different chip.

**Others were earlier with patches 1, 2 and 5.** ArtyomITA proposed CUDA graphs for these very cards in August 2026 ([#27721](https://github.com/ggml-org/llama.cpp/pull/27721), still open), and already ran them with a Mamba hybrid on a GTX 1080: Granite 4.0 tiny wrote 38.5 % faster on one card under Windows, with the same perplexity. The same proposal explains why llama.cpp had them switched off: in 2024 they made a Tesla P40 slightly slower ([#6766](https://github.com/ggml-org/llama.cpp/pull/6766)). [chen114514-h](https://github.com/chen114514-h/llama.cpp-pascal-cuda-graphs) offers CUDA graphs for these cards as a ready build for Windows. [qr0n/p100-llama-cpp](https://github.com/qr0n/p100-llama-cpp) made the faster adding up work on two Tesla P100, in nearly the same way as patch 1. [shinbunbun/llama-cpp-p100-patches](https://github.com/shinbunbun/llama-cpp-p100-patches) keeps the converted input like patch 5, and describes the very mistake that ours had. We only learned about them on 21 December, when Gemini, an AI by Google, reviewed these patches. That review also led us to the mistake.

**Patch 6 was Gemini's idea.** When we asked for ways to get more out of these cards, Gemini, an AI by Google, suggested carrying patch 3 over to Q4_0 and MXFP4. For Q8_0 on these cards ArtyomITA was earlier: [minicpm5-kernel-pascal](https://github.com/ArtyomITA/minicpm5-kernel-pascal) has a faster calculation for the GTX 1080, also with the same results to the last bit. We found it only after patch 6 was written.

**Patches 7 to 12 have ancestors too.**

- **Patch 7:** [Piggidragon](https://github.com/Piggidragon/llama.cpp/pull/3) shared the last matrix of a bigger Gemma 4 between two RTX cards in September 2026. How patch 7 recognises that matrix comes from there.
- **Patch 8:** the packed attention is from [llamascal](https://github.com/average-user-887/llamascal) by average-user-887, made for one Pascal card. We carried it over. That it now splits the work exactly like plain llama.cpp was the idea of MiniGPT, an AI agent.
- **Patch 9:** [WyvernTKC](https://github.com/WyvernTKC/llama.cpp-4xV100) had this earlier, for four Tesla V100 and in a more general form. We found it only after patch 9 was written.
- **Patch 10** came up while we checked an idea from Muse Wonder, an AI model that we had asked. [Titaniumtown](https://github.com/ggml-org/llama.cpp/pull/32458) had done the same for llama.cpp a month earlier, in November 2026. We only saw it when llama.cpp took it in on 27 December, so newer versions already have it.
- **Patch 11** is Gemini's idea again, after [thedrzinger's work on a Tesla P100](https://github.com/Niko1221/Strata/issues/1639) for the Strata engine. The first version made reading slower. Muse Wonder found out why and how to fix it, and Manus and ChatGPT named the same reason.
- **Patch 12** is an idea from Mistral Vibe, another AI model we had asked. Manus, Gemini and Muse Wonder, three more of them, found the mistake that was fixed on 25 December.

**Patch 13** carries llama.cpp's own work over to two cards. On one card it already bundles small pieces before it sends them.

**Patch 14** extends what danielhanchen added to llama.cpp for another model, Beam ([#30670](https://github.com/ggml-org/llama.cpp/pull/30670)), and left off for all older ones. We found no earlier proposal to use it for them.

**You have Tesla P100 cards?** They work differently inside, and patches 3, 6, 11 and 12 leave them out. The others brought [12 to 24 %](#on-other-gtx-10-cards) on the two we rented. Also look at [sbendhiba/llama-cpp-pascal-patches](https://github.com/sbendhiba/llama-cpp-pascal-patches), a well measured collection for two and three of them, with every layer shared.

The idea behind patch 5 is in [**Unsloth's**](https://unsloth.ai) engine. We found it by switching parts of that engine off until the speed was gone. maci0 had proposed much the same for llama.cpp in [#28002](https://github.com/ggml-org/llama.cpp/pull/28002), and am17an's [#34122](https://github.com/ggml-org/llama.cpp/pull/34122) does it in another way when one card has the whole model.

The crash that patch 4 fixes was reported by Cyrus-Hei in June 2026 ([#24440](https://github.com/ggml-org/llama.cpp/issues/24440)). philpax, Dani-Myking and oerisen shared fixes there, and nycdubliner explained the cause in two proposals that are still open, [#24549](https://github.com/ggml-org/llama.cpp/pull/24549) and [#24566](https://github.com/ggml-org/llama.cpp/pull/24566).

Nemotron 3 Nano shares its layers between two cards through the open pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220) by MrNicolass and cwozny, which answers kossakmarcin's request [#30798](https://github.com/ggml-org/llama.cpp/issues/30798). That splitting is their work. Inkling 2 Mini is fast on two cards because of NoahOksuz ([#33058](https://github.com/ggml-org/llama.cpp/pull/33058)), and can share every layer because of dfriehs ([#32751](https://github.com/ggml-org/llama.cpp/pull/32751)). We only added our patches on top.

**The other cards belong to people who still keep them running,** and rent them out on [vast.ai](https://vast.ai). Most of them came from one host in South Korea: the Titan Xp, the GTX 1080 and 1080 Ti, the GTX 1070 and 1070 Ti. The GTX 1060 came from Norway, the Quadro P4000 from Romania and the Tesla cards from the USA. Without them we would only know what the patches do on our own two cards.

The patches change llama.cpp, which is made by Georgi Gerganov and the ggml authors.

## More

| | |
| --- | --- |
| [Results](docs/results.md) | All the numbers and the setup |
| [What changed, and when](docs/changes.md) | Newest first |
| [What we learned](docs/what-we-learned.md) | What didn't work, and two crashes in stock llama.cpp |
| [The SLI bridge](docs/sli-bridge.md) | [Can it carry data?](docs/sli-bridge.md) Probably, the wires and connectors are there on both cards, but further testing is required. |
| [SLI and the sums](docs/sli-and-the-sums.md) | Why we looked into SLI, a faster prototype for WSL2, and why native Linux does without it |
| [Open questions](docs/open-questions.md) | What we can't explain yet: ChatRTX with two GTX 1080 Ti in the PC, and what SLI does |
| [Tests](tests) | The scripts behind the numbers here |

Corrections are welcome, above all from somebody who can read CUDA.

<p align="center">
  <img src="images/our-cards.jpg" alt="Two EVGA GTX 1080 Ti in one PC, joined by an EVGA SLI bridge" width="100%">
  <br>
</p>
<p align="center">
  <img src="images/sealed-away.jpg" alt="Anime scene: a shocked man in a leather jacket points to the side. Subtitle: Impossible. Those GPUs were sealed away nine years ago." width="100%">
</p>

<sub>Architected by Hans Kaufmann, charted by GPT Astra, socially managed by Muse Wonder and repo worked by Claude Opus. MIT, like llama.cpp. See [LICENSE](LICENSE).</sub>
