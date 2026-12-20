#!/bin/bash
# Speed of one model on two cards, with each change switched on and off.
#   LLAMA_BIN=/path/to/build/bin MODEL=/path/to/model.gguf ./bench.sh
# PAUSE = seconds between runs (default 5), REPS = repetitions per run (default 3).
set -u
: "${LLAMA_BIN:?set LLAMA_BIN to the folder with llama-bench}" "${MODEL:?set MODEL to a .gguf file}"
PAUSE=${PAUSE:-5}; REPS=${REPS:-3}
export LD_LIBRARY_PATH="$LLAMA_BIN:${LD_LIBRARY_PATH:-}"
GRAPHS=GGML_CUDA_GRAPHS_PASCAL=1; Q6K=GGML_CUDA_Q6K_STAGED=1; GENERIC=GGML_CUDA_ALLREDUCE=none; FIRST=CUDA_VISIBLE_DEVICES=0

run() { # label, environment variables, --, llama-bench arguments
  local label=$1; shift; local e=(); while [ "$1" != -- ]; do e+=("$1"); shift; done; shift
  local out; out=$(env "${e[@]}" "$LLAMA_BIN/llama-bench" -m "$MODEL" -ngl 99 -p 512 -n 128 -r "$REPS" -t 4 "$@" 2> /dev/null |
    grep -E "pp512|tg128" | sed -E 's/.*(pp512|tg128) *\| *//; s/ *\|.*//' | paste -sd'|' | sed 's/|/ | /')
  printf "| %-46s | %s |\n" "$label" "${out:-did not run}"; sleep "$PAUSE"; }

printf "| %-46s | pp512 t/s | tg128 t/s |\n| --- | ---: | ---: |\n" mode
run "one card, stock"                               "$FIRST"                 -- -sm none
run "one card, graphs"                              "$FIRST" "$GRAPHS"       -- -sm none
run "one card, graphs + Q6_K kernel"                "$FIRST" "$GRAPHS" "$Q6K" -- -sm none
run "layer split, stock"                            A=1                      -- -sm layer -ts 1/1
run "tensor split, generic AllReduce (stock)"       "$GENERIC"               -- -sm tensor -ts 1/1
run "tensor split, generic AllReduce + graphs"      "$GENERIC" "$GRAPHS"     -- -sm tensor -ts 1/1
run "tensor split, internal AllReduce"              A=1                      -- -sm tensor -ts 1/1
run "tensor split, internal + graphs"               "$GRAPHS"                -- -sm tensor -ts 1/1
run "tensor split, internal + graphs + Q6_K kernel" "$GRAPHS" "$Q6K"         -- -sm tensor -ts 1/1
