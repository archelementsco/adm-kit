---
name: migration
description: TOGAF Phase F Migration Planning. Prioritize work packages, finalize the Architecture Roadmap, and produce the Implementation and Migration Plan with stories and tasks carrying acceptance criteria at both levels. Optionally push the backlog to the ticketing system.
argument-hint: "[push]"
disable-model-invocation: true
---

# Phase F Migration Planning

## Tailoring check

A hook has already checked the approved tailoring, the phase order, and the Architecture Contract before this command reached you. If its note says an override is active, record what the override covered in `governance-log/adm-status.md`.

Now read `docs/architecture-repository/architecture-capability/tailored-adm.md`. For each deliverable this command produces, follow its level in the deliverable selection table: include means the full template, light means only the light version listed in `tailoring-guide.md` section 6, skip means do not produce it.

Paths are relative to `docs/architecture-repository/`.

## Plan

0. If Phase E was skipped, first do its essential work here: consolidate the gaps from the ADD, record reuse, buy, or build per building block, and group the work into work packages.
1. Prioritize work packages by business value, risk, and dependency. Riskiest integration early, after platform foundations.
2. Estimate effort and run cost change per work package. Fill the cost and value table.
3. Finalize `architecture-landscape/architecture-roadmap.md`.
4. Write the approach, sequence, cost and value, and risks in `architecture-landscape/implementation-and-migration-plan.md`.

## Backlog

Write the work package backlog at the end of the plan, in the format the plan shows.

1. Every story traces to requirements by REQ ID, to its work package, and to one feature by FEAT ID. Group stories into features a user or operator would name, and fill the Features table in the plan. A feature can span work packages.
2. Every story has story level AC in Given, When, Then form.
3. Every task has task level AC that a test or command verifies. No task AC like "works correctly."
4. A story fits one `/adm:build` session. Split anything sized L.
5. Every NFR in the ARS maps to at least one story.
6. Update the register trace column with the story IDs.

## If $ARGUMENTS is `push`

Use the ticketing MCP server named in the SoAW settings if it is connected. Create one epic per work package, stories under epics, tasks as subtasks. Show the first work package as a dry run and wait for approval. Write the ticket keys back into the plan.

Update adm-status.md. Tell the architect to run `/adm:gate F`.
