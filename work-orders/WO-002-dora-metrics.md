# WO-002 DORA delivery metrics

Work order for Claude Code, run in `D:\repos\adm` across both kit repos. It makes every project that ships to production measure the five DORA software delivery metrics from records GitHub already keeps, and report them as trends the architect reads, never as targets. The calculator lives in the `adm` plugin so every project gets the same math on plugin update. The records it reads (deployments, incidents, hotfixes) come from the template and the kit's pipeline, release, and handoff commands.

Drafted 2026-12-03 from the architect's request to add DORA to the template, using the defaults the architect accepted. Section 2 records the decisions. Build on them and do not reopen them. If something you find genuinely contradicts one, stop and say so.

## 0. How to run this work order

Paste this into Claude Code from `D:\repos\adm`, the folder that holds both repos.

```text
Read adm-kit/work-orders/WO-002-dora-metrics.md in full. Do section 9 first and report what you verified before writing any code.
Then implement the stories in section 7 in the order given at the end of section 8, on branch feat/dora-metrics
in both adm-kit and adm-project-template. Each task names its repo.
For each story: show a short plan and wait for my approval, write the tests first, implement, then run
adm-kit/tests/guard-tests.sh, adm-kit/tests/adm-tests.sh, and adm-kit/tests/dora-tests.sh and show me the output.
Run /adm:code-review staged before each commit and /adm:architecture-check since origin/main before each push.
Stop and show me the diff before each commit. Do not start the next story until I approve the commit.
Generate small bounded units. If a task needs more than one new script or about 300 changed lines, propose a split first.
Every change under adm-kit/templates is mirrored into adm-project-template in the same story.
Open the adm-kit pull request first. The template pull request merges after it.
```

WO-001 is being built at the same time on `feat/adm-crew`. Do not edit any file WO-001 owns. Where this work order reads crew output, it reads what WO-001 already specifies and changes nothing in it.

## 1. Outcome

1. A Medium or Large project that deploys to production can see, at any time, its five DORA metrics per production environment over a chosen window, from one read only command.
2. Every production deployment, rollback, incident, and hotfix leaves a GitHub record the calculator can read. No metric needs a person to type a number.
3. Change lead time starts at the first commit on the pull request's branch, so squash merges do not hide how long the work took.
4. Large projects report all five metrics. Medium projects report the two instability metrics. Small projects skip it. The tailoring can change the level like any other deliverable.
5. Each release leaves a dated snapshot. Reports show the trend against the project's own baseline and its previous snapshot, and never against another project or an industry tier.
6. When the crew from WO-001 has shipped work, every report splits the metrics into crew changes and attended changes, so the architect can watch the crew's effect on instability.
7. Nothing in this work order deploys, rolls back, opens an incident, labels a pull request as a hotfix, or sets a target. People do those things. The kit only reads the records.

## 2. Decisions already made

