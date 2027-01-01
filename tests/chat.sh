#!/bin/bash
# Real chats through llama-server: one chat, four at once, and with a draft model (MTP) if you have one.
#   LLAMA_BIN=/path/to/build/bin MODEL=/path/to/model.gguf [DRAFT=/path/to/mtp.gguf] ./chat.sh
set -u
unset "${!GGML_CUDA_@}" "${!GGML_META_@}" LLAMA_TIED_SPLIT LLAMA_SHARE_KV LLAMA_QUICK_PICK LLAMA_KEEP_PLAN LLAMA_GRAPH_REUSE_DISABLE # switches that are still set in your terminal
: "${LLAMA_BIN:?set LLAMA_BIN to the folder with llama-server}" "${MODEL:?set MODEL to a .gguf file}"
export LD_LIBRARY_PATH="$LLAMA_BIN:${LD_LIBRARY_PATH:-}"
export GGML_CUDA_ALLREDUCE=internal # patch 1. Without this, llama.cpp uses NVIDIA's NCCL by itself if it was built with it
HERE=$(cd "$(dirname "$0")" && pwd); PORT=${PORT:-11557}; TMP=$(mktemp -d); P=
trap '[ -n "$P" ] && kill "$P" 2> /dev/null; rm -rf "$TMP"' EXIT
GRAPHS=GGML_CUDA_GRAPHS_PASCAL=1; STAGED=GGML_CUDA_STAGED_MATVEC=1; NOREUSE=LLAMA_GRAPH_REUSE_DISABLE=1; NOTONCE=GGML_CUDA_SRC1_REUSE=0; FIRST=CUDA_VISIBLE_DEVICES=0
NEW=(LLAMA_TIED_SPLIT=1 LLAMA_SHARE_KV=1 GGML_CUDA_Q6K_PLANES=1) # patches 7, 9 and 11, and 12 with them
export LLAMA_QUICK_PICK=0 GGML_META_BUNDLE=0 LLAMA_KEEP_PLAN=0 # patches 10, 13 and 14 are on by themselves, so everything but "all patches" switches them off
LAST=(LLAMA_QUICK_PICK=1 GGML_META_BUNDLE=1 LLAMA_KEEP_PLAN=1)

try() { # label, number of chats, environment variables, --, llama-server arguments
  local label=$1 chats=$2; shift 2; local e=(); while [ "$1" != -- ]; do e+=("$1"); shift; done; shift
  env "${e[@]}" "$LLAMA_BIN/llama-server" -m "$MODEL" --port "$PORT" -ngl 99 -fit off -t 4 -tb 4 "$@" > "$TMP/log" 2>&1 & P=$!
  for _ in $(seq 240); do curl -sf "http://127.0.0.1:$PORT/health" > /dev/null && break; kill -0 "$P" 2> /dev/null || break; sleep 0.5; done
  python3 "$HERE/chat.py" "$label" "$PORT" "$chats" 2> /dev/null || { echo "$label: stopped. $(grep -oE '[a-z-]+\.cu[a-z]*:[0-9]+: .{0,60}' "$TMP/log" | head -1)"; }
  kill "$P" 2> /dev/null; wait "$P" 2> /dev/null; P=; sleep 3; }

curl -s "http://127.0.0.1:$PORT/health" > /dev/null 2>&1 && { echo "Port $PORT is taken by another program. Choose another one: PORT=12345 $0"; exit 1; }
ONE="-sm none -c 2304 -np 1"; TWO="-sm tensor -ts 1,1 -c 2304 -np 1"; FOUR="-c 3072 -np 4 -kvu"
try "one card, stock"                        1 "$FIRST" "$NOTONCE" -- $ONE
try "two cards, internal AllReduce"          1 "$NOTONCE"        -- $TWO
try "two cards, + graphs"                    1 "$GRAPHS" "$NOTONCE" -- $TWO
try "two cards, + graphs + new calculation"  1 "$GRAPHS" "$STAGED" "$NOTONCE" -- $TWO
try "two cards, patches 1 to 6"              1 "$GRAPHS" "$STAGED" -- $TWO
try "two cards, all patches"                 1 "$GRAPHS" "$STAGED" "${NEW[@]}" "${LAST[@]}" -- $TWO
if [ -n "${DRAFT:-}" ]; then
  MTP=(-md "$DRAFT" --spec-type draft-mtp --spec-draft-n-max 3 -ngld 99)
  try "one card, MTP"                        1 "$FIRST"          -- $ONE "${MTP[@]}"
  try "one card, MTP, graphs"                1 "$FIRST" "$GRAPHS" -- $ONE "${MTP[@]}"
  try "two cards, MTP, no graph reuse"       1 "$NOREUSE"        -- $TWO "${MTP[@]}"
  try "two cards, MTP, graphs"               1 "$GRAPHS" "$NOTONCE" -- $TWO "${MTP[@]}"
  try "two cards, MTP, patches 1 to 6"       1 "$GRAPHS" "$STAGED" -- $TWO "${MTP[@]}"
  try "two cards, MTP, all patches"          1 "$GRAPHS" "$STAGED" "${NEW[@]}" "${LAST[@]}" -- $TWO "${MTP[@]}"
fi
try "one card, stock"                        4 "$FIRST" "$NOTONCE" -- -sm none $FOUR
try "two cards, internal AllReduce"          4 "$NOTONCE"        -- -sm tensor -ts 1,1 $FOUR
try "two cards, + graphs"                    4 "$GRAPHS" "$NOTONCE" -- -sm tensor -ts 1,1 $FOUR
try "two cards, patches 1 to 6"              4 "$GRAPHS" "$STAGED" -- -sm tensor -ts 1,1 $FOUR
try "two cards, all patches"                 4 "$GRAPHS" "$STAGED" "${NEW[@]}" "${LAST[@]}" -- -sm tensor -ts 1,1 $FOUR
