# What we learned

The things that went wrong are written down here too, because they cost the most time.

## Where the time goes

With `-sm tensor` both cards work on every layer and have to add up their halves about a hundred times per token. Before the patches, that was slow for two reasons:

1. **Adding up** took about half a millisecond each time. Patch 1 brings that down to about 50 microseconds.
2. **Starting the jobs.** One token needs about 2,650 kernel launches on the two cards, and each takes the processor about 14 microseconds under WSL2. That alone is 37 ms per token, while one card needs about 40 ms for the whole thing. Patch 2 starts them in piles.

## What did not work

- **A second processor thread to start the jobs.** One thread per card sounds obvious, but the driver lets only one through at a time. It was never clearly faster. `tests/launch_cost.cu` shows it.
- **The new calculation for several tokens at once (tried with Q6_K).** The MTP helper file and parallel chats use a version that works on several inputs together. Two attempts gave correct results, about 10 % more speed for two inputs, nothing to speak of for three, and were slower for four. The stock code is already good there, so it stayed.
- **More buffers for the adding up, and `GGML_CUDA_P2P=1`.** No difference for a single chat.
- **Hoping for the 50 to 86 % that the P100 got from the idea behind patch 3.** llama.cpp already has a setting tuned for this chip, so there was only about 20 % left in that part of the work.

## A crash in stock llama.cpp

`-sm tensor` together with `--spec-type draft-mtp` stops at `fattn.cu:1111` on the second chat, every time, also with none of the patches in use. Patch 4 fixes it.

llama.cpp keeps a list of which piece of which tensor sits on which card. For anything that looks into a shared buffer it keeps two such lists and takes turns. That is enough for one model. But the MTP helper looks into the same chat memory as the main model. When one of them builds its work anew while the other one repeats its old work, the list of the other one is wiped while it is still in use. Patch 4 lets each of them hold on to the lists it is using, and only lists that nobody holds get wiped.

**We were not the first to find this.** It was reported in June 2026 ([#24440](https://github.com/ggml-org/llama.cpp/issues/24440), later [#25522](https://github.com/ggml-org/llama.cpp/issues/25522)), by people with RTX 3090, RTX 2080 Ti and AMD cards, so it is not a GTX 10 problem. [#24549](https://github.com/ggml-org/llama.cpp/pull/24549) and [#24566](https://github.com/ggml-org/llama.cpp/pull/24566) explain the same cause. The first turns off the repeating, which costs speed. The second gives each model its own lists, much like patch 4. Neither was merged on 20 December 2026, and the main branch still had the old code. Patch 4 was written before we had read them, and tested only here.

Without patch 4, `LLAMA_GRAPH_REUSE_DISABLE=1` avoids the crash, and so does patch 2. `tests/mtp_crash.sh` shows it. Under WSL2 every such crash leaves a dump of over 4 GB in `%LOCALAPPDATA%\Temp\wsl-crashes`, even with `ulimit -c 0`. Running `prlimit --core=1 --pid $$` first does stop that.

**A second one is still open.** With the helper file, two cards, and some layers of the main model kept on the processor (`-ot ...=CPU`), the server dies on the first chat. Stock llama.cpp does the same, and one card does not. We have not found the cause.
## The card that got stuck

In the middle of a test one card suddenly became slow at reading its own memory: 50 GB/s instead of 370 with 16-byte reads. The clocks looked normal, its arithmetic was as fast as ever, 15 billion numbers came back without a mistake, and it was the same in Windows and WSL2. Setting the clocks back and setting SLI up again did not help. Restarting the PC did. We do not know what caused it, and it has not come back.

It made every two-card number wrong, because the faster card always waits for the slower one. `tests/card_health/read_speed.py` takes a few seconds and shows it.

## Measuring

- **A video playing in the browser costs two cards much more than one.** They wait for each other about a hundred times per token, so every interruption counts twice.
- **With SLI switched on, `nvidia-smi` showed the same temperature for both cards** while one was busy and the other idle. Use something like HWiNFO.
- **A test can pass without reaching the code.** llama.cpp's own tests passed at once with the new calculation switched on. Most of the small test cases never used it, because llama.cpp sends narrow matrices elsewhere. We counted, and added cases with the sizes of real models.
- **A test can pass without testing anything.** An early test of ours compared zeros with zeros. Look at the numbers, not only at "0 wrong".
