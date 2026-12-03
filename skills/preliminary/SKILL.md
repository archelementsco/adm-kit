---
name: preliminary
description: TOGAF Preliminary Phase. Capture the Request for Architecture Work, set the project kinds and size tier (Small, Medium, Large), decide which ADM phases and deliverables the project needs, adopt principles, load client standards, and get the architect's approval. Run first on every new project.
argument-hint: "[path to SOW, RFP, client EA standards, or notes]"
disable-model-invocation: true
---

# Preliminary Phase

Paths are relative to `docs/architecture-repository/`. Read `architecture-capability/tailoring-guide.md` before starting. Ask every question with AskUserQuestion, two to four options, recommended first.

## 1. Gather

1. If $ARGUMENTS names documents, read them first. Capture the request in `governance-log/request-for-architecture-work.md`. In TOGAF the Request for Architecture Work comes out of the Preliminary Phase and goes into Phase A. Mark inferred values `(from source)`.
2. First AskUserQuestion batch:
   - Project kinds (multi select): personal, Arch Elements client work, portfolio demo, TOGAF practice.
   - Forced Large triggers (multi select): moves money or trades, runs unattended or on a schedule, other people's data or other users, none.
   - What the project is and its measurable outcome, if the documents do not say.
   - Rough size in person weeks.
3. For client work, a second batch:
   - Does the client permit its code and data to flow through Claude, and is zero data retention required? If no or unknown, stop. Record it as a constraint and go no further.
   - The client's own standards and stack, and who approves decisions on the client side.
   - Confirm this repo is private and holds only this client's work.

## 2. Tier and selection

1. If any forced Large trigger applies, the tier is Large. Record which trigger in `forced_large`.
2. Otherwise score the six criteria with evidence and suggest a tier from the totals in the guide.
3. Ask the architect to confirm the tier with AskUserQuestion, your suggestion first and labeled (Recommended), with one line on why.
4. Fill `architecture-capability/tailored-adm.md` from the tier's column in tailoring guide section 2. Every phase and deliverable gets a level, the artifact name, and a reason. Then apply the rules in section 4.
5. Set `reviews_held` and `contract_required` from section 6 of the guide, and fill the phase reviews table to match.
6. If the project moves money or runs unattended, mark the money, autonomy, and safety NFRs as include.
7. Present the selection: tier and why, what is included, light, and skipped, and anything you would challenge. Ask for Approve, Revise, or Discuss.

## 3. Principles and standards

1. Small: write a one line principles statement for README. Medium: principles become a section of the Architecture Vision. Large: keep `architecture-capability/architecture-principles.md`.
2. For client work, client principles and standards win. Show each conflict with the defaults and its resolution. Load client standards into `standards-information-base/engineering-standards.md`.
3. Record constraints from this phase as CON entries in the requirements register (or the README checklist for Small).
4. Large: write the Implications of each principle as checkable rules and fill the first self assessment in `architecture-principles.md`.
5. Check `architecture-metamodel/glossary.md` covers the TOGAF terms this project will use. Add any missing term in your own words, never quoted from the standard.
6. Fill `docs/setup.md` with the toolchain, the Claude Code tooling, and the documentation MCP servers for the project's platform, each with a verify command. Run each verify command that needs no sign in and record the result. Ask the architect which platform documentation servers they use if you cannot tell.

## 4. Close

1. Leave `selection_status: proposed`. `/adm:gate P` sets it to approved.
2. Update `governance-log/adm-status.md`. Tell the architect to run `/adm:gate P`.
