---
name: define
description: TOGAF Phases B, C, and D. Develop baseline and target Business, Data, Application, and Technology architectures with gap analysis, the Architecture Definition Document, the Architecture Requirements Specification, contracts, and ADRs. Runs all three in one pass or one domain at a time per tailored-adm.md.
argument-hint: "[B | C | D | adr \"title\"]"
disable-model-invocation: true
---

# Phases B, C, D Architecture Definition

## Tailoring check

A hook has already checked the approved tailoring, the phase order, and the Architecture Contract before this command reached you. If its note says an override is active, record what the override covered in `governance-log/adm-status.md`.

Now read `docs/architecture-repository/architecture-capability/tailored-adm.md`. For each deliverable this command produces, follow its level in the deliverable selection table: include means the full template, light means only the light version listed in `tailoring-guide.md` section 6, skip means do not produce it.

Paths are relative to `docs/architecture-repository/`. Read the Vision, SoAW, principles, requirements register, the cloud adapter for the SoAW cloud, and any existing code.

## If $ARGUMENTS starts with `adr`

Copy `reference-library/adr-template.md` to the next free number in `governance-log/decision-log/`. Lay out at least two real options with cost and fit. Recommend one. Status `proposed`. The board accepts it.

## Scope of this run

- No argument and `bcd_mode: combined`: every domain not marked skip, one review at the end.
- `B`, `C`, or `D`: that domain only. Only valid when `bcd_mode: separate`, or to revise one domain after review.
- A skipped domain gets one line in its ADD section: "Not in scope for this engagement" plus the reason from tailored-adm.md. Requirements in that domain still go in the register.
- A light domain gets only its light version from the tailoring guide.

## Steps per domain

For each domain in scope and not skipped, in order B, then C (data, then application), then D:

1. Describe the baseline. If there is no baseline (new build), say so.
2. Develop the target. For the shaping decisions in the domain, delegate option analysis to the `architect` subagent. Show the architect the recommended direction in five lines and wait for a yes before writing long sections.
3. Gap analysis. Each gap gets an ID (GAP-B, GAP-C-DATA, GAP-C-APP, GAP-D) and a resolution of new, changed, or retired.
4. Name the ABBs the target needs and add them to `solutions-landscape/building-blocks.md`.
5. Add or refine requirements in the register. Trace each requirement to an ABB.

## Artifact per tier

Medium light versions: B is a short capability list, C is a data model and component list, D is hosting and deployment notes. Large: B is a capability map and value stream, C is a data model, application diagram, and interfaces, D is the full Technology Architecture.

## Domain specifics

- B: only the capabilities, value streams, and processes this solution touches.
- C data: logical model in Mermaid, ownership, classification, retention, system of record.
- C application: components, responsibilities, interfaces. Draft OpenAPI 3.1 or AsyncAPI contracts in `contracts/` for every interface.
- D: target platform per the cloud adapter, environments, security view, operability view, monthly cost per environment with assumptions. Say when cost is a rough order of magnitude.

## Finish

1. Write everything to `architecture-landscape/architecture-definition-document.md`.
2. Write measurable NFRs and interoperability requirements to `architecture-requirements-repository/architecture-requirements-specification.md`. If `forced_large` is money or autonomous, fill section 6 of the ARS (hard limits, kill switch, action logging, paper mode, credential scope) before anything else. No code starts until those five are approved.
3. One ADR per significant decision.
4. Run the `security-reviewer` subagent on the ADD and ARS. Fix findings or log them as risks.
5. Update adm-status.md. Tell the architect to run `/adm:gate BCD`, or `/adm:gate B`, `/adm:gate C`, `/adm:gate D` in separate mode.
