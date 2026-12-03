---
name: gate
description: ADM phase review. Runs the automated checks, checks a phase's deliverables against the criteria in phase-review-criteria.md using the independent reviewer subagent, then records the architecture board decision in the governance log.
argument-hint: "<P | A | BCD | B | C | D | E | F | G>"
disable-model-invocation: true
---

# Phase review $ARGUMENTS

Paths are relative to `docs/architecture-repository/`. This review is read only until the architect decides. Report what you find. Do not fix during the review.

1. Read the phase reviews table in `architecture-capability/tailored-adm.md`. If $0 is not a held review, say which review covers it and stop.
2. If the repo has code, run `scripts/check.sh <tier>` with the tier from tailored-adm.md and keep the real output. A failure is a finding.
3. If the review covers Phase G, or code exists and the review covers BCD or later, run `/adm:architecture-check` (or read one no older than the last merged work package). Every Violated or Strained, unrecorded verdict without an approved route is a finding.
4. Load the criteria for every phase the review covers from `architecture-capability/phase-review-criteria.md`. For B, C, or D alone, use the BCD criteria limited to that domain. Drop criteria for deliverables marked skip. For deliverables marked light, check only the light version from `tailoring-guide.md`. Floor deliverables are always checked in full.
5. Send the `reviewer` subagent the criteria and the paths to the evidence. Do not send your own summary or opinion of the work.
6. Run `/adm:requirements trace` for the phase and include any untraced requirements as findings.
7. Present a table: criterion, met or not met or n/a, evidence, finding.
8. Summarize in five parts: what changed in the phase, how it was verified (with the check output), what was deferred and why, principle exceptions and the ADR that records each, and open questions.
9. Recommend approved, approved with conditions, or rejected. Lead with the recommendation.
10. Ask the architect for the decision with AskUserQuestion: Approve, Revise, or Discuss, your recommendation first. For client work, record which client approver agreed.
11. Append the entry to `governance-log/phase-reviews.md`. On approval, add the review code to `reviews_approved` in adm-status.md (the hook reads it), and update `current_phase` and `last_phase_approved`. When review P is approved, set `selection_status: approved` in tailored-adm.md. Never add a review to `reviews_approved` without the architect's explicit decision in this conversation.
