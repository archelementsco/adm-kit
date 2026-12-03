#!/usr/bin/env bash
# Copies the kit's project files into an existing repo. Never overwrites. Never commits.
# New projects should start from the archelementsco/adm-project-template repo instead.
set -euo pipefail
SRC="$(cd "$(dirname "$0")/../templates" && pwd)"; DEST="${1:-${CLAUDE_PROJECT_DIR:-$PWD}}"
put() { if [ -e "$DEST/$2" ]; then echo "kept existing $2"; else mkdir -p "$(dirname "$DEST/$2")"; cp -R "$SRC/$1" "$DEST/$2"; echo "added $2"; fi; }
put CLAUDE.md CLAUDE.md
put docs/architecture-repository docs/architecture-repository
put docs/setup.md docs/setup.md
put docs/features docs/features
put .claude/allow-apply .claude/allow-apply
put scripts/format.sh scripts/format.sh
put scripts/check.sh scripts/check.sh
put gitignore .gitignore
put gitattributes .gitattributes
for d in contracts infra/modules infra/envs; do mkdir -p "$DEST/$d"; [ -n "$(ls -A "$DEST/$d")" ] || touch "$DEST/$d/.gitkeep"; done
chmod +x "$DEST/scripts/format.sh" "$DEST/scripts/check.sh" 2>/dev/null || true
