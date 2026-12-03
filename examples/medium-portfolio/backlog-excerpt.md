# Implementation and Migration Plan, light (example excerpt)

## WP-01 Capture and extract   (closes GAP-C-DATA-01, GAP-C-APP-01, GAP-C-APP-02)

### STORY-01.1 Receive a forwarded receipt
As a user, I want to forward a receipt to my personal address, so that it is captured without typing.
Requirements: REQ-001, REQ-005, REQ-006

Story acceptance criteria
- AC1 Given a signed webhook for a known address, when it arrives, then the raw message is stored and a job is queued, and the response is 202.
- AC2 Given a webhook with a bad signature, when it arrives, then nothing is stored and the response is 401.
- AC3 Given any request, when it is logged, then the log line holds no subject, body, sender, or attachment name.

Tasks
- TASK-01.1.1 Address allocation on sign up
  - AC: `inbound.address.test.ts` passes. Two users never share an address.
- TASK-01.1.2 Webhook handler with signature check
  - AC: `inbound.signature.test.ts` passes for valid, invalid, and missing signatures.
- TASK-01.1.3 Logging allow list
  - AC: `logging.allowlist.test.ts` fails if a log call includes a field outside the allow list.

Depends on: none
Size: M

### STORY-01.2 Extract total, date, and merchant
As a user, I want the key fields parsed, so that my list is ready to export.
Requirements: REQ-002, REQ-004

Story acceptance criteria
- AC1 Given a queued message with a PDF or HTML receipt, when the extractor runs, then total, date, and merchant are saved with a confidence score.
- AC2 Given the 50 receipt synthetic set, when the accuracy test runs, then at least 45 have correct total and date.
- AC3 Given the extraction API times out, when the job runs, then it retries three times and lands in the dead letter queue with an alert.

Tasks
- TASK-01.2.1 Extraction client with retry and timeout
  - AC: `extract.retry.test.ts` passes, including the dead letter case.
- TASK-01.2.2 Field mapping and confidence
  - AC: `extract.fields.test.ts` passes.
- TASK-01.2.3 Accuracy harness
  - AC: `extract.accuracy.test.ts` reports 45 of 50 or better.

Depends on: STORY-01.1
Size: M
