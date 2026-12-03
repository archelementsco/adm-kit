#!/usr/bin/env bash
# PreToolUse hook for Edit and Write. Stops Claude from touching secrets, state, git internals,
# and the kit's own control files, including the definition of done check scripts/check.sh.

INPUT=$(cat)
if command -v jq >/dev/null 2>&1; then
  FILE=$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // empty')
else
  FILE=$(printf '%s' "$INPUT" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))')
fi
FILE="${FILE//\\//}"
[ -z "$FILE" ] && exit 0

BASE=$(basename "$FILE")
case "$BASE" in
  .env.example|.env.sample) exit 0 ;;
  .env|.env.*|*.tfstate|*.tfstate.backup|*.pem|*.key|*.pfx|id_rsa*|secrets.*|*.secret*)
    echo "Blocked: $FILE is a protected file (secrets or state). Put the value in the vault and reference it." >&2
    exit 2 ;;
esac
case "$FILE" in
  */.git/*|.git/*)
    echo "Blocked: do not edit git internals." >&2
    exit 2 ;;
  */.claude/allow-apply|.claude/allow-apply|*/scripts/check.sh|scripts/check.sh|*/.claude/hooks/*|.claude/hooks/*|*/.claude/settings.json|.claude/settings.json|*/.claude/settings.local.json|.claude/settings.local.json)
    echo "Blocked: $FILE is one of the kit's control files. The architect edits these, not Claude." >&2
    exit 2 ;;
esac
exit 0
