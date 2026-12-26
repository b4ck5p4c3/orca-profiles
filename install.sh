#!/usr/bin/env bash
set -euo pipefail

fail() { printf '%s\n' "$*" >&2; exit 1; }
cd "$(dirname "$0")"
if [[ ${1:-} == --update ]]; then
  git pull --ff-only
  shift
  exec bash ./install.sh "$@"
fi
case "$(uname -s)" in
  Darwin) config="$HOME/Library/Application Support/OrcaSlicer" ;;
  MINGW*|MSYS*|CYGWIN*) config="$(cygpath -u "$APPDATA")/OrcaSlicer" ;;
  Linux)
    config="${XDG_CONFIG_HOME:-$HOME/.config}/OrcaSlicer"
    flatpak="$HOME/.var/app/com.orcaslicer.OrcaSlicer/config/OrcaSlicer"
    if [[ ! -f "$config/OrcaSlicer.conf" && -f "$flatpak/OrcaSlicer.conf" ]]; then
      config=$flatpak
    fi ;;
  *) fail "Unsupported platform. Use Git Bash on Windows." ;;
esac
config=${1:-$config}
conf="$config/OrcaSlicer.conf"
[[ -f "$conf" ]] || fail "Open OrcaSlicer once or pass its configuration folder as the first argument."
account=$(sed -n 's/^[[:space:]]*"preset_folder"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$conf")
account=${account:-default}
[[ "$account" =~ ^[a-zA-Z0-9_-]+$ ]] || fail "Invalid preset folder."
dest="$config/user/$account"
[[ -d "$dest" ]] || fail "Cannot find $dest. Check Help > Show Configuration Folder."
manifest="$dest/.bksp-profiles"
files=(machine/*.json filament/*.json)
for file in process/*.json; do
  [[ ! -f "$file" ]] || files+=("$file")
done
digest() { git hash-object --no-filters -- "$1"; }
previous() {
  [[ -f "$manifest" ]] || return 0
  while IFS=' ' read -r hash path; do
    [[ "$path" != "$1" ]] || { printf '%s' "$hash"; return 0; }
  done < "$manifest"
}
# Check every collision before writing any presets.
for file in "${files[@]}"; do
  [[ -f "$file" ]] || fail "Missing $file"
  target="$dest/$file"
  if [[ -e "$target" || -L "$target" ]]; then
    [[ -f "$target" && ! -L "$target" ]] || fail "Unexpected path: $target"
    if ! cmp -s "$file" "$target" && [[ "$(digest "$target")" != "$(previous "$file")" ]]; then
      fail "Locally modified preset: $target. Save it under another name and move the original aside."
    fi
  fi
done
if command -v py >/dev/null && [[ "$(uname -s)" == MINGW* ]]; then
  py -3 configure.py "$config"
elif command -v python3 >/dev/null && python3 -c 'import json' 2>/dev/null; then
  python3 configure.py "$config"
else
  for vendor in Voron Flashforge OrcaFilamentLibrary; do
    [[ -f "$config/system/$vendor.opc" || -f "$config/system/$vendor.json" ]] ||
      fail "Missing $vendor. Enable the printers and filaments in OrcaSlicer first. See README."
  done
  echo "Using existing printer and filament selections. Verify them in OrcaSlicer."
fi
tmp=$(mktemp "$dest/.bksp-install.XXXXXX")
trap 'rm -f "$tmp"' EXIT
for file in "${files[@]}"; do
  mkdir -p "$dest/${file%/*}"
  if ! cmp -s "$file" "$dest/$file"; then
    cp "$file" "$dest/$file"
  fi
  printf '%s %s\n' "$(digest "$file")" "$file" >> "$tmp"
done
mv "$tmp" "$manifest"
printf 'Installed %s presets in %s\n' "${#files[@]}" "$dest"
