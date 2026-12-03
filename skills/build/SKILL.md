---
name: build
description: Phase G work package execution. Implement one story from the Implementation and Migration Plan under the Architecture Contract. Plan, tests first, small units, independent review, PR.
argument-hint: "<STORY-ID>"
disable-model-invocation: true
---

# Build story $ARGUMENTS

## Tailoring check

A hook has already checked the approved tailoring, the phase order, and the Architecture Contract before this command reached you. If its note says an override is active, record what the override covered in `governance-log/adm-status.md`.

Now read `docs/architecture-repository/architecture-capability/tailored-adm.md`. For each deliverable this command produces, follow its level in the deliverable selection table: include means the full template, light means only the light version listed in `tailoring-guide.md` section 6, skip means do not produce it.

Paths are relative to `docs/architecture-repository/`. Confirm the Architecture Contract exists and the story's work package is in its scope.

1. Read the story. Medium and Large: the backlog in `architecture-landscape/implementation-and-migration-plan.md`. Small: the requirement checklist item in README.md (for example REQ-1). Then read its REQ IDs in the register, the relevant ADD sections, ADRs, contracts, and the building block catalog.
2. Create branch `story/$ARGUMENTS-<slug>`.
3. Write a short plan: files to touch, tests to add, building blocks used, risks, any new dependency with why it is needed, any permission it adds or widens, and the platform docs you checked through the documentation MCP server (never from memory). Ask for Approve, Revise, or Discuss with AskUserQuestion. Write no code before approval.
4. Delegate test writing to the `test-engineer` subagent. Tests come first from the task AC, named by AC ID, failing for the right reason.
5. Implement task by task in small bounded units. If the story grows past roughly 400 changed lines or crosses more than one building block, stop and propose a split.
6. If the implementation needs anything the architecture does not specify, stop. Either drop it or raise `/adm:change`. If a choice would bend a principle or an accepted ADR, stop, cite it, and draft an ADR. If current platform docs contradict CLAUDE.md, stop and say so.
7. Run lint, type check, and the full suite. Fix until green. Follow every rule in the CLAUDE.md Code review guardrails section. If the story adds or widens a permission or data store, add its row to `solutions-landscape/permissions-register.md`.
8. Phase G review for the tier. Small: self review of the diff against the acceptance criteria. Medium: self review against the Architecture Principles, written into the PR body. Large: both, and the work package later gets `/adm:compliance`. Then run the `reviewer` subagent on the story. Fix every important finding. List minor findings you chose not to fix and why.
9. If the story touches identity, data handling, infrastructure, or external input, run the `security-reviewer` subagent.
10. Feature documentation. Medium and Large: find the story's feature (the `Feature:` line in the backlog). If `docs/features/FEAT-NN-<slug>.md` does not exist, copy `reference-library/feature-doc-template.md` there and add a row to `docs/features/README.md`. Then write or extend every section so it explains how the code in this branch achieves the feature: the flow, the key files and functions, the data and permissions, the design choices and ADRs, failure handling, how to verify it, and limits. Add this story to the stories line, the AC table, and the change history. Describe the code as it is now. Every file and function you name must exist. Small: write or update a short "How it works" note under the requirement in README, naming the main files and the flow in a few lines.
11. Stage the story's changes and run `/adm:code-review staged`. Fix each finding you can, run the checks again, and stage the fixes. For every finding still open, ask the architect with AskUserQuestion: Fix, Ignore with reason, or Discuss. Only the architect can choose to ignore a finding.
12. Stop for review. Show the diff summary, the check output, the review findings, the code review findings with how each was settled, the feature doc, and anything deferred. Ask for Approve, Revise, or Discuss with AskUserQuestion. Commit only on Approve.
13. Commit naming the story, with the feature doc in the same commit. Before pushing, run `/adm:architecture-check since origin/main`. Settle every finding the same way as step 11: fix it, or the architect chooses to ignore it. Fixes go in a new commit, approved like any other. Then push and open a PR. The PR body lists each AC with its proof, each REQ ID covered, links the feature doc, and lists every review finding the architect chose to ignore, with the reason.
14. Update the register trace column with the test names. Update adm-status.md.
15. When every story in the work package is merged, tell the architect to run `/adm:compliance <WP>`. After every few stories, suggest a full repo `/adm:code-review`.
