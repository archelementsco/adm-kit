---
name: pipeline
description: Phase G work package execution for CI/CD. Create or update the pipeline for the source control platform in the SoAW with OIDC cloud auth, quality gates, and environment promotion.
disable-model-invocation: true
---

# Pipeline

## Tailoring check

A hook has already checked the approved tailoring, the phase order, and the Architecture Contract before this command reached you. If its note says an override is active, record what the override covered in `governance-log/adm-status.md`.

Now read `docs/architecture-repository/architecture-capability/tailored-adm.md`. For each deliverable this command produces, follow its level in the deliverable selection table: include means the full template, light means only the light version listed in `tailoring-guide.md` section 6, skip means do not produce it.

1. Read the SoAW settings for `source_control` and `cloud`, and `standards-information-base/engineering-standards.md`.
2. Build these stages, in order:
   - build and unit test on every PR
   - lint, type check, dependency scan (SCA), static analysis (SAST)
   - IaC validate and plan on PRs that touch `infra/`, with the plan posted to the PR
   - deploy to dev on merge to main
   - manual approval, then deploy to test and prod
3. Cloud auth through OIDC federation. Write the one time federation setup to `docs/pipeline-setup.md` for the architect to run.
4. Fail the build on high severity findings. Allow a documented suppression file for accepted risks.
5. Validate the workflow syntax locally if a linter is available (actionlint for GitHub Actions).
6. Open a PR with the pipeline and the setup doc.
