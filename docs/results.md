# Results

All numbers are tokens per second, measured from 20 to 25 December 2026. Unless a section says otherwise, they are from one PC, under Windows with WSL2, with nothing else using the cards. [Native Linux](#native-linux) and the [rented cards](#rented-cards) have their own sections.

## Setup

| | |
| --- | --- |
| Cards | 2x EVGA GTX 1080 Ti (one SC, one SC2), each on PCIe 3.0 x16, with an SLI HB bridge fitted and SLI switched on in the driver |
| Clocks | graphics chips overclocked and locked at about 2.0 GHz. Under full load they hold about 1.95 GHz (HWiNFO, 21 December: 1,947 and 1,937 MHz on average over six minutes). The memory is set to 1400 MHz (stock is 1376), but for CUDA the driver uses a slower state. There it ran at 1276 MHz on 20 December, in every busy second HWiNFO recorded, and at 1300 MHz on 21 December, after a small step up. Without the overclock that state is 1251 MHz, so the memory was 2 and 4 % faster than stock. Everything after the first six models is at 1300 MHz |
| Power | about 300 W per card under full load (HWiNFO, 21 December, while reading a long text for six minutes: 285 and 286 W on average, below 330 W for 95 % of the time, 353 W in the highest second). One chat at a time takes less, see [power](#power) |
| Cooling | phase-change thermal pads and thermal putty, good airflow |
| Processor | Intel Xeon E5-2690 v4, 14 cores |
| Board | ASUS X99-A |
| Memory | 64 GB DDR4-2400 in eight 8 GB sticks (four channels), of which WSL2 may use 32 GB |
| System | Windows 11, WSL2 with Ubuntu 22.04, NVIDIA driver 582.78 |
| Running beside it | headless for most of the tests and as little as possible in the background, apart from an idle game server in WSL2 |
| Power usage | Yes ([how much](#power)) |
| Built with | CUDA 12.8, GCC 11.4, without [NCCL](#patch-2-alone-and-nccl) |
| llama.cpp | b13448 (3ea58b1) with the patches. Patch 6 came last: only Phi-4, Dark Champion, Groot, Qwen 3.5 9B and the [third](#third-round-what-was-left) and [fourth](#fourth-round-all-twelve-patches) round on native Linux have it. Patches 7 to 12 are from 24 December. Only the fourth round, [their own section](#what-patches-7-to-12-bring) and what is marked with them has them |
| Model | Gemma 4 12B, Q6_K (9.1 GiB), and its MTP helper file, unless it says otherwise |

"graphs" is patch 2, "Q6_K" is patch 3, and "all patches" means the ones that existed on that day. "Generic" is the way GTX 10 cards add up the two halves today, "internal" is patch 1.

## Three programs, sixteen models

All of this is under WSL2. [Native Linux](#native-linux) is further down. Six of the models are from the same evening, 512 tokens read and 128 written. llama.cpp and Unsloth: one clean run of 5 repetitions (3 for Qwen), in the mode that had written fastest for that model in the morning. Second.Wind: both cards on every layer, the lowest of four runs. For Qwen it is the lower of two, and a third one is left out: it gave 26.4, right after the 39.5 GiB had been dropped from memory. llama.cpp and Unsloth also got their better Qwen run. The other runs are below. GPT-OSS, Nemotron, Muse Glimmer, Devstral and Qwen 3.6 were added a day later, with 3 repetitions and the memory at 1300 instead of 1276 MHz. AREX-2 came another day later: the middle of six runs for both programs, in turns, at 1300 MHz. So did Phi-4, Dark Champion and Groot: the middle of two measurements for llama.cpp, and of twelve for Second.Wind. Qwen 3.5 9B followed on 24 December, with 3 repetitions. All ten have their own sections below. Writing speed in tokens per second, reading speed in brackets.

| model | GiB | mode of llama.cpp and Unsloth | llama.cpp | Unsloth | Second.Wind | against llama.cpp |
| --- | ---: | --- | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 3.2 | one card | 62.2 (1643) | 61.6 (1750) | **82.5** (2617) | x 1.3 |
| Gemma 4 12B Q4_K_M | 6.9 | one card | 29.9 (677) | 30.0 (678) | **43.0** (1011) | x 1.4 |
| Gemma 4 12B Q6_K | 9.1 | one card | 25.4 (621) | 25.3 (615) | **40.7** (960) | x 1.6 |
| Hermes 4 14B Q6_K | 11.3 | half the layers each | 21.0 (543) \* | 21.9 (545) | **44.3** (915) | x 2.1 |
| GPT-OSS 20B MXFP4 | 11.3 | half the layers each | 67.9 (1751) | not tested | **107.2** (2714) | x 1.6 |
| Relic-Y2K 20B Q4_K_M | 13.9 | half the layers each | 17.4 (472) \* | does not know it | **32.2** (796) | x 1.9 |
| Phi-4 14B Q8_0 | 14.5 | half the layers each | 19.6 (769) \* | not tested | **38.4** (1204) | x 2.0 |
| Muse Glimmer 1.5 30B Q4_K_M | 15.8 | half the layers each | 14.6 (325) \* | not tested | **31.8** (543) | x 2.2 |
| AREX-2 27B Q4_K_M | 16.0 | half the layers each | 14.1 (323) \* | not tested | **30.0** (553) | x 2.1 |
| Nemotron 3 Nano 30B Q4_0 † | 17.0 | half the layers each | 67.3 (1616) | not tested | **99.3** (2506) | x 1.5 |
| Qwen 3.5 9B BF16 | 17.1 | half the layers each | 21.8 (574) | not tested | **38.5** (962) | x 1.8 |
| Devstral Small 2 24B Q6_K | 18.0 | half the layers each | 13.7 (345) \* | not tested | **27.2** (615) | x 2.0 |
| Dark Champion 8X3B Q8_0 | 18.6 | half the layers each | 45.5 (1707) | not tested | **82.0** (2620) | x 1.8 |
| Groot 19B-A3B Q8_0 | 18.8 | half the layers each | 23.9 (1817) | not tested | **57.3** (2621) | x 2.4 |
| Qwen 3.6 35B-A3B Q4_K_S | 19.0 | half the layers each | 38.7 (1469) | not tested | **54.7** (2165) | x 1.4 |
| Qwen 4 35B-A3B Q4_K_S | 39.5 | half the layers each | 16.5 (212) | 20.4 (228) | **36.3** (225) | x 2.2 |

\* with a workaround, see below.

† with the open pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220) by MrNicolass and cwozny, see [below](#a-model-with-mamba-2-layers).

### Both systems side by side

Writing, in tokens per second, with Second.Wind against llama.cpp in brackets. The front page has a chart for each system.

| model | GiB | WSL2, llama.cpp | WSL2, Second.Wind | Linux, llama.cpp | Linux, Second.Wind |
| --- | ---: | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B, Q6_K | 3.2 | 62.2 | **93.0** (x 1.5) | 83.9 | **117.4** (x 1.4) |
| Gemma 4 12B, Q4_K_M | 6.9 | 29.9 | **54.3** (x 1.8) | 40.3 | **57.5** (x 1.4) |
| Gemma 4 12B, Q6_K | 9.1 | 25.4 | **48.9** (x 1.9) | 35.8 | **52.4** (x 1.5) |
| Hermes 4 14B, Q6_K | 11.3 | 21.0 \* | **48.9** (x 2.3) | 36.9 | **50.0** (x 1.4) |
| GPT-OSS 20B, MXFP4 | 11.3 | 67.9 | **107.2** (x 1.6) | 113.2 | **141.3** (x 1.2) |
| Relic-Y2K 20B, Q4_K_M | 13.9 | 17.4 \* | **32.2** (x 1.9) | 30.2 | **34.3** (x 1.1) |
| Phi-4 14B, Q8_0 | 14.5 | 19.6 \* | **38.4** (x 2.0) | 33.1 | **38.4** (x 1.2) |
| Muse Glimmer 1.5 30B, Q4_K_M | 15.8 | 14.6 \* | **31.8** (x 2.2) | 25.0 | **31.8** (x 1.3) |
| AREX-2 27B, Q4_K_M | 16.0 | 14.1 \* | **30.0** (x 2.1) | 24.1 | **30.6** (x 1.3) |
| Inkling 2 Mini 26B, Q4_K_M ¶ | 16.3 | 20.6 | **36.7** (x 1.8) | 43.4 | **47.4** (x 1.1) |
| Nemotron 3 Nano 30B, Q4_0 † | 17.0 | 67.3 | **99.3** (x 1.5) | 104.6 | **140.7** (x 1.3) |
| Qwen 3.5 9B, BF16 | 17.1 | 21.8 | **38.5** (x 1.8) | 37.2 | **40.0** (x 1.1) |
| Devstral Small 2 24B, Q6_K | 18.0 | 13.7 \* | **33.5** (x 2.4) | 22.6 | **29.4** (x 1.3) |
| Dark Champion 8X3B, Q8_0 | 18.6 | 45.5 | **82.0** (x 1.8) | 71.9 | **83.3** (x 1.2) |
| Groot 19B-A3B, Q8_0 | 18.8 | 23.9 | **57.3** (x 2.4) | 68.2 | **88.0** (x 1.3) |
| Qwen 3.6 35B-A3B, Q4_K_S | 19.0 | 38.7 | **54.7** (x 1.4) | 80.8 | **91.5** (x 1.1) |
| Qwen 4 35B-A3B, Q4_K_S | 39.5 | 16.5 | **36.3** (x 2.2) | 63.6 | **67.5** (x 1.1) |

\* and † as above. ¶ Inkling has the pull request [#33058](https://github.com/ggml-org/llama.cpp/pull/33058) in both numbers, and llama.cpp b13735.

**Native Linux:** the [fifth round](#fifth-round-fourteen-models-in-one-night), with llama.cpp b13735 and our first thirteen patches on b13448. Groot and Qwen 4 are from the third round, both on b13448. llama.cpp shares every layer, except for Groot, Inkling, Qwen 3.6 and Qwen 4 (half the layers each). The two numbers of Qwen 4 are within the spread of the runs.

**WSL2:** llama.cpp b13448. Devstral has all fourteen patches. Qwen 3.5 4B, both Gemma 4 and Hermes have twelve, Qwen 3.5 9B has six and [gains nothing from the others](#a-9b-model-at-full-size). The others gain 1 % or nothing from patches 7 to 12, and Groot was not tested with them.

### The files

The exact files behind these numbers, all from Hugging Face.

| model | file | SHA-256 |
| --- | --- | --- |
| Qwen 3.5 4B Q6_K | [Q3.5-4B-OpusGLM-MAX-0731-ablated.Q6_K.gguf](https://huggingface.co/prithivMLmods/Q3.5-4B-OpusGLM-MAX-0731-ablated-GGUF/blob/main/Q3.5-4B-OpusGLM-MAX-0731-ablated.Q6_K.gguf) | `b733827042052142d46c24b2086d0b6feb22e936e7e76690969c706b88d57b0d` |
| Gemma 4 12B Q6_K | [gemma-4-12b-it-Q6_K.gguf](https://huggingface.co/unsloth/gemma-4-12b-it-GGUF/blob/main/gemma-4-12b-it-Q6_K.gguf) | `6f394336500bb5409bd68c31aa9d75097b5e6104f6cf30c82a09a7b64df41faf` |
| Gemma 4 12B Q6_K, community version | [gemma-4-12b-heretic-Q6_K.gguf](https://huggingface.co/culturerevolt/gemma-4-12b-heretic-abliterated-GGUF/blob/main/gemma-4-12b-heretic-Q6_K.gguf) | `ea50ec1e6065576314a09f4f2051e07d5bf61d8d6cce11c09249c155217aeeab` |
| Hermes 4 14B Q6_K | [NousResearch_Hermes-4-14B-Q6_K.gguf](https://huggingface.co/bartowski/NousResearch_Hermes-4-14B-GGUF/blob/main/NousResearch_Hermes-4-14B-Q6_K.gguf) | `f7156c9ad8e9a0a4e01792714edb81424882507f7929a4d00f25689ccdb29552` |
| GPT-OSS 20B MXFP4 | [gpt-oss-20b-MXFP4.gguf](https://huggingface.co/ggml-org/gpt-oss-20b-GGUF/blob/main/gpt-oss-20b-MXFP4.gguf) | `27cd6c432c7672cb812a92f611cf3ba7bbc35928262bb1e1253ff4ee6ae35901` |
| Relic-Y2K 20B Q4_K_M | [Relic-Y2K-20B-Chat-Q4_K_M.gguf](https://huggingface.co/ngxson/Relic-Y2K-20B-Chat-GGUF/blob/main/Relic-Y2K-20B-Chat-Q4_K_M.gguf) | `a8b366a1f014df4e347ce9c474f487e2c08f6443f2986b0e2b41707a0326aca7` |
| Phi-4 14B Q8_0 | [p-e-w_phi-4-heretic-Q8_0.gguf](https://huggingface.co/bartowski/p-e-w_phi-4-heretic-GGUF/blob/main/p-e-w_phi-4-heretic-Q8_0.gguf) | `7a64bafd6fc1cda5022b0eaba50d77805f89745291bd073d82bd67a87506070f` |
| Muse Glimmer 1.5 30B Q4_K_M | [Muse-Glimmer-1.5-30B-Uncensored-Q4_K_M.gguf](https://huggingface.co/AtomicChat/Muse-Glimmer-1.5-30B-Uncensored-GGUF/blob/main/Muse-Glimmer-1.5-30B-Uncensored-Q4_K_M.gguf) | `8550cacbb313e343263de526873a3b2300da712b92e7600be4e3b1301c7381a3` |
| AREX-2 27B Q4_K_M | [BAAI_AREX-2-Q4_K_M.gguf](https://huggingface.co/bartowski/BAAI_AREX-2-GGUF/blob/main/BAAI_AREX-2-Q4_K_M.gguf) | `45453eed75a1c32b0ee203c1864ed388b46868305fb523d88f4484faa0837b4a` |
| Nemotron 3 Nano 30B Q4_0 | [Nemotron-3-Nano-30B-A3B-Q4_0.gguf](https://huggingface.co/unsloth/Nemotron-3-Nano-30B-A3B-GGUF/blob/main/Nemotron-3-Nano-30B-A3B-Q4_0.gguf) | `32385f5c469d3a362758f942726d484362214345a9788f6b402d35c5eccb9da3` |
| Qwen 3.5 9B BF16 | [Qwen3.5-9B-The-Defiant-Fable-Uncnr-Heretic-plusIQ-NEO-MAX-MTP-bf16.gguf](https://huggingface.co/DavidAU/Qwen3.5-9B-The-Defiant-Fable-Uncensored-Heretic-NEO-IMATRIX-MAX-MTP-GGUF/blob/main/Qwen3.5-9B-The-Defiant-Fable-Uncnr-Heretic-plusIQ-NEO-MAX-MTP-bf16.gguf) | `6a772118b107772fb83d111fec59e54b139c993fe6dc4906288a3bb81178705d` |
| Devstral Small 2 24B Q6_K | [mistralai_Devstral-Small-2-24B-Instruct-2512-Q6_K.gguf](https://huggingface.co/bartowski/mistralai_Devstral-Small-2-24B-Instruct-2512-GGUF/blob/main/mistralai_Devstral-Small-2-24B-Instruct-2512-Q6_K.gguf) | `a3e7b51f00baac8d9a840d1ae2277dab3c0aa7e91087548c40cfb1ccc18a923d` |
| Dark Champion 8X3B Q8_0 | [L3.2-8X3B-GATED-MOE-RSN-Dark-Champion-Inst-18.4B-uncen-ablit_D_AU-Q8_0.gguf](https://huggingface.co/DavidAU/Llama-3.2-8X3B-GATED-MOE-Reasoning-Dark-Champion-Instruct-uncensored-abliterated-18.4B-GGUF/blob/main/L3.2-8X3B-GATED-MOE-RSN-Dark-Champion-Inst-18.4B-uncen-ablit_D_AU-Q8_0.gguf) | `ab9c459837e79e92733bc6ae4e88e0a033e93667a42156b4eac16dd3935e6913` |
| Groot 19B-A3B Q8_0 | [GrootTeam_Groot-19B-A3B-261023-Q8_0.gguf](https://huggingface.co/bartowski/GrootTeam_Groot-19B-A3B-261023-GGUF/blob/main/GrootTeam_Groot-19B-A3B-261023-Q8_0.gguf) | `7e414a5e4dbb5aa3074a69b36104b2c8cdc188432527956a6ed9c916906a1882` |
| Qwen 3.6 35B-A3B Q4_K_S | [Qwen3.6-35B-A3B-uncensored-heretic-Native-MTP-Preserved-Q4_K_S.gguf](https://huggingface.co/llmfan46/Qwen3.6-35B-A3B-uncensored-heretic-Native-MTP-Preserved-GGUF/blob/main/Qwen3.6-35B-A3B-uncensored-heretic-Native-MTP-Preserved-Q4_K_S.gguf) | `44ee825ebc26640e81a751ea9333701dc21166eb4e96e2e0dc59ffff93860182` |
| Gemma 4 12B Q4_K_M | converted from the Q6_K above with `llama-quantize` | `ba6bd73d926f6c5fef7b86bb54e1461d1aa1bdf97eaced6573f3cc20c03119a7` (our file) |
| Qwen 4 35B-A3B Q4_K_S | converted from [UD-Q6_K_XL, two parts](https://huggingface.co/huihui-ai/Huihui-Qwen4-35B-A3B-abliterated-GGUF/tree/main/unsloth/UD-Q6_K_XL) with `llama-quantize` | `4b6db01c89718638e0f15c9d29041f61df25b072405acd23d560cd092f6b2eef`, `537fac733dd303202d4d13e517fd27eb0726b4e6452a45ae6540fa5db067ba0e` (the two parts) |
| Inkling 2 Mini 26B Q4_K_M | [Inkling-2-Mini-26B-The-DECKARD-(...).i1-Q4_K_M.gguf](https://huggingface.co/mradermacher/Inkling-2-Mini-26B-The-DECKARD-Heretic-Uncensored-Turbo-Brilliance-V2.0-50X-i1-GGUF/blob/main/Inkling-2-Mini-26B-The-DECKARD-Heretic-Uncensored-Turbo-Brilliance-V2.0-50X.i1-Q4_K_M.gguf) | `24ac946ed28ca5857854d4f7f9ced240d54b0437c979f5e1b1af5b6214b5c801` |

**There are two files of Gemma 4 12B in Q6_K.** The first one is Unsloth's original. It was used for the older numbers under WSL2 and on the rented cards. On native Linux on our own PC, and under WSL2 since 23 December, we used the community version, and this page did not say so until 24 December. Both have the same format and almost the same size, so the speed should be the same. We did not compare them side by side.

Both Qwen 3.5, Phi-4, Muse Glimmer, Dark Champion, Qwen 3.6, Qwen 4 and Inkling are community versions with the refusals removed. For the speed that should make no difference, but we did not test the original versions.

Only on the [rented cards](#rented-cards):

| model | file | SHA-256 |
| --- | --- | --- |
| Gemma 4 12B Q4_K_M, ready-made | [gemma-4-12b-it-Q4_K_M.gguf](https://huggingface.co/unsloth/gemma-4-12b-it-GGUF/blob/main/gemma-4-12b-it-Q4_K_M.gguf) | `0a270ec9fe6b34f4a0d33992b6135117b484ebc4766ab76b51d4ae8c457e4c42` |
| Qwen 3.6 35B-A3B UD-Q6_K | [Qwen3.6-35B-A3B-UD-Q6_K.gguf](https://huggingface.co/unsloth/Qwen3.6-35B-A3B-GGUF/blob/main/Qwen3.6-35B-A3B-UD-Q6_K.gguf) | `4fe53b148b46f9b88830e2a3055c5b15c3a4d1e3ddc9a1384a108d8b9d59f043` |
| Qwen 3.5 4B BF16 | [Q3.5-4B-OpusGLM-MAX-0731-ablated.BF16.gguf](https://huggingface.co/prithivMLmods/Q3.5-4B-OpusGLM-MAX-0731-ablated-GGUF/blob/main/Q3.5-4B-OpusGLM-MAX-0731-ablated.BF16.gguf) | `bb0a8d9e42837a33f91dc139e09b3f1e9426d33a01a965cc38d276c9ba2735b0` |
| Gemma 4 12B BF16 | [gemma-4-12b-it-BF16.gguf](https://huggingface.co/unsloth/gemma-4-12b-it-GGUF/blob/main/gemma-4-12b-it-BF16.gguf) | `5a5eefea73350705c6753105b725a51301d653e8d6646173db29a7e8da8e6efd` |

### What patch 5 brings

Both cards on every layer. The versions took turns, three rounds of 3 repetitions each. Qwen had fewer runs, because the file takes minutes to load.

| model | patches 1 to 4 | all patches | gain, by the middle runs | Unsloth's engine with the patches |
| --- | --- | --- | ---: | --- |
| Qwen 3.5 4B Q6_K | 67.2 (69.5, 66.5, 65.7) | 82.8 (82.5, 83.0, 82.9) | +25 % | 79.3 (88.8, 61.5, 87.5) |
| Gemma 4 12B Q4_K_M | 44.3 (42.7, 44.8, 45.5) | 46.0 (43.0, 47.7, 47.2) | +5 % | 47.2 (46.4, 48.2, 46.9) |
| Gemma 4 12B Q6_K | 41.2 (40.9, 41.2, 41.4) | 41.8 (42.3, 40.7, 42.3) | +3 % | 42.2 (41.9, 42.4, 42.3) |
| Hermes 4 14B Q6_K | 43.3 (42.2, 43.7, 44.0) | 44.6 (44.7, 44.3, 44.7) | +2 % | 44.3 (43.7, 44.6, 44.5) |
| Relic-Y2K 20B Q4_K_M | 32.0 (32.0, 32.0, 32.0) | 32.5 (32.5, 32.5, 32.6) | +2 % | does not know this model |
| Qwen 4 35B-A3B Q4_K_S | 36.9 (36.9) | 36.7 (37.1, 36.3) | -1 % | not measured again (35.2 in the morning) |

- **The small model gains by far the most.** Probably because its calculations are so short that everything around them counts more.
- **Qwen 4 gains nothing.** Relic and Gemma Q6_K gain so little that it could partly be chance.
- One run was disturbed by something, the 61.5. It is left in. The gains are from the middle run of each three and not from the average, so that a single bad run does not count.
- A clean run afterwards, 5 repetitions with all patches: 82.5, 48.1, 42.2, 44.4 and 32.2 for the first five models, in the same order.
- Reading speed does not change. One card does not change either, because llama.cpp has its own way there.
- `GGML_CUDA_SRC1_REUSE=0` turns patch 5 off.

## Every mode, before patch 5

`tests/compare.sh`, 512 tokens read and 128 written, 5 repetitions (3 for Qwen). Writing speed in tokens per second, reading speed in brackets. **Bold** is the fastest way to write for each model.

| model | GiB | one card, stock | one card, patched | half the layers each, stock | both on every layer, stock | both on every layer, patches 1 to 4 | gain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 3.2 | 62.2 (1660) | **74.9** (1611) | 47.8 (1617) | 10.1 (1656) | 56.4 (2612) | x 1.2 |
| Gemma 4 12B Q4_K_M | 6.9 | 29.4 (675) | 36.5 (672) | 27.4 (633) | 7.5 (640) | **44.9** (1017) | x 1.5 |
| Gemma 4 12B Q6_K | 9.1 | 23.6 (616) | 30.6 (613) | 23.5 (617) | 7.5 (615) | **40.5** (955) | x 1.7 |
| Hermes 4 14B Q6_K | 11.3 | does not fit | does not fit | 21.0 \* (544) | 9.7 (599) | **43.0** (908) | x 2.0 |
| Relic-Y2K 20B Q4_K_M | 13.9 | does not fit | does not fit | 17.3 \* (474) | 7.3 (502) | **30.6** (660) | x 1.8 |
| Qwen 4 35B-A3B Q4_K_S | 39.5 | 5.9 (56) | 7.1 (56) | 14.9 (201) | 5.0 (205) | **35.6** (220) | x 2.4 |

This is from the morning of the same day. "Gain" compares the fastest patched way with the fastest stock way, whichever that is.

- **Without patch 5 a small model does not need the second card.** The 4B model wrote fastest on one card with patch 3.
- **The bigger the model, the more sharing helps,** because stock llama.cpp can only let the two cards take turns.
- **\* Stock llama.cpp b13448 crashes here** with `too many resources requested for launch`. This happens on GTX 10 cards with models wider than 4,096 numbers. It was already reported by others ([#34949](https://github.com/ggml-org/llama.cpp/issues/34949), [#35175](https://github.com/ggml-org/llama.cpp/issues/35175)). One proposed fix, [#34667](https://github.com/ggml-org/llama.cpp/pull/34667), was merged on 20 December 2026, after b13448, and another one, [#35224](https://github.com/ggml-org/llama.cpp/pull/35224), is still open. We have not tested them. We measured it with `GGML_CUDA_DISABLE_FUSION=1`, which avoids the crash. That costs a little: Gemma Q6_K went from 23.3 to 21.8 with it.
- **Qwen 4 is different.** 20.3 GiB of it is a lookup table that stays off the cards. It was read from the SSD when needed (`--load-mode mmap --lazy-mode on -ot per_layer_token_embd=CPU`, as Unsloth recommends), through the Windows drive that WSL2 sees. That is probably why it reads so slowly. On one card, llama.cpp moved most of the model to the processor.
- The Qwen file was converted from a 6-bit version, only to compare speeds.
- **How steady the numbers are:** most repeat within a few percent. Sharing every layer varies more, because two cards that wait for each other notice every interruption. Where the same test was run more than once that night, the first pass and the later runs were mostly a little faster, for stock llama.cpp too. The table keeps the clean run.

## A model with Mamba-2 layers

Nemotron 3 Nano 30B-A3B Q4_0, 17.0 GiB, measured on 21 December 2026. It is not a plain transformer: 23 of its 52 layers are Mamba-2, 23 have experts and 6 have attention. A Mamba-2 layer carries a running state from token to token, so a small mistake could grow with every word.

**The splitting is not our work.** llama.cpp b13448 refuses this model with `-sm tensor`. The open pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220) by MrNicolass and cwozny teaches it to share the Mamba-2 layers and the experts between cards. It answers kossakmarcin's request [#30798](https://github.com/ggml-org/llama.cpp/issues/30798). The question here was whether our patches for GTX 10 cards work on top of it.

**To use it with our patches,** apply our 13 first, and then the pull request without its test files: `git apply --exclude='tests/*' 32220.diff`. Its test files don't fit b13448. A newer version of the pull request may not fit at all.

**CUDA graphs with Mamba layers on a GTX 10 card are not new either.** ArtyomITA ran them in August 2026 on one GTX 1080 with Granite 4.0 tiny, where 36 of 40 layers are Mamba: 38.5 % faster, with the same perplexity ([#27721](https://github.com/ggml-org/llama.cpp/pull/27721)). What we add is two cards that share every layer.

Three steps, all with the same file, all layers on the cards, KV cache in f16 and flash attention on. 128 tokens written, 512 and 2,048 read, 3 repetitions, everything twice in mirrored order. The better run for the first two, the lower one for the third:

| | writing | reading 512 | reading 2,048 |
| --- | ---: | ---: | ---: |
| 1. llama.cpp b13448, half the layers each (`-sm layer`) | 67.3 (67.2, 67.6, 67.1) | 1616 | **2440** |
| 2. the pull request alone, both on every layer (`-sm tensor`) | 14.0 (14.1, 14.6, 13.2) | 1704 | 1624 |
| 3. the pull request and Second Wind, both on every layer | **100.5** (97.8, 99.9, 103.8) | **2505** | 2305 |
| 3 again, with the sums sent in full | 97.9 (94.5, 97.7, 101.6) | 2282 | 2121 |

- **Step 2 says little about the pull request itself.** Its authors measured it on V100 cards with NVLink and NVIDIA's NCCL library, where it was faster than half the layers each. Ours are two GTX 1080 Ti on PCIe 3.0 x16, without NVLink, without NCCL and under WSL2, where llama.cpp falls back to its slow way of adding up.
- **For long texts, half the layers each still reads a little faster,** 2,440 against 2,305 tokens per second at 2,048 tokens.
- **The first table on this page says 99.3,** the lowest of three runs. The third one is in the next table.

What each patch adds on top of the pull request, 512 tokens read and 128 written:

| patches | writing | reading |
| --- | ---: | ---: |
| none | 12.8 | 1712 |
| only 1, faster adding up | 25.0 | 2478 |
| only 2, CUDA graphs | 27.3 | 1643 |
| 1 and 2 | **100.0** | 2509 |
| 1, 2 and 5 | 99.3 | 2506 |

Patch 5 brings nothing here. Patch 3 was switched off: it only knows Q4_K and Q6_K, and this file has neither. Patch 6 came later, knows Q4_0 and [adds about 2 %](#what-patch-6-brings). We took Q4_0 because the usual Q4_K_M has 24.6 GB, which does not fit on two cards with 11 GiB each.

**Are the answers still right?** One text of 4,096 tokens, fed one token at a time, about 2,000 of them scored:

| | mean KLD | maximum KLD | same top token |
| --- | ---: | ---: | ---: |
| step 1 against itself, read in one go | 0.0059 | 0.88 | 96.6 % |
| step 2 against step 1 | 0.0052 | 0.86 | 96.8 % |
| step 3 against step 1 | 0.0060 | 0.22 | 96.8 % |
| step 3 against step 2 | 0.0062 | 0.26 | 97.0 % |
| **step 3 against step 2, with the sums sent in full** | **0.000000** | **0.000057** | **100 %** |

- **Our patches change nothing.** What is left between steps 2 and 3 comes from llama.cpp's own habit of shortening the sums to 16 bits on its fast path. `GGML_CUDA_AR_BF16_THRESHOLD=0` turns that off and costs a few percent.
- **Patches 2 and 5, one at a time and together,** over 2,048 tokens: 0.000000, maximum 0.000050 and 100 %, exactly like running the same thing twice. No NaN anywhere.
- **Three real questions** gave the same text letter for letter with the sums sent in full, at 90 to 97 tokens per second instead of 13 to 14. With the default two of the three were worded differently, and still right.
- llama.cpp's own `test-llama-archs` passes for `nemotron_h` and `nemotron_h_moe` on both cards, with and without our patches.

<details>
<summary><b>The exact setup</b></summary>

<br>

- llama.cpp b13448 (3ea58b1), and the pull request as it was on 21 December 2026 (c64c265). Steps 1 and 2 were built without any of our code.
- Windows 11 (build 26100), driver 582.78, WSL2 with Ubuntu 22.04. SLI was switched on in the driver.
- About 2.0 GHz on the graphics chips and 1,300 MHz memory while busy, at most 53 C on the second card. Read with HWiNFO, because nvidia-smi shows one card twice while SLI is on.
- Not tested: longer chats than 8,192 tokens, several chats at once, other formats of this model. [Native Linux](#second-round-four-models) came a day later.

</details>

## A model that loops

Inkling 2 Mini 26B Q4_K_M, 16.3 GiB, DavidAU's version "The DECKARD", measured on 28 December 2026 under WSL2. It has 24 layers and runs 12 of them three times, so every word takes 48 passes and about 6,000 small jobs on the cards. While they wait for the next job they do nothing: without CUDA graphs the cards were about 30 % busy.

**Two other people made it possible.** NoahOksuz's open pull request [#33058](https://github.com/ggml-org/llama.cpp/pull/33058) makes this kind of model faster over two cards. dfriehs' [#32751](https://github.com/ggml-org/llama.cpp/pull/32751) lets both cards work on every layer. We had to adapt both a little to put them together with our patches.

This is llama.cpp b13735, a newer version than everywhere else on this page, with our patches moved to it. Those are not in the repo yet. 512 tokens read, 128 written, `-fa on -ub 512`. The third and fourth rows are the average of two runs:

| | writing | reading |
| --- | ---: | ---: |
| llama.cpp, split over both cards by hand (`-ts 12/36`) | 4.0 | 440 |
| llama.cpp, one card, experts of 11 layers on the processor | 12.6 | 361 |
| with #33058, half the layers each | 20.6 | 840 |
| with #33058 and Second Wind, half the layers each | **36.7** | **850** |
| with both pull requests and Second Wind, both cards on every layer | 36.2 | 886 |

- **Our part is patch 2, the CUDA graphs.** With only that one switched off, it writes 19.6 instead of 36.7. It saves 20 milliseconds per word, after 100 tokens as well as after 3,800. That is the time for starting all those small jobs.
- **Sharing every layer brings nothing more here.** That helps when a model waits for the memory, and this one waits for its next job.
- **Leave patch 11 off** (no `GGML_CUDA_Q6K_PLANES`). It makes this model no faster, and without it the answers stay closer to plain llama.cpp: KLD 0.000000 and the same most likely token in 100 % of 511. With it, 0.0043 and 97.2 %. Plain llama.cpp with its joining of small steps switched off gives 0.0029 and 98.2 %.
- **Longer texts now get the same scores too.** With the patch 8 of 28 December, ours and plain llama.cpp matched in every digit at all six lengths we tried, from 193 to 8,289 tokens, reading in portions of 128 and of 512. With the first patch 8 they differed from 193 on.
- **llama.cpp's own split did not start,** one card ran out of memory. So we set it by hand.
- **Not tested:** other cards.

**On native Linux** (1 January 2027, two runs each) the gain is much smaller, because starting a job costs far less there:

| | writing | reading |
| --- | ---: | ---: |
| llama.cpp, split over both cards by hand (`-ts 12/36`) | 31.0 | 512 |
| with #33058, half the layers each | 43.4 | 845 |
| with #33058 and Second Wind, half the layers each | 43.4 | 845 |
| with both pull requests and Second Wind, both cards on every layer | **47.4** | **887** |

With half the layers each, our patches add nothing there. With both cards on every layer it is 9 % more. Answers: 0.000000 and the same most likely token in 100 % with half the layers each, 0.0030 and 97.5 % on every layer, where plain llama.cpp against itself gives 0.0029 and 98.2 %.

## GPT-OSS 20B

GPT-OSS 20B in its own format, MXFP4, 11.3 GiB, measured on 21 December 2026 under WSL2, with the memory at 1300 MHz. It just misses one card. No pull request is needed. 512 tokens read and 128 written, 3 repetitions.

| | writing | reading |
| --- | ---: | ---: |
| half the layers each, stock | 67.9 (67.8, 67.9, 68.2) | 1751 |
| both on every layer, stock | 14.8 (14.8, 15.8, 13.9) | 1843 |
| both on every layer, patches 1, 2 and 5 | **107.2** (105.5, 108.5, 107.7) | 2714 |

- **The patches gave 107.2, 107.6, 110.1 and 111.5** in four runs, the table has the lowest. A fifth one is left out: 95.6, with a big download running, which also pushed a run of stock down to 58.5.
- **With both cards on every layer, patches 1 and 2 need each other here too:** 14.3 without them, 23.6 with only the first, 27.9 with only the second, 106.6 with both. Patch 5 adds next to nothing, and patch 3 does not know this format. [Patch 6](#what-patch-6-brings) does.
- **This model wobbles a lot by itself.** Stock llama.cpp against itself, read in one go instead of token by token: mean KLD 0.045 and the same top token in 91.4 % (one text of 2,048 tokens).
- **The patches add nothing to that.** With the sums sent in full, both cards on every layer give exactly the same numbers with and without them, down to the last digit: mean 0.036623, maximum 5.023767, same top token 93.060 %, against half the layers each.

## A model that fills both cards

Devstral Small 2 24B Q6_K, 18.0 GiB, measured on 21 December 2026 under WSL2. It does not fit on one card. The setup is the one above, but the memory ran at 1300 MHz during CUDA work instead of 1276, so these numbers are up to 2 % higher than they would be in the other tables. 512 tokens read and 128 written, 3 repetitions.

| | writing | reading |
| --- | ---: | ---: |
| half the layers each, stock \* | 13.7 (13.8, 13.8, 13.5) | 345 |
| both on every layer, stock | 10.6 (10.4, 10.9, 10.4) | 465 |
| both on every layer, all patches | **27.2** (27.2, 27.2, 27.2) | **615** |

\* with the same workaround as in the other tables.

With the patches the answers stay the same: mean KLD 0.000000, maximum 0.000044, same top token in 100 % (two cards, one token at a time, 2 chunks).

How long a chat fits next to it, with 0.7 GB per card in use by Windows. Each chat was filled almost completely, with a fact near the start that the model had to find:

| chat | card memory in use | writing, short chat | writing, full chat | found the fact |
| --- | ---: | ---: | ---: | --- |
| 8,192 tokens | 10,729 MiB | 26.9 | 24.3 | yes |
| 12,288 tokens | 10,863 MiB | 26.4 | 23.6 | yes |
| 16,384 tokens, `-ctk q8_0 -ctv q8_0` | 10,750 MiB | 24.6 | 20.8 | yes |
| 24,576 tokens, `-ctk q8_0 -ctv q8_0` | 10,876 MiB | 24.6 | 19.7 | yes |

## A 30B model and very long chats

Muse Glimmer 1.5 30B Q4_K_M, 15.8 GiB, measured on 21 December 2026 under WSL2, with the memory at 1300 MHz and one side panel of the case off. It does not fit on one card. 512 tokens read and 128 written, 3 repetitions.

| | writing | reading |
| --- | ---: | ---: |
| half the layers each, stock \* | 14.6 (14.6, 14.6, 14.5) | 325 |
| both on every layer, stock | 8.6 (8.6, 8.3, 8.9) | 359 |
| both on every layer, all patches | **31.8** (31.5, 31.8, 32.1) | **543** |

\* with the same workaround as in the other tables.

Long chats with all patches, one run each, nothing compressed. Again with a fact near the start that the model had to find:

| chat | card memory in use | writing, short chat | tokens in the long chat | reading them | writing, long chat | found the fact |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| 32,768 tokens | 9,219 MiB | 31.4 | 29,532 | 451 | 28.9 | yes |
| 65,536 tokens | 9,448 MiB | 30.1 | 60,364 | 397 | 26.9 | yes |
| 131,072 tokens | 9,893 MiB | 28.8 | 122,044 | 328 | 25.6 | yes |

- **Reading takes its time.** The longest text took about six minutes before the first word came.
- **Two runs are left out,** one with 65,536 and one with 131,072 tokens. Something on this PC slowed them down in the middle. The table has the repeats after a restart.
- **The patches change nothing in the answers:** both cards on every layer, without and with patches 2, 3 and 5, gives a mean KLD of 0.000000, a maximum of 0.000049 and the same top token in 100 % (one token at a time, 2 chunks).
- **Using two cards on every layer changes a little, with or without the patches.** Against half the layers each, over 3 chunks: 0.0006 with the patches and 0.0006 with stock llama.cpp, both read in one go. Stock llama.cpp with half the layers each, against itself with another batch size: 0.0005.

## A 35B model with experts

Qwen 3.6 35B-A3B Q4_K_S, 19.0 GiB, measured on 21 December 2026 under WSL2, with the memory at 1300 MHz and one side panel off. It does not fit on one card. 512 tokens read and 128 written, 3 repetitions.

| | writing | reading |
| --- | ---: | ---: |
| half the layers each, stock | 38.7 (39.7, 37.2, 39.2) | 1469 |
| both on every layer, stock | 8.5 (8.3, 8.6, 8.7) | 1403 |
| both on every layer, all patches | **54.7** (59.1, 50.5, 54.6) | 2165 |

This model varies more than the others, so it was measured five times. The patches gave 54.7, 57.6, 62.0, 60.4, 61.3, stock with half the layers each 38.2, 38.5, 38.5, 38.7, 36.0. The table has the lowest of ours and the best of stock. A run right after the 19 GiB had been copied is left out: 49.0 against 37.9.

The same model with a real request, which is **not the same test as in the other tables:** one chat in `llama-server`, about 5,400 tokens to read and 256 to write, temperature 0, nothing cached, a chat size of 8,192 tokens. Timed with a stopwatch from outside. The middle one of 5 runs, with all five in brackets.

| | writing | first word after |
| --- | ---: | ---: |
| half the layers each, stock | 40.5 (35.5, 29.7, 40.8, 40.5, 40.7) | **2.89 s** (2.89, 2.90, 2.94, 2.89, 2.89) |
| both on every layer, all patches | **66.3** (66.8, 66.3, 60.1, 62.7, 66.7) | 3.30 s (3.30, 3.30, 3.28, 3.42, 3.34) |
| the same, with the MTP helper that is in the file | 40.3 (41.2, 40.3, 40.6, 39.9, 40.0) | 4.03 s (4.12, 4.03, 4.00, 4.03, 4.03) |

- **It is fast because only a part of it works on each word.** That is also why it writes faster than the much smaller Gemma.
- **The helper makes it slower here.** Leave it off for this model.
- **With 5,400 tokens stock llama.cpp read faster,** so its first word came 0.4 seconds earlier. With 512 tokens it is the other way round.
- **It fills the cards:** 10,693 of 11,264 MiB on each at this chat size. Longer chats are not tested.
- Stock llama.cpp needed no workaround for this model.
- **The patches change nothing in the answers:** both cards on every layer, without and with patches 2, 3 and 5, gives a mean KLD of 0.000000, a maximum of 0.000061 and the same top token in 100 % (one token at a time, 2 chunks).
- **The model itself is sensitive.** Stock llama.cpp against itself with another batch size gives 0.0028, and the patches against stock with half the layers each give 0.0028 to 0.0033 (4 chunks). So the texts in the three rows were worded differently.

## A 27B model with linear attention

AREX-2 27B Q4_K_M, 16.0 GiB, by the Beijing Academy of Artificial Intelligence ([paper](https://arxiv.org/abs/2609.38288)). 48 of its 64 layers use linear attention, which carries a running state from token to token. Measured on 22 December 2026 under WSL2, with the memory at 1300 MHz. It does not fit on one card. 512 tokens read and 128 written, six runs each, in turns. The middle run, with the lowest and highest in brackets:

| | writing | reading |
| --- | ---: | ---: |
| half the layers each, stock \* | 14.1 (14.0 to 14.2) | 323 |
| half the layers each, patch 2 alone \* | 15.6 (15.6 to 15.7) | 324 |
| both on every layer, stock | 5.9 (5.6 to 6.4) | 358 |
| both on every layer, NCCL and patch 2 | 25.9 (22.9 to 26.6) | 566 |
| both on every layer, patches 1 and 2 | 26.7 (26.2 to 27.0) | 553 |
| both on every layer, all patches | **30.0** (28.8 to 30.8) | 553 |

\* with the same workaround as in the other tables.

- **This one needs both cards on every layer.** Patch 2 alone brings 11 %, all of them together x 2.1.
- **The patches change nothing in the answers:** mean KLD 0.000001 at most and the same top token in 100 %, against the same mode without them (1,024 tokens here, 2,048 on native Linux).
- We measured only the speed. What the paper says about how well it answers we have not tried to repeat.

## A 9B model at full size

Qwen 3.5 9B in BF16, 17.1 GiB, a community version by DavidAU, measured on 24 December 2026. Nothing in it is compressed: every weight has its 16 bits. That makes it as big as a 30B model in 4-bit, and it does not fit on one card.

**Native Linux.** 512 tokens read and 256 written, the middle of six measurements in two rounds:

| | writing | reading |
| --- | ---: | ---: |
| half the layers each, stock | 22.7 (22.7 to 22.7) | 581 |
| both on every layer, stock | 37.1 (37.1 to 37.2) | 899 |
| both on every layer, patches 1 to 6 | **40.2** (40.2 to 40.3) | 996 |
| both on every layer, all patches | **40.2** (40.2 to 40.3) | 996 |

**WSL2.** 512 tokens read and 128 written, 3 repetitions, with the memory at 1300 MHz:

| | writing | reading |
| --- | ---: | ---: |
| half the layers each, stock | 21.8 (22.0, 21.8, 21.8) | 574 |
| both on every layer, stock | 15.5 (15.7, 15.5, 15.3) | 703 |
| both on every layer, patches 1 to 6 | **38.5** (38.3, 38.6, 38.6) | **962** |

- **On native Linux the patches add 8 %,** because plain llama.cpp is already good there with both cards on every layer.
- **Only patches 1 and 2 make this one faster.** Patches 3, 5, 6, 11 and 12 are for compressed files, patch 4 is against a crash, and the others don't fit this model.
- **Leave its helper off.** The file has an MTP helper built in. In four real chats with `llama-server` 48 % of its guesses were right, and the model still wrote only 25.6 tokens per second with it, against 38.4 without.
- **The patches change nothing in the answers:** both cards on every layer, with patches 1 to 6 against none, gives a mean KLD of 0.000000, a maximum of 0.000049 and the same top token in 100 % (one token at a time, 2 chunks, with the sums sent in full). Stock against itself gives the same. By default llama.cpp shortens big sums to 16 bits, and then 2 of 510 tokens came out different.
- **With all twelve patches** on native Linux, 1,024 tokens: 0.000000, a maximum of 0.000057, 100 %.

## Three 8-bit models

All three are in Q8_0 from start to end, and none fits on one card. Measured on 22 December 2026.

- **Phi-4 14B,** 14.5 GiB, a plain model without experts.
- **Dark Champion 8X3B,** 18.6 GiB, by DavidAU: eight Llama 3.2 3B models as experts, two of them at work on each word.
- **Groot 19B-A3B,** 18.8 GiB, by GrootTeam: 128 small experts, eight of them at work on each word.

**Native Linux.** 512 tokens read and 256 written, nine measurements in three rounds, in changing order. Writing, the middle one, with the lowest and highest in brackets, and reading speed at the end:

| | Phi-4 14B | Dark Champion 8X3B | Groot 19B-A3B |
| --- | ---: | ---: | ---: |
| half the layers each, stock | 20.0 (20.0 to 20.0), 792 \* | 49.0 (49.0 to 49.0), 1706 | 68.2 (68.2 to 68.4), 1831 |
| both on every layer, stock | 33.2 (33.1 to 33.3), 1065 | 71.9 (71.8 to 72.0), 2241 | 55.6 (54.1 to 56.5), 2212 |
| both on every layer, patches 1 to 5 | 36.4 (36.4 to 36.4), 1281 | 81.8 (81.7 to 81.8), 2689 | 87.9 (87.5 to 88.0), 2689 |
| both on every layer, all patches | **38.7** (38.6 to 38.7), 1275 | **84.3** (84.2 to 84.3), 2690 | **88.0** (87.6 to 88.2), 2693 |

**WSL2.** The stock rows are two measurements each. For the patched rows the model was loaded once, and patch 6 was switched off and on in turns, twelve measurements of 256 tokens each:

| | Phi-4 14B | Dark Champion 8X3B | Groot 19B-A3B |
| --- | ---: | ---: | ---: |
| half the layers each, stock | 19.6 \* | 45.5 | 23.9 |
| both on every layer, stock | 11.5 | 13.1 | 7.1 |
| both on every layer, patches 1 to 5 | 36.1 (35.5 to 37.0) | 79.3 (71.1 to 80.0) | 58.2 (51 to 64) |
| both on every layer, all patches | **38.4** (37.7 to 39.1) | **82.0** (80.9 to 82.5) | **57.3** (51 to 64) |

\* with the same workaround as in the other tables.

- **Groot is the most uneven one.** Under WSL2 it jumps between 51 and 64 with and without patch 6. On native Linux llama.cpp by itself is faster with half the layers each, and the patches turn that around.
- **An earlier pair of runs is left out:** 72.2 for Dark Champion with all patches under WSL2. Something slowed both cards down for about 20 seconds in it, neither heat nor clocks, so we measured again in turns.
- **The patches change nothing in the answers:** patch 6 off and on, 1,024 tokens, one at a time, on native Linux: mean KLD 0.000000, maximum 0.000061, the same top token in 100 %, for all three.

## What patch 6 brings

Patch 3 knows only Q4_K and Q6_K. Patch 6 does the same for Q4_0, MXFP4 and Q8_0, also for the experts of a mixture. Both cards on every layer, patches 1, 2 and 5 on, patch 6 off and on. Native Linux, nine measurements each:

| | without patch 6 | with patch 6 | gain |
| --- | ---: | ---: | ---: |
| GPT-OSS 20B MXFP4 | 134.6 (134.3 to 134.8) | **143.6** (143.1 to 143.7) | + 6.7 % |
| Phi-4 14B Q8_0 | 36.4 (36.4 to 36.4) | **38.7** (38.6 to 38.7) | + 6.3 % |
| Dark Champion 8X3B Q8_0 | 81.8 (81.7 to 81.8) | **84.3** (84.2 to 84.3) | + 3.1 % |
| Groot 19B-A3B Q8_0 | 87.9 (87.5 to 88.0) | 88.0 (87.6 to 88.2) | none |
| Nemotron 3 Nano 30B Q4_0 † | 139.5 (138.8 to 139.6) | **142.6** (141.9 to 142.7) | + 2.2 % |

† with the pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220).

- **Under WSL2 it is similar for the 8-bit models,** 6.5 % for Phi-4 and 3.4 % for Dark Champion, and less for GPT-OSS: between 2.0 and 3.1 % in three comparisons. Nemotron gained about 3 % there.
- **The cards read the model faster:** 308 instead of 255 GB/s for the MXFP4 matrices of GPT-OSS, 350 instead of 324 for the Q8_0 ones of Phi-4 (native Linux, second card).
- **The answers stay the same.** Mean KLD 0.000000 and the same top token in 100 % for all four models. `tests/matvec_kernels.cu` compares the calculation itself with the old one: 200 matrix shapes in each format, no number differs.
- Models in Q4_K and Q6_K do not use it. Under WSL2 Qwen 3.5 4B wrote 87.8 without and 87.9 with it, 24 measurements each.
- **A fifth model gained nothing:** a mixture with 128 very small experts, 87.9 without and 88.0 with it. It is no longer in our tables.
- **Small matrices keep the old calculation,** and so do Q8_0 ones below 8 MB, where it is already good.

## What patches 7 to 12 bring

Measured on 24 December 2026. The same prompts, cards and settings with patches 1 to 6 and with all twelve, in turns.

**Native Linux,** milliseconds per token while writing. The first and the last row are from the [fourth round](#fourth-round-all-twelve-patches), the row between them from six measurements of 256 tokens twice, in turns with the last step:

| | Qwen 3.5 4B Q6_K | Gemma 4 12B Q6_K |
| --- | ---: | ---: |
| patches 1 to 6 | 9.86 | 21.94 |
| and 7, 8 and 9 | 9.03 | 20.20 |
| and 11 and 12 | **8.44** | **18.99** |

Patch 10 is not in there, because `llama-bench` does not pick any words. It shows in real chats.

**WSL2,** SLI on. 512 tokens read and 128 written, the middle of six measurements, with the lowest and highest in brackets, and reading speed at the end. For Qwen 3.5 4B and Gemma Q6_K it is a complete repeat, because the PC was also used for other things during the first runs and some of them dipped:

| | patches 1 to 6 | all patches | gain |
| --- | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 84.9 (79.5 to 87.7), 2667 | **93.0** (87.3 to 95.2), 2622 | + 9 % |
| Gemma 4 12B Q4_K_M | 48.8 (48.1 to 49.9), 1060 | **54.3** (54.0 to 54.5), 1109 | + 11 % |
| Gemma 4 12B Q6_K | 43.4 (43.2 to 43.4), 989 | **48.9** (47.3 to 49.7), 1019 | + 13 % |
| Hermes 4 14B Q6_K | 45.7 (45.0 to 46.4), 926 | **48.9** (48.4 to 48.9), 914 | + 7 % |
| Devstral Small 2 24B Q6_K | 27.2 (27.0 to 27.2), 627 | **28.7** (28.6 to 28.8), 606 | + 6 % |

**Real chats** with `llama-server`, both cards on every layer, tokens per second:

| | patches 1 to 6 | all patches | gain |
| --- | ---: | ---: | ---: |
| Gemma 4 12B Q6_K, native Linux | 43.9 | **51.6** | + 18 % |
| the same with the helper file | 68.9 | **99.4** | + 44 % |
| Qwen 3.5 4B Q6_K, native Linux | 95.7 | **116.5** | + 22 % |
| Qwen 3.5 9B BF16, native Linux | 39.3 | **40.0** | + 2 % |

Four questions of 300 tokens each. Here "patches 1 to 6" is the build with all twelve and the others switched off. Patch 8 has no switch, so it is in both. `tests/chat.sh` under WSL2, Gemma 4 12B Q6_K, best of two for each question, and four chats at once added up:

| | one card, stock | two cards, patches 1 to 6 | two cards, all patches |
| --- | ---: | ---: | ---: |
| a fact | 24.6 | 41.4 | **48.7** |
| some Python code | 24.6 | 41.8 | **48.6** |
| a short story | 24.6 | 40.8 | **47.5** |
| a fact, with the helper file | 36.0 | 51.2 | **64.5** |
| some Python code, with the helper file | 56.4 | 74.1 | **102.0** |
| a short story, with the helper file | 36.0 | 49.7 | **71.4** |
| four chats at once | 72.0 | 99.6 | **131.4** |

- **Who gains what:** patch 7 helps models that use their word table twice (Gemma 4 and Qwen 3.5 4B), patches 8 and 9 only Gemma 4, patches 11 and 12 those in Q6_K. Patch 10 helps in every chat.
- **Patches 11 and 12 on their own,** all matrices of one token played through without a model, second card: 5.81 to 5.06 ms for Qwen 3.5 4B, 14.82 to 13.51 ms for Gemma. In whole tokens on native Linux 75 % of that arrives for Qwen and 95 % for Gemma. **Under WSL2 much of it gets lost for Qwen,** and we don't know where.
- **Less power.** On native Linux the cards drew 198 and 196 W with Gemma Q6_K, against 243 and 240 W with patches 1 to 6, and wrote 16 % more. With Devstral it was 201 and 198 W against 258 and 249 W.
- **Reading no longer gets slower with patch 11.** The first version worked out again for every row where the four parts of a block are, and that took 2 to 3 % of the time. The new one works it out once and then only moves on. Under WSL2 on 27 December, both cards, 512 tokens:

  | | without patch 11 | first patch 11 | new patch 11 |
  | --- | --- | --- | --- |
  | Qwen 3.5 4B | 190 ms | 194 ms | **189 ms** |
  | Gemma 4 12B | 490 ms | 502 ms | **486 ms** |
  | Hermes 4 14B | 551 ms | 564 ms | **546 ms** |
  | Devstral Small 2 24B | 826 ms | 854 ms | **821 ms** |

  With prompts of only 32 tokens Devstral is still 4 milliseconds slower than without the patch, the other three are not. On one card alone we tried Qwen and Gemma, and reading was not slower there either. The new one gave the same words and exactly the same numbers as the first one with all fifteen models, and with Gemma's helper file. Not measured again yet: native Linux, and several chats at once.
- **Very long texts.** Gemma 4 12B Q6_K under WSL2 on 25 December, all patches, reading in tokens per second with half the layers each and with both cards on every layer: 841 and 920 at 2,048 tokens, 821 and 805 at 8,192, 720 and 697 at 16,384.
- **The picking itself,** patch 10, middle of 480 tokens: 572 to 81 microseconds with Qwen 3.5 4B, 596 to 120 with Gemma. The words are the same, also with the same random seed. With grammars, penalties, DRY, mirostat or a top-k above 128 it goes back to the old way.
- **Patch 10 with everything else,** 26 December: 86 requests to Qwen 3.5 4B with patch 10 on and off, among them grammars, JSON schemas, tool calls, penalties, DRY, mirostat, XTC and guessing from the chat. The words were the same in 86 of 86.
- **Not everything that was tried made it.** Joining the small jobs of a token, leaving the scores on the card, and splitting the last multiply brought about 0.2 ms at most, or nothing. [More of that](what-we-learned.md#what-did-not-work).

## What patch 13 brings

When a chat ends and another one takes its place, `llama-server` copies the old chat to the PC's memory, in case you come back to it. If you do, it copies it back. With two chats at once their words lie in turns in the cards' memory, so each chat is thousands of small pieces. On one card llama.cpp bundles them. When both cards work on every layer it did not, and moved them one by one. Nobody could write in the meantime.

We found it because the [two standard tests](#two-standard-tests) took so long: of 50 minutes, 19 were such pauses.

WSL2, 25 December, with all the other patches on. Twelve questions from those tests, two at a time, tokens per second added up. Then the same twelve once more, so that the server can fetch old chats back. Average of two runs each way, three for Gemma:

| | new chats, off | new chats, on | old chats again, off | old chats again, on | usual pause, new chats |
| --- | ---: | ---: | ---: | ---: | ---: |
| Gemma 4 12B Q6_K | 51 | **72** (+ 41 %) | 45 | **71** (+ 60 %) | 2.5 s, now 0.3 s |
| Hermes 4 14B Q6_K | 53 | **74** (+ 40 %) | 44 | **77** (+ 77 %) | 1.4 s, now 0.1 s |
| GPT-OSS 20B MXFP4 | 94 | **137** (+ 47 %) | 85 | **140** (+ 66 %) | 0.8 s, now 0.1 s |
| Qwen 3.5 4B Q6_K | 125 | **139** (+ 11 %) | 139 | **145** (+ 4 %) | 0.6 s, now 0.1 s |

- **Only when all chats share one memory.** The server was started with `-np 2 -kvu` here. Without any `-np` it shares the memory by itself. With `-np 2` alone every chat gets a fixed part of its own, and there the patch appears to make no difference: Gemma wrote 73 tokens per second with and without it, but the server did not fetch old chats back.
- **The shorter the answers, the bigger the gain,** because the pause comes once per chat. One long answer is as fast as before. These answers were 170 to 400 tokens long on average.
- **It is not caused by our patches.** Plain llama.cpp with `-sm tensor` made Gemma pause for 2.9 s. With one copy of the model per card the pauses were short, 0.2 s.
- **Same data, to the PC:** the old way and the new way were compared for Gemma, Qwen 3.5 4B, Hermes, GPT-OSS and Qwen 3.6, 639,292 pieces in all. No byte was different.
- **Same data, back to the cards:** each chat was written both ways, and then the whole chat memory of both cards was compared, 22 GB in all. With Gemma, Hermes, GPT-OSS and Qwen 3.6, 132,656 pieces, no byte was different. In this check the server never fetched a chat of Qwen 3.5 4B back.
- **Same words:** with new chats every pair of runs, patch on and off, gave the same twelve answers, if the first two chats had started the same way. Which one comes first, and whether they start together, changes the wording, with and without the patch. With old chats five of eight pairs were the same.
- **Once more, the same evening:** the same four models wrote twelve short stories, two at a time, and then the same twelve again. The gain was 7 to 67 % with new chats and 26 to 89 % with old ones. With both chats started together, Gemma and Hermes used the same words with the patch on and off, 24 of 24 each. GPT-OSS changed its words from run to run, also with the patch on both times, so there the words can't show anything.
- **Coming back to a long question:** six chats each with Gemma, Hermes and Qwen 3.5 4B were put away and then continued. The model took them from the saved copy and answered correctly every time, with the same words as without the patch.
- **Is saving worth it?** With `--cache-ram 0` nothing is saved, and Gemma reached 75 tokens per second with new chats. Without a saved copy, going back to a chat of 730 tokens took Hermes 0.9 s of reading instead of 0.3 s in all.

### Four chats, and Nemotron

26 December, WSL2, both cards on every layer, all patches on, `-np 4 -kvu`. A test copy of patch 13 moved every piece the old way and the new way and compared them. For the way back to the cards it compared the whole chat memory of both. Every chat also got its own code word and had to give it back twice:

| | pieces to the PC | back to the cards | wrong bytes | right code words |
| --- | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 14,624 | 4,704 | 0 | 16 of 16 |
| Gemma 4 12B Q6_K | 63,136 | 16,432 | 0 | 16 of 16 |
| Hermes 4 14B Q6_K | 81,920 | 35,760 | 0 | 16 of 16 |
| Nemotron 3 Nano Q4_0 † | 17,186 | 5,140 | 0 | 16 of 16 |
| GPT-OSS 20B MXFP4 | 78,768 | 16,848 | 0 | 15 of 16 |

† with the pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220).

- **The missing one is a refusal.** GPT-OSS would not repeat what it had just been told. It did that more often when the question called it a code, with patch 13 on and off. No chat got another chat's code word.
- **Nemotron, one chat after the other and then back to the old ones:** the same words in 12 of 12 answers with patch 13 on and off.

## What patch 14 brings

Measured on 1 January 2027 under WSL2, SLI on, Devstral Small 2 24B Q6_K, b13448 with all the other patches. Before every word, llama.cpp makes a plan of the jobs for the cards, and normally keeps it for the next word. In Mistral 3 models the attention is scaled by a value that depends on the position in the chat. llama.cpp does not let these models keep their plan. But it works the value out again before every word anyway, whether the plan is new or not. That is why danielhanchen let another model with such a value, Beam, keep its plan ([#30670](https://github.com/ggml-org/llama.cpp/pull/30670)), and left the older models as they were. Patch 14 does the same for the older ones.

| writing, tokens per second | without patch 14 | with patch 14 | gain |
| --- | ---: | ---: | ---: |
| all other patches, both cards on every layer | 28.7 | **33.5** | + 17 % |
| all switches off, half the layers each | 13.7 | **13.8** | + 1 % |
| real chats, both cards on every layer | 28.4 | **33.4** | + 17 % |

The first two rows are `llama-bench`, 512 tokens read and 128 written, four repetitions. The chats are two questions with two seeds, 200 tokens each, four rounds in turns. The words were the same in all 16.

**Are the answers still right?** The value only changes when a chat passes a multiple of 8,192 tokens. So we compared all scores of every word, bit by bit, with and without the patch. For nine of the ten cases we told the model that its border is 64, so that short chats cross it often:

| | words | different |
| --- | ---: | ---: |
| pieces of 17 tokens across the border | 340 | 0 |
| one chat above and one below the border, in turns | 120 | 0 |
| two chats at once, three variants | 680 | 0 |
| a chat cut off, restored, or shifted | 420 | 0 |
| pieces of 1, 7 and 16 tokens in turns | 364 | 0 |
| two chats at 8,190 and 8,194, and pieces across the real border | 348 | 0 |

To see that this test notices a mistake, we planted two: a kept plan that also keeps the old values, and one value for a whole piece. Both were caught in every case.

**In plain llama.cpp the gain is small.** We also put only this line into an unchanged b13735 and asked its `llama-server`, with half the layers on each card. Twelve chats, four at a time, one of them crossing 8,192 tokens: 26.3 instead of 25.9 tokens per second together, and 12.7 instead of 12.4 for one chat alone, about 2 %. The text was the same in all twelve. Five of them one after the other also gave the same probabilities for the five best words. With both cards on every layer, `llama-bench` wrote 11.0 instead of 10.1, but those runs are shaky, from 9.1 to 10.6 without the line.

**Why it helps us more:** a new plan costs about 5 milliseconds per word with both cards on every layer, and about 2 with half the layers each. That is a lot when a word takes 30 milliseconds, and little when it takes 80.

**Not tested:** native Linux, and other models of this kind. By reading the code, Llama 4 and some DeepSeek models have the same line in their way.

## Guessing ahead

llama.cpp can guess the next words from text that is already in the chat (`--spec-type ngram-simple`), and the model then checks many guesses at once. It needs no helper file and no extra card memory. **This is llama.cpp's own feature, we only measured it.** `tests/guess.sh` repeats it.

Six jobs, tokens per second while writing. Timed with the clock on the wall, without the time for reading the question:

| Gemma 4 12B Q6_K | llama.cpp, one card | with guessing | Second.Wind, two cards | with guessing |
| --- | ---: | ---: | ---: | ---: |
| rename a variable in a file | 23.3 | 127.3 | 39.3 | **170.0** |
| change one setting in a script | 23.5 | 191.1 | 39.6 | **248.9** |
| add comments to a script | 23.5 | 124.6 | 40.0 | **169.4** |
| explain a file | 24.0 | 23.9 | 41.0 | 40.2 |
| write new code | 24.5 | 24.4 | 41.5 | 40.5 |
| write a story | 24.6 | 24.0 | 41.7 | 40.7 |

| Devstral Small 2 24B Q6_K | llama.cpp, half the layers each | with guessing | Second.Wind, two cards | with guessing |
| --- | ---: | ---: | ---: | ---: |
| rename a variable in a file | 13.6 | 78.0 | 26.5 | **123.3** |
| change one setting in a script | 13.5 | 117.1 | 25.9 | **199.3** |
| add comments to a script | 13.6 | 151.1 | 26.4 | **249.4** |
| explain a file | 13.5 | 13.5 | 26.5 | 26.3 |
| write new code | 13.3 | 13.7 | 26.7 | 26.4 |
| write a story | 13.5 | 13.7 | 26.6 | 26.4 |

- **The text was the same with and without guessing,** in all 24 pairs of these two tables. In a [later test](#both-ways-of-guessing-together) it was not always. With the small Qwen 3.5 4B, one text in six came out worded differently, a new script in which the only guess was wrong. Plain llama.cpp does the same there. Checking many words at once rounds a little differently than one at a time, and that can tip a close call.
- **It helps when the answer repeats the question.** Between 80 and 95 % of the guesses were right in the three edits. In the other three there was nothing to copy, so it made no guesses, and cost 2 % at most. With the 4B on two cards it cost 3 to 12 % there.
- **A small model does not need the second card for this.** The 4B edits at 200 to 365 tokens per second on one card with plain llama.cpp, and at 210 to 366 on two with the patches.
- **It adds to the patches.** Changing one setting with Devstral took 84 seconds with plain llama.cpp, 45 with the patches, 12 with guessing, and 8 with both, with the reading included.
- One run per job, on small files of 26 to 63 lines. [Long files and a small coding agent](#long-files-and-a-coding-agent) came later.

### Both ways of guessing together

Measured on 25 December 2026 under WSL2. Gemma 4 12B Q6_K, both cards on every layer, all patches, the same six jobs, once each. The helper file is `--spec-type draft-mtp --spec-draft-n-max 3`, the chat is `--spec-type ngram-simple`, and "both" is both on the same line. Tokens per second while writing:

| | no guessing | helper file | from the chat | both |
| --- | ---: | ---: | ---: | ---: |
| rename a variable in a file | 47.0 | 117.0 | 204.4 | **226.9** |
| change one setting in a script | 45.9 | 102.9 | **306.6** | 305.3 |
| add comments to a script | 45.5 | 96.4 | 220.4 | **245.6** |
| explain a file | 41.8 | **62.7** | 41.2 | 62.2 |
| write new code | 43.7 | **100.6** | 46.3 | 99.8 |
| write a story | 44.8 | 63.2 | 46.1 | **66.8** |

- **The wording can change.** Two runs without guessing gave the same six texts. With guesses from the chat one of the six was worded differently, with the helper file three, and with both four.
- **That happens without our patches doing it.** With all switches off and half the layers on each card it was one of six with the chat and two of six with the helper file.

### Long files and a coding agent

Measured on 26 December 2026 under WSL2. Gemma 4 12B Q4_K_M, both cards on every layer, all patches. "With guessing" means `--spec-type ngram-simple`: the program proposes the next words from text that is already in the chat, and the model checks them. That helps most when the answer repeats the question, like here.

**Renaming one word in a whole file,** where the model has to write the complete file again. One run without guessing, three with:

| File | Without guessing | With guessing |
| --- | ---: | ---: |
| 315 lines | 76 s | 37 to 38 s |
| 638 lines | 156 s | 62 to 63 s |

**Check the file afterwards.** With guessing, a few lines came out differently. In the shorter file one name was wrong, `ctx_renED_renamed` instead of `ctx_renamed`. In the longer one, one word in a comment was not renamed. We looked at the wrong name more closely, because it could have been a mistake in our patches. We found no sign of one. We let the model read the text up to that spot again, cut into random pieces, which changes the rounding a little. Plain llama.cpp then preferred the wrong letters in 1 of 13 tries, and with the patches it was 2 of 16. So the model itself is unsure there. That is one spot in one file, not a general answer.

**A small coding agent** that we wrote for this test did three jobs on two short Python files: small edits, a comment for every function, and a new file with a table. Time for all three together:

| | Without guessing | With guessing |
| --- | ---: | ---: |
| One card, plain llama.cpp | 212 s | 118 s |
| Both cards, all patches | 118 and 119 s | 82 and 82 s |

The two rows differ in the number of cards and in the patches, so this does not show what the patches do alone. One run each on one card, two each on both.

Two of the three jobs came out right every time. The one with the comments left a Python file with a wrong indentation in all six runs, the same file each time, also with plain llama.cpp. So that is the model, not the patches or the guessing. Finished coding agents are not tested.

## The longest run

On 23 December 2026 three rented pairs ran for 55 minutes each, with patches 1 to 6. A fourth one with all twelve [is below](#the-same-with-all-twelve-patches). The three were a consumer card, a prosumer card and a server card. Gemma 4 12B Q6_K on both cards, four chats at once without a pause, native Linux in a container. The questions had random topics, lengths and up to 1,500 characters of background text, the same ones in the same order on all three. Every chat got a code word like SODA-2559 and had to give it back. The numbers of a row are for the five minutes before it: the average speed, power and clock, and the highest temperature.

All four pairs in short. Writing in tokens per second, the four chats together:

| two of these | chats | errors | hottest, minute 10 / 55 | writing, minute 10 / 55 | llama.cpp / Second.Wind, warm |
| --- | ---: | ---: | ---: | ---: | ---: |
| GTX 1080 Ti, limited to 180 of 250 W | 2,074 | 0 | 61 / 61 C | 58.2 / 58.7 | 48.9 / **58.4** (+ 19 %) |
| GTX 1080 Ti, limited to 150 of 250 W, all twelve patches | 2,511 | 0 | 61 / 61 C | 73.3 / 70.2 | 50.7 / **70.8** (+ 40 %) |
| Titan Xp, limited to 150 of 250 W | 1,964 | 0 | 74 / 75 C | 55.6 / 54.5 | 51.2 / **55.1** (+ 8 %) |
| Tesla P100, limited to 175 of 250 W | 1,765 | 0 | 69 / 69 C | 50.0 / 49.6 | 44.1 / **49.5** (+ 12 %) |

The three pairs of 23 December, row by row:

| two of these | minutes | chats | errors | wrong code words | writing, four chats together | hottest | power | clock | memory of the program |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| GTX 1080 Ti | 5 | 181 | 0 | 0 | 55.8 | 62 / 62 C | 147 / 144 W | 1,684 / 1,626 MHz | 1.88 GiB |
| GTX 1080 Ti | 15 | 559 | 0 | 1 | 60.9 | 61 / 60 C | 154 / 152 W | 1,674 / 1,616 MHz | 1.89 GiB |
| GTX 1080 Ti | 25 | 939 | 0 | 1 | 59.7 | 61 / 60 C | 155 / 152 W | 1,676 / 1,607 MHz | 1.68 GiB |
| GTX 1080 Ti | 35 | 1,315 | 0 | 1 | 58.6 | 61 / 60 C | 153 / 150 W | 1,673 / 1,610 MHz | 1.88 GiB |
| GTX 1080 Ti | 45 | 1,694 | 0 | 1 | 56.8 | 61 / 60 C | 152 / 150 W | 1,673 / 1,614 MHz | 1.99 GiB |
| GTX 1080 Ti | 55 | 2,070 | 0 | 1 | 58.7 | 61 / 60 C | 156 / 155 W | 1,676 / 1,608 MHz | 1.80 GiB |
| Titan Xp | 5 | 175 | 0 | 0 | 54.5 | 73 / 72 C | 134 / 134 W | 1,327 / 1,366 MHz | 1.82 GiB |
| Titan Xp | 15 | 536 | 0 | 1 | 57.8 | 74 / 74 C | 136 / 133 W | 1,246 / 1,322 MHz | 1.86 GiB |
| Titan Xp | 25 | 895 | 0 | 1 | 55.9 | 74 / 75 C | 137 / 139 W | 1,273 / 1,313 MHz | 1.81 GiB |
| Titan Xp | 35 | 1,246 | 0 | 1 | 55.3 | 75 / 75 C | 141 / 139 W | 1,239 / 1,304 MHz | 2.05 GiB |
| Titan Xp | 45 | 1,606 | 0 | 1 | 53.3 | 74 / 75 C | 137 / 136 W | 1,259 / 1,313 MHz | 1.83 GiB |
| Titan Xp | 55 | 1,960 | 0 | 1 | 54.5 | 75 / 75 C | 136 / 135 W | 1,272 / 1,300 MHz | 2.07 GiB |
| Tesla P100 | 5 | 150 | 0 | 0 | 47.6 | 68 / 67 C | 142 / 140 W | 1,326 / 1,326 MHz | 1.72 GiB |
| Tesla P100 | 15 | 476 | 0 | 0 | 52.7 | 69 / 69 C | 147 / 143 W | 1,324 / 1,324 MHz | 1.93 GiB |
| Tesla P100 | 25 | 801 | 0 | 0 | 49.5 | 69 / 68 C | 147 / 145 W | 1,325 / 1,325 MHz | 2.12 GiB |
| Tesla P100 | 35 | 1,115 | 0 | 0 | 50.0 | 69 / 68 C | 147 / 144 W | 1,325 / 1,325 MHz | 1.88 GiB |
| Tesla P100 | 45 | 1,436 | 0 | 0 | 46.8 | 69 / 68 C | 144 / 145 W | 1,325 / 1,325 MHz | 1.97 GiB |
| Tesla P100 | 55 | 1,761 | 0 | 0 | 49.6 | 69 / 68 C | 148 / 145 W | 1,325 / 1,325 MHz | 1.73 GiB |

| the whole run | GTX 1080 Ti | Titan Xp | Tesla P100 |
| --- | ---: | ---: | ---: |
| chats | 2,074 | 1,964 | 1,765 |
| tokens written | 193,083 | 182,461 | 163,812 |
| four chats together, average (lowest to highest row) | 58.4 (55.8 to 60.9) | 55.1 (53.3 to 57.8) | 49.5 (46.8 to 52.7) |
| the same with plain llama.cpp, three minutes right after it | 48.9 | 51.2 | 44.1 |
| one chat alone, before / after | 42.0 / 40.0 | 42.9 / 36.0 | 32.0 / 31.7 |
| the same with plain llama.cpp, warm cards, before / after its three minutes | 32.7 / 30.6 | 33.0 / 31.8 | 28.8 / 28.4 |
| memory per card, first / last row | 6,115 / 6,119 MiB | 6,131 / 6,133 MiB | 6,285 / 6,293 MiB |
| power limit (all three: 250 W is normal) | 180 W | 150 W | 175 W |
| lanes per card | 8 | 16 | 16 |

- **5,803 chats, 539,356 tokens, no errors,** and none in the engine's log either. No answer was broken.
- **The one wrong code word is Gemma's own.** It showed up once on the GTX 1080 Ti and once on the Titan Xp, both between minute 10 and 15. On the Titan Xp we asked 300 of the questions again. Only one failed: Gemma wrote SODA-25559 instead of SODA-2559, and plain llama.cpp gave the same answer with the same mistake. The Tesla P100 got that question too and answered it right. We did not ask again on the GTX 1080 Ti.
- **The Titan Xp gained the least.** Our guess: the patches keep the cards busier, which takes more power, and at a limit of 150 W the clock pays for it. It ran at about 1,240 to 1,370 MHz with them and at about 1,400 without. The Tesla P100 stayed below its limit and hardly slowed down when warm. The numbers for plain llama.cpp are from three minutes only.
- **The memory of the program** moved between 1.7 and 2.2 GiB without growing steadily.

### The same with all twelve patches

On 24 December 2026, two rented GTX 1080 Ti, limited to 150 of 250 W, 16 lanes each. Otherwise the same test, 55 minutes, then three minutes of plain llama.cpp:

| minutes | chats | errors | wrong code words | writing, four chats together | hottest | power | clock | memory of the program |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 5 | 225 | 0 | 0 | 68.6 | 60 / 61 C | 130 / 129 W | 1,481 / 1,508 MHz | 2.09 GiB |
| 15 | 688 | 0 | 0 | 72.3 | 61 / 61 C | 133 / 132 W | 1,467 / 1,496 MHz | 1.89 GiB |
| 25 | 1,143 | 0 | 0 | 71.8 | 61 / 61 C | 133 / 131 W | 1,467 / 1,494 MHz | 2.20 GiB |
| 35 | 1,605 | 0 | 0 | 68.2 | 61 / 61 C | 131 / 129 W | 1,456 / 1,486 MHz | 1.94 GiB |
| 45 | 2,060 | 0 | 0 | 70.9 | 61 / 61 C | 134 / 132 W | 1,464 / 1,493 MHz | 2.16 GiB |
| 55 | 2,507 | 0 | 0 | 70.2 | 61 / 61 C | 135 / 134 W | 1,461 / 1,488 MHz | 2.16 GiB |

- **2,511 chats, 234,189 tokens, no errors, no wrong code word, no broken answer.** The memory per card stayed at 5,751 MiB.
- **Four chats together wrote 70.8 on average,** plain llama.cpp 50.7 right after it, so 40 % more. One chat alone wrote 49.1 before and 46.3 after, plain llama.cpp 31.8 and 31.0.

### Three hours on our own cards

On 26 December 2026, with patches 1 to 13 and no lowered power limit. The same kind of test: Gemma 4 12B Q6_K on both cards, four chats at once without a pause, every chat with its own code word. The run had low priority and four processor threads, next to an idle game server.

| hour | chats | errors | wrong code words | writing, four chats together | average temperature | power | clock |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 2,798 | 0 | 2 | 72.6 | 65.7 / 61.0 C | 208 / 200 W | 1,982 / 1,988 MHz |
| 2 | 2,777 | 0 | 0 | 71.6 | | | |
| 3 | 2,809 | 0 | 0 | 71.8 | 65.8 / 61.1 C | 205 / 202 W | 1,982 / 1,989 MHz |

- **8,388 chats, 778,048 tokens, no errors,** and none in the engine's log either. No answer was broken. (The table counts full rows only, the last four chats ended after it.)
- **Nothing drifted.** The third hour was as fast as the first. The warmer card reached 68.5 C at most. The memory per card went from 6,304 to 6,293 MiB, the memory of the program moved between 1.7 and 2.2 GiB without growing.
- **Two code words came back wrong.** Gemma wrote SODA-25559 instead of SODA-2559, the same slip as on the rented cards, and TALU-8611 instead of TALU-8619. We asked both questions again beside three other chats. llama.cpp without our patches, on both cards: wrong in 8 of 42 and in 22 of 50 tries. With all patches: 10 of 78 and 40 of 109. So the patches don't appear to be the cause. With so few tries a small difference can't be ruled out.
- **It has to do with `-kvu`,** the setting that lets all chats share one memory. Grok suggested looking there. Without it, llama.cpp without patches got the two questions wrong in 0 of 23 and 1 of 26 tries. We picked these two questions because they failed with `-kvu`, so this says nothing about how often other questions fail.
- **The first try ended after 95 minutes,** because the app that had started it restarted. Until then there was no error.

**What it doesn't appear to be.** On 27 December we tried two more switches, both Grok's idea. This is llama.cpp without our patches, on both cards, always with `-kvu`, the same two questions beside three other chats, 240 seconds for each:

| wrong answers | SODA-2559 | TALU-8619 |
| --- | ---: | ---: |
| every layer on both cards | 9 of 57 | 29 of 73 |
| half the layers on each card | 9 of 101 | 59 of 162 |
| half the layers on each card, `-fa off` | 8 of 69 | 28 of 92 |
| every layer on both cards, `--no-cont-batching` | 0 of 9 | 4 of 10 |
| every layer on both cards again, at the end | 9 of 58 | 28 of 72 |

- **Flash attention and the way the cards share the layers make no clear difference.** llama.cpp doesn't allow `-fa off` together with `-sm tensor`, so that row has its own comparison above it.
- **`--no-cont-batching` doesn't cure it either.** Every chat waits for the others there, so we only got 19 tries.
- **We still don't know the cause.** One thing is odd: when SODA-2559 comes back wrong, llama.cpp is between 87 and 99.6 % sure of the wrong digit. That doesn't look like a close call.
- **If every digit matters and you run several chats at once, leave `-kvu` out.**

### Thirteen minutes on our own cards

Patches 1 to 5, Gemma 4 12B Q6_K on both cards, four chats at once without a pause. The questions had random topics, lengths and amounts of background text. Once a minute the same question was asked on its own. The run was given low priority and four processor threads, next to an idle game server, so it is slower than the four-chat numbers above.

| minutes | chats | errors | answers that made no sense | writing, four chats together | memory per card | warmer card |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 40 | 0 | 0 | 58.8 t/s | 6,399 MB | |
| 4 | 156 | 0 | 0 | 54.5 t/s | 6,414 MB | |
| 7 | 272 | 0 | 0 | 57.1 t/s | 6,403 MB | |
| 10 | 376 | 0 | 0 | 53.2 t/s | 6,402 MB | |
| 13 | 492 | 0 | 0 | 55.8 t/s | 6,402 MB | 87 C |

- **No errors,** and none in the engine's log either. The memory grew by about 70 MB in the first two minutes, then stayed flat. The engine's own memory in the PC went from 1.5 to 1.8 GB in the first minute, then moved between 1.7 and 1.9 GB without growing further.
- **We stopped after 13 minutes because of the heat.** That was with the glass side panel on the PC. Since it is off, these cards have stayed at 80 C or below, also in longer runs. The warmer card reached 87 C and slowed itself down from 1,949 MHz to between 1,860 and 1,890. The other one reached 79 C. The cards drew up to about 320 W each, against about 225 W with one chat at a time.
- **The question asked on its own came back in seven wordings in 13 tries.** With several chats at once, llama.cpp does not always put a chat in the same place in its memory, and that changes the order of some sums. Stock llama.cpp on one card did the same in a short check: two wordings in three tries.
- Memory per card is from `nvidia-smi`, which shows the same numbers for both cards with SLI on. HWiNFO showed 6,438 to 6,443 MB for the second card over the last five minutes. Temperatures are from HWiNFO.

## Native Linux

Measured by Claude in four rounds from 21 to 24 December 2026, on the same PC with the same files. This is the first round, the [second](#second-round-four-models), the [third](#third-round-what-was-left) and the [fourth](#fourth-round-all-twelve-patches) are below. "llama.cpp" is the patched build with all patches switched off, as in the tables above.

| | |
| --- | --- |
| System | Zorin OS 17.3 (Ubuntu 22.04 base), kernel 6.8, NVIDIA driver 580.196.07 |
| Built with | CUDA 12.8, GCC 11.4, without NCCL |
| Clocks | not overclocked: up to 1,961 and 1,974 MHz by themselves, memory at 1251 MHz during CUDA work |
| Power limit | 300 W per card (the default is 250 W) |
| Hottest | 82 C and 74 C, in the test with four chats |

### Speed

`tests/compare.sh`, 512 tokens read and 128 written, 3 repetitions, a minute of rest between the runs. Reading speed in brackets.

| model | one card, stock | one card, patched | half the layers each, stock | both on every layer, stock | both on every layer, all patches | gain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 67.8 (1658) | 74.8 (1646) | 69.4 (1647) | 79.7 (2248) | **99.5** (2675) | + 25 % |
| Gemma 4 12B Q6_K | 25.4 (630) | 29.6 (628) | 26.1 (632) | 35.5 (864) | **45.6** (990) | + 28 % |
| Hermes 4 14B Q6_K | does not fit | does not fit | 22.2 (535) \* | 35.7 (784) | **45.1** (902) | + 26 % |
| Relic-Y2K 20B Q4_K_M | does not fit | does not fit | 18.6 (461) \* | 29.0 (682) | **32.7** (780) | + 13 % |

\* with the same workaround as under WSL2. "Gain" is all patches against stock with both cards on every layer, which is the fastest stock way for all four.

Gemma with all patches gave 45.6 here, and 44.0 and 43.6 in two other tests, with stock at 35.5, 33.9 and 33.7. So single numbers move by 3 to 5 %, and the gain stays between 28 and 30 %.

### What each patch does there

`tests/bench.sh`, Gemma 4 12B Q6_K, both cards on every layer:

| | reading | writing |
| --- | ---: | ---: |
| stock | 826 | 33.9 |
| stock + graphs | 825 | 33.5 |
| patch 1 | 961 | 38.5 |
| patches 1 and 2 | 960 | 38.6 |
| patches 1, 2 and 3 | 964 | 43.7 |
| all patches | 959 | 44.0 |

- **Patch 2 made no difference for this model on native Linux.** The [second round](#second-round-four-models) has two models where it did. Starting a job costs the processor about 1.6 microseconds there, against about 14 under WSL2 (`tests/launch_cost.cu`).
- **Patch 5** changes next to nothing for Gemma Q6_K, as under WSL2. For the 4B model, patches 3 and 5 together added 8 % in the second round.

### Real chats

`tests/chat.sh`, Gemma 4 12B Q6_K, the same three questions as below:

| mode | fact | code | story |
| --- | ---: | ---: | ---: |
| one card, stock | 24.9 | 24.9 | 24.9 |
| two cards, all patches | 42.4 | 42.4 | 42.4 |
| one card + helper file | 38.1 | 59.3 | 37.9 |
| two cards + helper file, all patches | 54.9 | 79.1 | 53.1 |

Four chats at once, added up: 74.3 on one card, 106.2 on two cards with all patches. With the helper file and both cards on every layer, plain llama.cpp stops at `fattn.cu:1111`, as under WSL2. With patch 4 it runs.

### Same answers

`tests/answers.sh`, Gemma 4 12B Q6_K, 2 chunks, one token at a time. Graphs alone, patch 5 alone and everything together, on one card and on two: mean KLD 0.000000, maximum 0.000057, the same top token in 100 %.

### Vulkan

Plain llama.cpp b13448 built for Vulkan, against CUDA:

| model | cards | Vulkan | CUDA, stock | CUDA, all patches |
| --- | --- | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | one | 68.4 (549) | 67.8 (1658) | 74.8 (1646) |
| Qwen 3.5 4B Q6_K | both on every layer | 86.4 (993) | 79.7 (2248) | **99.5** (2675) |
| Gemma 4 12B Q6_K | one | 26.9 (196) | 25.4 (630) | 29.6 (628) |
| Gemma 4 12B Q6_K | both on every layer | 37.1 (315) | 35.5 (864) | **45.6** (990) |

Vulkan writes 1 to 9 % faster than stock CUDA and reads about three times slower. Its answers were not compared.

### Second round: four models

In the night to 22 December 2026, with `stock` built without any of our code for the first row, and the patched build with its switches for the others. Both contain NCCL and the pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220). 512 tokens read, 128 written, six runs each, in turns. This time the chips were overclocked to about the same speed as under Windows, 2,012 to 2,037 MHz, with the fans turned up. The memory stayed at 1251 MHz. Writing in tokens per second, the middle run, with the lowest and highest in brackets, and reading speed at the end:

| | Nemotron 3 Nano 30B † | GPT-OSS 20B | AREX-2 27B | Qwen 3.5 4B |
| --- | ---: | ---: | ---: | ---: |
| half the layers each, stock | 98.1 (98.0 to 98.3), 1582 | 90.8 (90.6 to 90.9), 1717 | 14.6 (14.6 to 14.7), 318 \* | 68.1 (68.0 to 68.1), 1646 |
| half the layers each, patch 2 | 98.1 (97.9 to 100.4), 1579 | 90.0 (89.8 to 92.7), 1709 | 14.6 (14.6 to 14.6), 319 \* | 67.9 (67.8 to 68.0), 1638 |
| both on every layer, stock | 100.7 (99.0 to 102.6), 2068 | 103.9 (102.8 to 107.2), 2230 | 22.9 (22.7 to 24.0), 468 | 77.1 (76.4 to 77.7), 2219 |
| NCCL | 107.7 (106.8 to 109.4), 2438 | 116.1 (110.8 to 117.6), 2675 | 24.5 (24.5 to 24.7), 542 | 86.5 (82.5 to 87.5), 2686 |
| patch 1 | 117.9 (112.7 to 119.8), 2485 | 124.5 (120.0 to 125.2), 2643 | 25.1 (25.0 to 25.2), 538 | 89.9 (89.3 to 90.8), 2689 |
| patch 2 | 105.9 (105.2 to 106.6), 2051 | 104.8 (104.4 to 105.2), 2259 | 22.6 (22.4 to 22.7), 467 | 74.2 (73.8 to 74.9), 2209 |
| NCCL and patch 2 | 124.7 (124.1 to 125.3), 2465 | 122.5 (121.9 to 122.9), 2583 | 24.4 (24.3 to 24.6), 541 | 85.8 (85.5 to 86.0), 2674 |
| patches 1 and 2 | 131.1 (130.4 to 131.7), 2420 | 128.1 (127.6 to 128.5), 2675 | 25.1 (25.0 to 25.1), 537 | 90.1 (89.8 to 90.3), 2680 |
| all patches | **131.1** (130.4 to 131.7), 2487 | **129.6** (129.2 to 129.9), 2566 | **28.8** (28.7 to 28.9), 536 | **96.9** (96.8 to 97.0), 2703 |

† with the pull request, in every row. \* with the same workaround as in the other tables.

- **Patch 2 is worth 11 % for Nemotron and 3 % for GPT-OSS** on top of patch 1, outside the spread. For AREX-2 and Qwen 3.5 4B we could not measure a gain, and by itself it made Qwen 3.5 4B 4 % slower. We have not looked into why Nemotron gains. hschougaard measured 88.4 instead of 70.8 tokens per second with another model with experts on a P102-100 ([#27721](https://github.com/ggml-org/llama.cpp/pull/27721)).
- **With half the layers each, patch 2 made no difference** for any of the four. Under WSL2 that was the simplest way to go faster, here it is not.
- **Patch 1 was 2 to 9 % faster than NCCL,** and none of the ranges overlap. NCCL chose the way through the PC's memory by itself, and we didn't force the direct one here. Patch 1 also sends the sums shortened to 16 bits by default, while NCCL sends sums of this size in full. We have not measured how much of the difference comes from that.
- **AREX-2 and Muse Glimmer write 4 % slower here than under WSL2** with all patches. Their memory ran 4 % slower too, so that is the likely reason.
- **At most 77 C and 70 C,** and no card slowed itself down.

Two more models with `tests/compare.sh`, one run of 3 repetitions each:

| | half the layers each, stock \* | both on every layer, stock | both on every layer, all patches | gain |
| --- | ---: | ---: | ---: | ---: |
| Muse Glimmer 1.5 30B Q4_K_M | 15.4 (327) | 25.3 (476) | **30.5** (548) | + 21 % |
| Devstral Small 2 24B Q6_K | 14.0 (347) | 22.0 (552) | **26.8** (610) | + 22 % |

**The answers** over 2,048 tokens, one at a time, with the sums sent in full: every row with both cards on every layer, NCCL included, against the same mode without patches and NCCL: mean KLD 0.000001 at most, maximum 0.000061, the same top token in 100 %, for Nemotron, GPT-OSS and AREX-2. The same for patch 2 with half the layers each.

### Third round: what was left

On 22 December 2026, with all six patches, the pull request #32220 and the clocks of the second round. 512 tokens read and 256 written, nine measurements in three rounds, in changing order. At most 60 C on both cards. The [three 8-bit models](#three-8-bit-models) and [patch 6](#what-patch-6-brings) have their own sections. These three were still missing on native Linux:

| | Qwen 3.6 35B-A3B Q4_K_S | Qwen 4 35B-A3B Q4_K_S | Gemma 4 12B Q4_K_M |
| --- | ---: | ---: | ---: |
| one card, stock | not tried | not tried | 31.9 (31.9 to 31.9), 702 |
| half the layers each, stock | 81.4 (81.3 to 81.5), 1517 | 63.6 (53.6 to 63.6), 1257 | 31.2 (31.2 to 31.2), 702 |
| both on every layer, stock | 53.0 (52.6 to 54.0), 1951 | 40.5 (37.2 to 40.9), 1551 | 40.5 (40.5 to 40.6), 923 |
| both on every layer, all patches | **92.0** (91.5 to 92.2), 2315 | **67.5** (56.1 to 67.8), 1709 | **52.8** (52.8 to 52.9), 1078 |
| gain | + 13 % | within the spread | + 30 % |

- **Qwen 4 is the exception.** The ranges overlap, so the 6 % may be chance. Its lowest runs are from the first round, while 20 GiB of it were still being read from the disk. Under WSL2 it went from 16.5 to 36.3.
- **NCCL straight from card to card** (`NCCL_P2P_LEVEL=SYS`) works on this PC. With patch 2 it wrote 130.3 with GPT-OSS and 134.4 with Nemotron. Patches 1 and 2 wrote 134.6 and 139.5 in the same rounds, so patch 1 is still about 3.5 % faster.
- **Patch 2 again helped Nemotron,** this time by 17 %: 139.5 against 118.9 with patch 1 alone. Cutting the graphs shorter, or not at all, made no difference. For AREX-2 it again made none, 26.6 with and without it. We don't know yet what sets Nemotron apart.
- **GPT-OSS and Nemotron were 4 and 6 % faster than in the second round** with the same patches. The measurements were twice as long this time, which is the likely reason, but we did not test that.
- **The answers** of these three, all patches against none, 1,024 tokens: mean KLD 0.000000, maximum 0.000058, the same top token in 100 %. This time the whole Qwen 4 was compared.

### Fourth round: all twelve patches

On 24 December 2026, with the clocks of the second round. 512 tokens read and 256 written, six measurements in two rounds, forwards and backwards. "Stock" is built without any of our code. Writing in tokens per second, the middle one, with the lowest and highest in brackets, and reading speed at the end:

| | half the layers each, stock | both on every layer, stock | both on every layer, patches 1 to 6 | both on every layer, all patches | gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 70.0 (69.8 to 70.0), 1678 | 81.0 (80.9 to 81.4), 2308 | 101.4 (101.2 to 101.6), 2775 | **118.5** (118.3 to 118.5), 2707 | + 46 % |
| Gemma 4 12B Q4_K_M | 31.1 (31.1 to 31.1), 692 | 40.5 (40.4 to 40.6), 920 | 52.7 (52.7 to 52.7), 1070 | **58.3** (58.2 to 58.3), 1130 | + 44 % |
| Gemma 4 12B Q6_K | 26.2 (26.1 to 26.2), 639 | 35.7 (35.7 to 35.8), 876 | 45.6 (45.5 to 45.7), 1005 | **52.7** (52.6 to 52.7), 1035 | + 48 % |
| Hermes 4 14B Q6_K | 23.1 (23.1 to 23.1), 554 \* | 37.2 (37.2 to 37.2), 828 | 47.5 (47.3 to 47.5), 946 | **50.2** (50.2 to 50.2), 913 | + 35 % |
| Qwen 3.5 9B BF16 | 22.7 (22.7 to 22.7), 581 | 37.1 (37.1 to 37.2), 899 | 40.2 (40.2 to 40.3), 996 | **40.2** (40.2 to 40.3), 996 | + 8 % |
| Devstral Small 2 24B Q6_K | 14.4 (14.4 to 14.5), 348 \* | 23.1 (23.0 to 23.2), 569 | 28.0 (28.0 to 28.0), 633 | **29.6** (29.6 to 29.6), 601 | + 28 % |

\* with the same workaround as in the other tables. "Gain" is all patches against the fastest stock way.

The other nine, only patches 1 to 6 against all twelve:

| | patches 1 to 6 | all patches |
| --- | ---: | ---: |
| GPT-OSS 20B MXFP4 | 143.2 (142.8 to 143.6) | 142.9 (142.5 to 142.9) |
| Relic-Y2K 20B Q4_K_M | 34.7 (34.6 to 34.7) | 34.6 (34.6 to 34.6) |
| Phi-4 14B Q8_0 | 38.6 (38.4 to 38.7) | 38.5 (38.5 to 38.6) |
| Muse Glimmer 1.5 30B Q4_K_M | 32.0 (32.0 to 32.0) | 32.0 (32.0 to 32.0) |
| AREX-2 27B Q4_K_M | 30.6 (30.5 to 30.6) | 30.9 (30.8 to 30.9) |
| Nemotron 3 Nano 30B Q4_0 † | 142.4 (141.6 to 142.7) | 142.2 (141.6 to 142.3) |
| Dark Champion 8X3B Q8_0 | 84.1 (84.0 to 84.2) | 83.9 (83.4 to 83.9) |
| Qwen 3.6 35B-A3B Q4_K_S | 92.1 (91.5 to 92.1) | 92.9 (92.4 to 92.9) |
| Qwen 4 35B-A3B Q4_K_S | 64.7 (61.7 to 67.9) | 67.5 (67.4 to 67.7) |

† with the pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220), which was in all patched builds of this round.

- **Muse Glimmer and AREX-2 are now level with WSL2 or a little faster,** 32.0 against 31.8 and 30.9 against 30.0. They wrote twice as many tokens per measurement here as in the second round, which is the likely reason. The front page keeps their WSL2 numbers, because stock llama.cpp did not run beside them this time.
- **Reading got slower for three:** Qwen 3.5 4B by 2.5 %, Hermes by 3.5 % and Devstral by 5 %. That was the first version of patch 11.
- **At most 68 C and 63 C,** and no card slowed itself down for heat.

### Fifth round: fourteen models in one night

In the night to 1 January 2027. 512 tokens read and 256 written, six measurements in two passes. This time llama.cpp is the newer b13735, which no longer stops with the wide models, and Second.Wind is b13448 with the first thirteen patches as they are here. The cards were hardly overclocked, up to 1,974 MHz instead of about 2,020 in the second to fourth round, with the memory at 1251 MHz. Kernel 6.8.0-163, driver 580.196.11. Writing in tokens per second, the middle one, with the lowest and highest in brackets, and reading speed at the end. llama.cpp in its fastest way, which is both cards on every layer, and half the layers each for Qwen 3.6:

| | llama.cpp b13735 | Second.Wind | gain |
| --- | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 83.9 (83.6 to 84.2), 2,165 | **117.4** (117.2 to 117.5), 2,734 | + 40 % |
| Gemma 4 12B Q4_K_M | 40.3 (40.3 to 40.3), 933 | **57.5** (57.5 to 57.5), 1,111 | + 43 % |
| Gemma 4 12B Q6_K | 35.8 (35.7 to 35.8), 860 | **52.4** (52.4 to 52.4), 1,045 | + 46 % |
| Hermes 4 14B Q6_K | 36.9 (36.9 to 36.9), 810 | **50.0** (49.9 to 50.0), 922 | + 36 % |
| GPT-OSS 20B MXFP4 | 113.2 (110.6 to 115.3), 2,307 | **141.3** (141.0 to 141.5), 2,723 | + 25 % |
| Relic-Y2K 20B Q4_K_M | 30.2 (30.2 to 30.3), 712 | **34.3** (34.3 to 34.4), 805 | + 14 % |
| Phi-4 14B Q8_0 | 33.1 (33.0 to 33.1), 1,044 | **38.4** (38.2 to 38.4), 1,244 | + 16 % |
| Muse Glimmer 1.5 30B Q4_K_M | 25.0 (25.0 to 25.0), 505 | **31.8** (31.8 to 31.8), 547 | + 27 % |
| AREX-2 27B Q4_K_M | 24.1 (24.1 to 24.2), 494 | **30.6** (30.6 to 30.7), 539 | + 27 % |
| Nemotron 3 Nano 30B Q4_0 † | 104.6 (102.5 to 105.8), 2,248 | **140.7** (140.0 to 140.7), 2,496 | + 35 % |
| Qwen 3.5 9B BF16 | 37.2 (37.2 to 37.3), 874 | **40.0** (40.0 to 40.2), 990 | + 8 % |
| Devstral Small 2 24B Q6_K | 22.6 (22.6 to 22.7), 557 | **29.4** (29.4 to 29.5), 612 | + 30 % |
| Dark Champion 8X3B Q8_0 | 71.9 (71.8 to 72.1), 2,209 | **83.3** (83.3 to 83.3), 2,622 | + 16 % |
| Qwen 3.6 35B-A3B Q4_K_S | 80.8 (80.7 to 80.8), 1,579 | **91.5** (91.0 to 91.5), 2,270 | + 13 % |

† with the pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220), in both.

- **Five of our older numbers were too low:** GPT-OSS, Nemotron, Muse Glimmer, AREX-2 and Relic. They were from the first two rounds, with fewer patches and shorter measurements.
- **The renewed patch 11:** Qwen 3.5 4B reads 2,734 tokens per second, Hermes 922 and Devstral 612. With the first one it was 2,707, 913 and 601, with faster clocks.
- **The patch 8 of 28 December** gives the same answers as plain llama.cpp here too: 0.000000 and the same most likely token in 100 % of 1,024 for Phi-4 and Relic, which differed a little before. That was measured with our patches moved to b13735.
- **Groot and Qwen 4** were not on the disk.
- **At most 67 C and 65 C,** and no card slowed itself down.

## Rented cards

On 22 and 23 December 2026 we rented nine PCs with two cards each on [vast.ai](https://vast.ai) and ran the same tests on all of them: build llama.cpp b13448 with the patches, run `tests/compare.sh` on three models and `tests/answers.sh` on the smallest one. The first three ran before patch 6 was public. A tenth PC, again with two Quadro P4000, ran only the smallest model. All of them run native Linux in a container (Ubuntu 24.04), with CUDA 12.8 and driver 580, on the Tesla P100 driver 550. All cards are of the GTX 10 generation (compute capability 6.1, the Tesla P100 6.0).

| | 2x Titan Xp | 2x Tesla P40 | 2x GTX 1070 | 2x Quadro P4000 | 2x GTX 1060 6 GB | 2x GTX 1060 3 GB | 2x Tesla P100 | 2x GTX 1080 | 2x GTX 1070 Ti |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Patches | 1 to 5 | 1 to 5 | 1 to 5 | 1 to 6 | 1 to 6 | 1 to 6 | 1 to 6, but 3 and 6 leave this chip out | 1 to 6 | 1 to 6 |
| Memory per card | 12 GB | 24 GB | 8 GB | 8 GB | 6 GB | 3 GB | 16 GB | 8 GB | 8 GB |
| Power limit | 150 W (standard is 250 W) | 250 W | 130 W | 105 W | 100 W | 120 W | 175 W (standard is 250 W) | 130 W (standard is 180 W) | 130 W (standard is 180 W) |
| Highest clock in the test | 1,898 MHz | 1,531 MHz | 1,911 MHz | 1,708 MHz | 1,949 MHz | 1,974 MHz | 1,328 MHz | 1,923 MHz | 1,873 and 1,898 MHz |
| Reading its own memory | 443 GB/s | 257 GB/s | 222 GB/s | 223 GB/s | 160 to 165 GB/s | 161 to 168 GB/s | not measured | 248 to 250 GB/s | 222 GB/s |
| Hottest | 63 C | 54 C | 54 C | 83 C | 68 C | 55 C | 65 C | 56 C | 74 C |
| PCIe 3.0 lanes | 16 and 16 | 16 and 16 | 16 and 16 | 16 and 16 | 16 and 16 | 16 and 16 | 16 and 16 | 16 and 8 | 8 and 4 |
| Processor | Xeon E5-2630 v4 | two Xeon E5-2678 v3, one card on each | Xeon E5-2630 v4 | Xeon W-2123 | two Xeon E5-2698 v4, one card on each | Xeon E5-2697A v4 | Xeon E5-2696 v4 | two Xeon E5-2680 v4, one card on each | Core i3-4160, two cores |

Writing in tokens per second, reading speed in brackets, one run of three repetitions each:

| 2x Titan Xp | one card, stock | one card, patched | half the layers each, stock | both on every layer, stock | both on every layer, patched | gain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 59.0 (1136) | 64.2 (1108) | 72.6 (1212) | 78.2 (1911) | **95.3** (2199) | + 22 % |
| Gemma 4 12B Q6_K | 20.5 (413) | 22.1 (406) | 26.2 (427) | 34.5 (706) | **41.1** (755) | + 19 % |
| GPT-OSS 20B MXFP4 | 77.2 (961) | 76.5 (1150) | 94.5 (1228) | 109.6 (1943) | **125.9** (2132) | + 15 % |

| 2x Tesla P40 | one card, stock | one card, patched | half the layers each, stock | both on every layer, stock | both on every layer, patched | gain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 50.1 (1374) | 52.8 (1369) | 50.0 (1371) | 61.5 (1828) | **72.0** (2183) | + 17 % |
| Gemma 4 12B Q6_K | 18.3 (557) | 20.4 (556) | 18.2 (556) | 26.7 (712) | **32.0** (826) | + 20 % |
| GPT-OSS 20B MXFP4 | 67.9 (1443) | 67.5 (1437) | 67.5 (1440) | 89.4 (1861) | **102.6** (2194) | + 15 % |

| 2x GTX 1070 | one card, stock | one card, patched | half the layers each, stock | both on every layer, stock | both on every layer, patched | gain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 43.0 (870) | 46.6 (869) | 43.0 (873) | 55.6 (1393) | **67.7** (1530) | + 22 % |
| Gemma 4 12B Q6_K | does not fit | does not fit | 16.0 (317) | 23.7 (492) | **29.6** (529) | + 25 % |
| GPT-OSS 20B MXFP4 | does not fit | does not fit | 56.8 (868) | 79.6 (1374) | **90.3** (1483) | + 13 % |

| 2x Quadro P4000 | one card, stock | one card, patched | half the layers each, stock | both on every layer, stock | both on every layer, patched | gain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 40.1 (741) | 44.0 (736) | 40.7 (733) | 53.7 (1223) | **64.6** (1311) | + 20 % |
| Gemma 4 12B Q6_K | does not fit | does not fit | 14.8 (257) | 22.0 (411) | **24.9** (428) | + 13 % |
| GPT-OSS 20B MXFP4, with patch 6 | does not fit | does not fit | 53.7 (719) | 75.5 (1182) | **94.5** (1231) | + 25 % |
| Qwen 3.5 4B Q6_K in the tenth PC | 40.0 (745) | 44.1 (737) | 40.4 (733) | 52.2 (1101) | **64.1** (1251) | + 23 % |

| 2x GTX 1060 6 GB | one card, stock | one card, patched | half the layers each, stock | both on every layer, stock | both on every layer, patched | gain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 30.1 (587) | 32.9 (587) | 30.5 (588) | 42.4 (865) | **50.4** (1027) | + 19 % |
| Gemma 4 12B Q4_K_M, ready-made | does not fit | does not fit | 14.0 (230) | 21.3 (324) | **27.5** (377) | + 29 % |
| Gemma 4 12B Q6_K | does not fit | does not fit | 11.3 (211) | 17.5 (303) | **21.9** (344) | + 25 % |

| 2x GTX 1060 3 GB | one card, stock | one card, patched | half the layers each, stock | both on every layer, stock | both on every layer, patched | gain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | does not fit | does not fit | 30.2 (595) | 42.5 (990) | **50.9** (1075) | + 20 % |

| 2x Tesla P100 | one card, stock | one card, patched | half the layers each, stock | both on every layer, stock | both on every layer, patched | gain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 56.9 (998) | 56.6 (997) | 56.7 (996) | 60.1 (1787) | **74.5** (2084) | + 24 % |
| Gemma 4 12B Q6_K | 21.5 (416) | 21.3 (416) | 21.4 (416) | 29.3 (545) | **32.7** (598) | + 12 % |
| GPT-OSS 20B MXFP4 | 70.2 (522) | 70.2 (521) | 69.7 (522) | 90.9 (887) | **106.8** (944) | + 17 % |

| 2x GTX 1080 | one card, stock | one card, patched | half the layers each, stock | both on every layer, stock | both on every layer, patched | gain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 46.6 (1016) | 51.0 (1005) | 48.1 (1037) | 60.1 (1417) | **72.5** (1561) | + 21 % |
| Gemma 4 12B Q6_K | does not fit | does not fit | 17.4 (376) | 25.2 (518) | **32.0** (573) | + 27 % |
| GPT-OSS 20B MXFP4, with patch 6 | does not fit | does not fit | 63.3 (1056) | 78.0 (1423) | **107.3** (1591) | + 38 % |

| 2x GTX 1070 Ti | one card, stock | one card, patched | half the layers each, stock | both on every layer, stock | both on every layer, patched | gain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 46.4 (956) | 48.2 (948) | 47.4 (969) | 58.9 (1063) | **69.0** (1387) | + 17 % |
| Gemma 4 12B Q6_K | does not fit | does not fit | 17.3 (354) | 24.9 (404) | **30.1** (505) | + 21 % |
| GPT-OSS 20B MXFP4, with patch 6 | does not fit | does not fit | 61.7 (990) | 83.1 (1126) | **102.6** (1415) | + 23 % |

- **Both cards on every layer was the fastest way everywhere,** for stock llama.cpp too. "Gain" is against that.
- **Against half the layers each** the gain is 31 to 96 %. That is what llama.cpp does with two cards unless you tell it otherwise, so part of it is llama.cpp's own `-sm tensor`.
- **The size of the processor hardly mattered.** The tenth PC has a Core i9-7960X with 16 cores and 8 lanes per card, the first one with Quadros a Xeon W-2123 with 4 cores and 16 lanes. Writing came out level, reading was 5 to 10 % slower with 8 lanes. The Core i3 with two cores was enough for two GTX 1070 Ti, but it needed 23 minutes to build llama.cpp.
- **The two GTX 1060 with 6 GB cannot reach each other's memory,** their driver says, and they hang on two different processors. Patch 1 goes through the PC's memory, so it works there too. GPT-OSS is too big for them, so they got a second Gemma instead. The pairs of GTX 1080 and GTX 1070 Ti cannot do it either. On the PC with the 3 GB ones and on the tenth PC our small test for the direct way got stuck, we don't know why. The patches ran there without trouble.
- **The same script on our own two 1080 Ti,** native Linux: 80.5 and 100.3 for Qwen 3.5 4B, 109.8 and 134.6 for GPT-OSS. Gemma was not part of that run, the 35.5 and 45.6 on the front page are from the [first round](#speed).
- **On one Tesla P100 the patches bring nothing we could measure,** because patches 3 and 6 leave it out. All of its gain comes from the two cards working together.
- **On one card patch 3 brings less here** than on our 1080 Ti: 4 to 11 %, against 10 to 17 % there on native Linux. The Titans ran with a lowered power limit, which may be part of it. We did not look into the others.
- **GPT-OSS did not get faster on one card,** because patch 3 does not know its format.
- **The answers,** Qwen 3.5 4B, 1,024 tokens one at a time: with every patch, on one card and on both, mean KLD 0.000001 at most and the same top token in 100 %, on nine of the ten PCs. With 3 GB the model does not fit on one card, so there it was checked on both only.
- **On the Tesla P100 it was 99.804 %** with both cards, one token of 510. That comes from the test: llama.cpp saves the reference rounded to 16 bits, and two tokens that are nearly level can then change places. Compared with itself, with patches 2, 3, 5 and 6 off both times, the reference gives the same 99.804 %.
- **One more pair gave no numbers.** On a PC with two GTX 1080 Ti, copies straight from card to card arrived wrong, in both directions, while copies through the PC's memory were right. The answer test gave no result there, not even with plain llama.cpp on one card, and we gave that PC up. The IOMMU, a protection for the PC's memory, can cause such wrong copies. We have not proven that it did here. It was on there, and also on the two PCs where our test got stuck. It was off on the first PC with Quadros and on the one with the Tesla P100, where the same copies were right.

### With patches 7 to 12

Two more pairs on 24 December 2026, native Linux in a container, driver 580, CUDA 12.8, 16 lanes per card. Writing in tokens per second, reading speed in brackets, two runs each, in turns:

| | GTX 1080 Ti at 150 W, Qwen 3.5 4B Q6_K | the same, Gemma 4 12B Q6_K | GTX 1070 Ti at 130 W, Qwen 3.5 4B Q6_K | the same, Gemma 4 12B Q6_K |
| --- | ---: | ---: | ---: | ---: |
| one card, stock | 57.4 (1074) | 21.4 (402) | 46.5 (950) | does not fit |
| half the layers each, stock | 64.7 (1167) | 24.1 (427) | 47.9 (972) | 17.4 (361) |
| both on every layer, stock | 71.8 / 71.6 (1784) | 32.2 / 32.1 (657) | 60.4 / 60.4 (1474) | 25.6 / 25.6 (538) |
| both on every layer, all patches | **107.5 / 107.2** (2056) | **49.6 / 49.4** (746) | **83.3 / 83.2** (1615) | **36.1 / 36.1** (605) |
| gain | + 50 % | + 54 % | + 38 % | + 41 % |

- **Here patch 8 is in the stock rows,** because it has no switch.
- **The gain is bigger than on our own cards when the power is held low.** Patches 11 and 12 alone took 10.4 % off the time per token with Gemma on the GTX 1080 Ti, at the same 150 W, and the clocks went up by 9 to 11 %.
- **The words Gemma repeats** are the same in 600 of 600 with and without patches 11 and 12, on both pairs. [More about the answers](#with-patches-7-to-12-1).

### NCCL on the rented cards

**NCCL worked on none of the eight PCs where we tried it. On seven it stopped.** It was installed in the container, so llama.cpp used it by itself, and every run with both cards on every layer and patches broke off. On the P40 and the GTX 1070 we kept this message:

```
CUDA error: unhandled cuda error (run with NCCL_DEBUG=INFO for details)
  current device: 1, in function ggml_backend_cuda_comm_allreduce_nccl at ggml-cuda.cu:1587
  ncclGroupEnd()
```

NCCL starts without a complaint and fails at the first sum. On the Quadros we asked it for more, and the reason it gave is `Cuda failure 'named symbol not found'`. It was NCCL 2.32.7 made for CUDA 13, and CUDA 13 dropped these cards. On our own PC the same version made for CUDA 12 works. So the code for these cards is very likely missing in the edition for CUDA 13. We have not tried the other edition on a rented PC.

On the eighth, with the Tesla P100, it did not start: `CUDA driver version is insufficient for CUDA runtime version`. That PC has driver 550. llama.cpp then used its own way of adding up by itself and wrote 71.4 with Qwen 3.5 4B and the other patches, against 74.5 with patch 1.

Two other ideas are ruled out: keeping NCCL from going straight from card to card (`NCCL_P2P_DISABLE=1`) gave the same error, and one of the containers had 94 GB of shared memory. All numbers above were made with `GGML_CUDA_ALLREDUCE=internal`, which picks patch 1.

## Somebody else's cards

[jtablerd](https://github.com/jtablerd) ran `tests/share.sh` once per model and sent the results on 30 December 2026 ([#1](https://github.com/Hans-Kaufmann/Second-Wind/issues/1)). We did not measure any of this ourselves.

Two GTX 1080 Ti, an EVGA SC2 and a Founders Edition, each on PCIe 3.0 x8. Both set to 180 W and not overclocked. The highest single readings were 259 and 208 W, which they describe as short spikes. The script doesn't record the average, so we can't say how well the limit held. Intel Core i7-8700K, native Linux (Ubuntu 24.04 in a container), driver 580.196.11, llama.cpp b13448 with the patches. At most 71 C and 60 C.

Writing speed in tokens per second, reading speed in brackets. "Gain" is Second.Wind against the fastest stock way. A dash means that the model does not fit on one card. "Stock" in this table is the patched build with all switchable patches off. Patches 4 and 8 have no switch.

| | one card, stock | one card, all patches | half the layers each, stock | both on every layer, stock | both on every layer, all patches | gain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen 3 VL 8B, Q4_K_M | 45.3 (852) | 52.2 (847) | 48.0 (881) | 63.8 (940) | **83.7** (1199) | + 31 % |
| Qwen 3 8B, Q4_K_M | 46.9 (864) | 54.4 (863) | 48.0 (888) | 64.3 (1018) | **85.6** (1317) | + 33 % |
| Qwen 3.5 9B, Q4_K_M | 43.8 (857) | 47.4 (855) | 44.6 (884) | 60.7 (1084) | **76.2** (1377) | + 26 % |
| Gemma 4 12B, Q4_K_M | 28.0 (549) | 33.4 (548) | 30.0 (564) | 38.6 (672) | **52.9** (867) | + 37 % |
| Groot 19B-A3B, Q4_K_M | - | - | 79.9 (1363) | 60.9 (1529) | **88.4** (1965) | + 11 % |
| GPT-OSS 20B, MXFP4 | - | - | 89.4 (1441) | 97.4 (1759) | **137.6** (2162) | + 41 % |
| Muse Glimmer 30B, Q4_K_S | - | - | stops | 24.8 (362) | **32.0** (434) | + 29 % |
| Gemma 4 26B-A4B, Q4_K_M | - | - | 65.4 (1262) | 62.0 (1152) | **85.3** (1541) | + 30 % |
| Nemotron 3 Nano 30B, Q4_0 † | - | - | 97.6 (1339) | 101.4 (1618) | **135.3** (2013) | + 33 % |

† with the pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220), in every column.

- **From one card to two:** the four models that fit on one card write 1.7 to 1.9 times as fast with both cards and the patches as with one card and stock llama.cpp. Against one card with the patches it is about 1.6 times.
- **Muse Glimmer stops with half the layers on each card,** with `too many resources requested for launch`. That is [the known bug in b13448](#every-mode-before-patch-5). It does the same on our cards, with and without our patches.

**Long answers, with and without a helper file.** The same two cards with Gemma 4 26B, UD-Q4_K_XL, temperature 0.4, in tokens per second:

| | writing |
| --- | ---: |
| stock b13448, half the layers each | 57 |
| stock with an MTP helper file, half the layers each | 36 |
| stock with an MTP helper file, both on every layer | stopped on the second chat |
| Second.Wind | 77 |
| Second.Wind with an MTP helper file | **91** |

## Four cards

On the same two evenings we also rented four PCs with four cards each. Patch 1 only knows two cards. With four, llama.cpp goes back to its own way of adding up by itself, so only the other patches are at work. The GTX 1080 Ti ran with patches 1 to 5, the others with 1 to 6. Native Linux in a container, driver 580, without NCCL. Writing in tokens per second, reading speed in brackets, one run of three repetitions each:

| four cards, model | layers shared out, stock | layers shared out, patched | all on every layer, stock | all on every layer, patched | gain |
| --- | ---: | ---: | ---: | ---: | ---: |
| Quadro P4000, Qwen 3.6 35B-A3B UD-Q6_K, 27.3 GiB | 37.0 (641) | 42.0 (645) | 29.7 (1034) | **45.3** (1020) | + 22 % |
| GTX 1070, Qwen 3.6 35B-A3B UD-Q6_K, 27.3 GiB | 42.6 (766) | 45.2 (776) | 27.0 (575) | **45.3** (571) | + 6 % |
| GTX 1070, one card on 4 lanes, the same model | 39.2 (778) | **43.4** (789) | 27.2 (687) | 35.9 (684) | + 11 % |
| Quadro P4000, GPT-OSS 20B MXFP4, 11.3 GiB | 47.9 (703) | 60.5 (709) | 52.3 (1507) | **87.5** (1476) | + 67 % |
| GTX 1070, GPT-OSS 20B MXFP4, 11.3 GiB | 54.0 (850) | 63.9 (850) | 48.7 (698) | **85.4** (697) | + 58 % |
| GTX 1080 Ti, GPT-OSS 20B MXFP4, 11.3 GiB | 81.1 (1319) | not tested | 49.4 (1825) | **102.4** (1816) | + 26 % |
| GTX 1080 Ti, Qwen 3.5 4B BF16, 7.8 GiB | 35.9 (779) | not tested | 40.1 (1339) | **52.9** (1333) | + 32 % |
| GTX 1080 Ti, Gemma 4 12B BF16, 22.2 GiB | 14.0 (269) | not tested | **26.5** (505) | 26.3 (504) | none |

"Gain" is the fastest patched way against the fastest stock way. GPT-OSS on the Quadros is the average of three runs.

- **A model that fits on two cards is better off on two.** Two Quadros wrote 94.5 with GPT-OSS, four wrote 87.5. Two GTX 1070 wrote 90.3, four wrote 85.4. Two of our own GTX 1080 Ti wrote 134.6, four rented ones 102.4. The PCs and power limits differ, so this is only a rough comparison. With two cards, patch 1 helps as well.
- **Look at the lanes.** In one PC with four GTX 1070, one card had only 4 of its 16 lanes. With all cards on every layer that PC wrote 35.9 instead of 45.3. With the layers shared out it hardly mattered, 43.4 against 45.2. The two PCs also have different processors.
- **We don't know why the Quadros read so much faster** with all cards on every layer, 1,020 against 571 tokens per second with Qwen 3.6 and 1,476 against 697 with GPT-OSS. The PC around them is different too.
- **The answers,** Qwen 3.6 and GPT-OSS, 512 tokens one at a time, with patches against without: mean KLD 0.000001 at most and the same top token in 100 %. On the GTX 1070 that was checked with the layers shared out and with all four cards on every layer, on the Quadros only with the layers shared out. The four GTX 1080 Ti were not checked.
- Processors: EPYC 7402P (Quadro P4000), Xeon E5-2630 v4 (GTX 1070 and GTX 1080 Ti), Xeon E5-2630 v3 (GTX 1070 with the 4 lanes). Power limits: 90 W for the Quadros, 130 W for the GTX 1070.

## Patch 2 alone, and NCCL

Two fair questions about sharing every layer: how far does patch 2 get by itself, with half the layers on each card? And is patch 1 needed at all, when llama.cpp can also use NVIDIA's own library for adding up, NCCL? It does that by itself when NCCL was installed at build time, on Linux and under WSL2. Measured in the night to 22 December 2026 under WSL2, with SLI on. On native Linux [the answers are different](#second-round-four-models). 512 tokens read, 128 written, all versions taking turns. Tokens per second while writing, the middle run, with the lowest and highest in brackets, and reading speed at the end:

| 8 runs each | Nemotron 3 Nano 30B † | GPT-OSS 20B |
| --- | ---: | ---: |
| half the layers each, stock | 64.3 (52.5 to 68.5), 1616 | 67.4 (44.4 to 68.9), 1746 |
| half the layers each, **patch 2 alone** | **95.3** (94.8 to 95.9), 1611 | 87.3 (86.1 to 87.7), 1727 |
| both on every layer, patches 1 and 2 | **96.6** (83.3 to 104.4), 2498 | **105.5** (82.4 to 114.2), 2710 |

| 10 runs each | Nemotron 3 Nano 30B † | GPT-OSS 20B | Qwen 3.5 4B |
| --- | ---: | ---: | ---: |
| half the layers each, stock | 63.7 | 67.3 | 62.5 |
| both on every layer, NCCL | 22.6 | 23.5 | 20.0 |
| both on every layer, patch 1 | 25.4 | 26.9 | 21.7 |
| both on every layer, NCCL and patch 2 | 86.2 (56.0 to 94.0) | 98.7 (87.3 to 102.4) | 70.4 |
| both on every layer, patches 1 and 2 | 88.2 (57.0 to 100.6) | 104.5 (67.0 to 110.8) | 68.4 |

† with the pull request [#32220](https://github.com/ggml-org/llama.cpp/pull/32220), in every row.

- **Most of the writing speed comes from patch 2.** On Nemotron it gets there alone, and more steadily. On GPT-OSS, sharing every layer adds another 21 %.
- **Sharing every layer reads about 55 % faster,** and patch 2 does not change that.
- **NCCL and patch 1 are about level under WSL2.** Where NCCL works, you hardly need patch 1 there. On the [rented cards](#rented-cards) it did not work, very likely because it was the edition for CUDA 13. NCCL 2.32.7 goes through the PC's memory by itself, like patch 1. Forced onto the direct way from card to card (`NCCL_P2P_LEVEL=SYS`) it was not faster in 6 runs: 82.2, 100.0 and 69.9 with patch 2, for the three models in the same order.
- **The answers stay the same with NCCL,** with and without patch 2: mean KLD 0.000000, maximum 0.000058, same top token in 100 % (Nemotron and GPT-OSS, 2,048 tokens, sums sent in full).
- The first table on this page has our lowest of several runs against one clean run of llama.cpp. In turns, as here, sharing every layer comes to x 1.4 and x 1.5 for Nemotron and x 1.6 twice for GPT-OSS.

## SLI on or off

You don't need SLI for these patches, but it makes a difference. All the numbers from Windows on this page were made with SLI switched on in the driver, unless it says otherwise. In the night to 22 December 2026 we switched it on, off, on and off again, and ran the same tests each time, at the same clocks. Tokens per second while writing, average of six passes, with the lowest and highest pass in brackets:

| | SLI on | SLI off |
| --- | ---: | ---: |
| Qwen 3.5 4B, the second card alone | 78.0 | 77.9 |
| Qwen 3.5 4B, both on every layer | **86.5** (81 to 89) | 73.5 (70 to 75) |
| GPT-OSS 20B, both on every layer | **102.2** (88 to 110) | 83.8 (69 to 92) |
| Nemotron 3 Nano 30B, both on every layer | **97.7** (93 to 101) | 85.7 (73 to 91) |

And in turns with the simpler way, the middle one of 6 to 8 runs:

| | SLI on | SLI off |
| --- | ---: | ---: |
| Nemotron, half the layers each, patch 2 alone | 95.3 | **93.1** |
| Nemotron, both on every layer, patches 1 and 2 | **96.6** | 85.8 |
| GPT-OSS, half the layers each, patch 2 alone | 87.3 | 86.4 |
| GPT-OSS, both on every layer, patches 1 and 2 | **105.5** | 88.4 |

- **It matters when both cards work on every layer.** They wrote 12 to 18 % slower with SLI off, both times. Phi-4, added later, lost 6 %: 40.3 with SLI on, 38.0 with it off. Half the layers on each card hardly changes.
- **The first card alone is slower too,** by 4 %: Qwen 3.5 4B wrote 78.0 with SLI on and 75.0 with it off, the middle of four and five runs. This page used to say that one card alone does not change. We had only measured the second one, and Gemini, an AI by Google, noticed that.
- **We know only part of the reason.** The patches don't use the direct way between the cards, and a small program that only plays through the adding up shows almost no difference. [What we found on 31 December](sli-and-the-sums.md).
- **Reading is not faster with SLI on.** With the patches it is about the same. Stock llama.cpp with both cards on every layer even read the 4B model faster with SLI off, 2,178 against 1,717 tokens per second.
- **Two other things changed with SLI off:** the first card read its own memory at about 380 GB/s instead of 405, which fits the 4 % above, and the driver did not let the cards read each other's memory.
- **An earlier, smaller test** on 21 December pointed the same way, but less: 7 % for the 4B model, 2 % for Gemma 4 12B Q6_K.
- **With SLI off there is more room:** Windows then used nothing on the card without the monitor, before about 0.4 GB.
- Without a running program both cards took the same power either way, 76 and 81 W, with their clocks locked.

## Unsloth's engine

The engine of Unsloth's app, b13171-mix-ed41b12, in their version for older cards. It is built on llama.cpp and was run in the same place with the same commands. Writing speed in tokens per second, reading speed in brackets.

| model | one card | half the layers each | both on every layer |
| --- | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K | 62.4 (1735) | 55.7 (1712) | 11.2 (1680) |
| Gemma 4 12B Q4_K_M | 30.6 (694) | 28.4 (689) | 8.2 (658) |
| Gemma 4 12B Q6_K | 26.1 (638) | 23.9 (634) | 8.1 (637) |
| Hermes 4 14B Q6_K | does not fit | 21.8 (544) | 10.3 (619) |
| Relic-Y2K 20B Q4_K_M | does not know this model |  |  |
| Qwen 4 35B-A3B Q4_K_S | not tried | 20.5 (156) | 5.4 (225) |

### Unsloth's engine with our patches

Patches 1, 2 and 4 go into their source as they are, patch 3 had to be adapted, and patch 5 is not needed there. `patches/unsloth` has all of it as one file. On one card the two gains add up. On two cards the versions took turns, four runs each, still without patch 5:

| model | one card, with the patches | both cards, Second.Wind | both cards, Unsloth with the patches |
| --- | ---: | --- | --- |
| Qwen 3.5 4B Q6_K | 77.6 | 64.0 (67.4, 68.2, 66.4, 54.0) | 89.5 (90.7, 90.5, 88.8, 87.9) |
| Gemma 4 12B Q4_K_M | 39.2 | 45.2 (47.2, 45.0, 45.5, 43.1) | 48.5 (49.5, 48.2, 48.1, 48.3) |
| Gemma 4 12B Q6_K | 31.8 | 41.6 (40.7, 41.3, 42.2, 42.3) | 43.1 (43.1, 43.2, 43.0, 42.9) |

Hermes gave 44.5 and Qwen 35.2 on two cards, in one run each. This was before patch 5. Most of the difference was one idea, which [patch 5](#what-patch-5-brings) brings over. Their answers stay the same with and without the patches (mean KLD 0.000000, same top token in 100 %), and the MTP helper file works.

Unsloth's engine can also let the cards write straight into each other's memory when they add up their halves. It was only written for newer cards. The patch opens it for GTX 10, where it passes their own check of every number. With every sum started on its own it was not faster here, 35.5 against 36.5 us for 32 KiB, and it stays off unless it is. Inside a CUDA graph it does halve the cost of a sum, but that is only [about 0.2 ms per token](what-we-learned.md#what-did-not-work). It needs SLI switched on.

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

The same in the evening with patch 5 as well: two cards 40.6, 40.5 and 40.4, with the helper file 47.9, 75.6 and 47.0. One card with stock llama.cpp gave 24.7, 24.8 and 24.9 that evening, and 36.1, 55.6 and 35.8 with the helper file.

Four chats at once, added up: one card 72.3, one card with graphs 73.2, two cards internal 64.0, two cards internal with graphs 99.6, the same with Q6_K 96.5. With all patches in the evening: 100.3, against 72.7 on one card.

These are the numbers with patches 1 to 5. [With all twelve](#what-patches-7-to-12-bring) two cards write 48.6, up to 102 with the helper file, and 131 for four chats at once.

## Comparing the answers

`llama-perplexity`, one token at a time (`-ub 1`), 512 tokens per chunk, full-size sums between the cards. The reference of each row is the same mode without the patch in question.

| run | chunks | mean KLD | maximum KLD | same top token |
| --- | ---: | ---: | ---: | ---: |
| Gemma, two cards, graphs | 3 | -0.000000 | 0.000051 | 100 % |
| Gemma, one card, graphs | 2 | -0.000001 | 0.000060 | 100 % |
| Qwen 4 35B-A3B, first 20 of 41 layers, two cards, graphs | 2 | 0.000000 | 0.000004 | 100 % |
| Gemma, two cards, graphs, Q6_K | 2 | -0.000000 | 0.000051 | 100 % |
| Gemma, one card, graphs, Q6_K | 2 | -0.000001 | 0.000060 | 100 % |
| Qwen 4 35B-A3B, first 20 of 41 layers, two cards, graphs, Q6_K | 2 | 0.000000 | 0.000004 | 100 % |

Patch 5, with the reference made by the same mode without it, 2 chunks each. With one card, llama.cpp's own way was switched off, so that patch 5 had something to do:

| run | mean KLD | maximum KLD | same top token |
| --- | ---: | ---: | ---: |
| Qwen 3.5 4B Q6_K, two cards | -0.000000 | 0.000053 | 100 % |
| Qwen 3.5 4B Q6_K, one card | 0.000001 | 0.000054 | 100 % |
| Gemma Q4_K_M, two cards | 0.000000 | 0.000056 | 100 % |
| Gemma Q4_K_M, one card | -0.000000 | 0.000050 | 100 % |

Three real questions to Gemma Q6_K on two cards also gave the same text with and without patch 5, with and without the helper file.

Patch 1 against the generic way, reading 512 tokens at a time, measured the day before at lower clocks. The reference is one card:

| run | mean KLD | same top token |
| --- | ---: | ---: |
| one card, reading 256 at a time instead | 0.050005 | 95.294 % |
| two cards, generic | 0.085134 | 94.510 % |
| two cards, internal, full-size sums | 0.085134 | 94.510 % |
| two cards, internal, default (16-bit sums) | 0.111609 | 93.211 % |

So patch 1 changes nothing compared with the generic way. The difference from one card comes from splitting the work, and is of the same kind as the one you get from reading in smaller pieces.

### With patches 7 to 12

All twelve patches, native Linux, both cards on every layer, 1,024 tokens one at a time, sums sent in full. The reference is plain llama.cpp in the same mode, for Nemotron the build with patches 1 to 6. The last column is a yardstick without any of our code: the same reference against itself, with llama.cpp's joining of small steps switched off (`GGML_CUDA_DISABLE_FUSION=1`). Mean KLD, and how often the most likely token is the same (an empty field was not measured):

| | patches 1 to 6 | all patches | yardstick |
| --- | ---: | ---: | ---: |
| GPT-OSS, Dark Champion, Qwen 4, Qwen 3.5 9B, Nemotron | | 0.000000, 100 % | |
| Phi-4 14B Q8_0 | 0.000000, 100 % | 0.000038, 99.80 % | 0.000000, 100 % |
| Relic-Y2K 20B Q4_K_M | 0.000000, 100 % | 0.000064, 99.61 % | 0.000297, 98.63 % |
| Devstral Small 2 24B Q6_K | 0.000001, 99.80 % | 0.000229, 97.65 % | 0.000001, 99.80 % |
| Qwen 3.5 4B Q6_K | 0.000000, 100 % | 0.000471, 98.43 % | 0.000402, 98.63 % |
| Hermes 4 14B Q6_K | 0.000000, 100 % | 0.000503, 97.85 % | 0.000466, 97.65 % |
| Muse Glimmer 1.5 30B Q4_K_M | | 0.000555, 100 % | |
| AREX-2 27B Q4_K_M | 0.000001, 100 % | 0.000684, 99.02 % | 0.000580, 98.63 % |
| Qwen 3.6 35B-A3B Q4_K_S | 0.000000, 100 % | 0.005902, 95.50 % | 0.004005, 95.50 % |
| Gemma 4 12B Q4_K_M | 0.000000, 100 % | 0.058776, 93.54 % | 0.135366, 91.98 % |
| Gemma 4 12B Q6_K | 0.000000, 100 % | 0.097944, 92.56 % | 0.127938, 90.22 % |

- **For Phi-4 and Devstral that yardstick says little,** because switching the joining off changes almost nothing there. So we took another one, again plain llama.cpp only: half the layers on each card against both cards on every layer. Phi-4 then differs by 0.000248 (99.02 %) and Devstral by 0.000244 (97.85 %). For Qwen 3.5 4B it is 0.000454 (97.65 %) under WSL2, where all patches gave 0.000479 (98.43 %).
- **Which patch it is:** the first patch 8 for Phi-4 (with the one of 28 December it gave the same digits as plain llama.cpp at all three lengths we tried), patch 11 for Devstral and Qwen 3.5 4B, patches 9 and 11 for Gemma. We switched them one at a time. For the other models we did not look. Patch 11 only does this while a model writes: when Qwen reads 512 tokens at a time, the numbers are the same with and without it.
- **Gemma 4 is a special case.** It can't write plain text outside its chat format, so it guesses, and a guess flips at the smallest rounding. In its chat format it read 6,000 tokens and repeated 600 of them, on two rented Titan Xp with and without patches 7 to 9, and on two GTX 1080 Ti and two GTX 1070 Ti with and without patches 11 and 12: the same word in 600 of 600 each time.
- **In real chats** the texts of Qwen 3.5 4B and Gemma came out worded differently with patches 1 to 6 and with all twelve. Those of Qwen 3.5 9B were the same. Patch 12 on and off gave the same texts.

### Two standard tests

Gemma 4 12B Q6_K ([the community version](#the-files)), WSL2, 25 December. The questions are 300 of the 1,319 in [GSM8K](https://huggingface.co/datasets/openai/gsm8k) (school maths), drawn at random, and all 164 in [HumanEval](https://huggingface.co/datasets/openai/openai_humaneval) (short Python programs, which are then run). Every round got the same questions, at temperature 0, without letting the model think first.

| Right answers | Maths (300) | Programming (164) | Together (464) |
| --- | ---: | ---: | ---: |
| Plain llama.cpp, first round | 289 (96.3 %) | 158 (96.3 %) | 447 |
| Plain llama.cpp, second round | 287 (95.7 %) | 159 (97.0 %) | 446 |
| All twelve patches | 287 (95.7 %) | 158 (96.3 %) | 445 |

- **Question by question:** the two plain rounds disagree on 7 of the 464, right in one and wrong in the other. The patches disagree with them on 2 and on 7.
- **Word for word:** 274 answers are the same in both plain rounds. With the patches, 272 and 274 are the same as in plain llama.cpp. The rest are worded differently.
- **One question went against the patches:** plain llama.cpp got it right both times, with the patches the model slipped in a division. Three others were right with the patches and wrong in the second plain round.
- **How it was run:** `llama-server` with two chats at once and 4,096 tokens per server. Plain llama.cpp ran as two copies of the model, one per card, which shared the list. With the patches it was one copy on both cards.
- **How it was marked:** with the wording of the questions and the program checks from llama.cpp's own [llama-eval](https://github.com/ggml-org/llama.cpp/tree/b13448/examples/llama-eval). The maths we marked ourselves, because that version of the tool reads an answer like 2,125 as 2. The official solutions all passed our marking, and empty programs all failed.
- **What it can't show:** this is one model, and both tests are easy for it, so a small difference would not be seen. The scores can't be compared with official ones.
- **For a long list like this, two plain copies are faster:** they took 30 and 28 minutes, one copy with the patches took 50. The patches are made for one copy on both cards. 19 of those 50 minutes were pauses in which a finished chat was put away. [Patch 13](#what-patch-13-brings), written afterwards, makes them much shorter. The long test has not been repeated with it.

## LoRA files and very long chats

26 December 2026, WSL2. The LoRA files were small random ones made for this test, not trained ones.

- **Both cards on every layer: it stops when it starts,** in `ggml-backend-meta.cpp` with `GGML_ASSERT(ret.axis != GGML_BACKEND_SPLIT_AXIS_UNKNOWN)`. Plain llama.cpp b13448 does the same with Qwen 3.5 4B. With our build it was the same for Gemma 4 12B and Hermes 4 14B, with the switches on and off.
- **Half the layers on each card, Qwen 3.5 4B:** works with all patches on. Switching the LoRA on, off and to half between questions gave the same answer again each time the strength was the same.
- **One card, all patches against none:** mean KLD 0.0006 with Qwen 3.5 4B and 0.051 with Gemma. Without our patches, reading in one go instead of word by word already gives 0.0006 and 0.119.
- **Chats longer than the memory** (`--context-shift`, 512 tokens): Gemma and Hermes dropped the oldest part two to four times without an error. After several times the text starts to repeat itself, with plain llama.cpp too. With Qwen 3.5 4B llama.cpp switches this off and stops when the memory is full.

## The parts on their own

| | before | after |
| --- | ---: | ---: |
| adding up 4,096 numbers across the cards (`test-backend-allreduce perf`) | 494 us | 45.5 us |
| 1,300 tiny jobs on each card, started one by one / as graphs of 13 | 53 to 99 ms | 6 to 12 ms |
| Q6_K matrix of 15,360 x 3,840, model data read per second | 267 to 297 GB/s | 329 to 359 GB/s |

The last row varied from run to run. For small matrices the new calculation is about even, and slower for very small ones.

## Power

Recorded with HWiNFO, one reading per second, during the run over several models, before patch 5. Only the seconds in which the cards were writing are counted. The processor's number comes from the sensor on the ASUS board. Memory, drives, fans and the losses in the power supply are not included.

| Gemma 4 12B, Q6_K | tokens per second | first card | second card | processor | together | energy per token |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| one card, stock | 23.6 | 247 W | 77 W | 85 W | 409 W | 17.3 J |
| one card, patched | 30.6 | 288 W | 77 W | 87 W | 452 W | 14.8 J |
| half the layers each, stock | 23.5 | 152 W | 169 W | 83 W | 404 W | 17.2 J |
| both on every layer, stock | 7.5 | 109 W | 105 W | 84 W | 298 W | 39.7 J |
| both on every layer, patched | 40.5 | 224 W | 224 W | 84 W | 532 W | 13.1 J |

| Gemma 4 12B, Q4_K_M | tokens per second | first card | second card | processor | together | energy per token |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| one card, stock | 29.4 | 252 W | 77 W | 81 W | 410 W | 13.9 J |
| one card, patched | 36.5 | 276 W | 75 W | 83 W | 434 W | 11.9 J |
| half the layers each, stock | 27.4 | 157 W | 171 W | 85 W | 413 W | 15.1 J |
| both on every layer, stock | 7.5 | 103 W | 100 W | 85 W | 288 W | 38.4 J |
| both on every layer, patched | 44.9 | 208 W | 204 W | 86 W | 498 W | 11.1 J |

Sharing every layer draws more power, but it is done so much sooner that a token costs about a fifth to a quarter less than on one card with stock llama.cpp.

That comparison includes the card with nothing to do, which still takes about 75 W here because its clocks are locked. Without the lock each card idles at about 60 W on this PC, with SLI switched on. Sharing would then still need the least energy per token, but only just: 13.1 against 14.2 J for Q6_K, and 11.1 against 11.5 J for one card with the patches and Q4_K_M. If your second card idles well below that, one card with the patches may be the cheaper way.

The processor hardly notices the difference. It takes about 82 W when no test is running, and 83 W on average during the tests, with a short peak of 124 W. The highest value of the night, 148 W, came from compiling the code.
