#!/bin/bash
# One command that tests one model before and after the patches and prints a block to share.
#   LLAMA_BIN=/path/to/build/bin ./share.sh /path/to/model.gguf
# It takes about 5 minutes. Copy everything between the two lines into a new issue on GitHub.
# The block holds the cards, the driver, the kind of system and the speeds. It leaves out the names of your PC, your
# account and your files. Read it before you post it.
# TS = how the work is split, for two different cards for example 3/2 (default 1/1). REPS and PAUSE as in compare.sh.
set -u
: "${LLAMA_BIN:?set LLAMA_BIN to the folder with llama-bench}"
MODEL=${1:?give the path of a .gguf model}; case $MODEL in /*) ;; *) MODEL=$PWD/$MODEL ;; esac # the full path, because of the cd below
BIN=$(cd "$LLAMA_BIN" 2> /dev/null && pwd) || { echo "folder not found: $LLAMA_BIN"; exit 1; }
export LLAMA_BIN=$BIN # the same
cd "$(dirname "$0")" || exit 1
[ -f "$MODEL" ] || { echo "model not found: $1"; exit 1; }
[ -x "$LLAMA_BIN/llama-bench" ] || { echo "no llama-bench in $LLAMA_BIN"; exit 1; }
command -v nvidia-smi > /dev/null || export PATH="$PATH:/usr/lib/wsl/lib"
TMP=$(mktemp -d); S=; trap '[ -n "$S" ] && kill "$S" 2> /dev/null; rm -rf "$TMP"' EXIT

ask() { nvidia-smi --query-gpu="$1" --format=csv,noheader 2> /dev/null; }
has() { grep -qa "$1" "$LLAMA_BIN"/lib{ggml-cuda,ggml-base,llama,llama-common}.so* "$LLAMA_BIN/llama-bench" 2> /dev/null && echo yes || echo no; }
if grep -qi microsoft /proc/version; then sys="WSL2"; else sys="native Linux"; fi
distro=$(. /etc/os-release 2> /dev/null; echo "${PRETTY_NAME:-unknown}")

if [ -z "${DRY:-}" ]; then
  echo "Testing. Please leave the PC alone, videos above all. This takes about 5 minutes." >&2
  nvidia-smi --query-gpu=index,clocks.sm,clocks.mem,temperature.gpu,power.draw --format=csv,noheader,nounits -l 1 > "$TMP/load" 2> /dev/null & S=$!
  bash ./compare.sh "$MODEL" > "$TMP/table"
  kill "$S" 2> /dev/null; wait "$S" 2> /dev/null; S=
else
  printf '| (no test, DRY=1) |\n' > "$TMP/table"; : > "$TMP/load"
fi

echo "----------------------------------------------------------------"
echo "**Cards**"
echo
echo "| | card | memory | PCIe | highest clock in the test | hottest | most power |"
echo "| --- | --- | --- | --- | --- | --- | --- |"
top() { # card, column of the load log, unit: the highest number seen, or "-" (nvidia-smi can answer [N/A])
  awk -F', *' -v i="$1" -v k="$2" -v u="$3" '$1 == i && $k ~ /^[0-9.]+$/ && $k + 0 > v { v = $k + 0 }
    END { if (v) printf "%d%s", v, u; else printf "-" }' "$TMP/load"; }
busy() { # card: its memory clock at the moment it drew the most power (at rest the clock can be higher than with CUDA)
  awk -F', *' -v i="$1" '$1 == i && $5 ~ /^[0-9.]+$/ && $3 ~ /^[0-9.]+$/ && $5 + 0 > p { p = $5 + 0; m = $3 }
    END { if (m) printf "%d MHz", m; else printf "-" }' "$TMP/load"; }
ask index,name,memory.total,pcie.link.gen.max,pcie.link.width.current | while IFS=, read -r i name mem gen width; do
  printf '| %s | %s | %s | %s.0 x%s | %s, memory %s | %s | %s |\n' "$i" "${name# }" "${mem# }" "${gen# }" "${width# }" \
    "$(top "$i" 2 " MHz")" "$(busy "$i")" "$(top "$i" 4 " C")" "$(top "$i" 5 " W")"
done
if [ "$sys" = WSL2 ] && [ "$(top 0 4 "")" != - ] && [ "$(top 0 4 "")" = "$(top 1 4 "")" ]; then
  echo; echo "Both cards show the same temperature. With SLI on in Windows, nvidia-smi under WSL2 can show one card's value for both."
fi
echo
echo "| | |"
echo "| --- | --- |"
echo "| System | $sys, $distro |"
echo "| Driver | $(ask driver_version | head -1) |"
echo "| Processor | $(sed -n 's/^model name[^:]*: *//p' /proc/cpuinfo | head -1) |"
echo "| llama.cpp | $("$LLAMA_BIN/llama-bench" --version 2>&1 | sed -n 's/.*version: *//p' | head -1) |"
echo "| Patch 2 in this build | $(has GGML_CUDA_GRAPHS_PASCAL) |"
echo "| Patch 3 in this build | $(has GGML_CUDA_STAGED_MATVEC) |"
echo "| Patch 5 in this build | $(has GGML_CUDA_SRC1_REUSE) |"
echo "| Patch 6 in this build | $(has mul_mat_vec_q_staged) |"
echo "| Patch 7 in this build | $(has LLAMA_TIED_SPLIT) |"
echo "| Patch 9 in this build | $(has LLAMA_SHARE_KV) |"
echo "| Patch 11 in this build | $(has GGML_CUDA_Q6K_PLANES) |"
echo "| Patch 12 in this build | $(has GGML_CUDA_Q6K_MERGE) |"
echo "| Patch 13 in this build | $(has GGML_META_BUNDLE) |"
echo "| Patch 14 in this build | $(has LLAMA_KEEP_PLAN) |"
echo "| Split | ${TS:-1/1} |"
echo
echo "**Writing speed in tokens per second, reading speed in brackets**"
echo
cat "$TMP/table"
echo "----------------------------------------------------------------"
echo "A dash in the table means that the model did not fit, or that llama.cpp stopped. The reason is further up, above the block." >&2
