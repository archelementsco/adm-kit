---
name: release
description: Phase G acceptance and go live for one environment. Runs acceptance testing against story acceptance criteria and KPIs, prepares the go or no go checklist with cutover and rollback steps, and verifies the release after the architect or pipeline deploys it. Claude never deploys to production itself.
argument-hint: "<env: test | prod>"
disable-model-invocation: true
---

# Release to $ARGUMENTS

## Tailoring check

A hook has already checked the approved tailoring, the phase order, and the Architecture Contract before this command reached you.

Paths are relative to `docs/architecture-repository/`. Write the record to `governance-log/releases/$ARGUMENTS-<date>.md`.

## 1. Readiness

1. List the work packages in this release and their Compliance Assessment levels. Any work package not at Conformant or Fully conformant, without a dispensation, is a no go item.
2. Confirm the pipeline is green on the release commit and that the commit is tagged.
3. Confirm open change requests do not affect this release.

## 2. Acceptance testing

1. Build the acceptance checklist from the story level acceptance criteria of every story in the release, plus the KPIs in the Architecture Vision or SoAW and the non functional requirements in the ARS that can be checked before go live.
2. Run what can be automated against the lower environment (smoke, contract, and end to end tests). Record real results.
3. List what needs a person, such as sponsor or user acceptance, as a script the architect can hand over: steps, expected result, pass or fail box.
4. Record defects. A failed must have criterion is a no go item.

## 3. Go live plan

1. Cutover steps in order, with owner and expected duration. Include data migration steps if any.
2. Rollback steps and the trigger for using them. Rollback must have been tried once in a lower environment. Say when it was.
3. Communication: who is told, when, and by whom.
4. Checks for the first hour and the first day: health endpoint, error rate, key business transaction, cost alert.

## 4. Decision

1. Present go or no go, recommendation first, with the no go items if any.
2. The architect decides, with the sponsor for client work. Record the decision and who made it.
3. Production is deployed by the pipeline approval or by the architect. Do not run the deploy. Give the exact command or the pipeline step to approve.

## 5. After deploy

When the architect says the deploy is done, run the first hour checks that are read only, record the results, update the deployed solution inventory in `solutions-landscape/building-blocks.md`, and update adm-status.md.
