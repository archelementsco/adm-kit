---
name: requirements
description: TOGAF Requirements Management. Add, change, trace, or assess the impact of requirements in the Architecture Requirements Repository. Runs in every phase. Use whenever a requirement appears, moves, or changes.
argument-hint: "<add \"text\" | change REQ-ID \"text\" | impact REQ-ID | trace | check>"
---

# Requirements Management

Register: `docs/architecture-repository/architecture-requirements-repository/requirements-register.md`.

- `add "text"`: classify the type (BUS, FUN, NFR, INT, CON, ASM), assign the next ID, record the source and current phase, status proposed. Ask the architect for priority if not obvious.
- `change REQ-ID "text"`: run impact first. If the current phase is F or later, the change goes through `/adm:change`. Otherwise update the row and add a change history line.
- `impact REQ-ID`: list every ABB, SBB, work package, story, test, ADR, and contract that traces to it. Say which phases would need to revisit their deliverables.
- `trace`: report requirements with no forward trace (no ABB after Phase D, no story after Phase F, no test after Phase G). These are gaps.
- `check`: look for duplicates, conflicts between requirements, requirements without a source, and NFRs without a measurable target.

When Claude invokes this on its own during another phase, keep the update small and mention it in the phase summary.