| ID | Decision |
| --- | --- |
| D1 | DORA here means the DevOps Research and Assessment software delivery metrics, as defined at dora.dev in the five metric model: change lead time, deployment frequency, failed deployment recovery time, change fail rate, and deployment rework rate. Throughput is the first three. Instability is the last two |
| D2 | The calculator is `scripts/dora.sh` in the adm-kit plugin. It is read only, needs only the architect's existing `gh` login, plain text by default and `--json` for scripts. Exit 0 on success, 2 when tailoring skips DORA, 1 on error |
| D3 | Tiers. Large: include, all five metrics. Medium: light, change fail rate and deployment rework rate only. Small: skip. A new row in the tailoring deliverable selection table holds the level, so the architect can move it with `/adm:change "retailor: ..."` |
| D4 | Production is whatever the tailoring names in `dora_production_environments` in `tailored-adm.md`. A project with a public demo and no production may name the demo environment, with the reason recorded. A project that names none skips DORA, whatever its tier |
| D5 | Deployments are GitHub deployment records. The pipeline's deploy jobs declare a GitHub Actions `environment:`, and the calculator reads deployments and their statuses through `gh api`. One environment per service when a repo ships more than one, because DORA measures one service at a time |
| D6 | Change lead time for a change starts at the earliest author date among the commits of the pull request that brought it in, and ends when the first successful production deployment containing its merge commit was created. A commit that reached main without a pull request uses its own author date. Report the median and the count, per window |
| D7 | Incidents are GitHub issues opened from the template's incident issue form, labeled `incident`. The form records the failed deployment (tag or commit), when the problem was detected, and when service was restored |
| D8 | A deployment needed immediate intervention, and counts toward change fail rate, when an `incident` issue names it as the failed deployment, or a rollback deployment followed it |
| D9 | Failed deployment recovery time runs from the failed deployment's creation time to the first later successful production deployment that is a rollback or contains a pull request labeled `hotfix` that links the incident. When recovery needed no deployment, the incident's restored time ends it |
| D10 | Deployment rework rate counts production deployments that are rollbacks or contain at least one pull request labeled `hotfix`, over all successful production deployments in the window |
| D11 | Rollbacks are deployments made by the rollback workflow `/adm:pipeline` adds. It redeploys an earlier tag and sets the deployment's description to start with `rollback:` |
| D12 | The metrics are observations, not targets. No Vision KPI, ARS success measure, contract term, or gate criterion may set a DORA target or threshold. Reports compare a project only with its own baseline and its previous snapshot. Recorded as a kit ADR and a CLAUDE.md hard limit |
| D13 | Claude never changes how work is split, merged, deployed, labeled, or recorded in order to move a metric |
| D14 | Snapshots. `dora.sh --snapshot` writes `governance-log/delivery-metrics/<YYYY-MM-DD>.md`. `/adm:release prod` runs it after each production deploy. The first snapshot is the baseline. Snapshot files are written by the command only, and protected like other governance records |
| D15 | Crew split. A pull request is a crew change when its body has the `## Crew report` section WO-001 section 5A defines. A deployment counts as crew when it contains at least one crew change. The split appears only when the window holds at least one crew change |
| D16 | No new slash command. `/adm:status detail` prints the metrics, `/adm:release` writes the snapshot, `/adm:handoff` documents the measurement in the runbook, and `/adm:gate G` and `/adm:change` read the trend. The architect can also run `dora.sh` from Git Bash |
| D17 | Labels `incident` and `hotfix` are created by the same label setup the template already uses for WO-001's `crew:` labels if one exists by then. Otherwise this work order adds `scripts/setup-labels.sh` to the template and WO-001 may reuse it |

## 3. Commands and records

| Item | What changes |
| --- | --- |
| `scripts/dora.sh` | New. `dora.sh [--window 30d] [--env <name>] [--since <date>] [--json] [--snapshot]`. Reads the tailoring, then deployments, statuses, pull requests, and incident issues. Prints one table per production environment, the crew split when D15 applies, the baseline and previous snapshot for comparison, and the data gaps it found |
| `/adm:pipeline` | Deploy jobs declare `environment:` so GitHub records each deployment. Adds a `rollback` workflow (`workflow_dispatch` with a tag input) that redeploys the tag through the same environment and marks the deployment per D11. Writes both into `docs/pipeline-setup.md` |
| `/adm:release` | Section 1 confirms the deployment record exists for the release commit. Section 5 runs `dora.sh --snapshot` after the architect says the production deploy is done, and adds the snapshot path to the release record |
| `/adm:status detail` | Adds a Delivery metrics section from `dora.sh --json`, as trends against the baseline and the previous snapshot, at the tier's level. `exec` stays five lines and mentions DORA only when an instability metric rose in two snapshots in a row |
| `/adm:gate G` and `/adm:change` | Read the latest snapshots. A rise in change fail rate or rework rate across two snapshots in a row is offered to the architect as a possible Phase H change trigger, with the incidents behind it. The architect decides. It never fails a gate |
| `/adm:handoff` | The runbook gains a Delivery metrics section: how each metric is measured here, where the records live, how to record an incident and a hotfix, and how to run `dora.sh` |
| Incident issue form | New `.github/ISSUE_TEMPLATE/incident.yml` in the template, labeled `incident`, with required fields for the failed deployment, detected at, restored at, and impact |
| Pull request template | Adds one line: `Hotfix for incident: #` with a note to apply the `hotfix` label when it is one |

## 4. Architecture

### 4.1 Components

