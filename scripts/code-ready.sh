#!/usr/bin/env bash
# Code readiness report (WO-001 STORY-C9). Read only: it changes no file, label, branch, or worktree.
#
#   code-ready.sh           plain text report
#   code-ready.sh --json    the same report as JSON, for scripts such as the crew's preflight
#
# Code gate: may /adm:build run now. The verdict comes from the same three checks the adm-check.sh hook enforces,
# read through adm-lib.sh, so the two never disagree: tailoring approved, every held review before Phase G approved,
# and the Architecture Contract signed where the tailoring requires one. It lists every blocker, not only the first.
# It also reports findings that do not block (TODO left in the tier's artifacts, stories or tasks without acceptance
# criteria), which make the verdict "ready with findings". An active override makes the gate pass, as it does for the hook.
#
# Crew: taken from the project's own scripts/crew.sh check, which the project template ships.
#
# Exit 0 when the code gate is ready (with or without findings, or by override), 1 when not.

JSON=0
case "${1:-}" in --json) JSON=1 ;; "") ;; *) sed -n '2,15p' "$0"; exit 2 ;; esac

. "$(dirname "$0")/adm-lib.sh"   # ROOT, REPO, TAILOR, STATUS, val, level, pos, override_reason

TA_REL="docs/architecture-repository/architecture-capability/tailored-adm.md"
ST_REL="docs/architecture-repository/governance-log/adm-status.md"
LAND="docs/architecture-repository/architecture-landscape"
ARS_REL="docs/architecture-repository/architecture-requirements-repository/architecture-requirements-specification.md"

# Each item is detail, file, field, clear, next, joined by the unit separator. Not a tab: read merges empty tab fields.
US=$'\037'
BLOCKERS=(); WARNINGS=(); FINDINGS=()
item() { printf '%s' "$1$US$2$US$3$US$4$US${5:-$4}"; }
blocker() { BLOCKERS+=("$(item "$@")"); }
finding() { FINDINGS+=("$(item "$1" "$2" "" "$3")"); }

todos() { [ -f "$1" ] && grep -o 'TODO' "$1" | wc -l | tr -d ' ' || echo 0; }
# section_todos <file> <heading prefix>: TODO count in one "## " section, up to the next "## " heading
section_todos() { [ -f "$1" ] || { echo 0; return; }
  awk -v h="$2" 'index($0, h) == 1 {on=1; next} on && /^## / {on=0} on {n += gsub(/TODO/, "")} END {print n+0}' "$1"; }

# ---------- code gate
if [ ! -f "$TAILOR" ]; then
  VERDICT="not installed"
  NOKIT="The ADM kit is not installed here (no $TA_REL), so nothing gates code. Clear with /adm:init."
