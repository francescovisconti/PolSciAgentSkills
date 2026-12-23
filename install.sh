#!/bin/sh
set -eu
dest=${1:-.}
for base in .agents .claude; do
  mkdir -p "$dest/$base/skills"
  for src in skills/polsci-*; do
    target="$dest/$base/skills/${src##*/}"
    if mkdir "$target" 2>/dev/null; then
      cp "$src/SKILL.md" "$target/"
    elif [ -d "$target" ]; then echo "Skipped $target"
    else exit 1
    fi
  done
done