| Component | Repo | File | Role |
| --- | --- | --- | --- |
| Calculator | kit | `scripts/dora.sh` | Fetches, joins, and computes. Pure jq over fetched JSON so tests drive it with fixtures |
| Fetch layer | kit | `scripts/dora.sh` functions | All `gh api` calls in one place, with `--paginate`. `DORA_FIXTURES=<dir>` replaces every call with fixture files for tests |
| Shared helpers | kit | `scripts/adm-lib.sh` | Reuse `val` and the tailoring readers WO-001 STORY-C9 moves there. If that story has not merged, read the same fields with the same patterns and leave a TODO naming the story |
| Snapshot writer | kit | `scripts/dora.sh --snapshot` | Writes the dated snapshot with the same tables plus the raw counts behind each number |
| Tailoring rows | kit templates and template | `tailored-adm.md`, `tailoring-guide.md` | New deliverable row and settings lines (section 4.3) |
| Records | kit templates and template | `.github/ISSUE_TEMPLATE/incident.yml`, `.github/pull_request_template.md`, label setup | The human inputs the calculator reads |
| Skills | kit | `skills/pipeline`, `skills/release`, `skills/status`, `skills/gate`, `skills/change`, `skills/handoff` | The integration points in section 3 |
| Guard | kit | `scripts/protect-files.sh` | Blocks Claude edits under `governance-log/delivery-metrics/` except through `dora.sh --snapshot` |

### 4.2 Metric definitions the calculator implements

All counts use successful production deployments created inside the window, per environment.

| Metric | Group | Computation |
| --- | --- | --- |
| Change lead time | Throughput | Median over changes deployed in the window of D6. Also report the count of changes |
| Deployment frequency | Throughput | Successful production deployments in the window, shown per week and as the median days between deployments |
| Failed deployment recovery time | Throughput | Median of D9 over failed deployments whose recovery ended in the window. List any still open |
| Change fail rate | Instability | Deployments meeting D8 divided by all deployments in the window |
| Deployment rework rate | Instability | Deployments meeting D10 divided by all deployments in the window |

Every report states the window, the environment, the number of deployments behind each figure, and a `data gaps` line: deployments with no status, incidents with no parseable failed deployment, hotfix pull requests with no incident link, and changes that reached main without a pull request. A metric with fewer than five deployments behind it prints the count and `too few deployments to read a trend`.

### 4.3 Tailoring additions

In `tailored-adm.md` Settings:

```text
dora_production_environments: TODO   (for example: prod, or prod-api, prod-web, or none)
```

In the Deliverable selection table, after Release record:

```text
| Delivery metrics (DORA) | G, H | TODO | Large include, Medium light (instability only), Small skip. Needs dora_production_environments |
```

`tailoring-guide.md` section 2 gains the same defaults, and its light versions list says what light means for this row.

### 4.4 Snapshot format

```markdown
# Delivery metrics 2026-12-03

- environment: prod
- window: 30 days ending 2026-12-03
- level: include | light
- release: governance-log/releases/prod-2026-12-03.md
- baseline: governance-log/delivery-metrics/2026-10-14.md

| Metric | This snapshot | Previous | Baseline | Behind it |
| --- | --- | --- | --- | --- |
| Change lead time (median) | 1d 4h | 2d 1h | 3d 0h | 23 changes |
| Deployment frequency | 2.5 per week | 1.8 per week | 1.0 per week | 11 deployments |
| Failed deployment recovery time (median) | 47m | 2h 10m | none | 2 failures |
| Change fail rate | 18% | 9% | 10% | 2 of 11 |
| Deployment rework rate | 18% | 9% | 10% | 2 of 11 |

## Crew and attended
<only when D15 applies: the same table split into two columns per metric>

## Data gaps
<one line per gap>

These are observations for this project only. They are not targets and are not comparable across projects.
```

## 5. Measurement rules

1. Times are UTC from the API and shown in the architect's local time zone.
2. A rerun of the same deploy job that creates a second deployment for the same commit and environment counts once.
3. A deployment whose latest status is not `success` is not counted as a deployment. It is listed under data gaps with its status.
4. Changes in a deployment are the commits between the previous successful production deployment and this one, through the compare API. Each commit maps to its pull request through the commits to pulls API.
5. An incident whose failed deployment field does not resolve to a deployment is listed under data gaps and left out of change fail rate and recovery time.
6. The calculator never writes to GitHub. Every call is a GET.

