#!/usr/bin/env bash
# Portable installer for the "double-check" Claude Code skill and its reviewer agents.
# Works on macOS and Linux. No GNU-only tools, no sudo.
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
SKILL_DEST="$HOME/.claude/skills/double-check"
AGENTS_DEST="$HOME/.claude/agents"

mkdir -p "$SKILL_DEST" "$AGENTS_DEST"
cp "$SRC_DIR/SKILL.md" "$SKILL_DEST/SKILL.md"

for f in "$SRC_DIR"/agents/doublecheck-*.md; do
  cp "$f" "$AGENTS_DEST/$(basename "$f")"
done

echo "Installed skill  -> $SKILL_DEST/SKILL.md"
echo "Installed agents -> $AGENTS_DEST/ (doublecheck-*.md)"
echo ""
echo "Done. Restart Claude Code, then run:"
echo "   /double-check <subject to pressure test>"
