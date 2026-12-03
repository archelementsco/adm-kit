#!/usr/bin/env bash
# Stop hook. When Claude tries to end its turn, run the project's scripts/check.sh with the tier as $1.
# Exit 2 sends the failure output back to Claude so it keeps working until the definition of done holds.
# Never blocks when the project has no executable scripts/check.sh, so the kit stays language agnostic.
# Claude Code ends the turn anyway after eight blocks in a row, so a check Claude cannot fix does not loop forever.

cat >/dev/null 2>&1   # hook input is not needed
ROOT="${CLAUDE_PROJECT_DIR:-.}"
CHECK="$ROOT/scripts/check.sh"
TAILOR="$ROOT/docs/architecture-repository/architecture-capability/tailored-adm.md"
[ -x "$CHECK" ] || exit 0

TIER=$(grep -E '^- tier:' "$TAILOR" 2>/dev/null | head -1 | sed -E 's/^- tier:[[:space:]]*//; s/[[:space:]]*<!--.*//; s/[[:space:]]*$//')
case "$TIER" in small|medium|large) ;; *) TIER="" ;; esac

OUT=$(cd "$ROOT" && "$CHECK" "$TIER" 2>&1); RC=$?
[ $RC -eq 0 ] && exit 0
echo "Definition of done check failed (scripts/check.sh, tier ${TIER:-not set}). Fix these before you finish:" >&2
printf '%s\n' "$OUT" | tail -40 >&2
exit 2
