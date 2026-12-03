---
name: infra
description: Phase G work package execution for infrastructure. Write or update infrastructure as code for one environment from the Technology Architecture and cloud adapter, run a plan, and hand it to the architect. Apply only for environments in .claude/allow-apply.
argument-hint: "<env: dev | test | prod>"
disable-model-invocation: true
---

# Infrastructure for $ARGUMENTS

## Tailoring check

A hook has already checked the approved tailoring, the phase order, and the Architecture Contract before this command reached you. If its note says an override is active, record what the override covered in `governance-log/adm-status.md`.

Now read `docs/architecture-repository/architecture-capability/tailored-adm.md`. For each deliverable this command produces, follow its level in the deliverable selection table: include means the full template, light means only the light version listed in `tailoring-guide.md` section 6, skip means do not produce it.

Paths are relative to `docs/architecture-repository/`.

1. Read the SoAW settings for `cloud` and `iac`, the Technology Architecture in the ADD, the cloud adapter in the Standards Information Base, and the SBBs in the building block catalog.
2. Delegate authoring to the `iac-engineer` subagent:
   ```
   infra/
     modules/<building-block>/
     envs/$ARGUMENTS/
   ```
3. Every resource carries the required tags and maps to an SBB. Secrets from the vault. No public endpoints unless an ADR allows it. Every role assignment, identity grant, and data store has a row with a reason in `solutions-landscape/permissions-register.md`. Add missing rows in the same change.
4. Run format, validate, and a static scan (tflint, checkov, or the equivalent if installed).
5. Run the plan. Save it as `infra/envs/$ARGUMENTS/plan.txt`.
6. Summarize in plain words: resources to add, change, destroy, and the monthly cost change. Put anything destroyed in bold.
7. If `$ARGUMENTS` is listed in `.claude/allow-apply`, ask the architect for a yes, then apply. Otherwise stop and give the exact apply command for the architect to run.
8. After apply, smoke check the environment. Add deployed SBBs to the deployed solution inventory in `solutions-landscape/building-blocks.md`. Update adm-status.md.
