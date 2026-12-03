---
name: status
description: Write a short sponsor update from adm-status.md, the phase reviews, the plan, open change requests, and git history.
argument-hint: "[exec | detail]"
disable-model-invocation: true
---

# Status update

1. Read `docs/architecture-repository/governance-log/adm-status.md`, `phase-reviews.md`, open change requests, the Implementation and Migration Plan, and `git log --since="7 days ago" --oneline`.
2. `exec` or empty: five lines at most. ADM phase, what shipped, what is next, top risk, decision needed from the sponsor.
3. `detail`: add stories done and open, compliance levels by work package, open change requests, and cost to date if known.
4. Plain language. No architecture detail unless it changes a decision.
5. Print it for the architect to send. Do not send it.
