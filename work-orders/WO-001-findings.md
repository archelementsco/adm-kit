# WO-001 findings: section 9 verification spike

Run 2026-12-03 on the architect's Windows 11 laptop, Git Bash, Claude Code 2.1.335, against a temporary detached worktree of adm-console (plugin `adm@archelements` at project scope, version `d0a5be69b408`). Engineer style runs used `claude -p --model haiku` to keep plan usage small. The worktrees, temporary skill, and temporary hook were removed afterwards.

Verdict per item: **confirmed** matches the work order, **changed** needs an edit to the work order, **open** could not be settled without burning the plan limit.

| Item | Verdict | Summary |
| --- | --- | --- |
| 1 Version | confirmed | 2.1.335. Preflight minimum is 2.1.305 |
| 2 Flags | confirmed | Every flag the design uses exists |
| 3 Plugin and hooks in a worktree | confirmed | Plugin loads, `adm-check.sh` fires, state is read from the worktree |
| 4 AskUserQuestion with `--permission-prompts none` | changed | The tool is absent, not denied. The model then asks in plain text and carries on |
| 5 Usage limit in `-p` | open, partly confirmed | Variables and message text confirmed. Behaviour of a plan limit in `-p` is not documented |
| 6 Detached launch and kill on Windows | changed | Launch survives. `taskkill //T` misses MSYS children. Path conversion breaks the launch |
| 7 Issue timeline | confirmed | `labeled` events carry `actor.login` and `label.name` |
| 8 Result fields and tokens | changed | Use `modelUsage`, not `usage`. Resumed results are cumulative and include subagents |
| 9 Finding the plugin | confirmed | `claude plugin list --json` gives `installPath`, also from worktrees |
| 10 Project skills in a worktree | changed | Works, but only with Git Bash path conversion off for the prompt |

## 1. Claude Code version

```
$ claude --version
2.1.335 (Claude Code)
```

The highest requirement is 2.1.305 for `CLAUDE_CODE_RETRY_WATCHDOG_USAGE_LIMIT_RECHECK_MS` (errors.md). Set the preflight minimum to **2.1.305**.

## 2. Flags

`claude --help` lists `--session-id <uuid>`, `-r, --resume [value]`, `--json-schema <schema>`, `--permission-prompts <target>` (choices `host`, `none`), `--permission-mode` (choices include `dontAsk`), `--model`, `--output-format` (`json`, `stream-json`), and `--allowedTools`. `--bare` is documented as skipping hooks, which D14 already forbids. `--permission-prompts` needs 2.1.259 or later (headless.md). Confirmed.

## 3. Plugin and hooks inside a worktree

Worktree at `D:\repos\adm-console\.claude\worktrees\crew-TEST`, detached at `origin/main`.

```
$ claude -p "/adm:build STORY-X" --model haiku --output-format json
UserPromptExpansion operation blocked by hook:
["C:\Users\tegan\.claude\plugins\cache\archelements\adm\d0a5be69b408"/scripts/adm-check.sh]: ADM check blocked /adm:build: the tailoring selection is not approved yet. ...
This hook comes from the adm@archelements plugin.
```

A recording hook showed `"cwd":"D:\\repos\\adm-console\\.claude\\worktrees\\crew-TEST"`. The block matches the state on `origin/main` (no approved tailoring there), not the main checkout's branch, which shows `adm-check.sh` read the worktree's files through `CLAUDE_PROJECT_DIR`. Confirmed.

## 4. AskUserQuestion with `--permission-prompts none`

```
$ claude -p "Call the AskUserQuestion tool once ... then reply with the single word FINISHED." \
    --permission-mode dontAsk --permission-prompts none --allowedTools Read --output-format json
{"result":"AskUserQuestion isn't available in this session. ... I'm asking in plain text instead: do you want red or blue?\n\nFINISHED","is_error":false,"permission_denials":[]}
```

It did not hang (8 seconds). The tool is not offered at all, so nothing shows in `permission_denials`. The model then followed the project's CLAUDE.md rule one, item 8, "stop and ask in plain text", and kept going. **Changed:** an engineer that meets a question would print it into its result and could still return `done`. `/crew-build` must override rule one: never ask in any form, return `blocked` with the question as the reason.

## 5. Usage limits in `-p`

