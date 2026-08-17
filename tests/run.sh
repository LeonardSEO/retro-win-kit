#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
bash -n "$ROOT/bin/retrowinkit" "$ROOT/lib/"*.sh "$ROOT/tests/"*.sh "$ROOT/tests/fakebin/"*
failures=0
for test in "$ROOT"/tests/test-*.sh; do
  printf '\n== %s ==\n' "$(basename "$test")"
  bash "$test" || failures=$((failures + 1))
done
printf '\nfailures=%s\n' "$failures"
test "$failures" -eq 0
