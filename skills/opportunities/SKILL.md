---
name: opportunities
description: TOGAF Phase E Opportunities and Solutions. Consolidate gaps across domains, decide reuse, buy, or build per building block, group work into work packages, define Transition Architectures, and draft the Architecture Roadmap.
disable-model-invocation: true
---

# Phase E Opportunities and Solutions

## Tailoring check

A hook has already checked the approved tailoring, the phase order, and the Architecture Contract before this command reached you. If its note says an override is active, record what the override covered in `governance-log/adm-status.md`.

Now read `docs/architecture-repository/architecture-capability/tailored-adm.md`. For each deliverable this command produces, follow its level in the deliverable selection table: include means the full template, light means only the light version listed in `tailoring-guide.md` section 6, skip means do not produce it.

Paths are relative to `docs/architecture-repository/`.

1. Consolidate every gap from the ADD into one table. Merge duplicates. Note cross domain dependencies.
2. For each ABB in `solutions-landscape/building-blocks.md`, decide reuse, buy, or build per principle PRN-01. Name the candidate SBB. Use the `architect` subagent where the choice is not obvious. Building custom needs an ADR.
3. Group gaps and SBBs into work packages. Each work package closes named gaps and delivers something testable.
4. Define Transition Architectures. Each one must deliver measurable business value on its own. One or two is normal for solution level work.
5. Put platform foundations (environments, pipeline, identity, observability) in the first work package.
6. Record interoperability requirements, dependencies, and risks in the register and the roadmap.
7. Draft `architecture-landscape/architecture-roadmap.md`.
8. Update adm-status.md. Tell the architect to run `/adm:gate E`.
