<p align="center">
  <img src="images/banner.svg" alt="Second Wind" width="100%">
</p>

<h3 align="center">To all my Pascal friends, it is still NOT safe to upgrade</h3>

<p align="center">
  <b>Pascal's apparent inability to perform efficient multi-GPU inference is, at least for these workloads, substantially a consequence of software optimisation paths that were never properly enabled or implemented for the architecture. Second Wind demonstrates that removing those restrictions allows the existing hardware to deliver dramatically better performance without changing its physical capabilities.</b>
</p>

<p align="center">
  <a href="#try-it">Try it</a> &nbsp;&bull;&nbsp;
  <a href="#the-patches">The patches</a> &nbsp;&bull;&nbsp;
  <a href="#on-native-linux">Native Linux</a> &nbsp;&bull;&nbsp;
  <a href="docs/results.md">All results</a> &nbsp;&bull;&nbsp;
  <a href="docs/what-we-learned.md">What went wrong</a> &nbsp;&bull;&nbsp;
  <a href="docs/sli-bridge.md">The SLI bridge</a>
</p>

---

[llama.cpp](https://github.com/ggml-org/llama.cpp) can already split a model over two GTX 1080 Ti. Under Windows with WSL2, a single chat just doesn't get any faster from it. These patches change that, and the answers stay the same. On native Linux llama.cpp already gets part of the way by itself, and the patches [add another 13 to 30 %](#on-native-linux). Under Windows with WSL2, Second.Wind writes 1.3 to 2.4 times as fast as llama.cpp in its fastest mode, and up to 8 times as fast in the same mode.

**Each model on the system where it ran fastest, Windows with WSL2 or native Linux:**

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="images/models-dark.svg">
    <img src="images/models-light.svg" alt="Tokens per second while writing, each model on its faster system. Qwen3.5 4B, Q6_K: llama.cpp 77.1, Second.Wind 96.9; Gemma 4 12B, Q4_K_M: llama.cpp 29.9, Second.Wind 43.0; Mellum2.1 12B-A2.5B, Q4_K_M, on one card: llama.cpp 47.4, Second.Wind 113.6; Gemma 4 12B, Q6_K: llama.cpp 35.5, Second.Wind 45.6; Hermes 4 14B, Q6_K: llama.cpp 35.7, Second.Wind 45.1; GPT-OSS 20B, MXFP4: llama.cpp 103.9, Second.Wind 129.6; Relic-Y2K 20B, Q4_K_M: llama.cpp 29.0, Second.Wind 32.7; Muse-Glim 1.5 30B, Q4_K_M: llama.cpp 14.6, Second.Wind 31.8; AREX-2 27B, Q4_K_M: llama.cpp 14.1, Second.Wind 30.0; Nemotron 3 Nano 30B, Q4_0, with an open pull request: llama.cpp 100.7, Second.Wind 131.1; Devstral Small 2 24B, Q6_K: llama.cpp 13.7, Second.Wind 27.2; Qwen3.6 35B-A3B, Q4_K_S: llama.cpp 38.7, Second.Wind 54.7; Qwen4 35B-A3B, Q4_K_S: llama.cpp 16.5, Second.Wind 36.3." width="760">
  </picture>
</p>

| Writing, tokens per second | GiB | llama.cpp | Second.Wind | Second.Wind against llama.cpp |
| --- | ---: | ---: | ---: | ---: |
| [Qwen3.5 4B](https://huggingface.co/prithivMLmods/Q3.5-4B-OpusGLM-MAX-0731-ablated-GGUF/blob/main/Q3.5-4B-OpusGLM-MAX-0731-ablated.Q6_K.gguf), Q6_K | 3.2 | 77.1 | **96.9** | x 1.3 |
| [Gemma 4 12B](https://huggingface.co/unsloth/gemma-4-12b-it-GGUF/blob/main/gemma-4-12b-it-Q4_K_M.gguf), Q4_K_M | 6.9 | 29.9 | **43.0** | x 1.4 |
| [Mellum2.1 12B-A2.5B](https://huggingface.co/JetBrains/Mellum2.1-12B-A2.5B-Thinking-GGUF/blob/main/Mellum2.1-12B-A2.5B-Thinking-Q4_K_M.gguf), Q4_K_M ‡ | 7.5 | 47.4 | **113.6** | x 2.4 |
| [Gemma 4 12B](https://huggingface.co/unsloth/gemma-4-12b-it-GGUF/blob/main/gemma-4-12b-it-Q6_K.gguf), Q6_K | 9.1 | 35.5 | **45.6** | x 1.3 |
| [Hermes 4 14B](https://huggingface.co/bartowski/NousResearch_Hermes-4-14B-GGUF/blob/main/NousResearch_Hermes-4-14B-Q6_K.gguf), Q6_K | 11.3 | 35.7 | **45.1** | x 1.3 |
| [GPT-OSS 20B](https://huggingface.co/ggml-org/gpt-oss-20b-GGUF/blob/main/gpt-oss-20b-MXFP4.gguf), MXFP4 | 11.3 | 103.9 | **129.6** | x 1.2 |
| [Relic-Y2K 20B](https://huggingface.co/ngxson/Relic-Y2K-20B-Chat-GGUF/blob/main/Relic-Y2K-20B-Chat-Q4_K_M.gguf), Q4_K_M | 13.9 | 29.0 | **32.7** | x 1.1 |
| [Muse-Glim 1.5 30B](https://huggingface.co/AtomicChat/Muse-Glimmer-1.5-30B-Uncensored-GGUF/blob/main/Muse-Glimmer-1.5-30B-Uncensored-Q4_K_M.gguf), Q4_K_M | 15.8 | 14.6 \* | **31.8** | x 2.2 |
| [AREX-2 27B](https://huggingface.co/bartowski/BAAI_AREX-2-GGUF/blob/main/BAAI_AREX-2-Q4_K_M.gguf), Q4_K_M | 16.0 | 14.1 \* | **30.0** | x 2.1 |
| [Nemotron 3 Nano 30B](https://huggingface.co/unsloth/Nemotron-3-Nano-30B-A3B-GGUF/blob/main/Nemotron-3-Nano-30B-A3B-Q4_0.gguf), Q4_0 † | 17.0 | 100.7 | **131.1** | x 1.3 |
| [Devstral Small 2 24B](https://huggingface.co/bartowski/mistralai_Devstral-Small-2-24B-Instruct-2512-GGUF/blob/main/mistralai_Devstral-Small-2-24B-Instruct-2512-Q6_K.gguf), Q6_K | 18.0 | 13.7 \* | **27.2** | x 2.0 |
| [Qwen3.6 35B-A3B](https://huggingface.co/llmfan46/Qwen3.6-35B-A3B-uncensored-heretic-Native-MTP-Preserved-GGUF/blob/main/Qwen3.6-35B-A3B-uncensored-heretic-Native-MTP-Preserved-Q4_K_S.gguf), Q4_K_S | 19.0 | 38.7 | **54.7** | x 1.4 |
| [Qwen4 35B-A3B](https://huggingface.co/huihui-ai/Huihui-Qwen4-35B-A3B-abliterated-GGUF/tree/main/unsloth/UD-Q6_K_XL), Q4_K_S | 39.5 | 16.5 | **36.3** | x 2.2 |

**Native Linux was the faster system for** Qwen3.5 4B, Gemma 4 12B Q6_K, Hermes 4 14B, GPT-OSS 20B, Relic-Y2K 20B and Nemotron 3 Nano 30B. The other numbers are from Windows with WSL2. [Both systems side by side](docs/results.md#both-systems-side-by-side).

**† Nemotron 3 Nano works on both cards thanks to other people.** llama.cpp refuses to share its Mamba-2 layers between two cards. The open pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220) by MrNicolass and cwozny adds that, and it is included in both numbers. With both cards on every layer, but without our patches, it writes 14.0 tokens per second under WSL2 and 100.7 on native Linux. [The three steps side by side](docs/results.md#a-model-with-mamba-2-layers).

**‡ Mellum2.1 runs on one card here, with patch 2 alone.** llama.cpp doesn't let two cards share every layer of it, and half the layers on each was no faster. Under WSL2 the patch wins back what WSL2 costs. On native Linux plain llama.cpp writes 113.0 without it. [Both systems side by side](docs/results.md#a-coding-model-on-one-card).

**The names link to the files.** Four of them are community versions with the refusals removed: Qwen3.5, Muse-Glim, Qwen3.6 and Qwen4. The Q4_K_M Gemma and the Qwen4 we converted ourselves from a 6-bit version, so the tested files can't be downloaded. Those links go to Unsloth's ready-made Q4_K_M, which is not quite the same, and to the 6-bit Qwen4 we started from. [Exact files and fingerprints](docs/results.md#the-files).

**[AREX-2](docs/results.md#a-27b-model-with-linear-attention) and [Mellum2.1](docs/results.md#a-coding-model-on-one-card) are new,** added on 22 December together with most of the Linux numbers. [GPT-OSS](docs/results.md#gpt-oss-20b), [Nemotron](docs/results.md#a-model-with-mamba-2-layers), [Muse-Glim](docs/results.md#a-30b-model-and-very-long-chats), [Devstral](docs/results.md#a-model-that-fills-both-cards) and [Qwen3.6](docs/results.md#a-35b-model-with-experts) came a day earlier. With 122,000 tokens in the chat, Muse-Glim still wrote 25.6 tokens per second and found a fact hidden near the start. Qwen3.6 answered a longer real request with 66.3 tokens per second, against 40.5 with llama.cpp.

Both run in their fastest mode for that model: on one card, with half the layers on each, or with both cards on every layer. Mostly, the bigger the model, the more the second card helps. Qwen3.6 gains less, because only a part of it works on each word.

Speeds vary from run to run. **Under WSL2 we kept the lower values:** for Second.Wind this is the lowest of four runs on the same evening. Gemma Q4_K_M, for example, is listed with 43.0 and also reached 48.1. llama.cpp is from one clean run right after that, with less than 3 % between its repetitions for most models. Muse-Glim and Devstral are from one clean run each, Qwen3.6 is the lowest of five, GPT-OSS the lowest of four and Nemotron the lowest of three, all five with the cards' memory 2 % faster than for the others. We ran GPT-OSS and Nemotron again the next night, in turns with llama.cpp: x 1.6 twice for GPT-OSS, x 1.4 and x 1.5 for Nemotron. AREX-2 and Mellum2.1 are the middle of six runs, in turns, for both programs. So are the Linux numbers of Qwen3.5, Mellum2.1, GPT-OSS, AREX-2 and Nemotron. The other five on Linux are one run each.

**SLI was switched on in the Windows driver for all the WSL2 numbers, and that matters when both cards work on every layer.** With it off, the three models we tried wrote 12 to 18 % slower. We don't know why yet. [On and off, side by side](docs/results.md#sli-on-or-off).

<details>
<summary><b>What exactly was compared</b></summary>

<br>

- **llama.cpp** is b13448, unchanged, with CUDA. Others have [measured its Vulkan version faster](https://github.com/ggml-org/llama.cpp/issues/34604) at writing than CUDA on a GTX 1080 Ti. WSL2 has no Vulkan for these cards, so we tested it on [native Linux](#on-native-linux): 1 to 9 % faster than CUDA without the patches.
- **\*** llama.cpp b13448 stops on GTX 10 cards with these models. We measured it with a workaround that costs about 6 %. A fix was merged into llama.cpp on 20 December 2026, after b13448. The [results](docs/results.md#every-mode-before-patch-5) have the details.
- **Second.Wind** is llama.cpp b13448 with the patches below.
- Same files, same commands, same cards. 20 GiB of the Qwen4 is a lookup table that stays off the cards.

</details>

With an MTP helper file, or with several chats at once. These are real chats with `llama-server`, the table above is from `llama-bench`, so the plain chat differs a little:

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="images/speed-dark.svg">
    <img src="images/speed-light.svg" alt="Gemma 4 12B Q6_K under WSL2, tokens per second, llama.cpp on one card against Second.Wind on two cards. Plain chat 24.8 and 40.5, with the helper file 36 and 47 for text, 56 and 76 for code, four chats at once 73 and 100." width="760">
  </picture>
</p>

> [!IMPORTANT]
> **Who did what.** This was my idea: I have two 1080 Ti that I look after a bit too well, and the second one was mostly just sitting there. I set the goal, picked the direction, and kept sending things back to be tested again. **Claude, an AI by Anthropic, wrote the code, the tests and these pages, and ran the measurements.**
>
> I do physics, not CUDA, so nobody who reads this kind of code for a living has checked it yet. Please do before you trust it.

## On native Linux

The same PC and the same files, started with Zorin OS instead of Windows. All ten models we ran there, with both cards on every layer, except for Mellum2.1, which runs on one card:

| Writing, tokens per second | GiB | llama.cpp | Second.Wind | gain |
| --- | ---: | ---: | ---: | ---: |
| Qwen3.5 4B, Q6_K | 3.2 | 77.1 | **96.9** | + 26 % |
| Mellum2.1 12B-A2.5B, Q4_K_M ‡ | 7.5 | 113.0 | **113.2** | none |
| Gemma 4 12B, Q6_K | 9.1 | 35.5 | **45.6** | + 28 % |
| Hermes 4 14B, Q6_K | 11.3 | 35.7 | **45.1** | + 26 % |
| GPT-OSS 20B, MXFP4 | 11.3 | 103.9 | **129.6** | + 25 % |
| Relic-Y2K 20B, Q4_K_M | 13.9 | 29.0 | **32.7** | + 13 % |
| Muse-Glim 1.5 30B, Q4_K_M | 15.8 | 25.3 | **30.5** | + 21 % |
| AREX-2 27B, Q4_K_M | 16.0 | 22.9 | **28.8** | + 26 % |
| Nemotron 3 Nano 30B, Q4_0 † | 17.0 | 100.7 | **131.1** | + 30 % |
| Devstral Small 2 24B, Q6_K | 18.0 | 22.0 | **26.8** | + 22 % |

- **Plain llama.cpp is far better here than under WSL2,** if you start it with `-sm tensor`: 100.7 instead of 14.0 for Nemotron, 35.5 instead of 7.5 for Gemma. Starting one job on a card costs the processor about 1.6 microseconds here, and about 14 under WSL2.
- **llama.cpp built with NVIDIA's NCCL library comes closer.** We tried that with four models: 107.7 for Nemotron, 116.1 for GPT-OSS, 24.5 for AREX-2 and 86.5 for Qwen3.5. Second.Wind is 12 to 22 % ahead of that. The tables on this page have llama.cpp without it.
- **Patch 1 helped all five models we tried it with here,** Gemma included, by 10 to 20 %. Patches 3 and 5 add another 8 to 15 % for the three of them in the Q4_K and Q6_K formats.
- **Patch 2 depends on the model.** On top of patch 1 it adds 11 % for Nemotron and 3 % for GPT-OSS, and nothing we could measure for AREX-2, Qwen3.5 and Gemma, or for Mellum2.1 on one card. By itself it made Qwen3.5 4 % slower. hschougaard measured 25 % more from CUDA graphs on native Linux, with another model with experts on a P102-100 ([#27721](https://github.com/ggml-org/llama.cpp/pull/27721)). None of ours gained that much.
- **Vulkan** was a little faster than plain CUDA and slower than Second.Wind: 37.1 against 45.6 for Gemma on two cards.
- Qwen3.5, Mellum2.1, GPT-OSS, AREX-2 and Nemotron are the middle of six runs, the others are one run of three repetitions, and Gemma, Hermes and Relic ran without the overclock. Qwen3.6, Qwen4 and the Q4_K_M Gemma have not been run here yet. [All the numbers](docs/results.md#native-linux), also [patch by patch](docs/results.md#second-round-five-models).

## The patches

| | What it does | Switch |
| --- | --- | --- |
| **[1. Faster adding up](patches/1-allreduce-on-pascal.patch)** | When both cards work on every layer, they have to add up their halves about a hundred times per token. llama.cpp has a fast way to do that, but not for GTX 10 cards, because its waiting loop uses an instruction they don't have. This one waits in a plain loop instead. | on by itself with `-sm tensor` |
| **[2. Fewer starts](patches/2-cuda-graphs-on-pascal.patch)** | One token takes about 2,650 small jobs on two cards, started one by one. CUDA graphs record them and start them in piles. llama.cpp has this too, but not for GTX 10 cards. A big step under WSL2. On [native Linux](#on-native-linux) it added 11 % for one model, 3 % for another, and nothing we could measure for four more. | `GGML_CUDA_GRAPHS_PASCAL=1` |
| **[3. Bigger bites](patches/3-faster-q4k-and-q6k-on-gtx10.patch)** | A new version of the main calculation for models in the Q4_K and Q6_K formats. Eight rows share one copy of the input, and the model is read in bigger pieces. Helps plain chat only. | `GGML_CUDA_STAGED_MATVEC=1` |
| **[4. No more crash](patches/4-helper-file-crash.patch)** | Two cards sharing every layer, plus an MTP helper file: stock llama.cpp stops on the second chat. This fixes it and keeps the speed. [Others found the cause first](docs/what-we-learned.md#a-crash-in-stock-llamacpp). | always on |
| **[5. Convert it once](patches/5-convert-the-input-once.patch)** | Before each big calculation, its input is converted to a compact format. Several calculations in a row often read the same input. On one card llama.cpp already converts it only once, but that step is [skipped when two cards share every layer](docs/what-we-learned.md#the-same-input-converted-again-and-again). This one remembers the last input. | on by itself, `GGML_CUDA_SRC1_REUSE=0` turns it off |

**The simplest version is patch 2 alone.** With half the layers on each card (`-sm layer`) under WSL2, it took Nemotron from 64 to 95 tokens per second and GPT-OSS from 67 to 87. Both cards on every layer with patches 1 and 2 gave 97 and 106, and read about 55 % faster. With SLI off, the simple version wrote about as fast or faster. On native Linux it made no difference with any of the five models we tried. [Side by side](docs/results.md#patch-2-alone-and-nccl).

When both cards work on every layer under WSL2, patches 1 and 2 need each other. With Gemma, two cards write 8 tokens per second without them, 18 with only the first, 12 with only the second, and 37 with both. Patch 3 makes it 40. Patch 5 helps small models most: the 4B model went from 67 to 83, the others gained a few percent or nothing.

Instead of patch 1, llama.cpp can also add up with NVIDIA's NCCL library, if you build it in. Under WSL2 that was [about as fast](docs/results.md#patch-2-alone-and-nccl). On native Linux patch 1 was 2 to 9 % faster. The answers are the same either way.

**Using Unsloth's engine?** The patches fit there too, as [one file](patches/unsloth). With them it is about as fast as Second.Wind, and still a little faster on the small 4B model. The [results](docs/results.md#what-patch-5-brings) have the details.

**Changed on 21 December 2026:** `GGML_CUDA_STAGED_MATVEC=0` now really turns patch 3 off, before any value turned it on. Patch 5 could crash with some models with experts, on a path that a normal build does not take on GTX 10 cards. Patch 1 now waits 10 seconds for the other card instead of half a second. The answers are the same as before, and so are the speeds, within about 1 %.

## Try it

You need two GTX 10 cards and CUDA 12.x, because newer versions dropped these cards. The patches are made for llama.cpp **b13448**.

```sh
git clone --depth 1 --branch b13448 https://github.com/ggml-org/llama.cpp
cd llama.cpp
git apply /path/to/this/repo/patches/*.patch
cmake -B build -DCMAKE_BUILD_TYPE=Release -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES=61
cmake --build build -j 8 --target llama-server llama-bench llama-perplexity
```

Then start it with everything on:

```sh
GGML_CUDA_GRAPHS_PASCAL=1 GGML_CUDA_STAGED_MATVEC=1 \
build/bin/llama-server -m model.gguf -ngl 99 -sm tensor -ts 1,1
```

> [!TIP]
> If your model has an MTP helper file, use it: `-md helper.gguf --spec-type draft-mtp --spec-draft-n-max 3 -ngld 99`. That was the fastest way to chat here.
>
> **If the model edits code or text that you gave it,** add `--spec-type ngram-simple`. It guesses ahead from what is already in the chat, and the model checks the guesses. Edits were [4 to 9 times faster](docs/results.md#guessing-ahead) with the two bigger models we tried, and came out letter for letter the same. It needs no helper file. For new text it does nothing, or costs a little. This is llama.cpp's own work, not ours, and it helps without our patches too.
>
> For very long texts, `-sm layer` was faster at reading: 802 against 685 tokens per second at 8,192 tokens, measured before patches 2 and 3.

## Tried it? Show us

One command tests a model before and after the patches and prints a block that you can paste into a [new issue](../../issues/new/choose). It names your cards, driver and system, and nothing personal.

```sh
LLAMA_BIN=build/bin bash /path/to/this/repo/tests/share.sh model.gguf
```

We can only test two 1080 Ti. What we would love to see most: other GTX 10 cards, a Tesla P40, two cards that do not match, and Windows without WSL2. "It did nothing" is a result too.

## Are the answers still right?

Yes, as far as we could test it. With patches 2, 3 and 5 the most likely next token was the same in 100 % of the cases. Real questions to Gemma also gave the same text with and without them.

<details>
<summary><b>How that was checked</b></summary>

<br>

- **Number by number:** writing one token at a time, the mean KL divergence against the same mode without the patches is 0.000000, for Gemma 4 12B on one and two cards, and for 20 layers of Qwen4-35B-A3B on two cards.
- **The three big models:** Devstral, Muse-Glim and Qwen3.6 on two cards, without and with patches 2, 3 and 5: 0.000000, and the same most likely token in 100 %.
- **GPT-OSS and Nemotron** on two cards, against the same mode without our patches, with the sums sent in full: the same numbers to the last digit for GPT-OSS, and 0.000000 with the same most likely token in 100 % for Nemotron.
- **Patch 5 on its own:** the same comparison for two models, on one and two cards: 0.000000 to 0.000001 either way, and the same most likely token in 100 %.
- **The new calculation on its own:** identical to the last bit, for 118 matrix shapes in each of the two formats.
- **Text:** three questions in four modes gave the same text with and without patches 2 and 3, and on two cards also with and without patch 5.
- **llama.cpp's own tests:** `test-backend-allreduce` 162 of 162. `test-llama-archs` with everything on: 1,674 cases passed, none failed, 714 skipped. `test-backend-ops` for matrix multiplication with the new calculation on: 3,055 of 3,055, including cases with the sizes of real models that patch 3 adds.
- **AREX-2 and Mellum2.1:** 0.000000 to 0.000001 for AREX-2 on two cards, and the same most likely token in 100 %. For Mellum2.1 on one card, the file with the results for every word is the same byte for byte, with and without patch 2.
- **On native Linux too:** Gemma 4 12B on one and two cards, and Nemotron, GPT-OSS and AREX-2 on two: 0.000000 to 0.000001 either way, and the same most likely token in 100 %. The crash with the helper file shows up there in plain llama.cpp as well, and patch 4 fixes it.
- **Thirteen minutes of four chats at once** with all five patches: 492 chats, no errors, no broken answers. Before that, nine minutes with patches 1 and 2: 348 chats, no errors.

Splitting a model over two cards adds up numbers in a different order than one card does. So one card and two cards can word an answer differently, and so can the MTP helper file. With several chats at once, the same question can also come back worded differently from one time to the next. All of this happens without the patches too, and the last one even on one card. By default llama.cpp also shortens big sums to 16 bits when it sends them between the cards. `GGML_CUDA_AR_BF16_THRESHOLD=0` turns that off, and the comparisons above were made that way, except for Muse-Glim and Qwen3.6, which ran with the default on both sides. The speeds are measured with the default.

</details>

## Before you get excited

> [!WARNING]
> **One PC has seen this.** under Windows 11 with WSL2 and under Zorin OS. Windows without WSL2 and other GTX 10 cards are not tested.
- **On native Linux you gain less,** because llama.cpp is already better there. Try it with `-sm tensor` and no patches first.
- **Thirteen minutes is the longest run with all patches.** The cards' memory grew by about 70 MB in the first two minutes and then stayed flat. Runs of hours are not tested yet.

## Standing on other people's shoulders

[**Kmic-68/llama.cpp**](https://github.com/Kmic-68/llama.cpp/tree/p100-optimizations) did this kind of work first, for two Tesla P100 on native Linux, and documented it very well. It tried the same ideas as patches 1 and 2, where neither helped plain writing. On native Linux patch 2 made little or no difference for us either, apart from 11 % with Nemotron. The idea behind patch 3 comes from there. The code here is new, for a different chip.

**Others were earlier with patches 1, 2 and 5.** ArtyomITA proposed CUDA graphs for these very cards in August 2026 ([#27721](https://github.com/ggml-org/llama.cpp/pull/27721), still open), and already ran them with a Mamba hybrid on a GTX 1080: Granite 4.0 tiny wrote 38.5 % faster on one card under Windows, with the same perplexity. The same proposal explains why llama.cpp had them switched off: in 2024 they made a Tesla P40 slightly slower ([#6766](https://github.com/ggml-org/llama.cpp/pull/6766)). [chen114514-h](https://github.com/chen114514-h/llama.cpp-pascal-cuda-graphs) offers CUDA graphs for these cards as a ready build for Windows. [qr0n/p100-llama-cpp](https://github.com/qr0n/p100-llama-cpp) made the faster adding up work on two Tesla P100, in nearly the same way as patch 1. [shinbunbun/llama-cpp-p100-patches](https://github.com/shinbunbun/llama-cpp-p100-patches) keeps the converted input like patch 5, and describes the very mistake that ours had. We only learned about them on 21 December, when Gemini, an AI by Google, reviewed these patches. That review also led us to the mistake.

The idea behind patch 5 is in [**Unsloth's**](https://unsloth.ai) engine. We found it by switching parts of that engine off until the speed was gone. maci0 had proposed much the same for llama.cpp in [#28002](https://github.com/ggml-org/llama.cpp/pull/28002), and am17an's [#34122](https://github.com/ggml-org/llama.cpp/pull/34122) does it in another way when one card has the whole model.

The crash that patch 4 fixes was reported and explained by others months before, see [llama.cpp #24440](https://github.com/ggml-org/llama.cpp/issues/24440) and the open fixes [#24549](https://github.com/ggml-org/llama.cpp/pull/24549) and [#24566](https://github.com/ggml-org/llama.cpp/pull/24566).

Nemotron 3 Nano shares its layers between two cards through the open pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220) by MrNicolass and cwozny, which answers kossakmarcin's request [#30798](https://github.com/ggml-org/llama.cpp/issues/30798). That splitting is their work. We only added our patches on top.

The patches change llama.cpp, which is made by Georgi Gerganov and the ggml authors.

## More

| | |
| --- | --- |
| [Results](docs/results.md) | All the numbers and the setup |
| [What we learned](docs/what-we-learned.md) | What didn't work, and two crashes in stock llama.cpp |
| [The SLI bridge](docs/sli-bridge.md) | [Can it carry data?](docs/sli-bridge.md) Probably, one bit at a time. The wires are there on both real cards, but nothing has been sent over them yet |
| [Tests](tests) | The scripts behind the numbers here |

Corrections are welcome, above all from somebody who can read CUDA.

<sub>MIT, like llama.cpp. See [LICENSE](LICENSE).</sub>
