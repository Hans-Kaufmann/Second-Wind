# Two GTX 1080 Ti working as one

Three small patches for [llama.cpp](https://github.com/ggml-org/llama.cpp) that make two GTX 1080 Ti share the work on one chat, under Windows with WSL2. Stock llama.cpp can split a model over two of these cards, but a single chat does not get faster. With the patches it does.

**Gemma 4 12B Q6_K, one chat, tokens per second while writing:**

| | one card | two cards |
| --- | ---: | ---: |
| stock llama.cpp, best split | 24.5 | 23.7 |
| stock llama.cpp, both cards on every layer | - | 8.0 |
| **with these patches** | **29.6** | **40.4** |
| with these patches and the model's MTP helper file, normal text | 37 | **46** |
| the same, writing code | 59 | **73** |

The answers stay the same, see [below](#are-the-answers-still-right).

There is no NVLink here and the SLI bridge is not used. The cards talk over PCIe, and the rest is software. What we found out about the bridge is in [docs/sli-bridge.md](docs/sli-bridge.md).

## Who did what

- The owner of this repo has the cards, set the goal, and decided what to try and what to drop.
- **Claude, an AI by Anthropic, wrote the patches, the tests and these pages, and ran the measurements.**
- The owner is not a programmer and cannot review the code. Nobody else has reviewed it either. Please read it before you trust it.

## This builds on other people's work

[Kmic-68/llama.cpp](https://github.com/Kmic-68/llama.cpp/tree/p100-optimizations) did this kind of work first, for two Tesla P100 on native Linux, and documented it very well:

- It tried the same two ideas as patches 1 and 2. There, neither helped plain writing, so do not expect our gains on native Linux. We think the difference is that starting a job on the card is slow under WSL2, and patch 2 is mostly about starting fewer of them.
- The idea behind patch 3 comes from there. The code is new, for a different chip.

The patches change llama.cpp, which is made by Georgi Gerganov and the ggml authors.

## The patches

| patch | what it does | how to switch it on |
| --- | --- | --- |
| [1-allreduce-on-pascal](patches/1-allreduce-on-pascal.patch) | Lets GTX 10 cards use llama.cpp's fast way of adding up the two halves. It was turned off because its waiting loop uses an instruction these cards do not have. The patch waits in a plain loop instead, and stops with an error after about half a second if the other card never answers. | on by itself with `-sm tensor`, off with `GGML_CUDA_ALLREDUCE=none` |
| [2-cuda-graphs-on-pascal](patches/2-cuda-graphs-on-pascal.patch) | Writing one token on two cards takes about 2,650 small jobs, started one by one. CUDA graphs record them and start them in piles. llama.cpp has this, but not for GTX 10 cards. | `GGML_CUDA_GRAPHS_PASCAL=1` |
| [3-faster-q6k-on-gtx10](patches/3-faster-q6k-on-gtx10.patch) | A new version of the main calculation for models in the Q6_K format. Eight rows share one copy of the input, and the model is read in bigger bites. Helps plain chat, not the MTP helper file and not several chats at once. | `GGML_CUDA_Q6K_STAGED=1` |

Patches 1 and 2 belong together. With only the first, two cards write 18 tokens per second, with only the second 12, with both 37.

## Try it

You need two GTX 10 cards and CUDA 12.x (newer versions dropped these cards). The patches are made for llama.cpp **b13448**.

```sh
git clone --depth 1 --branch b13448 https://github.com/ggml-org/llama.cpp
cd llama.cpp
git apply /path/to/this/repo/patches/*.patch
cmake -B build -DCMAKE_BUILD_TYPE=Release -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES=61
cmake --build build -j --target llama-server llama-bench llama-perplexity
```

What works best here:

```sh
GGML_CUDA_GRAPHS_PASCAL=1 GGML_CUDA_Q6K_STAGED=1 \
build/bin/llama-server -m model.gguf -ngl 99 -sm tensor -ts 1,1
```

With an MTP helper file add `-md helper.gguf --spec-type draft-mtp --spec-draft-n-max 3 -ngld 99`.

For long texts, `-sm layer` was faster at reading (802 against 685 tokens per second at 8,192 tokens, measured before patches 2 and 3).

## Are the answers still right?

- **Number by number:** writing one token at a time, graphs and the new calculation give the same results as the same mode without them. The mean KL divergence is 0.000000 and the most likely next token is the same in 100 % of the cases, for Gemma 4 12B on one and two cards, and for 20 layers of Qwen4-35B-A3B on two cards.
- **The new calculation on its own:** identical to the last bit for every row tested.
- **Text:** three questions in four modes gave the same text with and without patches 2 and 3.
- **llama.cpp's own tests:** `test-backend-allreduce` 162 of 162. `test-llama-archs` with graphs on: 116 two-card cases run, 0 failed. Those tests do not cover patch 3.
- **Nine minutes of four chats at once** with patches 1 and 2: 348 chats, no errors.

Splitting a model over two cards adds up numbers in a different order than one card does, so one card and two cards can word an answer differently, and so can the MTP helper file. That is also true without the patches. By default llama.cpp also shortens big sums to 16 bits when it sends them between the cards. `GGML_CUDA_AR_BF16_THRESHOLD=0` turns that off, and the comparisons above were made that way.

## What this is not

- **Not tested on other hardware.** One PC, two 1080 Ti, Windows 11 with WSL2. Native Linux, Windows without WSL2 and other GTX 10 cards are open.
- **Not typical cards.** They are overclocked to about 2.0 GHz and very well cooled, so take the speeds as a best case. The comparison between one card and two should matter more than the totals.
- **Not long-tested.** In the nine-minute run the cards' memory use rose by 137 MB. Where that stops is not known.
- **Not a maintained fork.** These are patches against one version.

## More

- [docs/results.md](docs/results.md): all the numbers and the setup
- [docs/what-we-learned.md](docs/what-we-learned.md): what did not work, a crash in stock llama.cpp, and a card that got stuck
- [docs/sli-bridge.md](docs/sli-bridge.md): can the SLI bridge carry data?
- [tests/](tests): every script used for the numbers here

Corrections are welcome, above all from somebody who can read CUDA.

## License

MIT, like llama.cpp. See [LICENSE](LICENSE).
