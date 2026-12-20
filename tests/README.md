# Tests

The scripts change no card settings and stop only what they start. Each one explains its settings at the top.

| file | what it answers | time |
| --- | --- | --- |
| `card_health/read_speed.py` | Can each card read its own memory at full speed? Run this first. Windows, WSL2 or Linux, needs only Python. | seconds |
| `bench.sh` | How fast is each change, on one card and on two? | 5 to 10 min |
| `chat.sh` | The same with real chats, one or four at once, with or without an MTP helper file. A code is printed for each text, so the same code means the same text. | 10 min |
| `answers.sh` | Do the changes give the same numbers as the code without them? | 10 min |
| `launch_cost.cu` | What does it cost to start many small jobs, and do CUDA graphs help? | seconds |
| `q6k_kernel.cu` | Is the new Q6_K calculation faster, and identical to the last bit? | seconds |
| `mtp_crash.sh` | Shows the crash in stock llama.cpp with `-sm tensor` and an MTP helper file. | 2 min |

```sh
export LLAMA_BIN=~/llama.cpp/build/bin MODEL=~/models/model.gguf
python3 card_health/read_speed.py
bash bench.sh
DRAFT=~/models/helper.gguf bash chat.sh
TEXT=text.txt bash answers.sh
```

Close browsers with videos first. Two cards that wait for each other notice every interruption.
