#!/usr/bin/env bash
# Walks the phase state check (scripts/adm-check.sh) through a Small and a Medium project in throwaway folders.
# Usage: tests/adm-tests.sh     (exit 0 when every case matches)
KIT="$(cd "$(dirname "$0")/.." && pwd)"; CHK="$KIT/scripts/adm-check.sh"
PASS=0; FAIL=0
setup() { T=$(mktemp -d); "$KIT/scripts/install-templates.sh" "$T" >/dev/null || { echo "install failed"; exit 1; }
  export CLAUDE_PROJECT_DIR="$T"; TA="$T/docs/architecture-repository/architecture-capability/tailored-adm.md"; ST="$T/docs/architecture-repository/governance-log/adm-status.md"; }
c() { want=0; [ "$1" = block ] && want=2; shift; "$CHK" "$@" >/dev/null 2>&1; rc=$?
  if [ $rc -eq $want ]; then PASS=$((PASS+1)); else FAIL=$((FAIL+1)); echo "FAIL want=$want got=$rc :: $* [$STAGE]"; fi; }
h() { want=0; [ "$1" = block ] && want=2; printf '{"hook_event_name":"UserPromptExpansion","command_name":"%s","command_args":"%s"}' "$2" "$3" | "$CHK" >/dev/null 2>&1; rc=$?
  if [ $rc -eq $want ]; then PASS=$((PASS+1)); else FAIL=$((FAIL+1)); echo "FAIL want=$want got=$rc :: hook $2 $3 [$STAGE]"; fi; }
CR="$KIT/scripts/code-ready.sh"
cr() { # code-ready must agree with adm-check build: exit 0 when the hook allows build, 1 when it blocks
  "$CHK" build x >/dev/null 2>&1; a=$?; [ $a -eq 2 ] && a=1
  "$CR" >/dev/null 2>&1; b=$?
  if [ -f "$CR" ] && [ $a -eq $b ]; then PASS=$((PASS+1)); else FAIL=$((FAIL+1)); echo "FAIL code-ready exit $b, adm-check build $a [$STAGE]"; fi; }
crx() { # expected exit, then each text the plain report must contain
  want=$1; shift; out="$("$CR" 2>&1)"; rc=$?; ok=1; [ $rc -eq $want ] || ok=0
  for t in "$@"; do printf '%s' "$out" | grep -qF -- "$t" || { ok=0; echo "  missing: $t"; }; done
  if [ $ok = 1 ]; then PASS=$((PASS+1)); else FAIL=$((FAIL+1)); echo "FAIL code-ready want exit $want got $rc [$STAGE]"; printf '%s\n' "$out" | sed 's/^/    | /'; fi; }
crn() { # text the plain report must not contain
  out="$("$CR" 2>&1)"; if printf '%s' "$out" | grep -qF -- "$1"; then FAIL=$((FAIL+1)); echo "FAIL code-ready should not say '$1' [$STAGE]"; else PASS=$((PASS+1)); fi; }
crj() { # jq filter that must be true on the --json report
  if "$CR" --json 2>/dev/null | jq -e "$1" >/dev/null 2>&1; then PASS=$((PASS+1)); else FAIL=$((FAIL+1)); echo "FAIL code-ready --json: $1 [$STAGE]"; fi; }
set_line() { sed -i.bak -E "s|^- $2:.*|- $2: $3|" "$1" && rm -f "$1.bak"; }
set_level() { sed -i.bak -E "s/^\| $1 \| [A-Za-z]+ \|/| $1 | $2 |/" "$TA" && rm -f "$TA.bak"; }

# ---------- Small
setup
STAGE="small: fresh"
grep -qxF '*.sh text eol=lf' "$T/.gitattributes" && PASS=$((PASS+1)) || { FAIL=$((FAIL+1)); echo "FAIL install did not add .gitattributes with the LF rule [$STAGE]"; }
c allow preliminary; c allow lean-start; c allow gate P; c allow status; c allow change "retailor: x"; c allow requirements trace; c allow architecture-check; c allow code-review security
c block build REQ-1; h block adm:build REQ-1; h allow adm:lean-start ""; h allow adm:init ""
cr
STAGE="small: approved at P"
for p in "Preliminary" "A Architecture Vision" "D Technology" "G Implementation Governance"; do set_level "$p" light; done
for p in "B Business" "C Data" "C Application" "E Opportunities and Solutions" "F Migration Planning" "H Change Management"; do set_level "$p" skip; done
set_line "$TA" tier small; set_line "$TA" reviews_held "P"; set_line "$TA" contract_required no; set_line "$TA" selection_status approved; set_line "$ST" reviews_approved "P"
c allow build REQ-1; h allow adm:build REQ-1; c allow pipeline; c allow infra dev
c block migration; c block opportunities; c allow define; c block define B; c allow vision
cr
rm -rf "$T"

