# Architecture Definition Document, light (example)

## Business Architecture

Not in scope for this engagement. Single user tool with no process change. Business requirements are in the register.

## Data Architecture (light)

| Entity | Owner | Classification | Retention | System of record |
| --- | --- | --- | --- | --- |
| User | Product | PII | Until account deletion | Postgres |
| Receipt | User | Confidential, may hold PII | Until the user deletes it | Postgres |
| Raw message | User | Confidential, may hold PII | 30 days, then deleted | Object storage |
| Export | User | Confidential | Generated on request, not stored | none |

Gap GAP-C-DATA-01: no store exists. Resolution: new.

## Application Architecture (light)

| Component | Responsibility | Interfaces | Contract |
| --- | --- | --- | --- |
| Inbound handler | Verify webhook, store raw message, enqueue | Email provider webhook | `contracts/inbound-email.openapi.yaml` |
| Extractor | Parse fields, score confidence, save receipt | Extraction API | `contracts/extraction.openapi.yaml` |
| Web app | Sign in, list, correct, export | Browser | `contracts/app-api.openapi.yaml` |

Gaps GAP-C-APP-01 to 03: none of the three components exist. Resolution: new.

## Technology Architecture (light)

| Component | Service | Environment | Monthly estimate |
| --- | --- | --- | --- |
| Web app and functions | Managed frontend and functions host | dev, prod | 0 to 20 dollars |
| Database, auth, storage, queue | Managed Postgres platform | dev, prod | 0 to 25 dollars |

Security: platform auth with email magic link, row level security by user, webhook signature check, secrets in the platform secret store. Cost is a rough order of magnitude and sits at the edge of CON-001 at 100 users.

## Building blocks

| ABB | Capability | SBB | Reuse, buy, build |
| --- | --- | --- | --- |
| ABB-01 | Inbound email capture | Email provider inbound webhook plus handler function | Buy plus thin build |
| ABB-02 | Field extraction | Document extraction API plus mapping code | Buy plus thin build |
| ABB-03 | Receipt management and export | Web app | Build |
