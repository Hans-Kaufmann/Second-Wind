# What we learned

The things that went wrong are written down here too, because they cost the most time.

## Where the time goes

With `-sm tensor` both cards work on every layer and have to add up their halves about a hundred times per token. Under WSL2 that was slow before the patches, for two reasons:

1. **Adding up** took about half a millisecond each time. Patch 1 brings that down to about 50 microseconds, with each sum started on its own. Inside a token with patch 2 it is only about 10.
2. **Starting the jobs.** One token needs about 2,650 kernel launches on the two cards, and each takes the processor about 14 microseconds under WSL2. That alone is 37 ms per token, while one card needs about 40 ms for the whole thing. Patch 2 starts them in piles.

**Native Linux is different.** Starting a job costs only about 1.6 microseconds there, so patch 2 has much less to win. It added 11 and 17 % for Nemotron in two rounds, 3 % for GPT-OSS, and nothing we could measure for three other models. Plain llama.cpp with `-sm tensor` writes 35.5 tokens per second with Gemma 4 12B, against 7.5 under WSL2, and 100.7 with Nemotron, against 14.0. We first measured only under WSL2 and took its slowness for the cards' own.

## The same input, converted again and again

The engine of Unsloth's app with our patches was faster than llama.cpp with our patches, by a third for the smallest model, and only on two cards. We switched parts of it off, one at a time. Seven of eight switches changed nothing. One took the speed from 88 down to 70.

Before llama.cpp multiplies, it converts the input to a compact format (q8_1). Three or more calculations in a row often read the same input. llama.cpp b13448 avoids converting it again, but it arranges that in a preparation step (`graph_optimize`), and that step does not run when two cards share every layer. llama.cpp's founder had noticed the same gap in September 2026, tried to pass the step on to both cards, wrote that this alone is not correct, and closed it again ([#28999](https://github.com/ggml-org/llama.cpp/pull/28999)).

Patch 5 does not touch that step. It remembers the last converted input, uses it as long as the next calculation reads the same one, and forgets it as soon as anything writes over the original. Unsloth's engine works the same way and covers more cases.