## 6. Safety and integrity requirements

| ID | Requirement | Verified by |
| --- | --- | --- |
| DRA-NFR-01 | Read only. `dora.sh` makes only GET calls and writes only the snapshot file when `--snapshot` is given | dora-tests case 30 asserts on the stub `gh` calls file, and a grep test over the script for `-X`, `--method`, `POST`, `PATCH`, `PUT`, `DELETE` |
| DRA-NFR-02 | No targets. No kit template or skill sets a DORA target, threshold, tier, or comparison with another project | Grep test over templates and skills for target and threshold wording next to each metric name |
| DRA-NFR-03 | No gaming. The CLAUDE.md hard limit in D13 is present in both template copies | Grep test |
| DRA-NFR-04 | Credentials. Uses the existing `gh` login. Stores no token and puts none on a command line or in a file | Code review and a grep over the snapshot fixtures |
| DRA-NFR-05 | Client privacy. Snapshots stay in the project's own repo. Nothing aggregates across repos | Code review |
| DRA-NFR-06 | Same answer everywhere. The calculator runs unchanged in Git Bash, Linux, and macOS, using jq for all date math | CI on Linux and macOS, and a manual Git Bash run recorded in the findings file |

## 7. Stories

### STORY-D0 Verification spike

Story acceptance criteria
- AC1 Given the items in section 9, when the spike finishes, then each has a recorded answer with the command output that shows it, in `work-orders/WO-002-findings.md`.

Tasks
- TASK-D0.1 Run every check in section 9 and record the results.
  - AC: findings file lists each item as confirmed or changed, with evidence. Any changed item becomes a proposed edit to this work order, approved before STORY-D1.

### STORY-D1 Tailoring, principles, and the no targets rule

Story acceptance criteria
- AC1 Given a new project, when the architect tailors it, then the deliverable table has the Delivery metrics (DORA) row with the tier default, and Settings has `dora_production_environments`.
- AC2 Given either template copy of CLAUDE.md, then it states D12 and D13 as hard limits.

Tasks
- TASK-D1.1 Add the settings line and deliverable row to `templates/docs/architecture-repository/architecture-capability/tailored-adm.md`, and the defaults and light definition to `tailoring-guide.md`. Mirror both.
  - AC: `diff` of each file against its template mirror is empty. `tests/adm-tests.sh` still passes.
- TASK-D1.2 Add to the template CLAUDE.md hard limits: "Never set a DORA metric as a target, threshold, or KPI, and never compare one project's metrics with another's. Never change how work is split, merged, deployed, labeled, or recorded in order to move a metric." Mirror it.
  - AC: grep tests for both sentences in both copies.
- TASK-D1.3 Add a note under Vision section 2 and ARS section 1: DORA metrics are observed in Phase G and H, never listed here as a target.
  - AC: grep test. Mirror matches.

### STORY-D2 Records: incidents, hotfixes, labels

Story acceptance criteria
- AC1 Given a project from the template, then it has an incident issue form that applies `incident`, and its pull request template has the hotfix line.
- AC2 Given label setup has run, then `incident` and `hotfix` exist with descriptions.

Tasks
- TASK-D2.1 Add `.github/ISSUE_TEMPLATE/incident.yml` with required fields `failed_deployment`, `detected_at`, `restored_at`, and `impact`. Mirror it.
  - AC: actionlint does not cover issue forms, so a dora-tests case parses the YAML with the same parser section 9 item 5 settles, and checks the field IDs and the label.
- TASK-D2.2 Add the hotfix line to `.github/pull_request_template.md`. Mirror it.
  - AC: grep test.
- TASK-D2.3 Label setup per D17.
  - AC: dora-tests case 31 runs it against the stub `gh` and asserts two `label create` calls, and that a rerun changes nothing.

### STORY-D3 Calculator

