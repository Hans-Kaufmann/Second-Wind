# Why SLI made chats faster, and what came out of it

[Back to the front page](../README.md)

On 31 December 2026 we tried to find out why two GTX 1080 Ti write faster with SLI switched on. We still don't know what SLI does. But we found out what the cards lose time with, and a change that makes them faster with SLI on **and** off.

**It is a prototype and not in the patches yet.** Everything here is from one PC under WSL2, with a newer llama.cpp (b13735) than the patches in this repo, one chat, 160 words per answer. Our other patches are in every number. Long chats, other cards and native Linux are not tested.

## The result

When both cards work on every layer, they have to add up their halves 48 times per word with GPT-OSS 20B and 80 times with Qwen 3.6 35B. Two things help:

- **The sum rides along.** Until now every sum was started as a job of its own. In the prototype it is the last job of the recorded graph before it. For GPT-OSS that halves what the PC has to start, from 194 to 98 per word.
- **More room and fewer marks.** The program sets a mark after a sum, so that it knows when a place in memory is free again. llama.cpp has two places and marks every sum. We use sixteen and mark every eighth.

Tokens per second while writing, the middle of 12 rounds in random order. The gain is worked out round by round first, and then we take the middle one, so it can differ a little from what the two speeds in the table give:

| | SLI | before | both changes | gain |
| --- | --- | ---: | ---: | ---: |
| GPT-OSS 20B | off | 85.4 | **103.6** | + 21 % |
| Qwen 3.6 35B-A3B | off | 57.1 | **70.7** | + 22 % |
| GPT-OSS 20B | on | 94.0 | **104.5** | + 10 % |
| Qwen 3.6 35B-A3B | on | 62.7 | **73.6** | + 18 % |

**With SLI off, both models are now faster than they were before with SLI on.** SLI still helps a little. With SLI on, two places with the ride-along sum are 1 to 3 % faster still, but with SLI off they are much slower.

**The words were the same in every run,** and more than 200,000 random sums came out right.

## What we found

- **The cards get stuck.** A piece of work between two sums sometimes takes 50 to 150 millionths of a second longer than it should, and often the next piece does too. In GPT-OSS with SLI on, that was the case for 21 of the 48 pieces of a word before, and for 7 with the ride-along sum.
- **Starting many small jobs makes it worse.** Extra empty jobs bring the same trouble on. The same jobs in one recorded graph don't.
- **Setting a mark costs more with SLI off,** about 6 millionths of a second instead of 0.7. That is a real difference between SLI on and off, but not the whole reason.
- **A mark costs more than its time.** With SLI off we left marks out and let the PC wait just as long instead. With Qwen, the lost time made new trouble start more often. Only the real marks made it last. With GPT-OSS the waiting alone did little harm.
- **The clock of the Linux kernel seems to get in the way.** The WSL2 kernel interrupts a busy processor core 250 times a second. We recorded these interruptions together with the work. When one fell into the moment the PC was handing out work, that took about 88 millionths of a second instead of 40, and the cards got stuck in 34 to 40 % of the cases. For the same interruptions moved to a wrong moment it was 5 to 9 %. That is strong evidence, but not proof: we have not tried a kernel with another clock. It would explain only a small part, 6 to 8 % of the times the trouble starts.

## What we don't know

- **What SLI itself does.** We only ever switched it in the driver, never the bridge on its own. Nothing we measured says that our data goes over the bridge.
- **Where the work gets stuck.** Between the program and the card there are Windows, WSL2 and NVIDIA's driver. Native Linux could narrow that down.
- **Why a real mark keeps the trouble going.**
- **A second rhythm,** about 63 times a second, that also makes the cards get stuck. It is there with both models, and we have not found where it comes from.

## Next

The same four versions on native Linux. If it holds up, the change becomes patch 14, with a switch.

<sub>Hans Kaufmann, Claude Opus, GPT Astra.</sub>
