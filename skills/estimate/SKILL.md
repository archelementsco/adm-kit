---
name: estimate
description: Turn the Implementation and Migration Plan into an effort, schedule, and price estimate for a client proposal or SOW, with ranges and stated assumptions. Use after Phase F planning, or earlier for a rough order of magnitude.
argument-hint: "[rom | detailed] [hourly rate or day rate]"
disable-model-invocation: true
---

# Estimate

## Tailoring check

A hook has already checked the approved tailoring and the phase order before this command reached you.

Paths are relative to `docs/architecture-repository/`. Write the result to `docs/estimate.md`. This is a working paper for the architect, not a client document.

## Inputs

1. `detailed` (default): the work package backlog in `architecture-landscape/implementation-and-migration-plan.md`.
2. `rom`: no backlog yet. Use the SoAW scope and the ADD gaps, and say the result is a rough order of magnitude with a wide range.
3. The rate from $ARGUMENTS. If none is given, ask the architect. Never assume a rate.

## Method

1. Estimate each story in architect hours, not Claude hours. Count the time to direct, review, test, and approve. Review is the bottleneck, so size it honestly: reading a pull request, running it, and deciding.
2. Give three points per story: optimistic, likely, pessimistic. Roll up per work package.
3. Add lines the backlog does not show: architecture phases already spent or still to come, phase reviews, sponsor meetings, acceptance testing, go live, handoff, and a contingency line sized to the risk register.
4. Add run costs separately: cloud per environment from the ADD, and third party licenses. Mark who pays.
5. Add Claude usage as a cost line if the architect wants it visible. Ask.

## Output

1. Lead with the range: likely total, low, and high, in hours and in price.
2. A table per work package: stories, hours (low, likely, high), price.
3. Schedule: calendar weeks at the architect's stated weekly capacity. Ask for capacity if unknown.
4. Assumptions and exclusions, written so they can be pasted into a SOW.
5. The three things most likely to move the number.
6. Fixed price or time and materials: state which the range supports and why. A range wider than about 30 percent of the likely figure argues against fixed price.

Do not send or publish it. The architect decides what the client sees.
