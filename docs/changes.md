# What changed, and when

[Back to the front page](../README.md)

## 1 January 2027

**[Patch 14](../patches/14-keep-the-plan.patch) is new.** llama.cpp made a new plan for the cards before every single word of Devstral, where most models keep theirs. Now Devstral keeps it too, and writes [17 % faster](results.md#what-patch-14-brings) under WSL2, with exactly the same scores. That is with both cards on every layer and our other patches. In plain llama.cpp with half the layers on each card it was only about 2 %. Not run on native Linux yet.

**The chart on the front page is new, and three gains in it are much smaller.** It showed each model on the system where it ran fastest. For Muse Glimmer, AREX-2 and Inkling that was WSL2, where plain llama.cpp is very slow with them. On native Linux they are as fast or faster now, so the gain is 27, 27 and 9 %, not 118, 113 and 78 %. Each system has its own chart now. [Fourteen models ran on native Linux again](results.md#fifth-round-fourteen-models-in-one-night), against a newer llama.cpp, and Inkling ran there for the first time.

**The faster sum is only for WSL2.** On native Linux [it costs about 1 %](sli-and-the-sums.md#on-native-linux).

`bench.sh`, `chat.sh` and `compare.sh` switch patch 14 off for everything that is called "stock".

## 31 December 2026

[SLI and the sums](sli-and-the-sums.md) is a new page. We looked for the reason why SLI makes chats faster, and found a change that helps with SLI on and off: 21 to 22 % faster with it off, in a prototype. It is not in the patches yet, and no patch has changed.

## 30 December 2026

[Open questions](open-questions.md) is a new page: how NVIDIA's ChatRTX ran with two GTX 1080 Ti in the PC, what a small third card added, and why chats get faster with SLI switched on. It comes with a small script that lists which cards the CUDA code in a file was built for. No patch has changed.

`compare.sh` and `share.sh` no longer leave an empty field when llama.cpp b13448 stops with `too many resources requested for launch`. They try again with `GGML_CUDA_DISABLE_FUSION=1` and put a star on that number. If a test gives no result for another reason, they now say why. [jtablerd](https://github.com/jtablerd) ran into it with the first results from somebody else ([#1](https://github.com/Hans-Kaufmann/Second-Wind/issues/1)), thank you!

Those results are [on the front page](../README.md#the-first-independent-results) now, with [the details here](results.md#somebody-elses-cards): nine models on two GTX 1080 Ti under native Linux, 11 to 41 % faster than llama.cpp in its fastest way.

## 28 December 2026

**Patch 10 is new, please use this one.** The first one could pick a word that was forbidden, if the same word had two biases. One way to get there is `ignore_eos` together with a small bias of your own on the word that ends an answer. llama.cpp gets this right without the patch, and now with it too. If you use no word biases, or only one for each word, nothing was wrong and nothing changes.

Our test scripts are stricter now. `answers.sh` says so when a run fails, `chat.py` shows each speed with its own text, and switches still set in your terminal no longer get into the comparison. The [bridge test](../tests/bridge/run.sh) stops at the first step that fails, and its simulation can no longer start the real thing. That second step has still never run on real cards. We know of no number on these pages that was wrong because of this.

ChatGPT found all of it by reading the thirteen patches and the tests.

[Inkling 2 Mini](results.md#a-model-that-loops) is the sixteenth model, and the first one that sends every word through some of its layers three times. It needs a newer llama.cpp and an open pull request by NoahOksuz. [Groot 19B-A3B](results.md#three-8-bit-models) is back on the page, with its numbers of 22 December. That makes seventeen.

**Patch 11 is new too.** It must not touch a table that is also read word by word. The first one went only by size and left out everything with more than 32,768 rows. A Q6_K model with a smaller vocabulary, and with its word table on a card, got nonsense from it without any warning. llama.cpp normally keeps that table with the processor, so it only happens if you move it yourself, for example with `-ot`. Now patch 11 leaves the word table alone by its name, whatever its size. We tested that under WSL2 with a tiny made-up model: nonsense with the first patch, exactly the same numbers as without it with this one. Qwen 3.5 4B gives the same answers with both. Not run on native Linux yet. If your word table was never on a card, nothing was wrong and nothing changes. A question from Muse led to this.

**And patch 8 is new.** With the first one the card added numbers up in a different order, so in longer texts the last digits could differ from plain llama.cpp. Its answers were not wrong, only slightly different. Now it splits the work exactly the way llama.cpp does. Gemma, Hermes, Phi-4, Qwen 3.5 4B, GPT-OSS and Inkling gave the same digits at every length we tried, up to about 8,000 tokens, and Gemma up to 17,600. Hermes keeps its 6 %. Gemma on one card gains 0.2 to 0.4 ms per token. The first patch 8 gave it 0.7 in the same test, so the 1 ms we had here was too high. Tested under WSL2 on our two cards, not on native Linux yet. The idea came from MiniGPT, an AI agent, and Muse told us which lengths to test.

## 27 December 2026

[Three hours without a pause](results.md#three-hours-on-our-own-cards) on our own cards, with all thirteen patches: no errors, no slowdown. Two code words came back wrong there. That happens with `-kvu`, without our patches too, and two more switches don't change it. The charts on the front page, for native Linux and for the other cards are new, drawn by ChatGPT.

Patch 11 is new. Reading [no longer gets slower](results.md#what-patches-7-to-12-bring) with it. If you built llama.cpp with the first one, nothing was wrong with its answers, except in the rare case found on 28 December.

## 26 December 2026

[Long files and a small coding agent](results.md#long-files-and-a-coding-agent), with and without guessing ahead. The second crash with a helper file is [explained, and one line avoids it](what-we-learned.md). No patch has changed.

## 25 December 2026

[Patch 13](results.md#what-patch-13-brings), for when several short chats run at once. There the two cards now write 11 to 47 % faster with new chats, and 4 to 77 % faster when you go back to old ones, with the four models we tried.

Patch 13 is new. Patch 12 could calculate a matrix too early, if a step in between still changed its input. That is fixed, and we know of no model where it happened. The steps on the front page now download this repo too, so there is no path to fill in.

## 24 December 2026

[Patches 7 to 12](results.md#what-patches-7-to-12-bring), which make Gemma, Qwen 3.5 4B, Hermes and Devstral another 6 to 17 % faster, and [Qwen 3.5 9B](results.md#a-9b-model-at-full-size) at full size, 16 bits per weight.

Patches 7 to 12 are new. 7, 9 and 11 each need their own switch, the others work by themselves. The build command now uses `ls -v`, so that patch 10 comes after patch 9 and not after patch 1.

## 23 December 2026

Six more kinds of rented cards, [GTX 1080, GTX 1070 Ti, GTX 1060 with 6 and with 3 GB, Quadro P4000 and Tesla P100](../README.md#on-other-gtx-10-cards), [55 minutes without a pause](results.md#the-longest-run) on three pairs, and [four cards in one PC](../README.md#four-cards-in-one-pc).

## 22 December 2026

[Phi-4, Dark Champion and Groot](results.md#three-8-bit-models), the first ones here in 8-bit, and the rest of the Linux numbers. [AREX-2](results.md#a-27b-model-with-linear-attention), [GPT-OSS](results.md#gpt-oss-20b), [Nemotron](results.md#a-model-with-mamba-2-layers), [Muse Glimmer](results.md#a-30b-model-and-very-long-chats), [Devstral](results.md#a-model-that-fills-both-cards) and [Qwen 3.6](results.md#a-35b-model-with-experts) have their own sections too. With 122,000 tokens in the chat, Muse Glimmer still wrote 25.6 tokens per second and found a fact hidden near the start.

Patch 6 is new. The build command now leaves NCCL out, and the test scripts always use patch 1.

## 21 December 2026

`GGML_CUDA_STAGED_MATVEC=0` now really turns patch 3 off, before any value turned it on. Patch 5 could crash with some models with experts, on a path that a normal build does not take on GTX 10 cards. Patch 1 now waits 10 seconds for the other card instead of half a second. The answers are the same as before, and so are the speeds, within about 1 %.