Story acceptance criteria
- AC1 Given fixture deployments, pull requests, commits, and incidents covering every rule in sections 4.2 and 5, when `dora.sh --json` runs with `DORA_FIXTURES`, then every metric matches the expected value in the fixture.
- AC2 Given Medium tailoring, then only the instability metrics print. Given Small or no production environment, then it prints why it skipped and exits 2.
- AC3 Given a gap from section 4.2, then the report lists it and the affected metric leaves it out.

Tasks
- TASK-D3.1 Fetch layer with fixture replacement and pagination.
  - AC: dora-tests cases 1 to 4: fixtures served, pagination joined, a missing fixture fails loudly, no write calls.
- TASK-D3.2 Deployment frequency and change lead time, including the squash merge case and the no pull request case.
  - AC: dora-tests cases 5 to 10.
- TASK-D3.3 Change fail rate, recovery time, and rework rate, including rollback, hotfix with and without incident link, and recovery without deployment.
  - AC: dora-tests cases 11 to 18.
- TASK-D3.4 Tier levels, skip paths, and data gaps.
  - AC: dora-tests cases 19 to 24.
- TASK-D3.5 Crew split per D15.
  - AC: dora-tests cases 25 and 26: a window with crew changes splits, a window without them does not.

### STORY-D4 Snapshots and the trend

Story acceptance criteria
- AC1 Given `--snapshot`, then the file in section 4.4 is written with the baseline and previous snapshot filled from earlier files.
- AC2 Given an earlier snapshot exists for today, then the new one takes a `-2` suffix and the earlier one is unchanged.

Tasks
- TASK-D4.1 Snapshot writer and trend columns.
  - AC: dora-tests cases 27 to 29.
- TASK-D4.2 Protect `governance-log/delivery-metrics/` in `protect-files.sh`, allowing only new files.
  - AC: new `f` cases in `tests/guard-tests.sh`: edit blocked, new file allowed, read allowed.

### STORY-D5 Pipeline records deployments and rollbacks

Story acceptance criteria
- AC1 Given `/adm:pipeline` runs, then every deploy job declares `environment:`, a rollback workflow exists, and `docs/pipeline-setup.md` explains both.

Tasks
- TASK-D5.1 Update `skills/pipeline/SKILL.md` per section 3.
  - AC: grep tests for `environment:` and the rollback workflow in the skill. Manual run on a sandbox project recorded in the findings file, with the `gh api` output showing the deployment record.

### STORY-D6 Skills report the metrics

Story acceptance criteria
- AC1 Given snapshots exist, then `/adm:status detail` shows the tier's metrics as trends, and `exec` mentions them only under the rule in section 3.
- AC2 Given a rise in an instability metric across two snapshots, then `/adm:gate G` and `/adm:change` offer it as a possible change trigger and never fail on it.
- AC3 Given `/adm:release prod` completes, then a snapshot exists and the release record links it.
- AC4 Given `/adm:handoff`, then the runbook has the Delivery metrics section.

Tasks
- TASK-D6.1 Edit `skills/status`, `skills/release`, `skills/gate`, `skills/change`, and `skills/handoff`.
  - AC: grep tests for each integration. `claude plugin validate .` passes.

### STORY-D7 ADR, README, and rollout

Story acceptance criteria
- AC1 Given the kit after this work order, then the decision is recorded, the README documents the metrics and their limits, and existing projects can take the template changes through `scripts/sync-template.sh`.

Tasks
- TASK-D7.1 Add `docs/decisions/0003-delivery-metrics-as-observations.md` with the text in section 10, numbered after WO-001's ADRs. Use the next free number if those changed.
  - AC: file exists. README links it.
- TASK-D7.2 README section: the five metrics, where each record comes from, tier levels, how to run `dora.sh`, and the residual risks in section 11. Add `tests/dora-tests.sh` to CI.
  - AC: CI green on the branch.
- TASK-D7.3 Confirm `scripts/sync-template.sh` carries the issue form, the pull request template line, and the label setup to an existing project.
  - AC: run it against a fixture project and show the resulting diff.

## 8. Tests

