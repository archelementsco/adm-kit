---
name: contract
description: TOGAF Phase G entry. Draft the Architecture Contract that governs implementation, pinning the architecture baseline by git commit and setting target compliance levels per work package.
disable-model-invocation: true
---

# Phase G Architecture Contract

## Tailoring check

A hook has already checked the approved tailoring, the phase order, and the Architecture Contract before this command reached you. If its note says an override is active, record what the override covered in `governance-log/adm-status.md`.

Now read `docs/architecture-repository/architecture-capability/tailored-adm.md`. For each deliverable this command produces, follow its level in the deliverable selection table: include means the full template, light means only the light version listed in `tailoring-guide.md` section 6, skip means do not produce it.

Paths are relative to `docs/architecture-repository/`.

1. Tag the current commit `architecture-baseline-v1` (or the next version) after asking the architect. That commit is the governing baseline.
2. Fill `governance-log/architecture-contract.md`: parties, baseline commit, accepted ADRs, work packages in scope with target compliance level (default Fully conformant), conformance requirements.
3. For client work, remind the architect the client approver signs too.
4. When the architect confirms the Contract is signed (and the client approver, for client work), set `contract_status: signed` in adm-status.md. Never set it without that confirmation.
5. Update adm-status.md to Phase G. From here, implementation runs through `/adm:build`, `/adm:infra`, `/adm:pipeline`, and `/adm:compliance` per work package.
