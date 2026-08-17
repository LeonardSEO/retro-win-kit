#!/usr/bin/env bash

rwk_fail() {
  printf 'RetroWinKit: %s\n' "$*" >&2
  exit 1
}

rwk_recipe_get() {
  local key="$1" file="$2"
  awk -v key="$key" 'index($0, key "=") == 1 { print substr($0, length(key) + 2); exit }' "$file"
}

rwk_validate_relative_path() {
  local value="$1"
  [[ -n "$value" && "$value" != /* && "$value" != *'..'* ]] || \
    rwk_fail "unsafe relative path in recipe: $value"
}

rwk_resolve_recipe() {
  local requested="$1" candidate
  if [[ -f "$requested" ]]; then
    candidate="$requested"
  elif [[ -f "$RWK_ROOT/recipes/$requested.conf" ]]; then
    candidate="$RWK_ROOT/recipes/$requested.conf"
  elif [[ -f "$RWK_BASE/games/$requested/recipe.conf" ]]; then
    candidate="$RWK_BASE/games/$requested/recipe.conf"
  else
    rwk_fail "recipe not found: $requested"
  fi
  printf '%s\n' "$candidate"
}

rwk_validate_recipe() {
  local file="$1" key value required
  for key in ID NAME EXE ARCH REQUIRED_PATHS RENDERER SAVE_PATH; do
    value="$(rwk_recipe_get "$key" "$file")"
    [[ -n "$value" ]] || rwk_fail "recipe is missing $key: $file"
  done
  value="$(rwk_recipe_get ID "$file")"
  [[ "$value" =~ ^[a-z0-9][a-z0-9-]*$ ]] || rwk_fail "invalid recipe ID: $value"
  rwk_validate_relative_path "$(rwk_recipe_get EXE "$file")"
  IFS=';' read -r -a required <<<"$(rwk_recipe_get REQUIRED_PATHS "$file")"
  for value in "${required[@]}"; do rwk_validate_relative_path "$value"; done
  value="$(rwk_recipe_get SAVE_PATH "$file")"
  rwk_validate_relative_path "${value//\{user\}/user}"
}

rwk_desktop_dir() {
  local result=''
  if command -v xdg-user-dir >/dev/null 2>&1; then
    result="$(xdg-user-dir DESKTOP 2>/dev/null || true)"
  fi
  [[ -n "$result" && "$result" != "$HOME" ]] || result="$HOME/Desktop"
  printf '%s\n' "$result"
}

rwk_backup_saves() {
  local recipe="$1" prefix="$2" backup_dir="$3" save_path username source stamp
  save_path="$(rwk_recipe_get SAVE_PATH "$recipe")"
  username="${USER:-$(id -un)}"
  save_path="${save_path//\{user\}/$username}"
  source="$prefix/$save_path"
  [[ -e "$source" ]] || return 0
  mkdir -p "$backup_dir"
  stamp="$(date +%Y%m%d-%H%M%S)-$RANDOM"
  tar -h -C "$(dirname "$source")" -czf "$backup_dir/saves-$stamp.tar.gz" \
    "$(basename "$source")" 2>/dev/null || true
  find "$backup_dir" -type f -name 'saves-*.tar.gz' -printf '%T@\t%p\0' 2>/dev/null \
    | sort -zrn | tail -z -n +11 | cut -z -f2- | xargs -0r rm -f -- || true
}
