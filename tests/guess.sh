#!/bin/bash
# How much does llama.cpp's own guessing ahead (--spec-type ngram-simple) help, when a model edits text that is already in the chat?
#   LLAMA_BIN=/path/to/build/bin MODEL=/path/to/model.gguf ./guess.sh
# ARGS = how to run the model, default: both cards on every layer. For one card: ARGS="-sm none"
set -u
unset "${!GGML_CUDA_@}" "${!GGML_META_@}" LLAMA_TIED_SPLIT LLAMA_SHARE_KV LLAMA_QUICK_PICK LLAMA_KEEP_PLAN LLAMA_GRAPH_REUSE_DISABLE # switches that are still set in your terminal
: "${LLAMA_BIN:?set LLAMA_BIN to the folder with llama-server}" "${MODEL:?set MODEL to a .gguf file}"
export LD_LIBRARY_PATH="$LLAMA_BIN:${LD_LIBRARY_PATH:-}" GGML_CUDA_GRAPHS_PASCAL=1 GGML_CUDA_STAGED_MATVEC=1
export GGML_CUDA_ALLREDUCE=internal # patch 1. Without this, llama.cpp uses NVIDIA's NCCL by itself if it was built with it
HERE=$(cd "$(dirname "$0")" && pwd); PORT=${PORT:-11562}; ARGS=${ARGS:--sm tensor -ts 1,1}; TMP=$(mktemp -d); P=
trap '[ -n "$P" ] && kill "$P" 2> /dev/null; rm -rf "$TMP"' EXIT

curl -s "http://127.0.0.1:$PORT/health" > /dev/null 2>&1 && { echo "Port $PORT is taken by another program. Choose another one: PORT=12345 $0"; exit 1; }
for spec in none ngram-simple; do
  # shellcheck disable=SC2086
  "$LLAMA_BIN/llama-server" -m "$MODEL" --port "$PORT" -ngl 99 -fit off -t 4 -tb 4 -np 1 -c 6144 --spec-type $spec $ARGS > "$TMP/log" 2>&1 & P=$!
  for _ in $(seq 1200); do curl -sf "http://127.0.0.1:$PORT/health" > /dev/null && break; kill -0 "$P" 2> /dev/null || break; sleep 0.5; done
  python3 "$HERE/guess.py" "$PORT" "$TMP/$spec" 2> /dev/null || { echo "stopped: $(grep -iE 'error|not supported' "$TMP/log" | head -1)"; exit 1; }
  kill "$P" 2> /dev/null; wait "$P" 2> /dev/null; P=; sleep 3
done
python3 "$HERE/guess.py" --table "$TMP/none" "$TMP/ngram-simple"
