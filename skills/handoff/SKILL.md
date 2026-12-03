---
name: handoff
description: Phase G close. Produce the runbook and handoff pack from the real repo and infrastructure state, update the Solutions Landscape, and prepare for the closing phase review.
disable-model-invocation: true
---

# Handoff

## Tailoring check

A hook has already checked the approved tailoring, the phase order, and the Architecture Contract before this command reached you. If its note says an override is active, record what the override covered in `governance-log/adm-status.md`.

Now read `docs/architecture-repository/architecture-capability/tailored-adm.md`. For each deliverable this command produces, follow its level in the deliverable selection table: include means the full template, light means only the light version listed in `tailoring-guide.md` section 6, skip means do not produce it.

Paths are relative to `docs/architecture-repository/`. Build from what exists, not from what the documents say should exist. Read the IaC, pipeline, and code.

1. `docs/runbook.md`
   - deploy, rollback, rotate each secret, scale, restore from backup
   - top five failure modes with symptoms, checks, and fixes
   - where logs, metrics, and alerts live
2. `docs/handoff.md`
   - every cloud resource by environment, from IaC state, with monthly cost owner
   - every access holder and how to revoke the architect's access
   - open risks, known debt, dispensations, and recommended next work packages
   - accepted ADRs and the governing baseline
   - a link to `docs/features/README.md`, with any feature doc found out of date by the last architecture check
3. Bring the deployed solution inventory in `solutions-landscape/building-blocks.md` up to date.
4. Run the `reviewer` subagent on both documents against the Phase G criteria.
5. For client work, remind the architect to transfer repo ownership and IaC state and to remove personal credentials.
6. Confirm a release record exists in `governance-log/releases/` for each environment released. If not, tell the architect to run `/adm:release <env>` first.
7. Tell the architect to run `/adm:gate G`. After that, the engagement moves to Phase H.
