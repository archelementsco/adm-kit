#!/usr/bin/env bash
# PreToolUse hook for Bash. Blocks a git commit when lines added in the staged diff look like a credential.
# Prints file names only, never the matched value, so the secret stays out of the transcript.
# Limit: in "git add . && git commit" the scan runs before the add, so newly added files are not seen.
# GitHub secret scanning with push protection is the backstop. Works with macOS bash 3.2 and BSD grep.

INPUT=$(cat)
if command -v jq >/dev/null 2>&1; then
  CMD=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // empty')
  HOOK_CWD=$(printf '%s' "$INPUT" | jq -r '.cwd // empty')
else
  CMD=$(printf '%s' "$INPUT" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))')
  HOOK_CWD=$(printf '%s' "$INPUT" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("cwd",""))')
fi
printf '%s' "$CMD" | grep -Eq '(^|[[:space:];&|])git([[:space:]]+-[a-zA-Z][[:space:]]+[^[:space:]]+)*[[:space:]]+commit([[:space:]]|$)' || exit 0

DIR="${HOOK_CWD:-${CLAUDE_PROJECT_DIR:-.}}"
git -C "$DIR" rev-parse --git-dir >/dev/null 2>&1 || exit 0

PATTERN='AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----|AccountKey=[A-Za-z0-9+/=]{20,}|SharedAccessSignature=|[?&]sig=[A-Za-z0-9%]{20,}|ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,}|sk-ant-[A-Za-z0-9_-]{20,}|xox[abpr]-[A-Za-z0-9-]{10,}|"private_key":'

FLAGGED=""
for F in $(git -C "$DIR" diff --cached --name-only --diff-filter=ACM); do
  if git -C "$DIR" diff --cached -U0 -- "$F" | grep -E '^\+' | grep -Ev '^\+\+\+' | grep -Eq -- "$PATTERN"; then
    FLAGGED="$FLAGGED $F"
  fi
done

if [ -n "$FLAGGED" ]; then
  echo "Blocked by delivery kit guard: staged changes look like they contain a credential in:$FLAGGED" >&2
  echo "Remove the value, reference it from Key Vault or a GitHub Actions secret, restage, and commit again." >&2
  exit 2
fi
exit 0
