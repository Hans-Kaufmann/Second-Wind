<p align="center">
  <img src="images/banner.svg" alt="Second Wind" width="100%">
</p>

<h3 align="center">To all my Pascal friends, it is still NOT safe to upgrade</h3>

<p align="center">
  <b>Two old cards, one model, one chat. And this time the second card actually helps.</b>
</p>

<p align="center">
  <a href="#try-it">Try it</a> &nbsp;&bull;&nbsp;
  <a href="#the-patches">The patches</a> &nbsp;&bull;&nbsp;
  <a href="docs/results.md">All results</a> &nbsp;&bull;&nbsp;
  <a href="docs/what-we-learned.md">What went wrong</a> &nbsp;&bull;&nbsp;
  <a href="docs/sli-bridge.md">The SLI bridge</a>
</p>

---

[llama.cpp](https://github.com/ggml-org/llama.cpp) can already split a model over two GTX 1080 Ti. A single chat just doesn't get any faster from it. These patches change that, under Windows with WSL2, and the answers stay the same.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="images/models-dark.svg">
    <img src="images/models-light.svg" alt="Tokens per second while writing. Q3.5 4B, Q6_K: llama.cpp 62.2, Unsloth 62.4, Second.Wind 74.9; Gemma 4 12B, Q4_0: llama.cpp 32.6, Unsloth 31.4, Second.Wind 42.8; Gemma 4 12B, Q4_K_M: llama.cpp 29.4, Unsloth 30.6, Second.Wind 44.9; Gemma 4 12B, Q6_K: llama.cpp 23.6, Unsloth 26.1, Second.Wind 40.5; Hermes 4 14B, Q6_K: llama.cpp 21.0, Unsloth 21.8, Second.Wind 43.0; Relic-Y2K 20B, Q4_K_M: llama.cpp 17.3, Unsloth does not run it, Second.Wind 30.6; Qwen4 35B-A3B, Q4_K_S: llama.cpp 14.9, Unsloth 20.5, Second.Wind 35.6." width="760">
  </picture>
</p>

| Writing, tokens per second | GiB | llama.cpp | Unsloth | Second.Wind | Second.Wind against llama.cpp |
| --- | ---: | ---: | ---: | ---: | ---: |
| Q3.5 4B, Q6_K | 3.2 | 62.2 | 62.4 | **74.9** | x 1.2, on one card |
| Gemma 4 12B, Q4_0 | 6.5 | 32.6 | 31.4 | **42.8** | x 1.3 |
| Gemma 4 12B, Q4_K_M | 6.9 | 29.4 | 30.6 | **44.9** | x 1.5 |
| Gemma 4 12B, Q6_K | 9.1 | 23.6 | 26.1 | **40.5** | x 1.7 |
| Hermes 4 14B, Q6_K | 11.3 | 21.0 \* | 21.8 | **43.0** | x 2.0 |
| Relic-Y2K 20B, Q4_K_M | 13.9 | 17.3 \* | - | **30.6** | x 1.8 |
| Qwen4 35B-A3B, Q4_K_S | 39.5 | 14.9 | 20.5 | **35.6** | x 2.4 |

Every program runs in its fastest mode for that model: on one card, with half the layers on each, or with both cards on every layer. The bigger the model, the more the second card helps. Small models do not need it.

Speeds vary from run to run. **We kept the lower values:** everything here is from one clean run, also where earlier or later runs were faster. Gemma Q4_0 on Second.Wind, for example, is listed with 42.8 and reached 44.8 to 48.4 in four later runs.

<details>
<summary><b>What exactly was compared</b></summary>

<br>

- **llama.cpp** is b13448, unchanged, with CUDA. Others have [measured its Vulkan version faster](https://github.com/ggml-org/llama.cpp/issues/34604) at writing than CUDA on a GTX 1080 Ti. We could not test that here, because WSL2 has no Vulkan for these cards.
- **\*** llama.cpp b13448 stops on GTX 10 cards with these two models. We measured it with a workaround that costs about 6 %. The [results](docs/results.md#seven-models) have the details.
- **Unsloth** is the engine of their app, b13171-mix-ed41b12, in their version for older cards. It is built on llama.cpp. It does not know Relic yet.
- **Second.Wind** is llama.cpp b13448 with the patches below.
- Same files, same commands, same cards. 20 GiB of the Qwen is a lookup table that stays off the cards.

</details>

With an MTP helper file, or with several chats at once:

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="images/speed-dark.svg">
    <img src="images/speed-light.svg" alt="Gemma 4 12B Q6_K, tokens per second, llama.cpp on one card against Second.Wind on two cards. Plain chat 24.5 and 40.4, with the helper file 35 and 46 for text, 55 and 73 for code, four chats at once 72 and 97." width="760">
  </picture>
</p>

There is no NVLink, and the SLI bridge is not used. The cards talk over PCIe, and the rest is software.

> [!IMPORTANT]
> **Who did what.** This was my idea: I have two 1080 Ti that I look after a bit too well, and the second one was mostly just sitting there. I set the goal, picked the direction, and kept sending things back to be tested again. **Claude, an AI by Anthropic, wrote the code, the tests and these pages, and ran the measurements.**
>
> I do physics, not CUDA, so nobody who reads this kind of code for a living has checked it yet. Please do before you trust it.

## The patches

| | What it does | Switch |
| --- | --- | --- |
| **[1. Faster adding up](patches/1-allreduce-on-pascal.patch)** | When both cards work on every layer, they have to add up their halves about a hundred times per token. llama.cpp has a fast way to do that, but not for GTX 10 cards, because its waiting loop uses an instruction they don't have. This one waits in a plain loop instead. | on by itself with `-sm tensor` |
| **[2. Fewer starts](patches/2-cuda-graphs-on-pascal.patch)** | One token takes about 2,650 small jobs on two cards, started one by one. CUDA graphs record them and start them in piles. llama.cpp has this too, but not for GTX 10 cards. | `GGML_CUDA_GRAPHS_PASCAL=1` |
| **[3. Bigger bites](patches/3-faster-q4k-and-q6k-on-gtx10.patch)** | A new version of the main calculation for models in the Q4_K and Q6_K formats. Eight rows share one copy of the input, and the model is read in bigger pieces. Helps plain chat only. | `GGML_CUDA_STAGED_MATVEC=1` |
| **[4. No more crash](patches/4-helper-file-crash.patch)** | Two cards sharing every layer, plus an MTP helper file: stock llama.cpp stops on the second chat. This fixes it and keeps the speed. [Others found the cause first](docs/what-we-learned.md#a-crash-in-stock-llamacpp). | always on |

Patches 1 and 2 need each other. Two cards write 8 tokens per second without them, 18 with only the first, 12 with only the second, and 37 with both. Patch 3 makes it 40.

**Using Unsloth's engine?** The patches fit there too, as [one file](patches/unsloth). The two together were 3 to 7 % faster than Second.Wind alone on Gemma, and a third faster on the small 4B model. The [results](docs/results.md#unsloths-engine) have the details.

## Try it

You need two GTX 10 cards and CUDA 12.x, because newer versions dropped these cards. The patches are made for llama.cpp **b13448**.

```sh
git clone --depth 1 --branch b13448 https://github.com/ggml-org/llama.cpp
cd llama.cpp
git apply /path/to/this/repo/patches/*.patch
cmake -B build -DCMAKE_BUILD_TYPE=Release -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES=61
cmake --build build -j --target llama-server llama-bench llama-perplexity
```

Then start it with everything on:

```sh
GGML_CUDA_GRAPHS_PASCAL=1 GGML_CUDA_STAGED_MATVEC=1 \
build/bin/llama-server -m model.gguf -ngl 99 -sm tensor -ts 1,1
```

> [!TIP]
> If your model has an MTP helper file, use it: `-md helper.gguf --spec-type draft-mtp --spec-draft-n-max 3 -ngld 99`. That was the fastest way to chat here.
>
> For very long texts, `-sm layer` was faster at reading: 802 against 685 tokens per second at 8,192 tokens, measured before patches 2 and 3.

## Tried it? Show us

One command tests a model before and after the patches and prints a block that you can paste into a [new issue](../../issues/new/choose). It names your cards, driver and system, and nothing personal.

```sh
LLAMA_BIN=build/bin /path/to/this/repo/tests/share.sh model.gguf
```

We can only test two 1080 Ti under WSL2. What we would love to see most: native Linux, other GTX 10 cards, a Tesla P40, and two cards that do not match. "It did nothing" is a result too.

## Are the answers still right?

Yes, as far as we could test it. Patches 2 and 3 gave the same text for the same question, and the same most likely next token in 100 % of the cases.

<details>
<summary><b>How that was checked</b></summary>

<br>

- **Number by number:** writing one token at a time, the mean KL divergence against the same mode without the patches is 0.000000, for Gemma 4 12B on one and two cards, and for 20 layers of Qwen4-35B-A3B on two cards.
- **The new calculation on its own:** identical to the last bit, for 118 matrix shapes in each of the two formats.
- **Text:** three questions in four modes gave the same text with and without patches 2 and 3.
- **llama.cpp's own tests:** `test-backend-allreduce` 162 of 162. `test-llama-archs` with graphs on: 116 two-card cases run, 0 failed. `test-backend-ops` for matrix multiplication with the new calculation on: 3,055 of 3,055, including cases with the sizes of real models that patch 3 adds.
- **Nine minutes of four chats at once** with patches 1 and 2: 348 chats, no errors.

Splitting a model over two cards adds up numbers in a different order than one card does. So one card and two cards can word an answer differently, and so can the MTP helper file. That is also true without the patches. By default llama.cpp also shortens big sums to 16 bits when it sends them between the cards. `GGML_CUDA_AR_BF16_THRESHOLD=0` turns that off, and the comparisons above were made that way.

</details>

## Before you get excited

> [!WARNING]
> **One PC has seen this, yours hasn't.** Two 1080 Ti, Windows 11 with WSL2. Native Linux, Windows without WSL2 and other GTX 10 cards are not tested.

- **These are not typical cards.** They are overclocked to about 2.0 GHz and very well cooled. Take the speeds as a best case, and look at the difference between one card and two.
- **On native Linux it may do nothing.** Starting a job on the card is slow under WSL2, and patch 2 is mostly about starting fewer of them.
- **Nine minutes is the longest run.** The cards' memory use rose by 137 MB in that time. Where that stops is not known.
- **This is not a maintained fork.** It is four patches against one version.

## Standing on other people's shoulders

[**Kmic-68/llama.cpp**](https://github.com/Kmic-68/llama.cpp/tree/p100-optimizations) did this kind of work first, for two Tesla P100 on native Linux, and documented it very well. It tried the same ideas as patches 1 and 2, where neither helped plain writing. The idea behind patch 3 comes from there. The code here is new, for a different chip.

The crash that patch 4 fixes was reported and explained by others months before, see [llama.cpp #24440](https://github.com/ggml-org/llama.cpp/issues/24440) and the open fixes [#24549](https://github.com/ggml-org/llama.cpp/pull/24549) and [#24566](https://github.com/ggml-org/llama.cpp/pull/24566).

The patches change llama.cpp, which is made by Georgi Gerganov and the ggml authors.

## More

| | |
| --- | --- |
| [Results](docs/results.md) | All the numbers and the setup |
| [What we learned](docs/what-we-learned.md) | What didn't work, two crashes in stock llama.cpp, and a card that got stuck |
| [The SLI bridge](docs/sli-bridge.md) | [Can it carry data?](docs/sli-bridge.md) Probably, one bit at a time. A test is ready, but has not run on real cards yet |
| [Tests](tests) | Every script used for the numbers here |

Corrections are welcome, above all from somebody who can read CUDA.

<sub>MIT, like llama.cpp. See [LICENSE](LICENSE).</sub>
