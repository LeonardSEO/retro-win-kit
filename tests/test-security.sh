#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
blocked="$(find "$ROOT" -type f \( \
  -iname '*.exe' -o -iname '*.dll' -o -iname '*.asi' -o -iname '*.7z' \
  -o -iname '*.zip' -o -iname '*.rar' -o -iname '*.iso' -o -iname '*.ico' \
  -o -iname '*.key' -o -iname '*.pem' \) -print)"
[[ -z "$blocked" ]] || { printf 'Blocked binary/private files:\n%s\n' "$blocked" >&2; exit 1; }
if grep -RIEq --exclude='test-security.sh' \
  'BEGIN (OPENSSH|RSA|EC|DSA) PRIVATE KEY|ssh-ed25519 AAAA|gho_[A-Za-z0-9]+' "$ROOT"; then
  printf 'FAIL: credential material detected.\n' >&2
  exit 1
fi
if grep -RIEq --exclude='test-security.sh' '/home/private-user|192\.168\.[0-9]+\.[0-9]+' "$ROOT"; then
  printf 'FAIL: personal machine data detected.\n' >&2
  exit 1
fi
printf 'PASS: no game binaries, archives, keys, tokens, or personal machine paths.\n'
