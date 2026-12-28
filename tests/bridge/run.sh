#!/bin/bash
# The SLI bridge test, in two steps. On native Linux, in this folder:
#   sudo bash run.sh look       only reads. Says which SLI wires both cards have. The desktop stays on.
#   sudo bash run.sh switch     sends bits over the bridge. The screen goes dark for about a minute, then the desktop
#                               comes back. The answer is in result_switch.txt next to this file.
set -u
HERE=$(cd "$(dirname "$0")" && pwd); STEP=${1:-}
[ "$(id -u)" = 0 ] || [ -n "${SIM:-}" ] || { echo "Please start it with sudo."; exit 1; }
grep -qi microsoft /proc/version && [ -z "${SIM:-}" ] && { echo "This is WSL. It has no access to the cards' registers, so this needs native Linux."; exit 1; }
[ -f "$HERE/bridge_test" ] || gcc -O2 -static -o "$HERE/bridge_test" "$HERE/bridge_test.c" || { echo "This needs gcc once, to build bridge_test."; exit 1; }
BIN=/var/tmp/bridge_test; [ -w /var/tmp ] || BIN=$(mktemp); cp "$HERE/bridge_test" "$BIN" && chmod 755 "$BIN" || exit 1
OUT="$HERE"; if ! touch "$OUT/.try" 2> /dev/null; then OUT=/var/tmp; fi; rm -f "$OUT/.try" # a Windows drive can be read-only

steps() { timeout 60 "$BIN" look "$@" && echo && timeout 90 "$BIN" switch --yes "$@" && echo && timeout 90 "$BIN" message --yes "$@"; } # each one only if the one before went well
if [ -n "${SIM:-}" ]; then # two pretend cards: no sudo, no driver, the real cards are never touched
  if [ "$STEP" = look ]; then "$BIN" look --simulate; else steps --simulate; fi; exit
fi

case "$STEP" in
look)
  "$BIN" look 2>&1 | tee "$OUT/result_look.txt"; code=${PIPESTATUS[0]}
  echo "Saved in $OUT/result_look.txt"; exit "$code" ;;
switch)
  echo "This switches one SLI wire on both cards and puts it back afterwards."
  echo "For that the graphics driver has to let go of the cards: the desktop closes, the screen goes dark for about a"
  echo "minute, and then the login screen comes back. Please save your work first."
  read -r -p "Type YES to start: " a; [ "$a" = YES ] || { echo "Nothing was done."; exit 0; }
  systemd-run --quiet --collect --unit=sli-bridge-test /bin/bash "$HERE/run.sh" inner "$BIN" "$OUT/result_switch.txt" || exit 1
  echo "Started. The screen goes dark in a few seconds." ;;
inner)
  BIN=$2; LOG=$3; exec > "$LOG" 2>&1; date; uname -r; code=1
  sleep 4; dm=$(systemctl is-active display-manager); systemctl stop display-manager nvidia-persistenced 2> /dev/null; sleep 3
  for v in /sys/class/vtconsole/vtcon*; do grep -q "frame buffer" "$v/name" && echo 0 > "$v/bind"; done 2> /dev/null
  had=$(lsmod | awk '$1 ~ /^(nvidia|nvidia_drm|nvidia_modeset|nvidia_uvm|nouveau)$/ { print $1 }')
  for m in nvidia_uvm nvidia_drm nvidia_modeset nvidia nouveau; do modprobe -r "$m" 2> /dev/null; done; sleep 2
  if lsmod | grep -qE '^(nvidia|nouveau) '; then
    echo "The graphics driver did not let go of the cards, so nothing was switched."; lsmod | grep -E '^(nvidia|nouveau)'
  else
    steps; code=$?; echo
    case $code in 0) echo "All three steps went through, and the wires are back as they were." ;;
      3) echo "A WIRE IS NOT BACK AS IT WAS. Please restart the PC." ;;
      *) echo "Stopped: a step did not go through (code $code), the ones after it did not run." ;; esac
  fi
  sync
  for m in nvidia nvidia_modeset nvidia_drm nvidia_uvm nouveau; do case " $(echo $had) " in *" $m "*) modprobe "$m";; esac; done
  for v in /sys/class/vtconsole/vtcon*; do grep -q "frame buffer" "$v/name" && echo 1 > "$v/bind"; done 2> /dev/null
  [ "$dm" = active ] && systemctl start display-manager
  echo; echo "Finished."; date; sync; exit $code ;;
*) sed -n '2,6p' "$0" | cut -c3- ;;
esac