From code.claude.com docs (errors.md, env-vars.md, headless.md):

- `CLAUDE_CODE_RETRY_WATCHDOG=1` keeps retrying 429 and 529 past `CLAUDE_CODE_MAX_RETRIES`. Needs 2.1.186.
- `CLAUDE_CODE_RETRY_WATCHDOG_USAGE_LIMIT_RECHECK_MS` takes 60000 to 10800000. Unset means no rechecks. Needs 2.1.305. The design's 600000 is in range.
- `CLAUDE_CODE_RETRY_WATCHDOG_MAX_USAGE_LIMIT_WAIT_MS` caps a wait on a session or weekly limit. Unset means no cap. When a reset is further away than a set cap, the request fails at once. D12 needs this **left unset**.
- Limit text: `You've hit your session limit · resets 3:45pm` and `You've hit your weekly limit · resets Mon 12:00am`. The docs do not say the time is local.

**Open:** the docs do not describe what a plan limit does to a `-p` run with the watchdog on, and testing it would burn the plan limit. The supervisor backstop in section 5 (parse the reset time, else retry every 15 minutes) covers both outcomes. Treat the reset time as local and record the first real limit event in the crew log to confirm it.

## 6. Detached launch and kill on Windows

A real `claude -p` session ran a launcher with the Bash tool, then exited.

```
cmd //c start "ADM crew spike" //min "C:\Program Files\Git\usr\bin\bash.exe" '<sup.sh>'
```

After the session exited, the supervisor stand-in (`bash.exe`) and its child were still running. **Launch confirmed.**

Two problems:

1. **Path conversion.** With `MSYS_NO_PATHCONV=1` inherited (see item 10), `cmd //c` reached cmd unconverted. cmd opened an interactive prompt, printed its banner, and exited without starting anything. Set `MSYS_NO_PATHCONV=1` only on the `claude` command line, never export it, and `unset` it in any script that calls `cmd`, `taskkill`, or other Windows tools with `//` switches.
2. **Kill.** `taskkill //T //F //PID <supervisor winpid>` ended the supervisor and every native child (a `powershell.exe` child died, reached through its MSYS stub). An MSYS child (`/usr/bin/sleep`) survived, because MSYS exec starts it as a new Windows process outside the tree. `kill -TERM -- -<pgid>` from Git Bash ended it. Also, `/proc/$!/winpid` returns the MSYS stub's PID, not the real program's. `ps -W` shows the real one. `taskkill //T` on the stub still reaches the real native process.

**Changed:** TASK-C5.1 stop path on MSYS: start each engineer in its own process group (`set -m`), save its MSYS PID, PGID, and stub Windows PID, then send SIGINT, wait 10 seconds, `kill -KILL -- -<pgid>`, and `taskkill //T //F //PID <stub winpid>`. Test both a native and an MSYS child.

## 7. Issue timeline

```
$ gh api "repos/cli/cli/issues/15218/timeline?per_page=100" -q '[.[] | select(.event=="labeled") | {actor: .actor.login, label: .label.name, created_at}]'
{"actor":"cli-triage[bot]","label":"agentic-workflows",...}, {"actor":"github-actions[bot]","label":"needs-triage",...}
```

Confirmed on a public repo, read only. The picker should page through the timeline (`--paginate`), since rule 2 needs the most recent `crew:ready` event.

## 8. Result fields, tokens, and transcripts

One run that launched a general purpose subagent, then one `--resume` of the same session.

Result keys include `result`, `session_id`, `is_error`, `subtype`, `num_turns`, `total_cost_usd`, `usage`, `modelUsage`, `permission_denials`, and `subagent_stats`.

| Field | Run 1 | Resumed run |
| --- | --- | --- |
| `total_cost_usd` | 0.01045992 | 0.01103324 |
| `modelUsage["claude-haiku-5-5"].outputTokens` | 181 | 188 |
| `modelUsage[...].cacheReadInputTokens` | 126207 | 176269 |
| `usage.output_tokens` | 5 | 7 |
| `subagent_stats.spawned` | 1 | 0 |

