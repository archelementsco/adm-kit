---
name: change
description: TOGAF Phase H Architecture Change Management. Raise a change request, assess impact across requirements, building blocks, work packages, ADRs, and contracts, classify it as simplification, incremental, or re-architecting, and route it to the right ADM phase.
argument-hint: "\"<what is changing and why>\""
disable-model-invocation: true
---

# Change request

## Tailoring check

A hook has already checked the approved tailoring, the phase order, and the Architecture Contract before this command reached you. If its note says an override is active, record what the override covered in `governance-log/adm-status.md`.

Now read `docs/architecture-repository/architecture-capability/tailored-adm.md`. For each deliverable this command produces, follow its level in the deliverable selection table: include means the full template, light means only the light version listed in `tailoring-guide.md` section 6, skip means do not produce it.

Paths are relative to `docs/architecture-repository/`.

1. Copy `reference-library/change-request-template.md` to `governance-log/change-requests/CR-<next>-<slug>.md`. Describe the change from $ARGUMENTS and name the driver.
2. Impact assessment. Search the register, ADD, ARS, building block catalog, roadmap, plan, ADRs, and `contracts/`. List every affected ID.
3. Classify using TOGAF change classes:
   - Simplification: reduces or simplifies. Handle through change management.
   - Incremental: adds value within the current architecture. Partial re-architecting at the earliest affected phase.
   - Re-architecting: changes the architecture fundamentally. New ADM cycle from Phase A.
4. Recommend the class and route, with reasoning in three lines or fewer. Ask the architecture board to decide.
5. On approval:
   - Simplification: update the plan, backlog, and register directly, then continue Phase G.
   - Incremental: set `current_phase` in adm-status.md to the re-entry phase and run that phase command for the affected scope only.
   - Re-architecting: draft a new Request for Architecture Work and set the phase to A.
6. If the change is a retailoring request (it starts with `retailor:`), update the selection tables, the phase reviews table, and the `reviews_held` line in `tailored-adm.md` on approval, and add a line to its Changing the selection table.
7. Record the CR in the register change history and in adm-status.md under open change requests until it is implemented.
