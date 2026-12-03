---
name: compliance
description: Phase G Compliance Assessment for one work package. The reviewer subagent checks the implementation against the governing architecture and assigns a TOGAF compliance level. The architecture board decides whether the work package closes.
argument-hint: "<WP-ID>"
disable-model-invocation: true
---

# Compliance Assessment $ARGUMENTS

Formal Compliance Assessments are a Large tier deliverable, run per release or per work package. Medium and Small use the self review in each pull request instead. If tailored-adm.md marks Compliance Assessments as skip or light, say so and offer the PR self review checklist.

## Tailoring check

A hook has already checked the approved tailoring, the phase order, and the Architecture Contract before this command reached you. If its note says an override is active, record what the override covered in `governance-log/adm-status.md`.

Now read `docs/architecture-repository/architecture-capability/tailored-adm.md`. For each deliverable this command produces, follow its level in the deliverable selection table: include means the full template, light means only the light version listed in `tailoring-guide.md` section 6, skip means do not produce it.

Paths are relative to `docs/architecture-repository/`.

1. Copy `reference-library/compliance-assessment-template.md` to `governance-log/compliance-assessments/$ARGUMENTS.md`.
2. Send the `reviewer` subagent the work package ID, the governing baseline commit from the Architecture Contract, and paths to the ADD, ARS, register, contracts, stories, and code. Do not send your own view of the work.
3. The reviewer fills the checklist with evidence, lists features implemented but not specified, and recommends a compliance level using the TOGAF levels in `architecture-capability/phase-review-criteria.md`.
4. For each unspecified feature, recommend remove it or raise `/adm:change`.
5. Lead with the recommended level and decision. Ask the architect for the board decision.
6. Record the decision in the assessment and in adm-status.md. The work package closes only at Conformant or Fully conformant. At Compliant or Consistent, list the missing features and offer three routes: build them, move them to another work package through `/adm:change`, or ask the board for a dispensation. Non conformant always keeps it open.
