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
set_line() { sed -i.bak -E "s|^- $2:.*|- $2: $3|" "$1" && rm -f "$1.bak"; }
set_level() { sed -i.bak -E "s/^\| $1 \| [A-Za-z]+ \|/| $1 | $2 |/" "$TA" && rm -f "$TA.bak"; }

# ---------- Small
setup
STAGE="small: fresh"
grep -qxF '*.sh text eol=lf' "$T/.gitattributes" && PASS=$((PASS+1)) || { FAIL=$((FAIL+1)); echo "FAIL install did not add .gitattributes with the LF rule [$STAGE]"; }
c allow preliminary; c allow lean-start; c allow gate P; c allow status; c allow change "retailor: x"; c allow requirements trace; c allow architecture-check; c allow code-review security
c block build REQ-1; h block adm:build REQ-1; h allow adm:lean-start ""; h allow adm:init ""
STAGE="small: approved at P"
for p in "Preliminary" "A Architecture Vision" "D Technology" "G Implementation Governance"; do set_level "$p" light; done
for p in "B Business" "C Data" "C Application" "E Opportunities and Solutions" "F Migration Planning" "H Change Management"; do set_level "$p" skip; done
set_line "$TA" tier small; set_line "$TA" reviews_held "P"; set_line "$TA" contract_required no; set_line "$TA" selection_status approved; set_line "$ST" reviews_approved "P"
c allow build REQ-1; h allow adm:build REQ-1; c allow pipeline; c allow infra dev
c block migration; c block opportunities; c allow define; c block define B; c allow vision
rm -rf "$T"

# ---------- Medium
setup
STAGE="medium: approved at P"
for p in "Preliminary" "C Data" "C Application" "D Technology" "E Opportunities and Solutions" "F Migration Planning" "G Implementation Governance" "H Change Management"; do set_level "$p" light; done
set_level "A Architecture Vision" include; set_level "B Business" skip
set_line "$TA" tier medium; set_line "$TA" reviews_held "P, A, BCD, F"; set_line "$TA" contract_required yes; set_line "$TA" selection_status approved; set_line "$ST" reviews_approved "P"
c allow vision; c block define; c block migration; c block build STORY-01.1; c block define B
STAGE="medium: A approved"
set_line "$ST" reviews_approved "P, A"
c allow define; c allow define C; c block define B; c block migration; c block opportunities
STAGE="medium: BCD approved"
set_line "$ST" reviews_approved "P, A, BCD"
c allow migration; c allow opportunities; c allow estimate; c block contract; c block build STORY-01.1
STAGE="medium: F approved, contract unsigned"
set_line "$ST" reviews_approved "P, A, BCD, F"
c allow contract; c block build STORY-01.1; c block infra dev; c block release test; h block adm:compliance WP-01
STAGE="medium: contract signed"
set_line "$ST" contract_status signed
c allow build STORY-01.1; c allow infra dev; c allow pipeline; c allow compliance WP-01; c allow release test; c allow handoff; h allow adm:build STORY-01.1
STAGE="medium: override"
set_line "$ST" reviews_approved "P"; set_line "$ST" contract_status unsigned
c block build STORY-01.1; set_line "$ST" override "sponsor demo Friday, approved by architect"; c allow build STORY-01.1; set_line "$ST" override none; c block build STORY-01.1
rm -rf "$T"

STAGE="no kit installed"
E=$(mktemp -d); CLAUDE_PROJECT_DIR="$E" "$CHK" build x >/dev/null 2>&1 && PASS=$((PASS+1)) || { FAIL=$((FAIL+1)); echo "FAIL no kit"; }; rm -rf "$E"
echo "adm state tests: $PASS passed, $FAIL failed"
[ $FAIL -eq 0 ]
