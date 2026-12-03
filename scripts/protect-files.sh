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

# Crew files (WO-001 D15). The crew runs unattended on these, so only the architect changes them, by syncing the template.
case "$FILE" in
  */.claude/crew.conf|.claude/crew.conf|*/.claude/crew.conf.*|.claude/crew.conf.*|*/.claude/crew/*|.claude/crew/*|\
  */scripts/crew.sh|scripts/crew.sh|*/scripts/crew-*.sh|scripts/crew-*.sh|*/scripts/crew-allowed-tools.txt|scripts/crew-allowed-tools.txt|\
  */.claude/skills/crew-*/*|.claude/skills/crew-*/*|*/tests/crew/*|tests/crew/*)
    echo "Blocked: $FILE is a crew file. The architect changes crew files by syncing the template (scripts/sync-template.sh)." >&2
    exit 2 ;;
esac

# Story worktrees. Only the engineer running inside a worktree edits files in it. Paths compare without case,
# because Windows hands over drive letters and separators in either form.
lc() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }
LFILE="$(lc "$FILE")"
case "$LFILE" in
  */.claude/worktrees/*|.claude/worktrees/*)
    LROOT="$(lc "${CLAUDE_PROJECT_DIR:-}")"; LROOT="${LROOT//\\//}"; LROOT="${LROOT%/}"
    REST="${LFILE#"$LROOT"/}"
    case "$REST" in
      */.claude/worktrees/*|.claude/worktrees/*)
        echo "Blocked: $FILE is inside a crew story worktree. Only that story's engineer edits it." >&2
        exit 2 ;;
    esac ;;
esac

# Accepted ADRs are superseded, never edited. The one allowed edit turns the status line into
# "- status: superseded by NNNN". Anything else, including a Write over the whole file, is blocked.
case "$FILE" in
  */decision-log/[0-9][0-9][0-9][0-9]-*.md|decision-log/[0-9][0-9][0-9][0-9]-*.md)
    ADR="$FILE"
    [ -f "$ADR" ] || ADR="${CLAUDE_PROJECT_DIR:-.}/$FILE"
    if [ -f "$ADR" ] && grep -qE '^- status:[[:space:]]*accepted' "$ADR"; then
      field() { # name of a tool_input field
        if command -v jq >/dev/null 2>&1; then printf '%s' "$INPUT" | jq -r --arg k "$1" '.tool_input[$k] // empty'
        else printf '%s' "$INPUT" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("tool_input",{}).get(sys.argv[1],""))' "$1"; fi; }
      OLD="$(field old_string)"; NEW="$(field new_string)"
      one_line() { [ -n "$1" ] && [ "$(printf '%s' "$1" | wc -l | tr -d ' ')" = 0 ]; }
      if one_line "$OLD" && one_line "$NEW" \
         && printf '%s' "$OLD" | grep -qE '^- status:[[:space:]]*accepted([[:space:]]*<!--.*-->)?[[:space:]]*$' \
         && printf '%s' "$NEW" | grep -qE '^- status:[[:space:]]*superseded by [0-9]{4}([[:space:]]*<!--.*-->)?[[:space:]]*$'; then
        exit 0
      fi
      echo "Blocked: $FILE is an accepted ADR. Accepted ADRs are never edited. Draft a new ADR that supersedes it, then change only this file's status line to '- status: superseded by NNNN'." >&2
      exit 2
    fi ;;
esac
exit 0
