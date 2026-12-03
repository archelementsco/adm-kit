#!/usr/bin/env bash
# PostToolUse hook for Edit and Write. Runs the project's formatter on the changed file if scripts/format.sh exists.
# Never blocks. Stack specific formatting lives in scripts/format.sh so the kit stays cloud and language agnostic.

INPUT=$(cat)
if command -v jq >/dev/null 2>&1; then
  FILE=$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // empty')
else
  FILE=$(printf '%s' "$INPUT" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))')
fi
FMT="${CLAUDE_PROJECT_DIR:-.}/scripts/format.sh"
if [ -n "$FILE" ] && [ -x "$FMT" ]; then
  "$FMT" "$FILE" >/dev/null 2>&1 || true
fi
exit 0
