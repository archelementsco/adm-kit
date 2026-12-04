# WO-001 ADM crew: parallel unattended engineers

Work order for Claude Code, run in `D:\repos\adm` across both kit repos. It adds a crew of background engineer agents to `adm-project-template`, so every project made from the template carries its own copy. The safety guards the crew relies on go in the `adm` plugin in `adm-kit`. Each engineer builds one ready story in its own git worktree, opens a pull request, and takes the next story. Engineers keep working through Claude plan usage limits and pick up again when the limit resets. The architect starts the crew with `/crew-start` and ends it with `/crew-stop`.

Drafted 2026-12-03 from a business analyst interview with the architect. Revised the same day when the architect moved the crew from the plugin into the template (D1, D15 to D17). Section 2 records the decisions. Build on them and do not reopen them. If something you find genuinely contradicts one, stop and say so.

## 0. How to run this work order

Paste this into Claude Code from `D:\repos\adm`, the folder that holds both repos.

```text
Read adm-kit/work-orders/WO-001-adm-crew.md in full. Do section 9 first and report what you verified before writing any code.
Then implement the stories in section 7 in the order given at the end of section 8, on branch feat/adm-crew
in both adm-kit and adm-project-template. Each task names its repo in section 4.1.
For each story: show a short plan and wait for my approval, write the tests first, implement, then run
adm-kit/tests/guard-tests.sh, adm-kit/tests/adm-tests.sh, and adm-project-template/tests/crew/crew-tests.sh
and show me the output.
Stop and show me the diff before each commit. Do not start the next story until I approve the commit.
Generate small bounded units. If a task needs more than one new script or about 300 changed lines, propose a split first.
Crew files live only in adm-project-template. adm-kit changes are limited to the guards, /adm:code-ready,
and the method docs. Open the adm-kit pull request first. The template pull request merges after it.
```

Building this work order is attended work. The crew it produces is unattended. Do not use the crew to build the crew.

## 1. Outcome

1. `/crew-start` launches a supervisor that keeps up to three engineers busy on stories the architect marked ready on GitHub.
2. Each engineer runs `/crew-build <STORY-ID>` in its own worktree on branch `story/<STORY-ID>-<slug>`, under the plugin's hooks, and finishes by opening a pull request that closes the story's issue.
3. When an engineer hits a Claude plan usage limit, its request waits for the reset and continues. If the process dies anyway, the supervisor resumes the same session.
4. A blocked engineer parks its story with the reason and takes another one.
5. The crew ends when the ready pool is empty and every engineer is idle, or when the architect runs `/crew-stop`. Nothing else ends it.
6. The architect merges every pull request. Nothing in the crew merges, pushes to main, deploys, or marks a story ready.
7. Every time an engineer stops, the architect gets a report of what it did and the tokens it used by model, as a local file, an issue comment, and a section in the pull request.
8. `/adm:code-ready` tells the architect, at any time, whether the project may start writing code and whether the crew can start, with every blocker and the command that clears it.
9. Every project made from the template has the crew from its first commit. An existing project gets the crew, and every later crew fix, by running `scripts/sync-template.sh` and merging the result through a pull request.

## 2. Decisions already made

