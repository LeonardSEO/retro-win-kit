#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
output="$($ROOT/bin/retrowinkit recipes)"
[[ "$output" == *nfs-underground-2* ]]
[[ "$output" == *nfs-most-wanted-2005* ]]
for recipe in "$ROOT"/recipes/*.conf; do
  grep -q '^REQUIRED_PATHS=' "$recipe"
  grep -q '^SAVE_PATH=' "$recipe"
done
printf 'PASS: example recipes are discoverable and structurally complete.\n'
