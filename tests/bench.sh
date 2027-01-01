#!/bin/bash
# Speed of one model on two cards, with each change switched on and off.
#   LLAMA_BIN=/path/to/build/bin MODEL=/path/to/model.gguf ./bench.sh
# PAUSE = seconds between runs (default 5), REPS = repetitions per run (default 3).
set -u
unset "${!GGML_CUDA_@}" "${!GGML_META_@}" LLAMA_TIED_SPLIT LLAMA_SHARE_KV LLAMA_QUICK_PICK LLAMA_KEEP_PLAN LLAMA_GRAPH_REUSE_DISABLE # switches that are still set in your terminal
: "${LLAMA_BIN:?set LLAMA_BIN to the folder with llama-bench}" "${MODEL:?set MODEL to a .gguf file}"
PAUSE=${PAUSE:-5}; REPS=${REPS:-3}
export LD_LIBRARY_PATH="$LLAMA_BIN:${LD_LIBRARY_PATH:-}"
export GGML_CUDA_ALLREDUCE=internal # patch 1. Without this, llama.cpp uses NVIDIA's NCCL by itself if it was built with it
GRAPHS=GGML_CUDA_GRAPHS_PASCAL=1; STAGED=GGML_CUDA_STAGED_MATVEC=1; GENERIC=GGML_CUDA_ALLREDUCE=none; NOTONCE=GGML_CUDA_SRC1_REUSE=0; FIRST=CUDA_VISIBLE_DEVICES=0
export LLAMA_KEEP_PLAN=0 # patch 14 is on by itself, so everything but "all patches" switches it off
NEW=(LLAMA_TIED_SPLIT=1 LLAMA_SHARE_KV=1 GGML_CUDA_Q6K_PLANES=1 LLAMA_KEEP_PLAN=1) # patches 7, 9, 11 and 14, and 12 with them

run() { # label, environment variables, --, llama-bench arguments
  local label=$1; shift; local e=(); while [ "$1" != -- ]; do e+=("$1"); shift; done; shift
  local out; out=$(env "${e[@]}" "$LLAMA_BIN/llama-bench" -m "$MODEL" -ngl 99 -p 512 -n 128 -r "$REPS" -t 4 "$@" 2> /dev/null |
    grep -E "pp512|tg128" | sed -E 's/.*(pp512|tg128) *\| *//; s/ *\|.*//' | paste -sd'|' | sed 's/|/ | /')
  printf "| %-46s | %s |\n" "$label" "${out:-did not run}"; sleep "$PAUSE"; }

printf "| %-46s | pp512 t/s | tg128 t/s |\n| --- | ---: | ---: |\n" mode
run "one card, stock"                               "$FIRST" "$NOTONCE"      -- -sm none
run "one card, graphs"                              "$FIRST" "$GRAPHS"       -- -sm none
run "one card, graphs + new calculation"            "$FIRST" "$GRAPHS" "$STAGED" -- -sm none
run "layer split, stock"                            "$NOTONCE"               -- -sm layer -ts 1/1
run "tensor split, generic AllReduce (stock)"       "$GENERIC" "$NOTONCE"    -- -sm tensor -ts 1/1
run "tensor split, generic AllReduce + graphs"      "$GENERIC" "$GRAPHS" "$NOTONCE" -- -sm tensor -ts 1/1
run "tensor split, internal AllReduce"              "$NOTONCE"               -- -sm tensor -ts 1/1
run "tensor split, internal + graphs"               "$GRAPHS" "$NOTONCE"     -- -sm tensor -ts 1/1
run "tensor split, internal + graphs + new calculation" "$GRAPHS" "$STAGED" "$NOTONCE" -- -sm tensor -ts 1/1
run "tensor split, patches 1 to 6"                  "$GRAPHS" "$STAGED"      -- -sm tensor -ts 1/1
run "tensor split, all patches"                     "$GRAPHS" "$STAGED" "${NEW[@]}" -- -sm tensor -ts 1/1
