#!/bin/bash
# A crash that is in stock llama.cpp b13448: -sm tensor with an MTP draft model stops at fattn.cu:1111 on the second chat.
# With patch 4 all three lines say ok. Without it the first one stops; no graph reuse or patch 2 (CUDA graphs) avoid it.
#   LLAMA_BIN=/path/to/build/bin MODEL=/path/to/model.gguf DRAFT=/path/to/mtp.gguf ./mtp_crash.sh
set -u
unset "${!GGML_CUDA_@}" "${!GGML_META_@}" LLAMA_TIED_SPLIT LLAMA_SHARE_KV LLAMA_QUICK_PICK LLAMA_GRAPH_REUSE_DISABLE # switches that are still set in your terminal
: "${LLAMA_BIN:?set LLAMA_BIN to the folder with llama-server}" "${MODEL:?set MODEL to a .gguf file}" "${DRAFT:?set DRAFT to the MTP .gguf file}"
export LD_LIBRARY_PATH="$LLAMA_BIN:${LD_LIBRARY_PATH:-}"
export GGML_CUDA_ALLREDUCE=internal # patch 1. Without this, llama.cpp uses NVIDIA's NCCL by itself if it was built with it
prlimit --core=1 --pid $$ # no core dumps: WSL2 writes 4 GB per crash, and "ulimit -c 0" does not stop it
exec 2> /dev/null        # no shell messages about the crash we are looking for
PORT=${PORT:-11558}; TMP=$(mktemp -d); P=
trap '[ -n "$P" ] && kill "$P" 2> /dev/null; rm -rf "$TMP"' EXIT
curl -s "http://127.0.0.1:$PORT/health" > /dev/null 2>&1 && { echo "Port $PORT is taken by another program. Choose another one: PORT=12345 $0"; exit 1; }
ask() { curl -sf -m 60 "http://127.0.0.1:$PORT/v1/chat/completions" -H 'Content-Type: application/json' \
  -d "{\"messages\":[{\"role\":\"user\",\"content\":\"$1\"}],\"temperature\":0,\"max_tokens\":$2,\"cache_prompt\":false,\"chat_template_kwargs\":{\"enable_thinking\":false}}" > /dev/null; }
try() {
  local label=$1; shift; printf "%-34s" "$label"
  for _ in $(seq "${TIMES:-3}"); do
    env "$@" "$LLAMA_BIN/llama-server" -m "$MODEL" --port "$PORT" -ngl 99 -fit off -t 4 -sm tensor -ts 1,1 -c 2304 -np 1 \
      -md "$DRAFT" --spec-type draft-mtp --spec-draft-n-max 3 -ngld 99 > "$TMP/log" 2>&1 & P=$!
    for _ in $(seq 240); do curl -sf "http://127.0.0.1:$PORT/health" > /dev/null && break; kill -0 "$P" 2> /dev/null || break; sleep 0.5; done
    if ask "Hi" 8 && ask "Count to thirty." 60 && ask "List ten birds." 80; then printf " ok"
    else sleep 1; printf " STOPPED (%s)" "$(grep -oE '[a-z-]+\.cu[a-z]*:[0-9]+' "$TMP/log" | head -1)"; fi
    kill "$P" 2> /dev/null; wait "$P" 2> /dev/null; P=; sleep 1
  done; echo; }
try "default"                        GGML_CUDA_ALLREDUCE=none
try "stock, no graph reuse"          GGML_CUDA_ALLREDUCE=none LLAMA_GRAPH_REUSE_DISABLE=1
try "with CUDA graphs (patch 2)"     GGML_CUDA_GRAPHS_PASCAL=1
