# What we learned

The things that went wrong are written down here too, because they cost the most time.

## Where the time goes

With `-sm tensor` both cards work on every layer and have to add up their halves about a hundred times per token. Before the patches, that was slow for two reasons:

1. **Adding up** took about half a millisecond each time. Patch 1 brings that down to about 50 microseconds.
2. **Starting the jobs.** One token needs about 2,650 kernel launches on the two cards, and each takes the processor about 14 microseconds under WSL2. That alone is 37 ms per token, while one card needs about 40 ms for the whole thing. Patch 2 starts them in piles.

## What did not work

- **A second processor thread to start the jobs.** One thread per card sounds obvious, but the driver lets only one through at a time. It was never clearly faster. `tests/launch_cost.cu` shows it.
- **The new Q6_K calculation for several tokens at once.** The MTP helper file and parallel chats use a version that works on several inputs together. Two attempts gave correct results, about 10 % more speed for two inputs, nothing to speak of for three, and were slower for four. The stock code is already good there, so it stayed.
- **More buffers for the adding up, and `GGML_CUDA_P2P=1`.** No difference for a single chat.
- **Hoping for the 50 to 86 % that the P100 got from the idea behind patch 3.** llama.cpp already has a setting tuned for this chip, so there was only about 20 % left in that part of the work.

## A crash in stock llama.cpp

`-sm tensor` together with `--spec-type draft-mtp` stops at `fattn.cu:1111` on the second chat, every time, also with none of the patches in use. `LLAMA_GRAPH_REUSE_DISABLE=1` avoids it. So does patch 2, with the same text as a run with graph reuse off. We have not found the cause. `tests/mtp_crash.sh` shows it. Under WSL2 every such crash leaves a dump of over 4 GB in `%LOCALAPPDATA%\Temp\wsl-crashes`, unless you run `ulimit -c 0` first.

## The card that got stuck

In the middle of a test one card suddenly became slow at reading its own memory: 50 GB/s instead of 370 with 16-byte reads. The clocks looked normal, its arithmetic was as fast as ever, 15 billion numbers came back without a mistake, and it was the same in Windows and WSL2. Setting the clocks back and setting SLI up again did not help. Restarting the PC did. We do not know what caused it, and it has not come back.

It made every two-card number wrong, because the faster card always waits for the slower one. `tests/card_health/read_speed.py` takes a few seconds and shows it.

## Measuring

- **A video playing in the browser costs two cards much more than one.** They wait for each other about a hundred times per token, so every interruption counts twice.
- **With SLI switched on, `nvidia-smi` showed the same temperature for both cards** while one was busy and the other idle. Use something like HWiNFO.
- **A test can pass without testing anything.** An early test of ours compared zeros with zeros. Look at the numbers, not only at "0 wrong".
