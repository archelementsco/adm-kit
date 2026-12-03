#!/usr/bin/env bash
# SessionStart hook. Prints the ADM phase and open items so Claude starts every session, and every resume after compaction, oriented.

ROOT="${CLAUDE_PROJECT_DIR:-.}"
REPO="$ROOT/docs/architecture-repository"
echo "Arch Elements ADM kit context"
if [ -f "$REPO/governance-log/adm-status.md" ]; then
  grep -E '^- (current_phase|last_phase_approved|reviews_approved|contract_status|override|open_change_requests|updated):' "$REPO/governance-log/adm-status.md" | sed 's/ *<!--.*//'
fi
if [ -f "$REPO/architecture-capability/tailored-adm.md" ]; then
  grep -E '^- (project_kinds|tier|forced_large|selection_status|contract_required):' "$REPO/architecture-capability/tailored-adm.md" | sed 's/ *<!--.*//'
  SKIPPED=$(grep -E '^\| [^|]+ \| skip \|' "$REPO/architecture-capability/tailored-adm.md" | cut -d'|' -f2 | sed 's/^ *//;s/ *$//' | paste -sd ',' -)
  [ -n "$SKIPPED" ] && echo "Skipped by tailoring: $SKIPPED"
  grep -q '^- selection_status: approved' "$REPO/architecture-capability/tailored-adm.md" || echo "Tailoring not yet approved. A hook blocks phase commands after Preliminary until /adm:gate P is approved."
  if grep -q '^- tier: TODO' "$REPO/architecture-capability/tailored-adm.md"; then
    echo "Preliminary Phase not done. Suggest /adm:preliminary, or /adm:lean-start for Small work."
  fi
fi
if [ -f "$ROOT/.claude/allow-apply" ]; then
  echo "Apply allowed for: $(grep -v '^#' "$ROOT/.claude/allow-apply" | tr '\n' ' ')"
fi
exit 0
