---
name: lean-start
description: Fast path for Small work such as a script, utility, or weekend build. Runs the Preliminary Phase and writes the README architecture sections (principles line, vision paragraph, requirements checklist with acceptance criteria, stack line) in one sitting with one review. Hands over to /adm:preliminary if the work is not Small.
argument-hint: "[path to notes or a one paragraph idea]"
disable-model-invocation: true
---

# Lean start (Small tier)

Paths are relative to `docs/architecture-repository/`. Ask every question with AskUserQuestion. Aim for one sitting and at most two rounds of questions.

## 1. Confirm it is Small

1. Read anything named in $ARGUMENTS.
2. One AskUserQuestion batch: project kinds, forced Large triggers (money, unattended, other people's data, client work, or none), the problem and the measurable outcome, and rough size.
3. Stop the fast path if any of these is true: client work, any forced Large trigger, more than one person week, any external integration beyond one API, or a public portfolio repo. Say why in two lines, keep what you gathered in `governance-log/request-for-architecture-work.md`, and tell the architect to run `/adm:preliminary` instead.

## 2. Tailor

1. Fill `architecture-capability/tailored-adm.md` with the Small column from the tailoring guide. Set `tier: small`, `forced_large: none`, `reviews_held: P`, `contract_required: no`.
2. Every phase line gets a reason.

## 3. README architecture sections

Write these at the top of the repo's README.md, after the title. Keep each short.

```
## Principles
One line. For example: cloud first, API first, secrets only in Key Vault or Actions secrets, small bounded changes.

## Vision
One paragraph: the problem, who has it, and the measurable outcome.

## Requirements
- [ ] REQ-1 <requirement>
  - AC: Given ..., when ..., then ...
- [ ] REQ-2 ...

## Stack
One line. For example: Node.js 22, TypeScript strict, Azure Functions, GitHub Actions.
```

Every requirement carries at least one acceptance criterion that a test can verify. These checklist items are the stories `/adm:build` works from. Each one is its own feature: when it is built, `/adm:build` adds a short "How it works" note under it.

## 4. Close

1. Present the four sections, the tier, and what is skipped, recommendation first. Ask for Approve, Revise, or Discuss.
2. Update `governance-log/adm-status.md`. Leave `selection_status: proposed`.
3. Tell the architect to run `/adm:gate P`. That one review approves the tailoring and the README sections together. After approval, the next command is `/adm:build REQ-1`.
