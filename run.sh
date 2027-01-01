#!/bin/sh
# Try a CBMC verification check locally with a 5-second limit; if it is too slow, answer it
# with Levin (which splits the formula across many machines and checks every piece's proof).
#
#   ./run.sh verification/pricing.c -DW=8
#
# Only the numbered SAT formula your checker produces is sent to Levin: no source code,
# file names or variable names. You need CBMC installed and on your PATH.
# After Levin answers, a kind note once per machine, only to a person at a terminal: never in
# CI or when a program reads the output, and never with LEVIN_NO_STAR=1. Nothing is sent; an
# empty file in ~/.config/levin remembers that it was shown.
star_note() {
  [ -t 1 ] || return 0
  [ -z "${CI:-}" ] && [ -z "${LEVIN_NO_STAR:-}" ] || return 0
  mark="${XDG_CONFIG_HOME:-$HOME/.config}/levin/asked-for-a-star"
  [ -e "$mark" ] && return 0
  { mkdir -p "$(dirname "$mark")" && : > "$mark"; } 2>/dev/null || return 0
  echo
  echo "Levin is a small project that is still growing. If this check helped, a star on GitHub"
  echo "helps others find it: https://github.com/Mattboss10/levin-examples"
  echo "(shown once; LEVIN_NO_STAR=1 turns it off)"
}

f="$1"
[ -n "$f" ] || { echo "usage: ./run.sh verification/<file>.c [-D...]"; exit 2; }
shift
BOUNDS="--function harness --unwind 34 --unwinding-assertions"
echo "1) Trying locally with a 5-second limit..."
if timeout 5 cbmc "$f" "$@" $BOUNDS; then
  echo
  echo "Finished locally in under 5 seconds. Levin was not needed."
  exit 0
fi
echo
echo "2) Too slow locally. Sending only the numbered formula to Levin (this can take up to"
echo "   a few minutes)..."
cbmc "$f" "$@" $BOUNDS --external-sat-solver ./levin-sat
status=$?
# CBMC exits 0 when the check holds and 10 when it found a bug: either way Levin answered.
if [ "$status" -eq 0 ] || [ "$status" -eq 10 ]; then
  star_note
fi
exit "$status"