| ID | Decision |
| --- | --- |
| D1 | The crew lives in adm-project-template: the supervisor scripts, the allowlist, the config example, the crew skills as project skills, and the crew tests. Each project carries its own copy. The guards the crew relies on stay in the adm-kit plugin, so enforcement is the same in every project and reaches them on plugin update: `protect-files.sh`, `guard-bash.sh`, `adm-check.sh`, and `/adm:code-ready`. Revised 2026-12-03. The first draft put the whole crew in the plugin |
| D2 | Three engineers at once by default. The architect can change the size in the project's crew config |
| D3 | Story status lives on GitHub issues as labels: `crew:ready`, `crew:in-progress`, `crew:blocked`, `crew:paused`, `crew:pr-open` |
| D4 | Only the architect's GitHub login may apply `crew:ready`. The crew checks the issue timeline and ignores a ready label anyone else applied |
| D5 | Each story issue body carries `Story:`, `Depends on:`, and `Owns:` lines. The crew reads dependencies and file ownership from the issue |
| D6 | The crew picks only stories that are ready, have every dependency done, and own no files or feature that a running story owns |
| D7 | The supervisor is a bash script that runs in Git Bash on the architect's Windows laptop. It must also run on Linux and macOS so CI can test it |
| D8 | Engineers run `claude -p` with `--permission-mode dontAsk`, `--permission-prompts none`, and an allowlist. Anything not on the list is denied, never prompted |
| D9 | Engineers run on Sonnet. The kit's reviewer subagents keep the model in their own frontmatter |
| D10 | On done, an engineer opens a pull request and the supervisor gives it the next story |
| D11 | On a blocker, the engineer parks the story with a reason and the supervisor gives it another story |
| D12 | No caps on stories per run, open PRs, or time window. The crew runs until the pool is empty or the architect stops it, waiting through every limit reset |
| D13 | Crew mode satisfies the kit's PRN-10. The architect applying `crew:ready` stands in for plan approval. The architect merging the pull request stands in for commit approval. Engineers commit only to their story branch. Recorded as a kit ADR and a crew clause in PRN-10 |
| D14 | AI runs use the architect's Claude plan, not an API key. Never pass `--bare`, because it skips the plugin's hooks and the subscription login |
| D15 | The crew files in a project are control files. Claude cannot edit them: the template's settings deny the edits and `protect-files.sh` blocks them. They change only when the architect syncs the template |
| D16 | Existing projects get the crew and its fixes through `scripts/sync-template.sh` (adm-project-template PR #5), reviewed and merged as a pull request. There is no separate crew installer |
| D17 | A project script cannot see `CLAUDE_PLUGIN_ROOT`. `crew.sh` finds the installed `adm` plugin through `claude plugin list --json`: the `adm@archelements` entry with `enabled` and `projectEnabled` true, its `installPath` converted with `cygpath -u` on MSYS, holding `scripts/code-ready.sh`. Settled by findings item 9, which showed it works from worktrees. If it cannot find the plugin, the crew refuses to start. It never runs without the plugin's hooks |

## 3. Commands

| Command | What it does |
| --- | --- |
| `/crew-start` | Runs the preflight checks, shows the stories the crew would take first, asks the architect to confirm with AskUserQuestion, then launches the supervisor detached from the Claude Code session. Takes `--dry-run`, which lists what the crew would do and launches nothing |
| `/crew-stop` | The kill switch. Stops every engineer within 10 seconds, marks their stories `crew:paused` with the session saved for resume, and ends the supervisor. Takes `--drain`, which claims no new stories but lets running engineers finish their current story first |
| `/crew-status` | Prints the crew status file: engineers, their stories, state, last activity, waits on a usage limit, and parked stories with reasons |
| `/adm:code-ready` | Read only readiness report in two sections. Code gate: may `/adm:build` run now, and if not, every blocker with the command that clears it. Crew: may `/crew-start` run now, how many stories are eligible, and why each other ready story is not. Ends with one verdict line per section and the next command. Changes nothing |

The four crew commands are project skills in the project's `.claude/skills/`, so they carry no `adm:` prefix. `/adm:code-ready` is a plugin skill. The plugin's `adm-check.sh` drops any prefix before it matches a command name, so it gates `/crew-start` and `/crew-build` the same way it gates `/adm:build`.

Each command also works from a plain Git Bash terminal without Claude Code: `scripts/crew.sh start`, `scripts/crew.sh stop`, `scripts/crew.sh stop --drain`, `scripts/crew.sh status`. `/crew-start` prints the full path to `crew.sh` so the architect can stop the crew even if Claude Code is closed. Creating the file `.claude/crew/STOP` in the project also stops the crew within one supervisor tick.

## 4. Architecture

### 4.1 Components

| Component | Repo | File | Role |
| --- | --- | --- | --- |
| Supervisor | template | `scripts/crew.sh` | One process per project. Picks stories, creates worktrees, launches and resumes engineers, updates labels, writes state and the log, handles stop. `crew.sh check --json` reports the crew half of readiness |
| Story picker | template | `scripts/crew-pick.sh` | Pure function over issue JSON. Returns the eligible stories in order. Separate so tests can drive it with fixtures |
| Engineer | template | `claude -p "/crew-build ..."` | One Claude Code process per story, run in the story's worktree so `CLAUDE_PROJECT_DIR` and every hook point at the worktree |
| Crew build skill | template | `.claude/skills/crew-build/SKILL.md` | Crew mode version of `/adm:build`. Same steps, no AskUserQuestion, park instead of ask, ends by opening the PR and returning a structured result |
| Command skills | template | `.claude/skills/crew-start`, `crew-stop`, `crew-status` | The architect's commands. Each runs `./scripts/crew.sh` |
| Allowlist | template | `scripts/crew-allowed-tools.txt` | The tool allowlist for engineers. A project may add entries only through its protected `.claude/crew.conf` |
| Stop reporter | template | `scripts/crew-report.sh` | Builds the run and story reports from the run result, git, the transcript, and supervisor timestamps, then posts them (section 5A) |
| Config example | template | `.claude/crew.conf.example` | Every key, its default, and a comment |
| Crew tests | template | `tests/crew/` | `crew-tests.sh`, the stub `claude` and `gh`, and fixtures. Template CI runs them, so each project's CI checks its own copy |
| Readiness check | kit | `scripts/code-ready.sh` | The one place readiness is decided. It decides the code gate itself and takes the crew section from the project's `scripts/crew.sh check --json`. `/adm:code-ready` prints it, and `crew.sh start` calls it as its preflight (D17), so the two never disagree. Plain text by default, `--json` for scripts. Exit 0 when the code gate is ready, 1 when not |
| Owns guard and control files | kit | `scripts/protect-files.sh` | Blocks an engineer's Edit and Write calls outside its story's `Owns:` globs, and every Claude edit to the crew files (D15) |
| Command gate | kit | `scripts/adm-check.sh` | Gates `/crew-start` and `/crew-build` with the build commands |

### 4.2 State on disk

Everything below lives in the project's main checkout under `.claude/crew/`, is gitignored, and is blocked for Claude edits by `protect-files.sh`. So are the crew files the template ships: `scripts/crew*.sh`, `scripts/crew-allowed-tools.txt`, `.claude/skills/crew-*/`, and `tests/crew/`.

| Path | Holds |
| --- | --- |
| `.claude/crew.conf` | Architect owned config: `architect_login`, `size` (default 3), `model` (default sonnet), `extra_allowed_tools`. Protected like `.claude/allow-apply` |
| `.claude/crew/supervisor.pid` | Supervisor PID. A second `crew.sh start` refuses while this PID is alive |
| `.claude/crew/STOP` | Stop flag. Contains `now` or `drain` |
| `.claude/crew/engineers/<n>.json` | Engineer slot: story ID, issue number, branch, worktree path, session ID, PID, Windows PID on MSYS, start time, attempt count, last commit SHA |
| `.claude/crew/paused/<STORY-ID>.json` | Session ID and branch of a stopped story, so the next start resumes it before taking new stories |
| `.claude/crew/crew-log.jsonl` | Append only action log, one JSON line per event |
| `.claude/crew/crew-status.md` | Human readable status, rewritten each tick |
| `.claude/crew/runs/<session-id>.json` | Each engineer run's JSON result from `claude -p` |
| `.claude/crew/reports/` | Stop reports, one per run and one rollup per story (section 5A) |
| `.claude/worktrees/crew-<STORY-ID>/` | The story's worktree |

### 4.3 Story issue format

`/adm:migration` writes this body when it pushes a story to GitHub Issues. The architect may also write it by hand.

```text
Story: STORY-03.2
Work package: WP-03
Feature: FEAT-02
Depends on: STORY-03.1, STORY-02.4      (or: none)
Owns: src/web/board/**, tests/web/board/**, docs/features/FEAT-02-*.md
```

The rest of the body may hold anything. The story text and acceptance criteria stay in the backlog on main, which `/crew-build` reads.

### 4.4 Story lifecycle

```mermaid
stateDiagram-v2
  [*] --> Ready: architect applies crew:ready
  Ready --> InProgress: supervisor claims
  InProgress --> PROpen: engineer opens PR
  InProgress --> Blocked: engineer parks it, or repeated failure
  InProgress --> Paused: crew-stop
  Paused --> InProgress: next crew-start resumes the session
  Blocked --> Ready: architect fixes the cause and reapplies crew:ready
  PROpen --> [*]: architect merges, PR closes the issue
```

Only the architect moves a story into Ready. The supervisor is the only crew component that changes labels. Engineers have no label, issue, or API tools on their allowlist.

### 4.5 Eligibility rules for the picker

A story is eligible when all of these hold.

1. The issue is open, has `crew:ready`, and has no other `crew:` label.
2. The issue timeline shows the most recent `labeled` event for `crew:ready` was by `architect_login`. Use `gh api --paginate repos/{owner}/{repo}/issues/{n}/timeline`, so a long timeline does not hide the latest event.
3. The body has parseable `Story:`, `Depends on:`, and `Owns:` lines, and the story ID appears in the backlog in `implementation-and-migration-plan.md` on `origin/main`.
4. Every story in `Depends on:` has its issue closed as completed.
5. No open pull request exists from a `story/<STORY-ID>-*` branch.
6. Its `Owns:` globs do not overlap any running or paused story's globs, and its `Feature:` differs from every running story's feature. Overlap is conservative: take each glob's literal prefix up to the first wildcard character. Two globs overlap when either prefix is a prefix of the other.

Order eligible stories by work package order in the backlog, then by issue number. Paused stories go first, ahead of new ones. Rule 6 also counts the stories picked earlier in the same list, so the picker never returns two stories that overlap each other. The picker reads JSON with `jq`, which the crew preflight checks for. `scripts/crew-pick.sh --why` lists each ready story that is not eligible with its rule, for the crew section of `/adm:code-ready`.

A ready story that fails rule 2 or 3 is not eligible, and the supervisor logs why once per run.

## 5. Usage limits and resume

Claude Code already waits out a plan limit in an unattended run when the retry watchdog is on. Every engineer starts with these environment variables.

```bash
CLAUDE_CODE_RETRY_WATCHDOG=1
CLAUDE_CODE_RETRY_WATCHDOG_USAGE_LIMIT_RECHECK_MS=600000   # check every 10 minutes whether the limit lifted
```

The supervisor unsets `CLAUDE_CODE_RETRY_WATCHDOG_MAX_USAGE_LIMIT_WAIT_MS` for engineers. Unset means no cap on a limit wait, which D12 needs. With a cap set, a reset further away than the cap fails the request at once (findings item 5).

With the watchdog on, a request that hits the session or weekly limit waits for the reset and then continues. The supervisor sees a long quiet period, not a failure. It writes `waiting on usage limit` in the status file when the engineer's process is alive but its transcript has not grown for 5 minutes.

The supervisor is the backstop for everything the watchdog does not cover.

1. Every engineer starts with `--session-id <uuid>`, generated by the supervisor and saved in the slot file, so the supervisor can resume it without waiting for output.
2. When an engineer exits without a structured result and `STOP` is absent, the supervisor resumes the same session with `--resume <uuid>` and the prompt `Continue /crew-build <STORY-ID> from where you stopped. Check git log and the working tree first.`
3. If the run's result text matches a limit message such as `You've hit your session limit · resets 3:45pm`, the supervisor sleeps until that local time plus 2 minutes, or until the next day at that time if it has passed. If it can't parse the time, it retries every 15 minutes.
4. Any other failure retries with backoff of 1, 5, 15, 30, then 60 minutes, repeating 60.
5. Five failed attempts in a row with no new commit on the story branch park the story as blocked with reason `repeated failure`. This guards against a crash loop. It is not a run limit.

Engineer launch, run from inside the worktree:

```bash
MSYS_NO_PATHCONV=1 claude -p "/crew-build STORY-03.2 #41" \
  --session-id "$SID" \
  --model "$MODEL" \
  --permission-mode dontAsk \
  --permission-prompts none \
  --allowedTools "$ALLOWED" \
  --output-format json \
  --json-schema "$RESULT_SCHEMA" \
  < /dev/null > ".claude/crew/runs/$SID.json"
```

`MSYS_NO_PATHCONV=1` goes on the `claude` command only. Without it, Git Bash turns the leading `/crew-build` into a Windows path and the skill never runs. Never export it: an engineer's own shell commands, and the supervisor's `cmd` and `taskkill` calls, need the conversion (findings items 6 and 10). The resume uses the same prefix and `< /dev/null`, which also stops `claude -p` waiting 3 seconds for stdin.

Result schema:

```json
{
  "type": "object",
  "required": ["status", "story"],
  "properties": {
    "status": { "enum": ["done", "blocked"] },
    "story": { "type": "string" },
    "pr_url": { "type": "string" },
    "reason": { "type": "string" },
    "commits": { "type": "integer" },
    "summary": { "type": "string", "description": "Plain language account of what this run did, 3 to 8 sentences" },
    "tasks_done": { "type": "array", "items": { "type": "string" }, "description": "TASK IDs finished in this run" },
    "tasks_open": { "type": "array", "items": { "type": "string" } },
    "tests_added": { "type": "array", "items": { "type": "string" } },
    "checks": { "type": "string", "description": "Last scripts/check.sh outcome: pass or fail with the failing step" },
    "review": { "type": "string", "description": "Reviewer, code review, and architecture check outcomes: finding counts, and what was left open" }
  }
}
```

## 5A. Stop reports

Every time an engineer stops, the supervisor writes a stop report. That covers done, blocked, paused by `/crew-stop`, crashed, and the end of each resumed run. A story that took three runs has three run reports plus one rolled up story report.

### What a report holds

```markdown
# Crew stop report STORY-03.2, run 2 of 2

- outcome: done | blocked | paused | crashed
- engineer: slot 2
- session: <uuid>
- branch: story/STORY-03.2-board-filters
- started: 2026-12-04 01:12 MST   ended: 2026-12-04 02:47 MST   active: 1h 21m   limit waits: 14m
- pr: <url, when one exists>
- reason: <blocked or crash reason, when there is one>

## What it did
<the engineer's summary, or "The engineer did not write a summary because the run was stopped. Facts below come from git and the transcript.">

| Item | Detail |
| --- | --- |
| Tasks finished | TASK-03.2.1, TASK-03.2.2 |
| Tasks open | TASK-03.2.3 |
| Tests added | board.filter.test.ts, board.filter.a11y.test.ts |
| Commits this run | 4, listed below |
| Files changed | 9 files, +412 / -37 |
| Last check | pass |
| Review | 0 important, 2 minor, 2 left open with reasons in the PR |
| Denied tool calls | 1: Bash(npm install left-pad) |

## Tokens

| Model | Input | Output | Cache write | Cache read | Est. API USD |
| --- | --- | --- | --- | --- | --- |
| claude-sonnet... | 182,400 | 41,250 | 96,000 | 1,240,000 | 2.91 |
| claude-opus... (reviewer) | 38,100 | 6,900 | 22,000 | 210,000 | 1.84 |
| Total | 220,500 | 48,150 | 118,000 | 1,450,000 | 4.75 |

Source: result | transcript | transcript, partial. Plan usage counts tokens. The dollar column is the API price estimate Claude Code reports and is not a charge on your plan.

## Commits
<git log --oneline for this run's commits>
```

The story report has the same shape, with one row per run in a runs table and token totals summed across runs.

### Where the facts come from

| Fact | Source |
| --- | --- |
| Summary, tasks, tests, checks, review | The engineer's structured result. Missing when the run was stopped or crashed |
| Commits, files changed, line counts | `git log` and `git diff --shortstat` on the story branch between the commit the run started at and the commit it ended at. The supervisor records the starting commit in the slot file at launch |
| Denied tool calls | The result's `permission_denials` |
| Active time and limit waits | Supervisor timestamps, and the waiting periods it logged |
| Tokens, when the run returned a result | The result's `modelUsage`, keyed by model (`inputTokens`, `outputTokens`, `cacheCreationInputTokens`, `cacheReadInputTokens`, `costUSD`), and `total_cost_usd`. Never `usage`, which covers only the last API call. `modelUsage` includes subagent tokens. A resumed run reports the whole conversation's total, earlier runs included, so the run's tokens are this result's totals minus the totals saved from the previous run of the same session |
| Tokens, when the run was stopped or crashed | Sum `message.usage` by `message.model` over assistant lines written since the previous report, in `~/.claude/projects/<worktree path with :, \, and . as ->/<session>.jsonl` and every `<session>/subagents/agent-*.jsonl`. Mark the source `transcript`, or `transcript, partial` when the subagents folder can't be read |
| Subagents | The result's `subagent_stats`: spawned, completed, failed, and `by_type` |

### Where reports go

1. A markdown file at `.claude/crew/reports/<STORY-ID>-run<N>.md`, and the story rollup at `.claude/crew/reports/<STORY-ID>.md`. `crew-status.md` links the latest report for each slot and shows today's token totals per model.
2. A comment on the story's issue, holding the run report.
3. A `## Crew report` section in the pull request body, holding the story rollup, when a PR exists. The supervisor replaces that section with `gh pr edit` on each later run, so it stays current and appears once.

Before anything is posted to GitHub, the report goes through the same credential patterns as `secret-scan.sh`. A match stops the post, keeps the local file, and logs `report withheld` with the file name only. Reports over 60,000 characters are cut at the commits section with a pointer to the local file, staying under GitHub's comment limit.

## 6. Safety requirements

These apply to the crew itself, because it runs unattended.

| ID | Requirement | Verified by |
| --- | --- | --- |
| CRW-NFR-01 | Limits in code. At most `size` engineers. One supervisor per project. Engineers never push to main, merge, force push, deploy, edit labels, or touch issues. The plugin's `guard-bash.sh` stays active as a second layer | crew-tests cases 20 to 26 |
| CRW-NFR-02 | Kill switch. `/crew-stop`, `crew.sh stop`, and the `STOP` file each stop every engineer within 10 seconds without a deploy or a Claude Code session. It works even if the supervisor already died, using the PIDs in the slot files | crew-tests cases 30 to 34 |
| CRW-NFR-03 | Action log. Every claim, launch, resume, wait, label change, park, PR, stop, report, and error appends one JSON line with timestamp, engineer slot, story, session ID, branch, token totals for that run, and detail. No credentials or secrets | crew-tests case 40 and a secret pattern grep over the log |
| CRW-NFR-04 | Dry run. `--dry-run` runs every preflight check and the picker, prints the plan, changes no labels, creates no worktrees, and launches nothing | crew-tests cases 1 to 4 |
| CRW-NFR-05 | Credentials. The crew uses the architect's existing `gh` login and Claude Code login. It stores no token. It never passes a token on a command line or writes one to a file | Code review and the log grep |
| CRW-NFR-06 | Hooks always on. No engineer runs with `--bare` or with hooks disabled. A test proves `adm-check.sh` and `protect-files.sh` fire inside an engineer run | crew-tests case 50 |
| CRW-NFR-07 | Main checkout untouched. The supervisor reads the backlog with `git show origin/main:<path>`. It never checks out, edits, or commits in the main checkout | crew-tests case 27 |
| CRW-NFR-08 | Human gates intact. No crew code path applies `crew:ready`, merges a PR, signs a contract, or writes `reviews_approved` | crew-tests case 28 and a grep test over the crew scripts |
| CRW-NFR-09 | Crew files are control files (D15). Claude cannot edit any crew script, skill, allowlist, config, or test in a project | guard-tests `f block` cases, one per path pattern, and the template settings deny list |
| CRW-NFR-10 | No crew without the plugin (D17). `crew.sh start` refuses when it cannot find the installed `adm` plugin or its `code-ready.sh` | crew-tests case 4a |

## 7. Stories

Story level acceptance criteria use Given, When, Then. Every task names the check that proves it.

### STORY-C0 Preflight and verification spike

Story acceptance criteria
- AC1 Given the items in section 9, when the spike finishes, then each has a recorded answer with the command output that shows it, in `work-orders/WO-001-findings.md`.

Tasks
- TASK-C0.1 Run every check in section 9 and record the results.
  - AC: findings file lists each item as confirmed or changed, with evidence. Any changed item becomes a proposed edit to this work order, approved before STORY-C1.

### STORY-C1 Config, state, and protection

Story acceptance criteria
- AC1 Given a project from the template, when it updates the plugin, then Claude edits to `.claude/crew/`, `.claude/crew.conf`, and every crew file the template ships are blocked, and the state and worktree folders are gitignored. Edits inside `.claude/worktrees/<name>/` are blocked unless `CLAUDE_PROJECT_DIR` is that worktree, so the main session cannot touch a story worktree and an engineer edits only its own. A blanket block would stop every engineer.
- AC2 moved to TASK-C3.1, because it needs `crew.sh`. Given no `.claude/crew.conf`, when the crew starts, then it refuses with the exact lines to add, including `architect_login`.
- AC3 Given the main session, then Claude may run `scripts/crew.sh` and `tests/crew/crew-tests.sh` without a redirect, the same way it runs `scripts/check.sh`, so `/crew-start` and the crew tests work. Every other Bash use of a crew file except reading is blocked.

`.claude/crew.conf` holds one `key=value` per line with `#` comments. `crew.sh` parses it and never sources it, so the file cannot run code. `extra_allowed_tools` is comma separated.

Tasks
- TASK-C1.1 (template, and kit `templates/gitignore` for `/adm:init` repos) Add `.claude/crew/` and `.claude/worktrees/` to the template repo's `.gitignore` and to `templates/gitignore`.
  - AC: `git check-ignore` reports both paths in a fixture made from the template.
- TASK-C1.2 (kit) Extend `protect-files.sh` and `guard-bash.sh` to treat these as control files: `.claude/crew.conf`, `.claude/crew/**`, `scripts/crew*.sh`, `scripts/crew-allowed-tools.txt`, `.claude/skills/crew-*/**`, and `tests/crew/**`.
  - AC: new `f block` and `g block` cases in `tests/guard-tests.sh`, one per pattern, pass. Reading the files stays allowed.
- TASK-C1.3 (template) Add the same paths as `Edit(...)` deny rules to the template's `.claude/settings.json`, and add `.claude/crew.conf.example` with every key, its default, and a comment.
  - AC: the deny list holds one rule per pattern in TASK-C1.2. `crew.sh start --dry-run` in a fixture without `crew.conf` prints the refusal with the keys.

### STORY-C2 Story picker

Story acceptance criteria
- AC1 Given issue fixtures covering every rule in section 4.5, when the picker runs, then it returns exactly the eligible stories in the stated order.
- AC2 Given a ready label applied by another login, then that story is excluded and the reason is logged.

Tasks
All C2 to C5 and C10 tasks are in the template repo, with their cases in `tests/crew/crew-tests.sh`.

- TASK-C2.1 Write `scripts/crew-pick.sh`. Input is a folder of JSON from `gh issue list`, the timeline calls, `gh pr list`, the backlog text, and the running stories. Output is one story per line with issue number, story ID, branch slug, and Owns.
  - AC: `tests/crew/crew-tests.sh` picker cases 5 to 15 pass, one per rule plus ordering and paused first.
- TASK-C2.2 Glob overlap function with fixture cases.
  - AC: cases cover `src/a/**` with `src/a/b.ts` (overlap), `src/a/**` with `src/b/**` (none), `**/*.ts` with anything (overlap), and same Feature (overlap).

### STORY-C3 Supervisor and engineer lifecycle

Story acceptance criteria
- AC1 Given three eligible stories and size 3, when the crew starts, then three engineers run, each in `.claude/worktrees/crew-<ID>` on `story/<ID>-<slug>` branched from `origin/main`, and each issue shows `crew:in-progress` plus a comment naming the slot and session.
- AC2 Given an engineer returns `done` with a PR URL, when the supervisor reaps it, then the PR exists and says `Closes #<n>`, the label becomes `crew:pr-open`, the worktree is removed, the branch is kept, and the slot takes the next eligible story.
- AC3 Given an engineer returns `blocked`, then the branch is pushed, the label becomes `crew:blocked`, the reason is posted as an issue comment, the worktree is kept, and the slot takes another story.
- AC4 Given the pool is empty and every slot is idle, then the supervisor writes a final status, logs `crew finished`, and exits 0.

Tasks
- TASK-C3.1 `crew.sh start` finds the plugin per D17 and runs the plugin's `code-ready.sh --json` as its preflight, refusing unless both sections are ready. Build `crew.sh check --json` here, which supplies the crew section: plugin found and enabled, contract signed through the plugin's `adm-check.sh crew-start`, tier is medium or large, `crew.conf` has `architect_login`, `gh auth status` ok, main checkout has a remote, Claude Code 2.1.305 or later (findings item 1), the plugin version reported, no live supervisor, `STOP` absent, at least one eligible story. STORY-C9 builds the code gate section and the command in the kit.
  - AC: crew-tests cases 1 to 4 fail with a clear message for each missing condition, and the message matches what `code-ready.sh` prints for the same fixture. Case 4a: with no plugin found, start refuses and names D17.
- TASK-C3.2 Detached launch. On MSYS, start the supervisor with `cmd //c start "ADM crew" //min bash ...` so it survives the Claude Code session and the terminal. Elsewhere use `nohup` with `setsid` where available.
  - AC: manual check on the Windows laptop recorded in the findings file. Closing the Claude Code session leaves the supervisor running. CI covers the non MSYS path.
- TASK-C3.3 Tick loop every 5 seconds for `STOP` and every 60 seconds for reaping and claiming. Write the slot file, labels, comment, and log line for each claim. Build the worktree with `git worktree add` and copy files listed in the project's `.worktreeinclude`.
  - AC: crew-tests cases 16 to 19 with the stub `claude` and stub `gh`.
- TASK-C3.4 Reap results per AC2 and AC3. Rewrite `crew-status.md` each tick.
  - AC: crew-tests cases 20 to 24.

### STORY-C4 Limit wait and resume

Story acceptance criteria
- AC1 Given an engineer started by the crew, then its environment has `CLAUDE_CODE_RETRY_WATCHDOG=1` and the recheck interval, and its command line has `--session-id`.
- AC2 Given an engineer exits with a limit message that names a reset time, when the supervisor reaps it, then it logs `limit wait until <time>`, does not relaunch before that time, then resumes the same session.
- AC3 Given five failed attempts in a row with no new commit, then the story is parked as blocked with reason `repeated failure`.

Tasks
- TASK-C4.1 Launch builder that sets the environment and flags from section 5.
  - AC: crew-tests case 35 asserts on the stub's recorded argv and environment.
- TASK-C4.2 Limit message parser for `resets 3:45pm` and `resets Mon 12:00am` forms, local time.
  - AC: crew-tests cases 36 and 37, including a time already past today.
- TASK-C4.3 Resume and backoff, with the consecutive failure counter reset by any new commit.
  - AC: crew-tests cases 38 and 39, using a fake clock through `CREW_NOW` for tests.

### STORY-C5 Stop and kill switch

Story acceptance criteria
- AC1 Given running engineers, when the architect runs `/crew-stop`, then every engineer process tree ends within 10 seconds, each story becomes `crew:paused` with its session saved in `paused/`, and the supervisor exits.
- AC2 Given `--drain`, then no new story is claimed, running stories finish normally, and the supervisor exits when the last one ends.
- AC3 Given the supervisor already died, when `crew.sh stop` runs, then it still ends every engineer listed in the slot files.

Tasks
- TASK-C5.1 Stop path: write `STOP`, send SIGINT to each engineer, wait 10 seconds, then end the tree. Start each engineer in its own process group (`set -m`) and save its PID, PGID, and, on MSYS, `/proc/<pid>/winpid` in the slot file. On MSYS do both `kill -KILL -- -<pgid>` and `taskkill //T //F //PID <winpid>`: `taskkill` alone ends native children such as `claude.exe` but misses MSYS children, and the group kill alone misses native ones (findings item 6). Elsewhere `kill -TERM`, then `kill -KILL`, the process group.
  - AC: crew-tests cases 30 to 34 with a stub that ignores SIGINT and starts one native and one MSYS child. Manual Windows check recorded in the findings file.
- TASK-C5.2 Resume paused stories first on the next start, with `--resume <session-id>`.
  - AC: crew-tests case 15 and case 33.

### STORY-C6 Crew build skill and Owns guard

Story acceptance criteria
- AC1 Given a ready story, when `/crew-build <STORY-ID> #<n>` runs unattended, then it follows `/adm:build` steps 1, 4 to 11, and 13 to 14 with the crew rules below, opens a PR, and returns a valid structured result.
- AC2 Given an Edit or Write outside the story's `Owns:` globs, then `protect-files.sh` blocks it when `ADM_CREW_OWNS` is set.
- AC3 Given any reason the story can't finish inside its scope, then the skill returns `blocked` with that reason and does not ask a question.

Crew rules the skill states, replacing `/adm:build` steps 2, 3, and 12. Step numbers follow adm-kit PR #5, which adds `/adm:code-review staged` before every commit (step 11) and `/adm:architecture-check since origin/main` before every push (step 13). Merge PR #5 before STORY-C6.

1. The branch and worktree already exist. Do not create or switch branches.
2. Write the plan into the PR body, not into a question. The architect's `crew:ready` label is the plan approval (D13).
3. Never ask, with AskUserQuestion or in plain text. This overrides CLAUDE.md rule one for crew runs, whose fallback of asking in plain text would put a question in a run that can still return `done` (findings item 4). Any question becomes `blocked` with the question as the reason. Return `blocked` when the work needs: a file outside `Owns:`, a new dependency, a new or widened permission, a new ADR or change request, anything the architecture does not specify, a decision between options, a reviewer important finding it cannot fix, or a review finding rule 6 does not let it settle. Commit work in progress to the story branch first.
4. Never edit `governance-log/adm-status.md`. Register edits are limited to the trace column of rows for the story's own REQ IDs.
5. Commit only to the story branch. The PR merge is the commit approval (D13). The PR body holds the plan, each AC with its proof, the REQ IDs, the reviewer table, minor findings left open and why, the paths of the code review and architecture check reports, any proposed CLAUDE.md guardrails, the run's session ID, and `Closes #<n>`.
6. Run `/adm:code-review staged` before every commit and `/adm:architecture-check since origin/main` before the push. Fix every finding inside `Owns:` and run the review again. Only the architect can choose to ignore a finding, and an engineer cannot ask, so any finding still open parks the story as `blocked`. The reason lists each open finding ID with its report path. Never write to the CLAUDE.md guardrails section. List proposed guardrails in the PR body instead.

Tasks
- TASK-C6.1 (template) Write `.claude/skills/crew-build/SKILL.md` with `disable-model-invocation: true`.
  - AC: crew-tests case 50 runs a real `claude -p` against a fixture project only when `CREW_LIVE=1`, otherwise skipped. The skill text is checked by a grep test for the six crew rules.
- TASK-C6.2 (kit) `ADM_CREW_OWNS` check in `protect-files.sh`, comma separated globs, with `docs/features/` and the register allowed as rule 4 says, and the review report folders `docs/code-review/` and `governance-log/architecture-checks/` allowed for rule 6.
  - AC: new `f` cases in `tests/guard-tests.sh`, at least 8, allow and block.
- TASK-C6.3 (kit) Add `crew-start` and `crew-build` to the build command group in `adm-check.sh`, and allow `crew-stop`, `crew-status`, and `code-ready` always. The hook sees the project skills without a prefix.
  - AC: new cases in `tests/adm-tests.sh`, fed both `crew-build` and `/crew-build` as the command name: blocked before the contract is signed, allowed after, stop, status, and code-ready always allowed.
- TASK-C6.4 (template) `scripts/crew-allowed-tools.txt` with the engineer allowlist: `Read, Glob, Grep, Edit, Write, Agent, Skill, TodoWrite, Bash(npm ci), Bash(npm run *), Bash(npm test *), Bash(npm audit *), Bash(npx tsc *), Bash(./scripts/check.sh *), Bash(git status *), Bash(git diff *), Bash(git log *), Bash(git add *), Bash(git commit *), Bash(git push origin story/*), Bash(gh pr create *), Bash(gh pr view *)`. The supervisor appends `extra_allowed_tools` from the protected config.
  - AC: crew-tests case 26 asserts `gh issue`, `gh label`, `gh api`, `gh pr merge`, and `git push origin main` are not on the effective list.

### STORY-C7 Command skills

Story acceptance criteria
- AC1 Given a project with a signed contract and ready stories, when the architect runs `/crew-start`, then the skill shows the preflight results and the first stories, asks Approve, Dry run only, or Cancel with AskUserQuestion, and on Approve launches the supervisor and prints the stop commands with full paths.
- AC2 `/crew-stop` and `/crew-status` work with or without a running supervisor.

Tasks
- TASK-C7.1 (template) `.claude/skills/crew-start/SKILL.md`, `.claude/skills/crew-stop/SKILL.md`, `.claude/skills/crew-status/SKILL.md`, each with `disable-model-invocation: true` and an `allowed-tools` entry for `Bash(./scripts/crew.sh *)` only, calling `./scripts/crew.sh`.
  - AC: crew-tests case 68 checks each skill's frontmatter and its single script call. A fixture made from the template lists all four crew commands (section 9 item 10).

### STORY-C10 Stop reports

Story acceptance criteria
- AC1 Given an engineer stops for any reason, when the supervisor reaps it, then a run report exists in `.claude/crew/reports/`, the same report is a comment on the story issue, and the story rollup is updated, all within one supervisor tick.
- AC2 Given the story has a PR, then its body has exactly one `## Crew report` section holding the current rollup.
- AC3 Given a resumed session, then each run report shows only that run's tokens, and the rollup equals the sum of the run reports.
- AC4 Given a stopped or crashed run with no result, then the report still lists commits, files changed, and tokens from the transcript, and marks the summary and token source accordingly.
- AC5 Given a report containing a credential pattern, then nothing is posted to GitHub, the local file is kept, and the log records `report withheld`.

Tasks
- TASK-C10.1 Extend the result schema and `/crew-build` so the engineer fills `summary`, `tasks_done`, `tasks_open`, `tests_added`, `checks`, and `review` before it returns.
  - AC: grep test over the skill for each field. crew-tests case 70 validates a stub result against the schema.
- TASK-C10.2 Record the starting commit and previous usage totals in the slot file at each launch and resume.
  - AC: crew-tests case 71.
- TASK-C10.3 `scripts/crew-report.sh`: token math from the result's `modelUsage` with the resume subtraction, and the transcript fallback over the session file and its `subagents` folder.
  - AC: crew-tests cases 72 to 75 with fixture results and transcripts: single run, resumed run, stopped run, missing subagent usage.
- TASK-C10.4 Markdown rendering, the issue comment, the PR section replace, the secret scan, and the length cut.
  - AC: crew-tests cases 76 to 79 assert on the stub `gh` calls file: comment posted, PR section replaced not duplicated, withheld on a secret, truncated over 60,000 characters.
- TASK-C10.5 Today's token totals per model in `crew-status.md` and `/crew-status`.
  - AC: crew-tests case 79a.

### STORY-C9 Code readiness command

Story acceptance criteria
- AC1 Given any project state, when the architect runs `/adm:code-ready`, then the code gate verdict matches what `adm-check.sh build` decides for the same state, every time.
- AC2 Given a project that is not ready, then the report lists every blocker, not only the first, each with the file and field that shows it and the command that clears it, and names one next command.
- AC3 Given a ready project, then the crew section shows how many stories are eligible and lists each ready story that is not eligible with its rule from section 4.5.
- AC4 Given any run, then no file, label, branch, or worktree changes. The command runs in any phase, including before the tailoring is approved.

Code gate checks, in this order. All are read from the main checkout.

1. Tailoring approved: `selection_status: approved` in `tailored-adm.md`. Clears with `/adm:gate P`.
2. Every review in `reviews_held` that comes before Phase G is in `reviews_approved`. List each missing review. Clears with `/adm:gate <code>`.
3. Architecture Contract signed when `contract_required` is not `no`. Clears with `/adm:contract`.
4. The tier's artifacts through Phase D exist and hold no `TODO`. Small: the four README sections, with an acceptance criterion under every requirement. Medium and Large: the Architecture Vision, the ADD sections the tailoring includes or marks light, and the Architecture Requirements Specification. Large with money or autonomy: section 6 safety NFRs present. List each file with a TODO count.
5. Medium and Large: the backlog in the Implementation and Migration Plan has at least one story with story level AC and a task level AC under every task.
6. An active `override` in `adm-status.md` is reported as a warning with its reason. It makes the gate pass, the same as `adm-check.sh`.

With no `tailored-adm.md` the hook allows everything, so the report says the kit is not installed, names `/adm:init`, and exits 0. With an override active the verdict is `ready (override: <reason>)`, exit 0, and what the override covers is listed as warnings.

Checks 1 to 3 decide the verdict, because they are what the hook enforces. Checks 4 and 5 are reported as findings with the verdict `ready with findings` when 1 to 3 pass, so the command never disagrees with the hook.

Tasks
All C9 tasks are in the kit. The crew section comes from the project's `scripts/crew.sh check --json`. When the project has no `scripts/crew.sh`, the crew section says the crew is not installed and names `scripts/sync-template.sh` as the command that adds it.

- TASK-C9.1 Code gate section of `scripts/code-ready.sh`, reusing the `val`, `level`, and `pos` logic from `adm-check.sh` through a shared `scripts/adm-lib.sh` rather than copying it.
  - AC: `tests/adm-tests.sh` gains a `code-ready` assertion at every existing stage, comparing its exit code with `adm-check.sh build`. All match.
- TASK-C9.2 Findings for checks 4 to 6, plain text and `--json` output.
  - AC: `tests/adm-tests.sh` code-ready cases 60 to 66: fresh template, Small ready, Medium missing BCD, contract unsigned, TODO in the Vision, story missing task AC, override active. Case 66a: no `scripts/crew.sh` in the project.
- TASK-C9.3 `skills/code-ready/SKILL.md` with `disable-model-invocation: true`. It runs `"${CLAUDE_PLUGIN_ROOT}"/scripts/code-ready.sh` and shows the report as it is printed, adding nothing of its own.
  - AC: `tests/adm-tests.sh` case 67 greps the skill for the script call and for the absence of any write tool. `claude plugin validate .` passes.

### STORY-C8 Kit method and docs

Story acceptance criteria
- AC1 Given the kit after this work order, then the crew decision is recorded, PRN-10 carries the crew clause, the backlog and migration flow produce issues the crew can read, and the README documents the commands, the labels, and the stop paths.

Tasks
- TASK-C8.1 (kit) Add `docs/decisions/0001-crew-mode-approvals.md` and `docs/decisions/0002-crew-lives-in-the-template.md` to adm-kit with the text in section 10.
  - AC: both files exist. README links them.
- TASK-C8.2 Add the crew clause to PRN-10 in the principles template: "Crew mode (`/crew-start`). The architect applying `crew:ready` on a story issue is the plan approval for that story. The architect merging its pull request is the commit approval. Crew engineers commit only to their story branch and never apply `crew:ready`."
  - AC: template and adm-project-template match. `diff` shows only the added clause.
- TASK-C8.3 Add the `Owns:` line to the backlog format in the Implementation and Migration Plan template, and the issue body fields from section 4.3. Read `skills/migration/SKILL.md` and extend it so that when `ticketing: github-issues`, it creates one issue per story with that body and the label `story`, never `crew:ready`.
  - AC: the example in `examples/medium-portfolio/backlog-excerpt.md` gains `Owns:` lines. A grep test confirms the migration skill never mentions applying `crew:ready`.
- TASK-C8.4 (template) README section for the crew: commands, labels and who applies each, eligibility rules, limits and resume, stop paths, and the residual risks in section 11. Add a step to the `build` job in `.github/workflows/ci.yml` that runs `tests/crew/crew-tests.sh`, so the required check covers it in every project.
  - AC: template CI green on the branch.
- TASK-C8.5 (kit) README section for the guards the crew relies on and for `/adm:code-ready`, linking the template's crew section.
  - AC: kit CI green on the branch.

### STORY-C11 Rollout to existing projects

Depends on adm-project-template PR #5 (`scripts/sync-template.sh`) being merged.

Story acceptance criteria
- AC1 Given a project made from the template before the crew existed, when the architect runs `scripts/sync-template.sh` on a branch, then every crew file, the gitignore entries, and the settings deny rules arrive, and the script reports no file it could not apply.
- AC2 Given that branch, when its pull request runs CI, then the crew tests pass in the project.

Tasks
- TASK-C11.1 (template) Add a crew test case that builds a fixture project from template commit `d5abc25`, runs `sync-template.sh` against the branch's template, and checks AC1.
  - AC: crew-tests case 80.
- TASK-C11.2 (template) README "Add the crew to an existing project" steps: sync on a branch, resolve conflicts, merge through a pull request, update the plugin, add `.claude/crew.conf`, then `/adm:code-ready`.
  - AC: the steps match case 80. The architect runs them on adm-console and adm-smoke-test after this work order, not as part of it.

## 8. Tests

Add `tests/crew/crew-tests.sh` to adm-project-template in the style of adm-kit's suites: throwaway folders, a pass and fail counter, exit 0 only when every case matches. It puts stub `claude` and `gh` scripts first on `PATH`.

The stub `claude` records its argv and environment, then acts on `FAKE_CLAUDE_MODE`: `done`, `blocked`, `crash`, `limit` (prints a limit message with a reset time and exits non zero), `hang` (sleeps and ignores SIGINT), or `hook` (runs the plugin's hooks against a sample tool call). Hook cases need the plugin, so template CI checks out `archelementsco/adm-kit` beside the project and points the tests at it. Without a plugin checkout, the hook cases skip and say so. The stub `gh` serves issues, timelines, and PRs from fixture JSON and records every write to a calls file the cases assert on. A local bare repository stands in for `origin`.

Number the cases as section 7 references them. In crew-tests: cases 1 to 4a preflight and dry run, 5 to 15 picker, 16 to 19 claiming, 20 to 28 reaping and limits in code, 30 to 34 stop, 35 to 39 limits and resume, 40 log, 50 live hook check behind `CREW_LIVE=1`, 68 crew skills, 70 to 79a stop reports, 80 rollout. In adm-kit's `tests/adm-tests.sh`: 60 to 67 code readiness. The stub `claude` writes a result with per model usage, and for `crash` and `hang` modes it writes a fixture transcript instead.

Implement the stories in this order: C0, C1, C9, C2, C3, C4, C5, C10, C6, C7, C8, C11. C9 comes early because `crew.sh start` depends on `code-ready.sh`, and it is useful on its own before the crew exists.

## 9. Verify before writing code

Record each answer in `work-orders/WO-001-findings.md` with the command and output.

1. `claude --version` on the laptop. The design needs v2.1.305 or later for the usage limit recheck variable, and v2.1.259 or later for `--permission-prompts`. Set the preflight minimum to the real requirement you find.
2. `claude --help` and the CLI reference show `--session-id`, `--resume`, `--json-schema`, `--permission-prompts`, and `--model` with `-p`. If `--session-id` is missing, capture the session ID from `--output-format stream-json` instead and update section 5.
3. A `-p` run started inside a `git worktree add` folder loads the project scope plugin and fires `adm-check.sh` with `CLAUDE_PROJECT_DIR` set to the worktree. Show the hook output.
4. A `-p` run with `--permission-prompts none` that calls AskUserQuestion is denied and continues, rather than hanging.
5. With `CLAUDE_CODE_RETRY_WATCHDOG=1`, read the current docs for how a session or weekly limit behaves in `-p` mode, and note any cap on the wait. Do not burn the plan limit to test it.
6. In Git Bash, a process started with `cmd //c start` survives the parent Claude Code session exiting, and `taskkill //T //F` on its Windows PID ends `claude` and its children.
7. `gh api repos/{owner}/{repo}/issues/{n}/timeline` returns `labeled` events with `actor.login` and `label.name` for a test issue.
8. For stop reports, run a small `-p` task with `--output-format json` that calls one subagent, then resume it once. Record the exact field names for per model usage, `total_cost_usd`, and `permission_denials`. Confirm whether subagent tokens are included in the result. Confirm the resumed result reports the conversation's cumulative totals. Find the session transcript `.jsonl` path on Windows, the shape of its `usage` blocks, and where subagent transcripts are stored. Update section 5A to the real names before STORY-C10.
9. How a project script finds the installed `adm` plugin's folder without `CLAUDE_PLUGIN_ROOT` (D17). Check `claude plugin list` and its JSON output for an install path, on the Windows laptop in Git Bash and from inside a `git worktree add` folder. Record the command `crew.sh` will use and what it prints when the plugin is missing or disabled.
10. Project skills in `.claude/skills/` load in a `-p` run started inside a worktree, and the `UserPromptExpansion` hook receives `command_name` for `/crew-build` in a form `adm-check.sh` reduces to `crew-build`. Show the hook input.

## 10. ADR text for the kit

```markdown
# 0001 Crew mode approvals

- status: proposed
- date: 2026-12-03
- deciders: architect

## Context
The kit's PRN-10 requires the architect to approve each story plan and each commit in the conversation.
Unattended crew engineers cannot ask. The architect wants stories built in parallel overnight and through
Claude plan limit resets.

## Options
1. Ready label plus PR merge stand in for the two approvals.
2. Crew drafts plans unattended, the architect approves each, then the crew builds.
3. Keep both approvals and park at each one.

## Decision
Option 1. The architect applying crew:ready, verified by login on the issue timeline, is the plan approval.
The architect merging the pull request is the commit approval. Engineers commit only to their story branch,
inside their story's Owns globs, and park the story instead of making any decision the architecture
does not already make.

## Consequences
The architect reviews more in the pull request and less in the conversation. Readiness must be real: the story,
its acceptance criteria, its Owns globs, and its dependencies must be right before crew:ready goes on.
A wrong Owns list can still produce conflicting PRs, caught at merge. Using the crew does not change a
project's tier, because the product does not run unattended. Only its delivery does.
```

```markdown
# 0002 Crew lives in the project template

- status: proposed
- date: 2026-12-03
- deciders: architect

## Context
The crew could ship in the adm plugin, where every project gets it on plugin update, or in
adm-project-template, where each project carries its own copy. The architect wants the crew to be part
of each project.

## Options
1. Whole crew in the plugin.
2. Crew in the template, safety guards in the plugin.
3. Crew and its guards in the template, as project hooks.

## Decision
Option 2. The supervisor scripts, allowlist, config example, crew skills, and crew tests live in the
template and are copied into each project. The guards that keep the crew safe stay in the plugin:
the command gate, the control file and Owns guard, the Bash guard, and the readiness check. Claude
cannot edit the crew files in a project. They change only through scripts/sync-template.sh.

## Consequences
Each project's CI tests its own copy of the crew. A crew fix reaches a project only when the architect
syncs it, so projects can run different crew versions. Guard fixes still reach every project on plugin
update. The crew depends on finding the installed plugin and refuses to start without it. Repos added
with /adm:init have no template history to sync from.
```

## 11. Residual risks to state in the README

1. The crew acts with the architect's own `gh` login, so GitHub can't tell the architect's label from one the crew applies. The protection is that no crew component has a label tool and a test enforces it. True separation needs a GitHub App or bot account for the crew.
2. `Owns:` stops edits through Edit and Write. A shell command can still write outside it. The reviewer and the PR diff are the backstop.
3. Three engineers plus their Opus reviewer subagents share one plan limit. Expect long waits between resets on large backlogs.
4. A weekly limit can pause the crew for days. That is by design under D12.
5. The kit's hooks are seatbelts, as the README already says. Branch protection on `main` is the real control, so `scripts/protect-main.sh` must have run in every project that uses the crew.
6. Each project carries its own copy of the crew. A crew fix reaches a project only when the architect runs `scripts/sync-template.sh` there, so two projects can run different crew versions. `.template-base` shows which template commit a project last synced to.
7. Repos added to the kit with `/adm:init` did not start from the template, so `sync-template.sh` has no starting commit for them. Copy the crew files from the template by hand, or pass `--base` with the template commit the repo matches most closely.

## 12. Definition of done

1. Every story's acceptance criteria met, with the check output shown.
2. adm-kit's `tests/guard-tests.sh` and `tests/adm-tests.sh`, and the template's `tests/crew/crew-tests.sh`, pass locally and in each repo's CI. `claude plugin validate .` passes in adm-kit.
3. Crew files exist only in `adm-project-template`. adm-kit changes are limited to the guards, `/adm:code-ready`, `templates/gitignore`, and the method docs. Any change to a file both repos carry, such as the principles template, is made in both. The adm-kit pull request merges before the template pull request.
4. The findings file from section 9 is committed, and the manual Windows checks are recorded in it.
5. Both READMEs and ADRs 0001 and 0002 are updated. No secrets in code or history.