# ---------- Medium
setup
cr
STAGE="medium: approved at P"
for p in "Preliminary" "C Data" "C Application" "D Technology" "E Opportunities and Solutions" "F Migration Planning" "G Implementation Governance" "H Change Management"; do set_level "$p" light; done
set_level "A Architecture Vision" include; set_level "B Business" skip
set_line "$TA" tier medium; set_line "$TA" reviews_held "P, A, BCD, F"; set_line "$TA" contract_required yes; set_line "$TA" selection_status approved; set_line "$ST" reviews_approved "P"
c allow vision; c block define; c block migration; c block build STORY-01.1; c block define B
cr
STAGE="medium: A approved"
set_line "$ST" reviews_approved "P, A"
c allow define; c allow define C; c block define B; c block migration; c block opportunities
cr
STAGE="medium: BCD approved"
set_line "$ST" reviews_approved "P, A, BCD"
c allow migration; c allow opportunities; c allow estimate; c block contract; c block build STORY-01.1
cr
STAGE="medium: F approved, contract unsigned"
set_line "$ST" reviews_approved "P, A, BCD, F"
c allow contract; c block build STORY-01.1; c block infra dev; c block release test; h block adm:compliance WP-01
cr
STAGE="medium: contract signed"
set_line "$ST" contract_status signed
c allow build STORY-01.1; c allow infra dev; c allow pipeline; c allow compliance WP-01; c allow release test; c allow handoff; h allow adm:build STORY-01.1
cr
STAGE="medium: override"
set_line "$ST" reviews_approved "P"; set_line "$ST" contract_status unsigned
c block build STORY-01.1; set_line "$ST" override "sponsor demo Friday, approved by architect"; c allow build STORY-01.1; set_line "$ST" override none; c block build STORY-01.1
cr
rm -rf "$T"

STAGE="no kit installed"
E=$(mktemp -d); CLAUDE_PROJECT_DIR="$E" "$CHK" build x >/dev/null 2>&1 && PASS=$((PASS+1)) || { FAIL=$((FAIL+1)); echo "FAIL no kit"; }
CLAUDE_PROJECT_DIR="$E" cr; CLAUDE_PROJECT_DIR="$E" crx 0 "not installed" "/adm:init"; rm -rf "$E"

# ---------- Code readiness report (WO-001 STORY-C9, cases 60 to 67)
medium() { # a Medium project approved through P, with the given reviews approved and contract state
  setup
  for p in "Preliminary" "C Data" "C Application" "D Technology" "E Opportunities and Solutions" "F Migration Planning" "G Implementation Governance" "H Change Management"; do set_level "$p" light; done
  set_level "A Architecture Vision" include; set_level "B Business" skip
  set_line "$TA" tier medium; set_line "$TA" reviews_held "P, A, BCD, F"; set_line "$TA" contract_required yes; set_line "$TA" selection_status approved
  set_line "$ST" reviews_approved "$1"; set_line "$ST" contract_status "$2"; }
BL="$T/docs/architecture-repository/architecture-landscape/implementation-and-migration-plan.md"
backlog() { # append a backlog with one story; $1 = yes to give its task an AC
  BL="$T/docs/architecture-repository/architecture-landscape/implementation-and-migration-plan.md"
  { printf '\n## WP-01 Board\n\n### STORY-01.1 Filter the board\nFeature: FEAT-01\n\nStory acceptance criteria\n- AC1 Given a board, when I filter, then only matches show\n\nTasks\n- TASK-01.1.1 Filter function\n'
    [ "$1" = yes ] && printf '  - AC: npm test board.filter passes\n'
    printf -- '- TASK-01.1.2 Filter UI\n  - AC: npm test board.ui passes\n'; } >> "$BL"; }

STAGE="60 fresh template"
setup; cr; crx 1 "Code gate: not ready" "selection_status" "/adm:gate P" "Next: /adm:preliminary"
crj '.code_gate.verdict == "not ready"'; crj '.code_gate.blockers | length >= 1'; rm -rf "$T"

