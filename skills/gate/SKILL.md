---
name: gate
description: ADM phase review. Checks a phase's deliverables against the criteria in phase-review-criteria.md using the independent reviewer subagent, then records the architecture board decision in the governance log.
argument-hint: "<P | A | BCD | B | C | D | E | F | G>"
disable-model-invocation: true
---

# Phase review $ARGUMENTS

Paths are relative to `docs/architecture-repository/`.

1. Read the phase reviews table in `architecture-capability/tailored-adm.md`. If $0 is not a held review, say which review covers it and stop.
2. Load the criteria for every phase the review covers from `architecture-capability/phase-review-criteria.md`. For B, C, or D alone, use the BCD criteria limited to that domain. Drop criteria for deliverables marked skip. For deliverables marked light, check only the light version from `tailoring-guide.md`. Floor deliverables are always checked in full.
3. Send the `reviewer` subagent the criteria and the paths to the evidence. Do not send your own summary or opinion of the work.
4. Run `/adm:requirements trace` for the phase and include any untraced requirements as findings.
5. Present a table: criterion, met or not met or n/a, evidence, finding.
6. Recommend approved, approved with conditions, or rejected. Lead with the recommendation.
7. Ask the architect for the decision with AskUserQuestion: Approve, Revise, or Discuss, your recommendation first. For client work, record which client approver agreed.
8. Append the entry to `governance-log/phase-reviews.md`. On approval, add the review code to `reviews_approved` in adm-status.md (the hook reads it), and update `current_phase` and `last_phase_approved`. When review P is approved, set `selection_status: approved` in tailored-adm.md. Never add a review to `reviews_approved` without the architect's explicit decision in this conversation.
