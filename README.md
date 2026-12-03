# Arch Elements ADM kit

A Claude Code plugin that runs software delivery through a tailored TOGAF 10 Architecture Development Method, from the Preliminary Phase to running infrastructure. The architect decides and approves. Claude drafts, builds, tests, and reviews, and every build decision traces back to an architecture artifact.

This repo is both the `adm` plugin and the `archelements` marketplace that serves it. Projects get the kit by starting from [adm-project-template](https://github.com/archelementsco/adm-project-template).

## Start a new project

1. On GitHub, open `archelementsco/adm-project-template` and choose **Use this template**. Make the new repo private for client work.
2. Clone it and open Claude Code in the folder. Accept the trust prompt. That registers the `archelements` marketplace for the project.
3. Install the plugin for this project, once:

   ```bash
   claude plugin install adm@archelements --scope project
   ```

4. Run `/adm:lean-start` for Small work, or `/adm:preliminary` for everything else.

For a repo that did not start from the template, install the plugin the same way, then run `/adm:init` to copy in the project files without overwriting anything.

## Get updates

Changes pushed here reach every project the next time you update:

```bash
claude plugin update adm@archelements
```

Or turn on auto update once per machine: run `/plugin`, open **Marketplaces**, select `archelements`, and turn auto update on. The plugin has no `version` field, so every commit to `main` counts as a new release.

## Size tiers

The Preliminary Phase sets the tier and the phases each project needs. Client work, anything that moves money or touches financial accounts, anything unattended, and anything with other people's data is always Large.

| Tier | Typical work | Code starts after |
| --- | --- | --- |
| Small | Script, utility, weekend build | README principles, vision, requirements checklist, and stack line approved |
| Medium | App or service, an integration, any public repo | Vision, light B, C, D, and the backlog approved, and a light Architecture Contract |
| Large | Client work, money, autonomy, other people's data | Full Phase A through F, an Architecture Contract, and money and autonomy NFRs where they apply |

## Commands

| ADM phase | Command | Review |
| --- | --- | --- |
| Preliminary | `/adm:preliminary`, or `/adm:lean-start` for Small | `/adm:gate P` |
| A Architecture Vision | `/adm:vision` | `/adm:gate A` |
| B, C, D | `/adm:define` | `/adm:gate BCD` |
| E Opportunities and Solutions | `/adm:opportunities` | `/adm:gate E` |
| F Migration Planning | `/adm:migration`, `/adm:estimate` | `/adm:gate F` |
| G Implementation Governance | `/adm:contract`, `/adm:build`, `/adm:infra`, `/adm:pipeline`, `/adm:compliance`, `/adm:release`, `/adm:handoff` | `/adm:gate G` |
| H Change Management | `/adm:change` | per change |
| Requirements Management | `/adm:requirements` | continuous |
| Reviews, any phase with code | `/adm:code-review staged` before every commit, `/adm:architecture-check since origin/main` before every push, both in full every few stories | read only reports |
| Setup and reporting | `/adm:init`, `/adm:status` | none |

## The review loop

Two review commands keep the code honest between phase reviews. Both are read only except for the report files they write.

| Command | Looks | Asks | Writes |
| --- | --- | --- | --- |
| `/adm:architecture-check [scope]` | Inward | Does the code still honor this project's principles and ADRs? Gives each one a verdict: Honored, Strained recorded, Strained unrecorded, Violated, or Not yet built. Proves from git history that no accepted ADR was edited | `governance-log/architecture-checks/<date>-architecture-check.md` |
| `/adm:code-review [staged | focus]` | Outward | Does the code meet current practice for its stack? Classes each finding as structural (the bug will return) or isolated | A report with stories, a CLAUDE.md guardrail per structural finding, and a self contained fix prompt for a fresh session |

Claude runs `/adm:code-review staged` before every commit and `/adm:architecture-check since origin/main` before every push. Each finding is fixed, or the architect chooses to ignore it and the reason goes in the pull request. Claude never ignores a finding on its own.

Every structural finding becomes two things: a rule in the project's CLAUDE.md "Code review guardrails" section, which guides every future session, and a story to enforce the rule with a lint rule, test, CI step, or hook, which guards every contributor (principle PRN-09 Enforced, not assumed). `/adm:gate` runs `scripts/check.sh` and the architecture check before any review that covers code.

## Feature documentation

Every feature gets one document in the project's `docs/features/`, explaining what it does and how the code achieves it: the flow through the components, the key files and functions, the data and permissions, the design choices and ADRs, failure handling, and how to verify it. `/adm:migration` assigns each story a feature (FEAT ID). `/adm:build` creates the doc with a feature's first story, extends it with each later story, and commits it with the code. `/adm:architecture-check` confirms every file the docs name still exists and the flow still matches. Small projects keep a short "How it works" note under each README requirement instead.

Subagents: `adm:architect`, `adm:reviewer`, `adm:security-reviewer`, `adm:iac-engineer`, `adm:test-engineer`.

## What enforces the process

| Control | What it does | Strength |
| --- | --- | --- |
| `scripts/adm-check.sh` | Blocks a phase command when the tailoring is not approved, the phase was skipped, an earlier review is not approved, or a required Architecture Contract is not signed | Mechanical |
| `scripts/guard-bash.sh` | Judges each part of a chained command. Blocks destroy, force push, push to main, and PR merge. Cloud and deploy commands run only for an environment in the project's `.claude/allow-apply`. Production never | Pattern matching |
| `scripts/secret-scan.sh` | Before any `git commit`, scans lines added in the staged diff for credential patterns and blocks the commit. Prints file names only, never the value. Blocks if the scanner itself fails | Pattern matching. Misses files that `git add` stages in the same command, so keep GitHub secret scanning on |
| `scripts/stop-check.sh` | When Claude ends a turn, runs the project's `scripts/check.sh` with the tier and sends Claude back to work if it fails. Template default is lint and strict typecheck on every tier, plus tests on Large | Only as good as `scripts/check.sh`, which Claude cannot edit |
| `scripts/protect-files.sh` | Blocks edits to secrets, state files, git internals, and the project's control files. Blocks any edit to an accepted ADR except marking it superseded | Mechanical for Edit and Write. Shell edits are caught afterwards by `/adm:architecture-check` |
| `adm:reviewer` subagent | Grades phase reviews, pull requests, and Compliance Assessments from the artifacts | Judgment |

These hooks run only in projects where the plugin is enabled. They are seatbelts. The real controls sit outside Claude: dev scoped credentials in the shell, branch protection on `main`, and production deploys only through a pipeline approval.

## Tests

```bash
tests/guard-tests.sh   # 121 cases for the safety hooks, secret scan, ADR protection, and Stop check
tests/adm-tests.sh     # 52 cases walking the phase check through a Small and a Medium project
```

CI runs both, plus `claude plugin validate`, on every push and pull request. On Windows Git Bash one guard case is skipped, because `chmod -x` has no effect there. Neither suite runs the commands inside a live Claude Code session.

## Layout

```
.claude-plugin/plugin.json        the adm plugin
.claude-plugin/marketplace.json   the archelements marketplace, serving this repo as the plugin
skills/                           21 commands
agents/                           5 subagents
hooks/hooks.json                  hook wiring
scripts/                          hook scripts and install-templates.sh
templates/                        project files copied by /adm:init and mirrored in adm-project-template
examples/medium-portfolio/        a filled in Medium project to read before your first run
tests/                            the two suites
```

When you change anything in `templates/`, copy the same change into `adm-project-template` so new projects match.

## Source discipline

TOGAF is a registered trademark of The Open Group. The kit uses TOGAF terms only as a descriptive reference and reproduces no text from the TOGAF Standard. Each project's glossary (`architecture-metamodel/glossary.md`) ships with the kit's own plain language definitions, and Claude adds terms in its own words as the project uses them.
