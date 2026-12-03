#!/usr/bin/env bash
# Mechanical ADM state check. Blocks a phase command that the approved tailoring or the phase order does not allow.
#
# Runs two ways
#   As a UserPromptExpansion hook: reads the hook JSON on stdin (command_name, command_args). Exit 2 blocks the command.
#   By hand:                       .claude/hooks/adm-check.sh <command> [argument]
#
# State it reads (all under docs/architecture-repository/)
#   architecture-capability/tailored-adm.md   - selection_status, - reviews_held, and the phase selection table
#   governance-log/adm-status.md              - reviews_approved, - contract_status, - override

ROOT="${CLAUDE_PROJECT_DIR:-.}"
REPO="$ROOT/docs/architecture-repository"
TAILOR="$REPO/architecture-capability/tailored-adm.md"
STATUS="$REPO/governance-log/adm-status.md"

if [ $# -ge 1 ]; then
  NAME="$1"; ARG="${2:-}"
else
  INPUT=$(cat)
  if command -v jq >/dev/null 2>&1; then
    NAME=$(printf '%s' "$INPUT" | jq -r '.command_name // empty'); ARG=$(printf '%s' "$INPUT" | jq -r '.command_args // empty')
  else
    NAME=$(printf '%s' "$INPUT" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("command_name",""))' 2>/dev/null)
    ARG=$(printf '%s' "$INPUT" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("command_args",""))' 2>/dev/null)
  fi
fi
NAME="${NAME##*:}"; NAME="${NAME#/}"          # drop a plugin prefix and a leading slash
ARG1="$(printf '%s' "$ARG" | awk '{print $1}')"

[ -f "$TAILOR" ] || exit 0                    # kit not installed here

val() { grep -E "^- $1:" "$2" 2>/dev/null | head -1 | sed -E "s/^- $1:[[:space:]]*//; s/[[:space:]]*<!--.*//; s/[[:space:]]*$//"; }
level() { grep -E "^\| $1 \|" "$TAILOR" | head -1 | awk -F'|' '{gsub(/ /,"",$3); print $3}'; }
stop() { echo "ADM check blocked /adm:$NAME: $1" >&2; exit 2; }
pos() { case "$1" in P) echo 0;; A) echo 1;; B) echo 2;; C) echo 3;; D|BCD) echo 4;; E) echo 5;; F) echo 6;; G) echo 7;; *) echo 99;; esac; }

case "$NAME" in
  vision)        NEED=1; PHASE="A Architecture Vision" ;;
  define)        case "$ARG1" in B) NEED=2; PHASE="B Business";; C) NEED=3; PHASE="C";; D) NEED=4; PHASE="D Technology";; *) NEED=2; PHASE="BCD";; esac ;;
  opportunities) NEED=5; PHASE="E Opportunities and Solutions" ;;
  migration) NEED=6; PHASE="F Migration Planning" ;;
  estimate)  NEED=6; PHASE="" ;;
  contract)      NEED=7; PHASE="" ;;
  build|infra|pipeline|compliance|handoff|release) NEED=7; PHASE=""; CONTRACT=1 ;;
  *) exit 0 ;;                                 # preliminary, lean-start, gate, change, requirements, status, anything else
esac

OVERRIDE="$(val override "$STATUS")"
case "$OVERRIDE" in ""|none|None|TODO) OVERRIDE="" ;; esac
if [ -n "$OVERRIDE" ]; then
  echo "ADM check: architect override is active ($OVERRIDE). /adm:$NAME allowed. Record what this override covered in adm-status.md."
  exit 0
fi

[ "$(val selection_status "$TAILOR")" = "approved" ] \
  || stop "the tailoring selection is not approved yet. Finish /adm:preliminary (or /adm:lean-start) and get /adm:gate P approved."

# Skipped phases
LV=""
case "$PHASE" in
  "") ;;
  BCD) ALL=skip; for p in "B Business" "C Data" "C Application" "D Technology"; do [ "$(level "$p")" = "skip" ] || ALL=""; done
       [ "$ALL" = "skip" ] && stop "Phases B, C, and D were all skipped in the approved tailoring. Next is /adm:opportunities or /adm:migration." ;;
  C)   [ "$(level "C Data")" = "skip" ] && [ "$(level "C Application")" = "skip" ] && stop "Phase C was skipped in the approved tailoring." ;;
  *)   LV="$(level "$PHASE")"; [ "$LV" = "skip" ] && stop "Phase $PHASE was skipped in the approved tailoring. To bring it back, run /adm:change \"retailor: ...\"." ;;
esac

# Phase order: every held review that comes before this command must be approved.
HELD="$(val reviews_held "$TAILOR" | tr ',' ' ')"
DONE=" $(val reviews_approved "$STATUS" | tr ',' ' ') "
for r in $HELD; do
  if [ "$(pos "$r")" -lt "$NEED" ]; then
    case "$DONE" in *" $r "*) ;; *) stop "phase review $r is not approved yet. Run /adm:gate $r first, or have the architect set an override line in adm-status.md." ;; esac
  fi
done

if [ -n "$CONTRACT" ] && [ "$(val contract_required "$TAILOR")" != "no" ] && [ "$(val contract_status "$STATUS")" != "signed" ]; then
  stop "the Architecture Contract is not signed. Run /adm:contract first."
fi

echo "ADM check passed for /adm:$NAME.${LV:+ Phase level is $LV.}"
exit 0
