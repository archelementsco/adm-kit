# Compliance Assessment WP-01 (example)

- governing baseline: tag architecture-baseline-v1

## Checklist

| Area | Specification | Evidence | Result |
| --- | --- | --- | --- |
| Data | Raw message deleted after 30 days | No deletion job found in `functions/` or the database | not met |
| Application | Three contracts in `contracts/` | Handler and extractor match their contracts | met |
| Technology | PaaS adapter, secrets in secret store | No secrets in repo, scan clean | met |
| Requirements | REQ-001, 002, 004, 005, 006 | All five have passing tests | met |
| Story AC | STORY-01.1 and 01.2 | 11 of 11 tests pass, accuracy 46 of 50 | met |
| Security | No high findings | One medium: webhook replay not rejected | met, medium logged |

## Features implemented but not specified

- A "resend to extractor" admin endpoint. Not in the ADD or any story.

## Compliance level

- level: Consistent. One specified feature is missing (30 day deletion) and one unspecified feature is present (admin endpoint).
- recommendation: fix and reassess. Add the deletion job as TASK-01.1.4. Remove the admin endpoint or raise a change request for it.
- board decision: fix and reassess. Deletion job added, admin endpoint removed. Reassessed at Fully conformant.
