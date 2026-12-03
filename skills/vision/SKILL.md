---
name: vision
description: TOGAF Phase A Architecture Vision. Starting from the Request for Architecture Work, map stakeholders, set drivers, goals, KPIs, and scope, then draft the Architecture Vision and Statement of Architecture Work for sponsor approval.
argument-hint: "[path to SOW, RFP, or request]"
disable-model-invocation: true
---

# Phase A Architecture Vision

## Tailoring check

A hook has already checked the approved tailoring, the phase order, and the Architecture Contract before this command reached you. If its note says an override is active, record what the override covered in `governance-log/adm-status.md`.

Now read `docs/architecture-repository/architecture-capability/tailored-adm.md`. For each deliverable this command produces, follow its level in the deliverable selection table: include means the full template, light means only the light version listed in `tailoring-guide.md` section 6, skip means do not produce it.

Paths are relative to `docs/architecture-repository/`.

1. Read `governance-log/request-for-architecture-work.md` from the Preliminary Phase. It is the input to this phase. If $ARGUMENTS names a newer source document, read it and update the request first.
2. Ask the architect for what is missing, three or four questions at a time, highest impact first: sponsor, outcome and KPIs, scope boundaries, cloud, IaC tool, target date.
3. Push back on goals without a measure. "Modernize the platform" is not a goal. Ask for the measurable result.
4. Map stakeholders with their concerns and the view that addresses each.
5. Draft `architecture-landscape/architecture-vision.md`. Two pages at most. Include a high level baseline and target diagram and the capabilities affected.
6. Add drivers, business requirements, constraints, and assumptions to the requirements register with IDs and sources.
7. Draft `governance-log/statement-of-architecture-work.md`, including the Settings block every later phase reads.
8. Record the top risks in the SoAW and in adm-status.md.
9. Tell the architect to get sponsor approval on the SoAW, then run `/adm:gate A`.
