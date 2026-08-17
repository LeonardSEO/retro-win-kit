#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
SANDBOX="$(mktemp -d "${TMPDIR:-/tmp}/retrowinkit-test.XXXXXX")"
trap 'rm -rf -- "$SANDBOX"' EXIT
export HOME="$SANDBOX/home" USER=tester
export XDG_DATA_HOME="$HOME/.local/share" XDG_STATE_HOME="$HOME/.local/state"
export PATH="$ROOT/tests/fakebin:/usr/bin:/bin"
export RWK_TEST_TRACE="$SANDBOX/wine.trace"
source_dir="$SANDBOX/source/Need for Speed Underground 2"
mkdir -p "$source_dir/GLOBAL" "$source_dir/CARS" "$source_dir/TRACKS"
touch "$source_dir/SPEED2.EXE"

"$ROOT/bin/retrowinkit" check nfs-underground-2 "$SANDBOX/source"
"$ROOT/bin/retrowinkit" install nfs-underground-2 "$SANDBOX/source" --skip-runtime
test -f "$XDG_DATA_HOME/retro-win-kit/games/nfs-underground-2/game/SPEED2.EXE"
test -x "$HOME/.local/bin/retrowinkit-nfs-underground-2"
test -x "$HOME/Desktop/Need for Speed - Underground 2.desktop"
"$HOME/.local/bin/retrowinkit-nfs-underground-2"
grep -q 'SPEED2.EXE' "$RWK_TEST_TRACE"
grep -q 'nvidia=1' "$RWK_TEST_TRACE"
if grep -Rqi 'GTX 980\|/home/sample-private-user\|192\.168\.' "$XDG_DATA_HOME/retro-win-kit/core"; then
  printf 'FAIL: installed core contains machine-specific data.\n' >&2
  exit 1
fi
printf 'PASS: validated install, isolated launch, generic GPU selection and local integration.\n'
