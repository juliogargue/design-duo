#!/usr/bin/env bash
# Install Agent Design Duo for Claude Code.
# Source of truth: this directory (final/design-duo/).
# Edit files here, then re-run this script. Never hand-edit runtime copies.
#
# Deploys:
#   - the design-duo skill  -> ~/.claude/skills/design-duo/
#   - both subagents        -> ~/.claude/agents/{design-researcher,design-principal}.md
set -euo pipefail

bundle_dir="$(cd "$(dirname "$0")" && pwd)"
claude_root="${CLAUDE_HOME:-$HOME/.claude}"
skill_dest="$claude_root/skills/design-duo"
agents_dest="$claude_root/agents"

# --- preflight -------------------------------------------------------------
if [ ! -f "$bundle_dir/SKILL.md" ]; then
  echo "error: $bundle_dir/SKILL.md not found — run from the design-duo directory?" >&2
  exit 1
fi
if [ ! -d "$bundle_dir/personas" ]; then
  echo "error: $bundle_dir/personas/ not found" >&2
  exit 1
fi

mkdir -p "$skill_dest" "$agents_dest"

# --- install: skill --------------------------------------------------------
# personas/ is copied into the skill dir so the orchestrator's "read
# personas/<name>.md from the installed skill directory" step resolves.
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

# --- install: subagents ----------------------------------------------------
# The canonical personas double as Claude Code agent definitions (their
# frontmatter carries name + description). Deploy as canonical names — no
# de- prefix, since design-duo is original work.
for persona in "$bundle_dir"/personas/*.md; do
  [ -f "$persona" ] || continue
  cp "$persona" "$agents_dest/$(basename "$persona")"
  echo "  agents/$(basename "$persona")"
done

echo ""
echo "✓ skill installed:  $skill_dest"
echo "✓ agents installed: $agents_dest/{design-researcher,design-principal}.md"
echo ""
echo "Use it in Claude Code with:  /design-duo <your feature or pattern question>"
