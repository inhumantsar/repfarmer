#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source_dir="$root/RepFarmer"
addons=${1:-"$HOME/.local/share/Steam/steamapps/compatdata/2904970636/pfx/drive_c/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns"}
link="$addons/RepFarmer"

if [[ ! -d "$addons" ]]; then
    printf 'Pass the path to your existing AddOns directory as the first argument.\n' >&2
    exit 1
fi
if [[ ! -L "$link" || ! "$link" -ef "$source_dir" ]]; then
    ln -sT -- "$source_dir" "$link"
fi
printf '%s -> %s\n' "$link" "$source_dir"
