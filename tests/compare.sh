#!/bin/bash
# Before and after for any number of models: one line per model, ready to paste into a table.
#   LLAMA_BIN=/path/to/build/bin ./compare.sh model1.gguf model2.gguf ...
# "before" = the best that stock llama.cpp does with one chat, on one card or split by layers.
# Patches 5 and 14 are on by themselves, so "before" switches them off with GGML_CUDA_SRC1_REUSE=0 and LLAMA_KEEP_PLAN=0.
# Patch 8 has no switch, so it is in "before" too. It only matters for Gemma in long chats. Patch 10 plays no part here.
# Stock llama.cpp adds up in its slow way here (GGML_CUDA_ALLREDUCE=none), without NCCL.
# "after"  = both cards on every layer with all patches. A model that does not fit on one card shows "-" there.
# llama.cpp b13448 stops on GTX 10 cards with some wide models. Then this tries again with GGML_CUDA_DISABLE_FUSION=1 and
# puts a star on the number.
# PAUSE = seconds between runs (default 8), REPS = repetitions per run (default 3), EXTRA = more llama-bench arguments.
# TS = how the work is split, for two different cards for example 3/2 (default 1/1).
set -u
unset "${!GGML_CUDA_@}" "${!GGML_META_@}" LLAMA_TIED_SPLIT LLAMA_SHARE_KV LLAMA_QUICK_PICK LLAMA_KEEP_PLAN LLAMA_GRAPH_REUSE_DISABLE # switches that are still set in your terminal
: "${LLAMA_BIN:?set LLAMA_BIN to the folder with llama-bench}"
PAUSE=${PAUSE:-8}; REPS=${REPS:-3}; TS=${TS:-1/1}; ONCE=GGML_CUDA_SRC1_REUSE
export LD_LIBRARY_PATH="$LLAMA_BIN:${LD_LIBRARY_PATH:-}"
export GGML_CUDA_ALLREDUCE=internal # patch 1. Without this, llama.cpp uses NVIDIA's NCCL by itself if it was built with it
export LLAMA_KEEP_PLAN=0 # patch 14 is on by itself, so "before" switches it off
PATCHED="GGML_CUDA_GRAPHS_PASCAL=1 GGML_CUDA_STAGED_MATVEC=1 LLAMA_TIED_SPLIT=1 LLAMA_SHARE_KV=1 GGML_CUDA_Q6K_PLANES=1 LLAMA_KEEP_PLAN=1"

TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

bench() { # environment variables, --, llama-bench arguments; numbers go to $TMP/out, messages to $TMP/err
  local e=(); while [ "$1" != -- ]; do e+=("$1"); shift; done; shift
  # shellcheck disable=SC2086
  env "${e[@]}" "$LLAMA_BIN/llama-bench" -ngl 99 -p 512 -n 128 -r "$REPS" -t 4 -o jsonl ${EXTRA:-} "$@" > "$TMP/out" 2> "$TMP/err"; }

run() { # name of the mode, environment variables, --, llama-bench arguments; prints "reading|writing|model|star"
  local mode=$1 star=; shift
  if ! bench "$@" && grep -q "too many resources requested" "$TMP/err"; then
    echo "$mode: llama.cpp stopped with a known bug on GTX 10 cards. Trying again with the workaround." >&2
    star='\*'; bench GGML_CUDA_DISABLE_FUSION=1 "$@"
  fi
  python3 -c '
import json, sys
r = {}
for line in sys.stdin:
    try: d = json.loads(line)
    except ValueError: continue
    r["p" if d["n_prompt"] else "w"] = d["avg_ts"]
    r["name"] = "%s (%.1f GiB)" % (d["model_type"], d["model_size"] / 2**30)
print("%s|%s|%s" % ("%.0f" % r["p"] if "p" in r else "-", "%.1f" % r["w"] if "w" in r else "-", r.get("name", "-")), end="")' < "$TMP/out"
  if grep -q '"n_prompt": 0,' "$TMP/out"; then echo "|$star"; else
    echo "|"; echo "$mode: no result. $( (grep -iE 'error|failed|out of memory' "$TMP/err" || tail -1 "$TMP/err") | head -1)" >&2; fi
  sleep "$PAUSE"; }

stars=
echo "| model | one card, stock | one card, patched | half the layers each, stock | both on every layer, stock | both on every layer, patched |"
echo "| --- | ---: | ---: | ---: | ---: | ---: |"
for m in "$@"; do
  cells=(); name=-
  while IFS='#' read -r mode args; do
    # shellcheck disable=SC2086
    IFS='|' read -r p w n star <<< "$(run "$mode" $args -m "$m" < /dev/null)"
    cells+=("$w$star (reads $p)"); [ "$n" != - ] && name=$n; stars+=$star
  done << END
one card, stock#CUDA_VISIBLE_DEVICES=0 $ONCE=0 -- -sm none
one card, patched#CUDA_VISIBLE_DEVICES=0 $PATCHED -- -sm none
half the layers each, stock#$ONCE=0 -- -sm layer -ts $TS
both on every layer, stock#GGML_CUDA_ALLREDUCE=none $ONCE=0 -- -sm tensor -ts $TS
both on every layer, patched#$PATCHED -- -sm tensor -ts $TS
END
  printf "| %s" "$name"; printf " | %s" "${cells[@]}"; echo " |"
done
[ -z "$stars" ] || printf '\n%s\n' '\* with `GGML_CUDA_DISABLE_FUSION=1`, which costs a little speed. Without it llama.cpp stops here with `too many resources requested for launch`, with or without our patches. It was fixed in llama.cpp on 20 December 2026 (https://github.com/ggml-org/llama.cpp/pull/34667).'
