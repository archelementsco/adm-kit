# Tailored ADM (example)

## Engagement settings

- project_kinds: personal, portfolio
- tier: medium
- forced_large: none
- scope_level: solution
- bcd_mode: combined
- iteration: single cycle
- architecture_board: architect
- client_framework: none
- selection_status: approved
- reviews_held: P, A, BCD, F
- contract_required: yes

## Scoring

| Criterion | Score | Evidence |
| --- | --- | --- |
| Size | 2 | About three person weeks |
| Business change | 1 | Single user tool, no process or role change |
| Integration complexity | 2 | Inbound email provider and a document extraction API |
| Data sensitivity and regulation | 2 | The architect's own receipts. Synthetic data in the public repo |
| Governance expectation | 2 | Public portfolio repo |
| Cost of a wrong decision | 1 | Hosting and data store are easy to swap at this size |
| Total and suggested tier | 9, Medium | Public repo and an integration put it above Small. Nothing forces Large |

## Phase selection

| Phase | Level | Reason |
| --- | --- | --- |
| Preliminary | light | Principles section in the Vision |
| A Architecture Vision | include | Vision doc with the principles section |
| B Business | skip | No process change. Business requirements kept in the register |
| C Data | light | Four entities. Classification matters because of PII |
| C Application | light | Three components, two external interfaces |
| D Technology | light | PaaS adapter |
| E Opportunities and Solutions | light | Hosting options compared in ADR 0001 |
| F Migration Planning | light | Milestone list with the story backlog |
| G Implementation Governance | light | Contract light, self review against principles at each PR |
| H Change Management | light | ADR for each change |
| Requirements Management | include | Floor |

## Phase reviews

| Review | Covers | Held |
| --- | --- | --- |
| P | Preliminary | yes |
| A | Architecture Vision and SoAW | yes |
| BCD | Light C and D | yes |
| F | Backlog | yes |
