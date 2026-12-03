#!/usr/bin/env bash
# Shared reads of the ADM state, sourced by adm-check.sh and code-ready.sh so the hook and the readiness
# report can never disagree about what the state says. Defines paths and functions only. Runs nothing.

ROOT="${CLAUDE_PROJECT_DIR:-.}"
REPO="$ROOT/docs/architecture-repository"
TAILOR="$REPO/architecture-capability/tailored-adm.md"
STATUS="$REPO/governance-log/adm-status.md"

# val <field> <file>: the value of a "- field: value" line, without trailing comments or spaces
val() { grep -E "^- $1:" "$2" 2>/dev/null | head -1 | sed -E "s/^- $1:[[:space:]]*//; s/[[:space:]]*<!--.*//; s/[[:space:]]*$//"; }

# level <phase row>: include, light, or skip from the phase selection table in tailored-adm.md
level() { grep -E "^\| $1 \|" "$TAILOR" | head -1 | awk -F'|' '{gsub(/ /,"",$3); print $3}'; }

# pos <review code>: where a phase review sits in the ADM order. 99 for anything unknown
pos() { case "$1" in P) echo 0;; A) echo 1;; B) echo 2;; C) echo 3;; D|BCD) echo 4;; E) echo 5;; F) echo 6;; G) echo 7;; *) echo 99;; esac; }

# override_reason: the architect's override line from adm-status.md, empty when none is active
override_reason() { local o; o="$(val override "$STATUS")"; case "$o" in ""|none|None|TODO) o="" ;; esac; printf '%s' "$o"; }
