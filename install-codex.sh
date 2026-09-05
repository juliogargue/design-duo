#!/usr/bin/env bash
set -euo pipefail

bundle_dir="$(cd "$(dirname "$0")" && pwd)"
codex_root="${CODEX_HOME:-$HOME/.codex}"
skill_dest="$codex_root/skills/design-duo"
agents_dest="$codex_root/agents"

mkdir -p "$skill_dest" "$agents_dest"

for entry in SKILL.md README.md LICENSE personas templates assets platforms; do
  source_path="$bundle_dir/$entry"
  [ -e "$source_path" ] || continue
  if [ -d "$source_path" ]; then
    mkdir -p "$skill_dest/$entry"
    cp -R "$source_path/." "$skill_dest/$entry/"
  else
    cp "$source_path" "$skill_dest/$entry"
  fi
done

for adapter in "$bundle_dir"/platforms/codex/agents/*.toml; do
  [ -f "$adapter" ] || continue
  cp "$adapter" "$agents_dest/$(basename "$adapter")"
done

echo "Installed Design Duo skill into $skill_dest"
echo "Installed Codex custom agents into $agents_dest"
