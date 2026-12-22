#!/bin/bash
# Do the changes give the same numbers as the code without them? Decodes one token at a time (-ub 1), as a chat does.
# A mean KLD of 0.000000 and "Same top p: 100 %" means the answers did not change.
#   LLAMA_BIN=/path/to/build/bin MODEL=/path/to/model.gguf TEXT=some_text.txt ./answers.sh
# TEXT needs at least 1024 tokens, for example: find llama.cpp/docs -name '*.md' | sort | xargs cat > text.txt
set -u
: "${LLAMA_BIN:?set LLAMA_BIN to the folder with llama-perplexity}" "${MODEL:?set MODEL to a .gguf file}" "${TEXT:?set TEXT to a text file}"
export LD_LIBRARY_PATH="$LLAMA_BIN:${LD_LIBRARY_PATH:-}"
export GGML_CUDA_ALLREDUCE=internal # patch 1. Without this, llama.cpp uses NVIDIA's NCCL by itself if it was built with it
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
GRAPHS=GGML_CUDA_GRAPHS_PASCAL=1; STAGED=GGML_CUDA_STAGED_MATVEC=1; FULL=GGML_CUDA_AR_BF16_THRESHOLD=0; FIRST=CUDA_VISIBLE_DEVICES=0
NOTONCE=GGML_CUDA_SRC1_REUSE=0 # patch 5 is on by itself, so the references switch it off
NOPREP=GGML_CUDA_CONVERT_SCRATCH=0 # on one card llama.cpp has its own way, switch that off to see patch 5 at work

k() { # label, environment variables, --, llama-perplexity arguments
  local label=$1; shift; local e=(); while [ "$1" != -- ]; do e+=("$1"); shift; done; shift
  env "${e[@]}" "$LLAMA_BIN/llama-perplexity" -m "$MODEL" -f "$TEXT" -ngl 99 -fit off -c 512 -b 512 -ub 1 --chunks "${CHUNKS:-2}" "$@" > "$TMP/log" 2>&1
  printf "%-42s %s\n" "$label" "$(grep -E 'Mean +KLD|Maximum KLD|Same top p:|Final estimate' "$TMP/log" | sed -E 's/^[0-9.]+ I //; s/ +/ /g' | paste -sd' ')"; }

k "one card, stock (reference)"               "$FIRST" "$NOTONCE"      -- -sm none --kl-divergence-base "$TMP/one"
k "one card, graphs"                          "$FIRST" "$GRAPHS"       -- -sm none --kl-divergence --kl-divergence-base "$TMP/one"
k "one card, graphs + new calculation"        "$FIRST" "$GRAPHS" "$STAGED" -- -sm none --kl-divergence --kl-divergence-base "$TMP/one"
k "one card, patch 5 only"                    "$FIRST" "$NOPREP"       -- -sm none --kl-divergence --kl-divergence-base "$TMP/one"
k "tensor split, internal (reference)"        "$FULL" "$NOTONCE"       -- -sm tensor -ts 1,1 --kl-divergence-base "$TMP/two"
k "tensor split, patch 5 only"                "$FULL"                  -- -sm tensor -ts 1,1 --kl-divergence --kl-divergence-base "$TMP/two"
k "tensor split, graphs"                      "$FULL" "$GRAPHS" "$NOTONCE" -- -sm tensor -ts 1,1 --kl-divergence --kl-divergence-base "$TMP/two"
k "tensor split, all patches"                 "$FULL" "$GRAPHS" "$STAGED" -- -sm tensor -ts 1,1 --kl-divergence --kl-divergence-base "$TMP/two"
