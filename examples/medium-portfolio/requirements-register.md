# Requirements register (example excerpt)

| ID | Type | Requirement | Source | Phase raised | Priority | Status | Traces to (ABB, WP, story, test) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| REQ-001 | BUS | A user gets a unique forwarding address | SoAW scope | A | Must | accepted | ABB-01, WP-01, STORY-01.1, `inbound.address.test.ts` |
| REQ-002 | FUN | Parse total, date, and merchant from body or PDF | DRV-01 | A | Must | accepted | ABB-02, WP-01, STORY-01.2, `extract.fields.test.ts` |
| REQ-003 | FUN | Export the receipt list as CSV | SoAW scope | A | Must | accepted | ABB-03, WP-02, STORY-02.2 |
| REQ-004 | NFR | 90 percent of receipts parsed correctly | DRV-01 | A | Must | accepted | ABB-02, WP-01, STORY-01.2, `extract.accuracy.test.ts` |
| REQ-005 | NFR | No receipt content or PII in logs | Risk 3 | C | Must | accepted | ABB-01, ABB-02, WP-01, STORY-01.1, `logging.allowlist.test.ts` |
| REQ-006 | INT | Inbound email arrives by signed webhook, verified before processing | Phase C | C | Must | accepted | ABB-01, WP-01, STORY-01.1, `inbound.signature.test.ts` |
| CON-001 | CON | Run cost under 25 dollars a month at 100 users | DRV-02 | A | Must | accepted | ADR-0001 |
| ASM-001 | ASM | Users forward receipts in English | Architect | A | Should | accepted | |