Add `tests/dora-tests.sh` in adm-kit, in the style of the existing suites: throwaway folders, a pass and fail counter, exit 0 only when every case matches. It sets `DORA_FIXTURES` to fixture folders under `tests/fixtures/dora/` and puts a stub `gh` first on `PATH` that records every call to a calls file. Number the cases as section 7 references them: 1 to 4 fetch, 5 to 10 throughput, 11 to 18 instability, 19 to 24 levels and gaps, 25 to 26 crew split, 27 to 29 snapshots, 30 to 31 read only and labels.

Implement the stories in this order: D0, D1, D2, D3, D4, D5, D6, D7. D3 does not depend on D5, so the calculator is tested on fixtures before any real pipeline records deployments.

## 9. Verify before writing code

Record each answer in `work-orders/WO-002-findings.md` with the command and output.

1. Read https://dora.dev/guides/dora-metrics/ again. Confirm the five metric names and definitions in D1 still stand, and note the page's last updated date. The draft used the version updated 2026-01-05.
2. In a sandbox repo, a GitHub Actions job that declares `environment: prod` creates a deployment record and deployment statuses. Record the exact fields for environment, commit SHA, ref, description, creation time, and latest status from `gh api repos/{owner}/{repo}/deployments` and `.../deployments/{id}/statuses`. Record what a job rerun creates.
3. Whether a deployment's description can be set from a workflow job that uses `environment:`, for the rollback marker in D11. If it cannot, propose another marker, such as the workflow name from the deployment payload, and update D11.
4. `gh api repos/{owner}/{repo}/commits/{sha}/pulls` returns the pull request for a squash merge commit, and `gh api repos/{owner}/{repo}/pulls/{n}/commits` returns the branch commits with author dates after the squash.
5. The body format GitHub writes for an issue opened from an issue form, so the calculator can read each field, and how a test can validate the form YAML without a new dependency.
6. Whether creating a repo from a GitHub template copies labels. Whether WO-001 has added a label setup script by now (D17).
7. API calls needed for a 90 day window on a project with 100 deployments, against the `gh` rate limit. If it is close, add a cache under `.claude/dora-cache/`, gitignored, and update section 4.1.
8. jq's `fromdateiso8601` and `strftime` give the same results in Git Bash on the laptop, on Linux, and on macOS for the fixture timestamps.

## 10. ADR text for the kit

```markdown
# 0003 Delivery metrics as observations

- status: proposed
- date: 2026-12-03
- deciders: architect

## Context
The architect wants projects built with the kit to measure delivery with the five DORA metrics. DORA warns
that the metrics stop being useful when they become goals, when teams are compared, or when one metric is
read alone. Kit projects range from client systems to portfolio work, and many never deploy to production.

## Options
1. Measure from GitHub records, report trends against the project's own baseline, set no targets.
2. Add the metrics as Vision KPIs with targets per tier.
3. Leave measurement to each project.

## Decision
Option 1. A read only plugin script computes the metrics from deployment, pull request, and incident records.
Large projects report all five, Medium projects the two instability metrics, Small projects skip. Reports
compare a project only with itself. No artifact sets a target, and Claude never changes how work is done
to move a metric.

## Consequences
The numbers are only as good as the records, so incidents and hotfixes must be recorded every time, and
the report shows its gaps. A project without production measures nothing unless the tailoring names a
stand in environment. The crew's effect on instability becomes visible, which informs how far the crew grows.
```

## 11. Residual risks to state in the README

1. The metrics depend on people recording incidents and labeling hotfixes. An unrecorded incident lowers change fail rate. The data gaps line shows missing links, not missing incidents.
2. Deployments made outside the pipeline leave no record and are invisible to the metrics.
3. Small numbers swing. Most kit projects deploy rarely, so a single incident can move a rate a lot. Reports print the counts behind every figure for this reason.
4. Lead time from the first branch commit includes time a branch sat waiting for review or approval. A long lead time can mean a slow review, not slow work. Read it with the other four.

## 12. Definition of done

1. Every story's acceptance criteria met, with the check output shown.
2. `tests/guard-tests.sh`, `tests/adm-tests.sh`, and `tests/dora-tests.sh` pass locally and in CI. `claude plugin validate .` passes.
3. Every template change mirrored into `adm-project-template`.
4. The findings file from section 9 is committed, with the manual sandbox and Git Bash checks recorded in it.
5. The README and ADR 0003 are updated. No secrets in code or history.