**Our first version had a mistake.** It kept the converted input in memory that has to be given back in reverse order. For some models with experts, llama.cpp has a path that takes memory from the same place before it calls this step, and there it crashed. It also handed over a temporary label, so an old copy could have been taken for a new one. A normal build does not take that path on GTX 10 cards, which is why no test had shown it. We forced the path, saw the crash, and fixed it on 21 December: 318 of 318 tests pass there now. [shinbunbun's patch](https://github.com/shinbunbun/llama-cpp-p100-patches) warns of exactly this in a comment.

## The switch that was there all along

The patches bring Gemma 4 12B from 25 to about 42 tokens per second. Then we tried a switch that llama.cpp already has, `--spec-type ngram-simple`, and the same model rewrote a file at 170 to 249. It guesses the next words from text that is already in the chat, and the model checks dozens of guesses in one go. For edits that beats everything we did, for new text it brought nothing. The two add up, because faster cards also check faster. [The numbers](results.md#guessing-ahead).

## The library that switched itself on

On the first rented PC every test with our patches on both cards stopped, while stock llama.cpp ran. It looked like our mistake. It was a library we had not asked for: when NVIDIA's NCCL is installed, llama.cpp builds it in and uses it by itself on Linux, instead of the code that patch 1 fixes. On our own PC it had never been installed, except where we wanted to compare it. So we had tested patch 1 there and not on the rented PC.

NCCL works on our two cards and on none of the eight rented pairs where we tried it. On seven it stopped, [very likely](results.md#rented-cards) because the edition installed there was made for CUDA 13, which dropped these cards. On the eighth the driver was too old for it. What we changed: the build command on the front page leaves it out, and the test scripts now say which way of adding up they mean.

## What did not work

- **A second processor thread to start the jobs.** One thread per card sounds obvious, but under WSL2 the driver lets only one through at a time, and it was never clearly faster. `tests/launch_cost.cu` shows it. On native Linux it does halve the time in that small test, from 4.1 to 2.1 ms. We have not tried it in llama.cpp there.
- **The new calculation for several tokens at once (tried with Q6_K, before patch 11).** The MTP helper file and parallel chats use a version that works on several inputs together. Two attempts gave correct results, about 10 % more speed for two inputs, nothing to speak of for three, and were slower for four. The stock code is already good there, so it stayed. With the other memory layout of patch 11 it did work: 12 % less time for four tokens at once with Qwen 3.5 4B.
- **Even faster adding up.** Every sum cuts the CUDA graphs in two, about 50 times per token, so we expected a lot from putting the sums inside them. A small program that plays through one token (`tests/sum_turns.cu`) says otherwise: with patch 2 in place, all the sums together cost about 0.5 of roughly 10 ms. Writing straight into the other card's memory saves 0.2 ms of that. One single graph for the whole token was 0.6 to 0.9 ms slower, because the cards only start when all of it has been handed over. On native Linux it looks the same: 0.5 ms for all the sums, about 0.25 less when written straight across, and one single graph is a little slower. We did not build any of it into llama.cpp then. On 31 December we did, and under WSL2 [it helped after all](sli-and-the-sums.md), on native Linux it did not.
- **More buffers for the adding up, and `GGML_CUDA_P2P=1`.** No difference for a single chat.
- **Hoping for the 50 to 86 % that the P100 got from the idea behind patch 3.** llama.cpp already has a setting tuned for this chip, so there was only about 20 % left in that part of the work.
- **Most ideas of seven other AI models.** We asked them for ways to save a millisecond per token, and built or worked through what they sent. Three ideas led to patches 10, 11 and 12. Joining the small jobs, leaving the scores on the card, splitting the last multiply, two rows per group of threads, and `__ldg` saved 0.3 ms at best, mostly nothing we could measure. Giving the small jobs to one card only we ruled out on paper.

## A crash in stock llama.cpp

`-sm tensor` together with `--spec-type draft-mtp` stops at `fattn.cu:1111` on the second chat, every time, also with none of the patches in use. Patch 4 fixes it.

llama.cpp keeps a list of which piece of which tensor sits on which card. For anything that looks into a shared buffer it keeps two such lists and takes turns. That is enough for one model. But the MTP helper looks into the same chat memory as the main model. When one of them builds its work anew while the other one repeats its old work, the list of the other one is wiped while it is still in use. Patch 4 lets each of them hold on to the lists it is using, and only lists that nobody holds get wiped.

**We were not the first to find this.** It was reported in June 2026 ([#24440](https://github.com/ggml-org/llama.cpp/issues/24440), later [#25522](https://github.com/ggml-org/llama.cpp/issues/25522)), by people with RTX 3090, RTX 2080 Ti and AMD cards, so it is not a GTX 10 problem. [#24549](https://github.com/ggml-org/llama.cpp/pull/24549) and [#24566](https://github.com/ggml-org/llama.cpp/pull/24566) explain the same cause. The first turns off the repeating, which costs speed. The second gives each model its own lists, much like patch 4. Neither was merged on 20 December 2026, and the main branch still had the old code. Patch 4 was written before we had read them, and tested only here.

Without patch 4, `LLAMA_GRAPH_REUSE_DISABLE=1` avoids the crash, and so does patch 2. Both only keep llama.cpp off the path with the mistake, they do not repair it. `tests/mtp_crash.sh` shows it. Under WSL2 every such crash leaves a dump of over 4 GB in `%LOCALAPPDATA%\Temp\wsl-crashes`, even with `ulimit -c 0`. Running `prlimit --core=1 --pid $$` first does stop that.

**A second one is explained now. It is not repaired, but one line avoids it.** With the helper file, two cards, and part of a late layer on the processor (with Gemma `-ot 'blk\.4[4-7]\.ffn.*=CPU'`), the server dies on the first chat, without a message. Stock llama.cpp does the same. To find out which card holds which part of a tensor, llama.cpp asks the tensor it was made from, and that one asks the next. Here the question goes back through more than 40 layers, over 1,000 calls inside each other at about 35 KB each. The usual stack of 8 MB is full after about 230. `ulimit -s 65536`, typed in the same shell just before you start the server, gives it 64 MB. With that it ran in both of our tries, with different layers and three short chats each (Gemma 4 12B Q4_K_M).

**Whole layers can't go to the processor with `-ot` when both cards work on every layer.** Each card then keeps half of the chat memory, but a layer whose attention is calculated on the processor (`-ot 'blk\.[0-3]\..*=CPU'`) hands over its keys and values whole. llama.cpp stops with `GGML_ASSERT(split_states_equal(src_ss[0], src_ss[2])) failed`, with and without a helper file. A lower `-ngl` works, and so does moving only the feed-forward part (`.ffn.*`, or `-ncmoe` for mixture models). We tried a patch that keeps the memory of these layers whole on both cards. It was 16 to 20 % slower than those two ways. With the last layers the helper guessed right only once in 153 tries. So we left it out.

## Measuring

- **Check each card on its own first.** Two cards always wait for the slower one, so one slow card makes every two-card number wrong. `tests/card_health/read_speed.py` takes a few seconds.
- **Look at how many lanes each card has.** `nvidia-smi --query-gpu=name,pcie.link.width.current --format=csv` shows it. In a rented PC with four cards one had 4 lanes instead of 16, and the way where all cards work on every layer was [a fifth slower](results.md#four-cards) than in a PC where all had 16. The offer for a rented PC may only name the lanes of the first card: in two of ours the second card had half as many.
- **A video playing in the browser costs two cards much more than one.** They wait for each other about a hundred times per token, so every interruption counts twice.
- **With SLI switched on, `nvidia-smi` showed the same temperature and memory use for both cards** while one was busy and the other idle. Use something like HWiNFO.
- **The memory clock you set is not the one CUDA gets.** These cards are set to 1400 MHz, but HWiNFO showed 1276 MHz in every second they spent on CUDA work. The driver uses a slower state for CUDA, 1251 MHz on these cards, and adds the overclock to that. Check what your card really runs at before you compare numbers.
- **CUDA from NVIDIA's single archives needs one extra link.** They unpack into `lib`, but `nvcc` looks in `lib64`. On a PC with an older CUDA installed it then quietly took the old library, and `launch_cost` crashed. `ln -s lib lib64` in the CUDA folder fixes it.
- **Four chats at once heat a card much more than one.** After 13 minutes the warmer card was at 87 C and slowing itself down, while the shorter tests that day never took it past 80 C. The glass side panel was on. Without it, even longer runs stay at 80 C or below.
- **A low power limit eats part of the gain.** Rented cards often have one. Two Titan Xp held at 150 W gained 19 % in a short test and [8 % with four chats](results.md#the-longest-run) once they were warm.
- **Compare the reference with itself.** On two Tesla P100 one token of 510 came out different with the patches. It came out different without them too, because llama.cpp saves the reference rounded.
- **Use a yardstick from the program itself.** Patches 8, 9 and 11 change the last decimals, and "the same word in 98 %" sounds bad until you see that plain llama.cpp gives 98 % too when it splits the model another way. One yardstick is not always enough: the first one we took said nothing for two of the models.
- **Gemma 4 fails the usual answer test without being wrong.** Outside its chat format it only guesses, and guesses flip at the smallest rounding. Let it repeat a text in its chat format instead.
- **A choice inside a loop can cost more than the work.** In patch 12 the first version picked one of four matrices with a variable number. The compiler then copied the whole set to slow memory first, and the loop took twice as long. Written out as four cases it is fast.
- **A benchmark can miss a whole step.** `llama-bench` picks no words, so the half millisecond that patch 10 saves was in none of our tables.
- **The lost time can sit between two answers.** Almost every speed on our page is the speed while writing. A test with 464 short questions was much slower than those numbers, because the server paused after every chat. Look at the clock too, not only at tokens per second.
- **When a test counts a mistake, it should also keep the answer.** Our 55-minute test counted one wrong code word and threw the answer away. Only because every question can be repeated could we see that the model gets it wrong by itself.
- **Loading the model anew for every run can fake a gain.** Patch 6 first seemed to bring 6.3 % for GPT-OSS under WSL2. The runs without it had probably caught more of the PC's slow moments. With the model loaded once, and the patch switched off and on in turns, it was 2 to 3 %. On native Linux, which is steadier, it is 6.7 %.
- **"One card" is not enough, say which one.** We wrote that SLI makes no difference for one card alone. That was measured on the second card only. The first one does get slower.
- **A test can pass without reaching the code.** llama.cpp's own tests passed at once with the new calculation switched on. Most of the small test cases never used it, because llama.cpp sends narrow matrices elsewhere. We counted, and added cases with the sizes of real models.
- **Count, not only time.** To check something else, we counted how often each model makes its plan for the cards. Most did it 10 times in a test, Devstral 824 times, once for every word. That is how patch 14 was found. We had looked at the speed of Devstral many times and seen nothing odd.
- **A package that works on your own PC can still be incomplete.** Our test kit for native Linux lacked nine libraries. Here it found them in another folder, so nobody noticed. There the gaps were filled from an older version, and the first results were a mix that had to be thrown away.
- **Look at your own chart with fresh eyes.** Our front page showed each model on the system where it was fastest. When that changed for three models, the chart did not, and their gains looked four to nine times as big as they now are on native Linux.
- **A test can pass without testing anything.** An early test of ours compared zeros with zeros. Look at the numbers, not only at "0 wrong".
