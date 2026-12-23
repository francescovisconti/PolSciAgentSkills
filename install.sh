#!/bin/sh
# Usage: sh install.sh [project directory, default: current directory]
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
dest=${1:-.}
for base in .agents .claude; do
  mkdir -p "$dest/$base/skills"
  for src in "$root"/skills/polsci-*; do
    [ -f "$src/SKILL.md" ] || { echo "No skills found in $root/skills" >&2; exit 1; }
    target="$dest/$base/skills/${src##*/}"
    if mkdir "$target" 2>/dev/null; then
      cp -R "$src/." "$target/"
    elif [ -d "$target" ]; then echo "Skipped $target"
    else echo "Cannot create $target" >&2; exit 1
    fi
  done
done