STAGE="61 small ready"
setup
for p in "Preliminary" "A Architecture Vision" "D Technology" "G Implementation Governance"; do set_level "$p" light; done
for p in "B Business" "C Data" "C Application" "E Opportunities and Solutions" "F Migration Planning" "H Change Management"; do set_level "$p" skip; done
set_line "$TA" tier small; set_line "$TA" reviews_held "P"; set_line "$TA" contract_required no; set_line "$TA" selection_status approved; set_line "$ST" reviews_approved "P"
printf '# Tool\n\n## Principles\nCloud first.\n\n## Vision\nSave time.\n\n## Requirements\n- [ ] REQ-1 Import a file\n  - AC: Given a CSV, when I import, then rows appear\n- [ ] REQ-2 Export\n  - AC: Given rows, when I export, then a CSV is written\n\n## Stack\nNode.js 22.\n' > "$T/README.md"
cr; crx 0 "Code gate: ready"; crn "ready with findings"; crj '.code_gate.verdict == "ready"'
sed -i.bak '/^## Stack/i - [ ] REQ-3 Undo\n' "$T/README.md" && rm -f "$T/README.md.bak"
crx 0 "Code gate: ready with findings" "REQ-3"
rm -f "$T/README.md"; crx 0 "Code gate: ready with findings" "README.md"; rm -rf "$T"

STAGE="62 medium missing BCD, every blocker listed"
medium "P, A" unsigned; cr
crx 1 "Code gate: not ready" "/adm:gate BCD" "/adm:gate F" "/adm:contract" "Next: /adm:gate BCD"
crn "/adm:gate A "; crj '.code_gate.blockers | length == 3'; rm -rf "$T"

STAGE="63 contract unsigned"
medium "P, A, BCD, F" unsigned; cr; crx 1 "Code gate: not ready" "contract_status" "/adm:contract"; crn "/adm:gate"; rm -rf "$T"

STAGE="64 TODO in the Vision"
medium "P, A, BCD, F" signed; backlog yes; cr
crx 0 "Code gate: ready with findings" "architecture-vision.md" "TODO" "/adm:vision"
crj '.code_gate.verdict == "ready with findings"'; crj '[.code_gate.findings[].file] | any(test("architecture-vision.md"))'
crn "STORY-01.1"; crn ".md: /adm:"; crj '.code_gate.findings | all(.field == "" and (.clear | startswith("/adm:")))'; rm -rf "$T"

STAGE="65 story missing a task AC"
medium "P, A, BCD, F" signed; backlog no; crx 0 "ready with findings" "TASK-01.1.1" "/adm:migration"; crn "TASK-01.1.2"; rm -rf "$T"
medium "P, A, BCD, F" signed; crx 0 "ready with findings" "no story" "/adm:migration"; rm -rf "$T"

STAGE="66 override active"
medium "P" unsigned; set_line "$ST" override "sponsor demo Friday, approved by architect"; cr
crx 0 "Code gate: ready (override: sponsor demo Friday, approved by architect)" "Warning" "/adm:gate A" "/adm:contract"
crj '.code_gate.override != ""'; crj '.code_gate.warnings | length >= 2'; crj '.code_gate.blockers | length == 0'; rm -rf "$T"

STAGE="66a no crew in the project"
medium "P, A, BCD, F" signed; crx 0 "Crew: not installed" "scripts/sync-template.sh"; crj '.crew.verdict == "not installed"'

STAGE="AC4 changes nothing"
before="$(cd "$T" && find . -type f -exec cksum {} + | sort)"; "$CR" >/dev/null 2>&1; "$CR" --json >/dev/null 2>&1
after="$(cd "$T" && find . -type f -exec cksum {} + | sort)"
[ "$before" = "$after" ] && PASS=$((PASS+1)) || { FAIL=$((FAIL+1)); echo "FAIL code-ready changed files [$STAGE]"; }
rm -rf "$T"

STAGE="67 code-ready skill"
SK="$KIT/skills/code-ready/SKILL.md"
for t in "disable-model-invocation: true" "scripts/code-ready.sh"; do grep -qF -- "$t" "$SK" 2>/dev/null && PASS=$((PASS+1)) || { FAIL=$((FAIL+1)); echo "FAIL skill missing: $t"; }; done
grep -qE '^allowed-tools:.*(Edit|Write|NotebookEdit)' "$SK" 2>/dev/null && { FAIL=$((FAIL+1)); echo "FAIL skill allows a write tool"; } || PASS=$((PASS+1))
echo "adm state tests: $PASS passed, $FAIL failed"
[ $FAIL -eq 0 ]