else
  TIER="$(val tier "$TAILOR")"

  # 1. Tailoring approved
  SEL="$(val selection_status "$TAILOR")"
  if [ "$SEL" != "approved" ]; then
    case "$TIER" in small|medium|large) NX="/adm:gate P" ;; *) NX="/adm:preliminary" ;; esac
    blocker "The tailoring selection is '${SEL:-missing}', not approved" "$TA_REL" "selection_status" "/adm:preliminary (or /adm:lean-start), then /adm:gate P" "$NX"
  fi

  # 2. Every held review before Phase G approved
  DONE=" $(val reviews_approved "$STATUS" | tr ',' ' ') "
  for r in $(val reviews_held "$TAILOR" | tr ',' ' '); do
    [ "$(pos "$r")" -lt 7 ] || continue
    case "$DONE" in *" $r "*) ;; *) blocker "Phase review $r is not approved" "$ST_REL" "reviews_approved" "/adm:gate $r" ;; esac
  done

  # 3. Architecture Contract signed where required
  if [ "$(val contract_required "$TAILOR")" != "no" ]; then
    CS="$(val contract_status "$STATUS")"
    [ "$CS" = "signed" ] || blocker "The Architecture Contract is '${CS:-missing}', not signed" "$ST_REL" "contract_status" "/adm:contract"
  fi

  # 4. The tier's artifacts through Phase D hold no TODO
  if [ "$TIER" = "small" ]; then
    RM="$ROOT/README.md"
    if [ ! -f "$RM" ]; then
      finding "README.md is missing, so the Small architecture sections are too" "README.md" "/adm:lean-start"
    else
      for s in Principles Vision Requirements Stack; do
        if grep -q "^## $s" "$RM"; then
          n="$(section_todos "$RM" "## $s")"; [ "$n" -gt 0 ] && finding "README.md section $s has $n TODO" "README.md" "/adm:lean-start"
        else
          finding "README.md has no ## $s section" "README.md" "/adm:lean-start"
        fi
      done
      while IFS= read -r req; do
        [ -n "$req" ] && finding "README.md requirement $req has no acceptance criterion" "README.md" "/adm:lean-start"
      done < <(awk '/^## /{on=($0 ~ /^## Requirements/)} !on{next}
        /^- \[[ xX]\] REQ-/ {if (cur != "" && !ac) print cur; match($0, /REQ-[A-Za-z0-9._-]+/); cur=substr($0, RSTART, RLENGTH); ac=0; next}
        /^[[:space:]]+- AC:/ {ac=1}
        END {if (cur != "" && !ac) print cur}' "$RM")
    fi
  elif [ "$TIER" = "medium" ] || [ "$TIER" = "large" ]; then
    VIS="$ROOT/$LAND/architecture-vision.md"
    if [ "$(level "A Architecture Vision")" != "skip" ]; then
      n="$(todos "$VIS")"; [ "$n" -gt 0 ] && finding "The Architecture Vision has $n TODO" "$LAND/architecture-vision.md" "/adm:vision"
    fi
    ADD="$ROOT/$LAND/architecture-definition-document.md"
    for pair in "B Business:2" "C Data:3" "C Application:4" "D Technology:5"; do
      ph="${pair%:*}"; sec="${pair##*:}"
      [ "$(level "$ph")" = "skip" ] && continue
      n="$(section_todos "$ADD" "## $sec.")"; [ "$n" -gt 0 ] && finding "The Architecture Definition Document section $sec ($ph) has $n TODO" "$LAND/architecture-definition-document.md" "/adm:define"
    done
    ARS="$ROOT/$ARS_REL"
    n=0; for sec in 1 2 3 4 5; do n=$((n + $(section_todos "$ARS" "## $sec."))); done
    [ "$n" -gt 0 ] && finding "The Architecture Requirements Specification has $n TODO in sections 1 to 5" "$ARS_REL" "/adm:define"
    case "$(val forced_large "$TAILOR")" in *money*|*autonomous*)
      n="$(section_todos "$ARS" "## 6.")"; [ "$n" -gt 0 ] && finding "The money, autonomy, and safety NFRs have $n TODO" "$ARS_REL" "/adm:define" ;;
    esac

    # 5. Backlog: at least one story with story level AC, and a task level AC under every task
    PLAN_REL="$LAND/implementation-and-migration-plan.md"
    if [ -f "$ROOT/$PLAN_REL" ]; then
      while IFS= read -r line; do
        case "$line" in
          NOSTORY) finding "The backlog has no story yet" "$PLAN_REL" "/adm:migration" ;;
          NOSTORYAC) finding "No story in the backlog has story level acceptance criteria" "$PLAN_REL" "/adm:migration" ;;
          TASK*) finding "${line%% *} has no task level AC" "$PLAN_REL" "/adm:migration" ;;
        esac
      done < <(awk '
        /<!-- backlog starts here -->/ {started=1; stories=0; withac=0; next}
        /^```/ {fence=!fence; next}
        fence {next}
        /^### STORY-/ {stories++; next}
        /^- AC[0-9]+ / {withac++; next}
        pending != "" {if ($0 ~ /^[[:space:]]+- AC:/) {pending=""; next} else if ($0 !~ /^[[:space:]]*$/) {print pending " missing"; pending=""}}
        /^- TASK-/ {match($0, /TASK-[A-Za-z0-9._-]+/); pending=substr($0, RSTART, RLENGTH)}
        END {if (pending != "") print pending " missing"; if (stories == 0) print "NOSTORY"; else if (withac == 0) print "NOSTORYAC"}' "$ROOT/$PLAN_REL")
    else
      finding "The Implementation and Migration Plan is missing" "$PLAN_REL" "/adm:migration"
    fi
  fi

  # 6. An active override passes the gate, as it does for the hook. What it covers is shown as warnings.
  OVERRIDE="$(override_reason)"
  if [ -n "$OVERRIDE" ]; then
    WARNINGS=("${BLOCKERS[@]}"); BLOCKERS=()
    VERDICT="ready (override: $OVERRIDE)"
  elif [ ${#BLOCKERS[@]} -gt 0 ]; then VERDICT="not ready"
  elif [ ${#FINDINGS[@]} -gt 0 ]; then VERDICT="ready with findings"
  else VERDICT="ready"
  fi
fi

if [ ${#BLOCKERS[@]} -gt 0 ]; then NEXT="${BLOCKERS[0]##*$US}"
elif [ ${#FINDINGS[@]} -gt 0 ] && [ -z "${OVERRIDE:-}" ]; then NEXT="${FINDINGS[0]##*$US}"
elif [ "$VERDICT" = "not installed" ]; then NEXT="/adm:init"
else NEXT="/adm:build"
fi

# ---------- crew
CREW_SH="$ROOT/scripts/crew.sh"
if [ -f "$CREW_SH" ]; then
  if [ $JSON = 1 ]; then CREW_JSON="$(bash "$CREW_SH" check --json 2>/dev/null)"; else CREW_TEXT="$(bash "$CREW_SH" check 2>&1)"; fi
  CREW_VERDICT=""
else
  CREW_VERDICT="not installed"
  CREW_DETAIL="This project has no scripts/crew.sh. The crew comes from the project template."
  CREW_CLEAR="scripts/sync-template.sh"
fi

# ---------- output
js() { printf '"'; printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/\t/\\t/g' | awk 'BEGIN{ORS=""} NR>1{print "\\n"} {print}'; printf '"'; }
items_json() { local first=1 it; printf '['
  for it in "$@"; do
    [ $first = 1 ] || printf ','; first=0
    IFS="$US" read -r d f fl c nx <<< "$it"
    printf '{"detail":%s,"file":%s,"field":%s,"clear":%s}' "$(js "$d")" "$(js "$f")" "$(js "$fl")" "$(js "$c")"
  done; printf ']'; }
items_text() { local label=$1 it; shift
  for it in "$@"; do
    IFS="$US" read -r d f fl c nx <<< "$it"
    printf '  %s: %s (%s%s). Clear with %s\n' "$label" "$d" "$f" "${fl:+: $fl}" "$c"
  done; }

if [ $JSON = 1 ]; then
  printf '{"code_gate":{"verdict":%s,"override":%s,' "$(js "$VERDICT")" "$(js "${OVERRIDE:-}")"
  printf '"blockers":%s,"warnings":%s,"findings":%s},' "$(items_json "${BLOCKERS[@]}")" "$(items_json "${WARNINGS[@]}")" "$(items_json "${FINDINGS[@]}")"
  if [ -n "$CREW_VERDICT" ]; then
    printf '"crew":{"verdict":%s,"detail":%s,"clear":%s},' "$(js "$CREW_VERDICT")" "$(js "$CREW_DETAIL")" "$(js "$CREW_CLEAR")"
  elif [ -n "$CREW_JSON" ]; then printf '"crew":%s,' "$CREW_JSON"
  else printf '"crew":{"verdict":"error","detail":"scripts/crew.sh check --json printed nothing","clear":"scripts/crew.sh check"},'
  fi
  printf '"next":%s}\n' "$(js "$NEXT")"
else
  echo "Code gate: $VERDICT"
  [ -n "${NOKIT:-}" ] && echo "  $NOKIT"
  items_text Blocker "${BLOCKERS[@]}"
  [ -n "${OVERRIDE:-}" ] && [ ${#WARNINGS[@]} -gt 0 ] && echo "  The override covers these. Record what it covered in adm-status.md:"
  items_text Warning "${WARNINGS[@]}"
  items_text Finding "${FINDINGS[@]}"
  if [ -n "$CREW_VERDICT" ]; then
    echo "Crew: $CREW_VERDICT"; echo "  $CREW_DETAIL Clear with $CREW_CLEAR"
  else
    printf '%s\n' "$CREW_TEXT"
  fi
  echo "Next: $NEXT"
fi

[ "$VERDICT" = "not ready" ] && exit 1
exit 0
