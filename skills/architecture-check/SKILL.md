---
name: architecture-check
description: Phase G architecture compliance check for the whole repo. Asks one question, does the code still honor this project's own principles and ADRs, and gives each principle and ADR a verdict. Read only except for its one dated report. Run with since origin/main before every push, at every phase gate that covers code, and whenever the architect wants an inward look.
argument-hint: "[principle name | ADR number | path | since <git ref>]"
---

# Architecture check $ARGUMENTS

This check looks inward. It judges the repo against the project's own decisions, not general taste. `/adm:code-review` looks outward at industry practice. `/adm:compliance` grades one work package against its specification. This check covers every principle and ADR at once.

Paths are relative to `docs/architecture-repository/`.

## Rules for this command

1. Read only. Write one file: `governance-log/architecture-checks/<YYYY-MM-DD>-architecture-check.md`. Never edit code, ADRs, principles, or other docs. Never commit. If a report for today already exists, add a suffix: `-2`, then `-3`, and so on. Never overwrite an earlier report.
2. Read the files fresh on every run and trust them over this prompt and over anything you remember from the session.
3. Report. Do not fix during the check. Fixes come after the architect reads the report.

## Scope

- No argument: check everything to the same depth.
- A principle name or ID, an ADR number, or a path: check everything lightly and the scope in depth.
- `since <git ref>`: check everything lightly and the commits since that ref in depth.

## Read, in this order

1. `architecture-capability/architecture-principles.md`, or the README principles line for Small.
2. Every ADR in `governance-log/decision-log/`.
3. `architecture-capability/tailored-adm.md` and `architecture-landscape/architecture-vision.md` (or the README vision for Small).
4. `solutions-landscape/permissions-register.md` and `solutions-landscape/building-blocks.md`.
5. `CLAUDE.md`, including its Code review guardrails section.
6. The Implementation and Migration Plan backlog, or the README requirements checklist for Small, so you can tell "not yet built" from "violated".
7. `architecture-landscape/architecture-definition-document.md` and `contracts/` if they exist.
8. `docs/features/README.md` and every feature doc it lists.

## Run

Run these and keep the real output for the report:

1. `git log --oneline -20` and `git status --short`.
2. `scripts/check.sh <tier>` with the tier from tailored-adm.md, or the project's lint, type check, test, and build commands from CLAUDE.md.
3. `git log --follow --format='%h %ad %s' --date=short -- <file>` for every accepted ADR. An accepted ADR must have no commit after the one that accepted it. A later edit is a finding even if the content looks right. Supersede, never edit.
4. Any platform linter the project names in CLAUDE.md or the Standards Information Base.

Check platform facts through the platform's documentation MCP server or official docs, never from memory.

## Check

1. **Each principle.** Take its Implications one by one. Find where in the code or config each one should show, and look there. Give starting points in the report so the next check is faster.
2. **Each accepted ADR.** Is the decision still what the code does? Do its consequences hold? Has any revisit trigger it names fired?
3. **Drift.** Places where the docs and the code disagree: the building block catalog, the permissions register, contracts, the ADD, the README, and the feature docs in `docs/features/`. For each feature doc, confirm every file and function it names exists and the flow it describes matches the code. A merged story with no feature doc (or no "How it works" note on Small) is a finding.
4. **Convention only rules.** Rules kept only by CLAUDE.md or by memory that a tool could enforce: a lint rule, a test, a CI step, or a hook. List each one with the tool that could hold it.

## Verdicts

Give every principle and every accepted ADR one verdict:

| Verdict | Meaning |
| --- | --- |
| Honored | The code does what it says, with evidence |
| Strained, recorded | The code bends it, and an accepted ADR records why |
| Strained, unrecorded | The code bends it, and no ADR records why. Needs an ADR or a fix |
| Violated | The code contradicts it |
| Not yet built | The plan has not reached the work that would show it |

A TOGAF term used in the project's documents but missing from `architecture-metamodel/glossary.md` is a minor drift finding.

## Report

Use this shape:

```
# Architecture check YYYY-MM-DD

- scope: <everything | the argument>
- commit: <short hash>
- tier: <tier>

## Summary
Counts by verdict. The three findings that matter most, recommendation first.

## Principles
| Principle | Verdict | Evidence | Where to look next time |

## ADRs
| ADR | Verdict | Edited after acceptance | Revisit trigger fired | Evidence |

## Drift between docs and code
| Doc | Says | Code does | Recommended fix |

## Rules a tool could enforce
| Rule | Kept by today | Tool that could enforce it |

## Command output
The real output of each command you ran, trimmed to what matters.
```

## Close

1. Lead with the recommendation. For each Strained, unrecorded or Violated verdict, recommend one route: fix the code, draft an ADR with `/adm:define adr "title"`, or raise `/adm:change`.
2. Ask the architect with AskUserQuestion which findings to act on: Approve the recommended routes, Revise, or Discuss.
3. Record the check date and the count of open Violated and Strained, unrecorded verdicts in `governance-log/adm-status.md` only after the architect answers. That is the one other file this command may touch.
