---
name: code-review
description: Full repo code review against current practice for the project's stack, the outward look that complements /adm:architecture-check. Classes each finding as structural or isolated, turns every structural finding into a CLAUDE.md guardrail and a story to enforce it with a tool, and writes a self contained fix prompt for a fresh session. Read only except for its report, its fix prompt, and the guardrails section.
argument-hint: "[staged | focus: security | a path | an area]"
---

# Code review $ARGUMENTS

`/adm:architecture-check` asks whether the code honors this project's own decisions. This review asks whether the code meets current industry practice for its stack. Run it with `staged` before every commit, on the whole repo every few stories, and before a phase builds on fragile ground.

## Rules for this command

1. Read only, except for three writes:
   - `docs/code-review/<YYYY-MM-DD>-code-review.md`, the report
   - `docs/code-review/<YYYY-MM-DD>-fix-prompt.md`, the fix prompt, skipped with `staged`
   - new lines in the `## Code review guardrails` section of `CLAUDE.md`, after the architect approves them
2. Never fix code during the review. Never commit.
3. Check current practice and platform APIs through the platform's documentation MCP server or official docs, not from memory.
4. If a report for today already exists, add a suffix to both file names: `-2`, then `-3`, and so on. Never overwrite an earlier report.

## Read, ranked by risk

1. The manifest, lockfile, compiler config, lint and format config, CI workflows, README, `CLAUDE.md`, and the accepted ADRs.
2. The source, highest risk first: authentication and authorization, trust boundaries and external input, data access, secrets handling, integrations with other systems. Then the rest.
3. `solutions-landscape/permissions-register.md` under `docs/architecture-repository/`, to compare requested permissions with what the code uses.

With `staged`, the focus is the files in `git diff --cached --name-only`. Review them in depth and the rest of the repo lightly, and skip the fix prompt, because the findings are fixed in this session before the commit. If nothing is staged, say so and stop.

With any other $ARGUMENTS, review everything lightly and the focus in depth. For a large repo, send the highest risk areas to parallel subagents with only the files and the checks for that area, then merge and deduplicate their findings yourself.

## Run

Run what the project has and keep the real output: the type check (for example `tsc --noEmit`), the lint script, the dependency audit (for example `npm audit`), and the test suite. A suite that reports zero tests is a finding.

## Check

- Language and runtime: strict typing, current idioms for the runtime version, error handling, async correctness.
- Security: OWASP Top 10 and OWASP API Security Top 10, secrets, dependency risk, least privilege against the permissions register.
- Architecture: layering and building block boundaries from the ADD, and whether a tool enforces them.
- API design: contracts in `contracts/` match the code, versioning, validation at the edge.
- Resilience and observability: timeouts, retries, idempotency, structured logs with correlation IDs, no PII or tokens in logs.
- Testing: AC coverage, failure paths, tests that would catch the findings below.
- Maintainability: duplication, dead code, naming, size of units.

## Each finding gets

- An ID: `R<n>-<nn>`, where n counts reviews in `docs/code-review/` (R1 for the first).
- Severity: high, medium, or low.
- Confidence: high, medium, or low.
- Class:
  - **structural**: a missing pattern, so the bug will return in new code (for example, no shared helper for outbound calls, so each call handles failures differently)
  - **isolated**: a one off
- File and line, the risk in one sentence, and the fix.

## Report

```
# Code review YYYY-MM-DD   (R<n>)

- focus: <everything | the argument>
- commit: <short hash>

## Summary
Counts by severity and class. The three findings that matter most, recommendation first.

## Findings
| ID | Severity | Confidence | Class | Where | Risk | Fix |

## Proposed guardrails
One line per structural finding, in the form the guardrails section uses.

## Stories
One story per structural finding to enforce the guardrail with a tool (a lint rule, a test, a CI step, or a hook),
and one story per high isolated finding. Use the backlog format in the Implementation and Migration Plan,
with Given, When, Then AC, ready to paste into the plan or to push with `/adm:migration push`.

## Command output
```

## Guardrails

For each structural finding, propose one line for the `## Code review guardrails` section of `CLAUDE.md`:

```
- <rule in one sentence>. (R<n>-<nn>, YYYY-MM-DD)
```

A guardrail guides every future session. The story that enforces it with a tool guards every contributor. Propose both, every time.

## Fix prompt

Write `docs/code-review/<YYYY-MM-DD>-fix-prompt.md` so the architect can paste it into a fresh Claude Code session. A fresh session keeps the fixer from inheriting the reviewer's assumptions. It must stand alone:

1. The repo, the commit reviewed, and a pointer to the report.
2. The findings to fix, in order, each with its ID, file, line, risk, and fix.
3. The working rules: one branch per finding named `fix/R<n>-<nn>-<slug>`, a failing test first that proves the finding, then the fix, then `scripts/check.sh`, then stop and ask for approval before the next finding. Commit messages name the finding ID.
4. What not to touch: anything outside the finding, accepted ADRs, and the kit's control files.

## Close

1. Lead with the recommendation and the counts.
2. Ask the architect with AskUserQuestion: Approve the proposed guardrails and stories, Revise, or Discuss.
3. On approval, append the guardrail lines to `CLAUDE.md`. Do not change any other part of that file. Tell the architect where the fix prompt is and that it is meant for a fresh session.