- `modelUsage` is keyed by model and holds `inputTokens`, `outputTokens`, `cacheReadInputTokens`, `cacheCreationInputTokens`, and `costUSD`. **Use it.** `usage` covers only the last API call.
- The resumed result is cumulative for the whole session: 176269 minus 126207 is exactly the resumed call's 50062 cache reads. The subtraction in section 5A is right.
- Subagent tokens are included: the main transcript's output tokens sum to 155, the subagent's to 5, and `modelUsage` reports 181.
- `subagent_stats` gives spawned, completed, failed, and `by_type` counts. Worth adding to the report.
- Transcript: `C:\Users\tegan\.claude\projects\D--repos-adm-console--claude-worktrees-crew-TEST\<session>.jsonl`. The folder name is the run's working directory with `:`, `\`, and `.` turned into `-`. Assistant lines carry `message.model` and `message.usage` (`input_tokens`, `output_tokens`, `cache_read_input_tokens`, `cache_creation_input_tokens`). Subagent transcripts are in `<session>\subagents\agent-<id>.jsonl` with a `.meta.json` beside each.

**Changed:** section 5A field names become `modelUsage` and `total_cost_usd`, and the transcript fallback reads the session file plus every file in its `subagents` folder.

## 9. Finding the plugin from a project script

```
$ claude plugin list --json
{ "id": "adm@archelements", "version": "d0a5be69b408", "scope": "project", "enabled": true,
  "installPath": "C:\\Users\\tegan\\.claude\\plugins\\cache\\archelements\\adm\\d0a5be69b408",
  "projectPath": "d:\\repos\\adm-console", "projectEnabled": true }
```

The same record came back from a worktree outside the repo and from one under `.claude/worktrees/`. **Confirmed:** `crew.sh` selects `id == "adm@archelements"` with `enabled` and `projectEnabled` true, takes `installPath`, converts it with `cygpath -u`, and checks that `scripts/code-ready.sh` exists there. Anything else refuses under D17.

Side finding: adm-console runs plugin version `d0a5be69b408`, from before adm-kit #5. It needs `claude plugin update adm@archelements`. The preflight should report the plugin version.

## 10. Project skills inside a worktree

A placeholder `.claude/skills/crew-build/SKILL.md` and a recording `UserPromptExpansion` hook in the worktree.

First run, plain Git Bash:

```
$ claude -p "/crew-build STORY-X #1" ...
"... Your input began with `C:/Program Files/Git/`..."
```

Git Bash rewrote the leading `/crew-build` into a Windows path, so the skill never expanded and no hook fired. `/adm:build` survived only because the colon stops the rewrite.

Second run:

```
$ MSYS_NO_PATHCONV=1 claude -p "/crew-build STORY-X #1" ...
SPIKE-OK
hook input: {"command_name":"crew-build","command_args":"STORY-X #1","cwd":"D:\\repos\\adm-console\\.claude\\worktrees\\crew-TEST"}
```

**Confirmed with a change:** the project skill loads in a worktree and the hook gets `crew-build` with no prefix and no slash, which `adm-check.sh` already handles. Every engineer launch and resume in section 5 needs `MSYS_NO_PATHCONV=1` on the `claude` command only (item 6).

Also seen: `claude -p` waits 3 seconds for stdin and warns when none comes. Launch engineers with `< /dev/null`.

## Proposed edits to the work order

For approval before STORY-C1, per TASK-C0.1.

1. Section 5 launch: prefix `MSYS_NO_PATHCONV=1` on the `claude` command only, and add `< /dev/null`. Same for the resume.
2. Section 5: leave `CLAUDE_CODE_RETRY_WATCHDOG_MAX_USAGE_LIMIT_WAIT_MS` unset (D12), and have the supervisor unset it for engineers if the architect's shell sets it.
3. Section 5A and TASK-C10.3: token facts from `modelUsage` per model and `total_cost_usd`. Transcript fallback reads `<session>.jsonl` plus `<session>/subagents/*.jsonl`. Add `subagent_stats` counts to the report.
4. TASK-C3.1: preflight minimum Claude Code 2.1.305, and report the plugin version found.
5. TASK-C5.1: stop path on MSYS per item 6, with a native and an MSYS stub child in the tests.
6. STORY-C6 crew rule 3: never ask, in a tool or in plain text. Any question becomes `blocked` with the question as the reason. This overrides CLAUDE.md rule one for crew runs.
7. Section 4.5 rule 2: page through the timeline with `--paginate`.
8. D17: settled as `claude plugin list --json`, per item 9.
