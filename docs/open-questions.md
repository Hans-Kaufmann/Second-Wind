# Open questions

[Back to the front page](../README.md)

Things we ran into that we can't fully explain yet. For each one: what we saw, what we checked, what is still open, and which test could settle it. If you can answer one of them, please open an issue.

| question | where it stands |
| --- | --- |
| [How did ChatRTX run with two GTX 1080 Ti in the PC?](#1-nvidias-chatrtx-with-two-gtx-1080-ti-in-the-pc) | partly explained |
| [What does a small third card add?](#what-a-small-third-card-adds) | measured, for one simple job |
| [Why do chats get faster with SLI switched on?](#2-why-do-chats-get-faster-with-sli-switched-on) | measured several times, cause unknown |
| [Can the SLI bridge carry data?](#3-can-the-sli-bridge-carry-data) | wires found on both cards, sending only simulated |

## "Not supported" can mean three things

1. **The software is missing.** The card could do the work, but the code was never written, compiled or switched on for it. Most of the patches in this repo are about this.
2. **The software refuses.** A program or driver checks the card and stops.
3. **The hardware can't.** GTX 10 cards have no tensor cores, for example.

From the outside they can look the same, and more than one can be true at once.

## 1. NVIDIA's ChatRTX with two GTX 1080 Ti in the PC

**What we saw.** In May 2025 this PC had a third card, an RTX A400 with 4 GB, between the two GTX 1080 Ti. NVIDIA's ChatRTX 0.5.0 ran without any changes, and all three cards showed some load. Without the A400 the app still opened, but the AI did not answer. Nothing was logged at the time, and we no longer know which model it was.

**What we checked in December 2026:**

- **We found no "RTX only" check that stops the AI,** in the parts of the [source code](https://github.com/NVIDIA/ChatRTX) we read. The installer is not part of it, so we can't speak for that.
- **There is a memory check, and it asks one card only.** The app hides every model that needs more memory than card 0 has ([verify_model_install.py](https://github.com/NVIDIA/ChatRTX/blob/release/0.5.0/ChatRTX_APIs/ChatRTX/model_manager/verify_model_install.py), lines 194 to 218). Mistral 7B is listed with 8 GB. An A400 as card 0 would hide it, a GTX 1080 Ti would show it.
- **The model code we looked at can't run on a GTX 1080 Ti.** ChatRTX uses TensorRT-LLM 0.9.0. NVIDIA's Windows file for it holds no machine code for GTX 10 (sm_61), and nothing the driver could translate for it. It does hold code for the A400 (sm_86). We did not look inside the other libraries ChatRTX uses.

So at least one thing in the way was missing software. We don't know whether there are more, or how well GTX 10 cards would do the job if somebody built it for them.

<details>
<summary>The file, and how to repeat the check</summary>

- `tensorrt_llm-0.9.0-cp310-cp310-win_amd64.whl` from pypi.nvidia.com, 719,835,942 bytes
- SHA-256 `8ea1452184a4bcd99e0072351629feb42e9c1989319b4cb5356f427d8b80a9c6`, the same as NVIDIA lists
- `python3 tests/list_architectures.py FILE` only reads the file, it doesn't install or run anything. We tried it first on two of our own builds, where the answer was known.

| library in the file | CUDA bundles | each one holds code for |
| --- | ---: | --- |
| nvinfer_plugin_tensorrt_llm.dll | 101 | sm_80, sm_86, sm_89 |
| tensorrt_llm.dll | 26 | sm_80, sm_86, sm_89 |
| th_common.dll | 5 | sm_80, sm_86, sm_89 |

The first library also has separate pieces outside these bundles, for sm_70, sm_80, sm_86, sm_89 and sm_90. There is none for sm_61, and translatable code (PTX) only for sm_70, which is newer than GTX 10 too.
</details>

**Still open:**

- **Which card was card 0?** The engine uses CUDA card 0 ([model_runner.py](https://github.com/NVIDIA/TensorRT-LLM/blob/v0.9.0/tensorrt_llm/runtime/model_runner.py), line 425), so for the engine that should have been the A400. The memory check asks another library, NVML, for its card 0. The two libraries can number the cards differently. If the memory check saw a GTX 1080 Ti and the engine saw the A400, everything would fit, but we have not seen that this is what happened.
- **What did the GTX cards do?** Our guess is the document search, which runs on PyTorch.
- **Did the model fit on the A400?** We don't know which one it was. If it needed more than 4 GB, part of it may have been in system memory.

**The test:** the same model and question with the A400 alone, with one GTX 1080 Ti added, and with both.

- Write down which card each library calls card 0. The PCI address tells them apart.
- Record memory, load and the kernels that run, for each card. Memory use alone is not enough, a card can hold data without calculating anything.

ChatRTX was discontinued in January 2026, so it is not certain that it can still be installed.

### What a small third card adds

For a simple job we do have numbers. GPUPI 3.3 calculates digits of pi and hands out separate pieces of work to every card. Same PC, spring 2025:

| cards | highest graphics clock | time for 32B | work done per second |
| --- | ---: | ---: | ---: |
| one GTX 1080 Ti | 2,025 MHz | 547.2 s | 1.00 |
| two GTX 1080 Ti | 2,050 MHz | 271.5 s | 2.02 |
| two GTX 1080 Ti and the A400 | 2,038 MHz | 237.4 s | 2.30 |

With the A400, 14.3 % more work got done per second. GPUPI says the A400 did 12.1 % of the work in that run. Take that away, and the two GTX cards alone should need 270.1 s. They really needed 271.5 s, half a per cent more. So the third card seems to have slowed them down very little, or not at all. Each time is a single run.

**This says little about chats.** The pieces of pi have nothing to do with each other. Two cards sharing a chat have to add up their halves about a hundred times per token.

## 2. Why do chats get faster with SLI switched on?

**What we saw.** Under WSL2, two cards that share every layer write 14 to 22 % faster with SLI switched on in the Windows driver. We switched it on, off, on and off again, and it came out the same way both times:

| | SLI on | SLI off | with SLI on |
| --- | ---: | ---: | ---: |
| Qwen 3.5 4B | 86.5 | 73.5 | + 18 % |
| GPT-OSS 20B | 102.2 | 83.8 | + 22 % |
| Nemotron 3 Nano 30B | 97.7 | 85.7 | + 14 % |

Tokens per second while writing. [All the numbers](results.md#sli-on-or-off), also for a fourth model that gained less.

**What probably isn't the reason:**

- **Different clocks.** They were the same.
- **The direct way between the cards.** It only works with SLI on, but the patches don't use it.
- **The adding up by itself.** A small program that only does that shows almost no difference.
- **Slower memory, at least not alone.** With SLI off, the first card read its own memory about 6 % slower and wrote 4 % slower by itself. That is a part of it at most.

Half the layers on each card hardly changes. So it seems to have to do with the two cards working closely together.

**Our guess, not tested:** SLI may change how the Windows driver groups the two cards, or how it queues and times the work for them. Nothing we measured says that the bridge itself carries any of our data.

**The tests:**

- **The same runs on native Linux, SLI on and off.** If the difference is gone there, it has to do with Windows, WSL2 or their drivers.
- **A timeline of both cards,** with SLI on and off. Do the calculations themselves get shorter, or only the waiting between them?
- **The cost of starting a job on both cards at once,** with SLI on and off (`tests/launch_cost.cu`).
- **The same runs with and without patch 2,** which starts the jobs in piles. If the difference is much bigger without it, the starting of jobs is the place to look.
- **SLI switched on with the bridge taken off,** if the driver allows it.

## 3. Can the SLI bridge carry data?

This has [its own page](sli-bridge.md). In short: the wires are there on both cards, and a test program is ready, but the step that sends something has only run on simulated cards.

## Who did what

The owner of this repo ran all the experiments of 2025 and noticed that every card was working, and switched SLI on and off for the tests of December 2026. Claude (Anthropic) ran those tests, read the source code, looked inside NVIDIA's file and wrote this page. ChatGPT (OpenAI) suggested looking inside that file, after doubting Claude's first idea that the model ran on a GTX 1080 Ti. It also found the old GPUPI results and reviewed this page.
