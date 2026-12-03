# Statement of Architecture Work (example)

## Settings

- client_or_product: Receipt Inbox
- sponsor: architect
- architecture_board: architect
- cloud: paas
- iac: terraform
- source_control: github
- ticketing: github-issues
- target_date: six weeks from approval

## 1. Background and request

Freelancers lose time retyping emailed receipts into a spreadsheet at tax time. Receipt Inbox gives each user a forwarding address. Forwarded receipts are parsed and listed, and the list exports as CSV.

### Vision in brief

| ID | Driver | Goal | KPI and target |
| --- | --- | --- | --- |
| DRV-01 | Manual entry takes hours each quarter | Capture receipts with no typing | 90 percent of forwarded receipts parsed with correct total and date |
| DRV-02 | Low willingness to pay for a heavy tool | Keep run cost low | Under 25 dollars a month at 100 users |

```mermaid
flowchart LR
  subgraph Baseline
    b1[Receipts sit in email] --> b2[Typed into a spreadsheet]
  end
  subgraph Target
    t1[Forward to personal address] --> t2[Parsed and listed] --> t3[CSV export]
  end
```

## 2. Scope

In scope: forwarding address per user, parsing of email body and PDF attachments, list view, CSV export, sign in.

Out of scope: bank feeds, mobile app, accounting system integration, teams.

## 3. Approach

Tailored TOGAF 10 ADM, Medium tier. See tailored-adm.md.

## 6. Risks

| Risk | Impact | Mitigation |
| --- | --- | --- |
| Extraction accuracy below target | KPI missed | Spike in the first story with 50 real receipts, synthetic copies in tests |
| Email provider webhook limits | Dropped receipts | Queue inbound messages, alert on dead letters |
| PII in logs | Privacy exposure | Structured logging with field allow list, checked by security reviewer |

## 7. Acceptance criteria for the engagement

- Both KPIs measured in the release record
- Every pull request carries a self review against the principles

## 8. Approval

- sponsor: architect
- date: example
