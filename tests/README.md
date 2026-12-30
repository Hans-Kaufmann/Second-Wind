# Tests

The scripts change no card settings and stop only what they start. Each one explains its settings at the top.

| file | what it answers | time |
| --- | --- | --- |
| `card_health/read_speed.py` | Can each card read its own memory at full speed? Run this first. Windows, WSL2 or Linux, needs only Python. | seconds |
| `bench.sh` | How fast is each change, on one card and on two? | 5 to 10 min |
| `share.sh` | Everything in one command: tests one model before and after, and prints a block to share. | 5 min |
| `compare.sh` | Before and after for any number of models, as a table. | 5 min per model |
| `chat.sh` | The same with real chats, one or four at once, with or without an MTP helper file. A code is printed for each text, so the same code means the same text. | 10 min |
| `guess.sh` | How much does llama.cpp's own guessing ahead help with edits? | 5 min |
| `answers.sh` | Do the changes give the same numbers as the code without them? | 10 min |
| `bridge/` | Can software send bits over the SLI bridge? Native Linux and two GP102 cards only. **Only the first step, which just looks, has run on real cards.** The second one closes the desktop for a minute. Read `run.sh` first. | 2 min |
| `launch_cost.cu` | What does it cost to start many small jobs, and do CUDA graphs help? | seconds |
| `list_architectures.py` | Which GPU generations was the CUDA code in a library or package built for? Only reads the file. | seconds |
| `sum_turns.cu` | What do the sums between the cards cost inside a token? It plays through one token, without a model | 1 minute |
| `matvec_kernels.cu` | Are the new calculations of patches 3 and 6 faster, and identical to the last bit? | seconds |
| `mtp_crash.sh` | Does `-sm tensor` with an MTP helper file crash? It does without patch 4. | 2 min |

```sh
export LLAMA_BIN=~/llama.cpp/build/bin MODEL=~/models/model.gguf
python3 card_health/read_speed.py
bash bench.sh
DRAFT=~/models/helper.gguf bash chat.sh
TEXT=text.txt bash answers.sh
```

`answers.sh` also needs `llama-perplexity`. Add it to the end of the last build command.

Close browsers with videos first. Two cards that wait for each other notice every interruption.

The scripts always use patch 1 for adding up, also when llama.cpp was built with [NCCL](../README.md#nccl).

Patch 8 has no switch, so it is in every row, also in the ones called "stock". It only matters for Gemma in long chats. For a clean "before", build llama.cpp without the patches.

Patches 3 and 6 also add cases to llama.cpp's own `test-backend-ops`. Run them with `GGML_CUDA_STAGED_MATVEC=1 test-backend-ops test -o MUL_MAT,MUL_MAT_ID -b CUDA0`.
