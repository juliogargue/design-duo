#!/usr/bin/env bash
# Install Agent Design Duo for Cursor.
# Source of truth: this directory. Edit files here, then re-run this script.
# Never hand-edit runtime copies.
#
# Deploys:
#   - the design-duo skill  -> ~/.cursor/skills/design-duo/
#   - both subagents        -> ~/.cursor/agents/{design-researcher,design-principal}.md
set -euo pipefail

bundle_dir="$(cd "$(dirname "$0")" && pwd)"
cursor_root="${CURSOR_HOME:-$HOME/.cursor}"
skill_dest="$cursor_root/skills/design-duo"
agents_dest="$cursor_root/agents"

if [ ! -f "$bundle_dir/SKILL.md" ] || [ ! -d "$bundle_dir/personas" ]; then
  echo "error: run this from the design-duo directory (SKILL.md and personas/ not found)" >&2
  exit 1
fi

mkdir -p "$skill_dest" "$agents_dest"

for entry in SKILL.md README.md LICENSE personas templates assets; do
  source_path="$bundle_dir/$entry"
  [ -e "$source_path" ] || continue
  if [ -d "$source_path" ]; then
    mkdir -p "$skill_dest/$entry"
    cp -R "$source_path/." "$skill_dest/$entry/"
  else
    cp "$source_path" "$skill_dest/$entry"
  fi
done

for persona in "$bundle_dir"/personas/*.md; do
  [ -f "$persona" ] || continue
  cp "$persona" "$agents_dest/$(basename "$persona")"
  echo "  agents/$(basename "$persona")"
done

echo ""
echo "✓ skill installed:  $skill_dest"
echo "✓ agents installed: $agents_dest/{design-researcher,design-principal}.md"
echo ""
echo "Start a new Cursor chat, then use /design-duo <your feature or pattern question>."
