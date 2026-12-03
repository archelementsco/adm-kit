---
name: code-ready
description: Read only readiness report. Says whether /adm:build may run now and whether the crew can start, lists every blocker with the command that clears it, and changes nothing.
argument-hint: "[--json]"
disable-model-invocation: true
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/code-ready.sh"), Bash("${CLAUDE_PLUGIN_ROOT}/scripts/code-ready.sh" --json)
---

# Code readiness

1. Run `"${CLAUDE_PLUGIN_ROOT}/scripts/code-ready.sh" $ARGUMENTS` once.
2. Show the architect its output exactly as printed. Add nothing of your own: no summary, no advice, no reordering. The report already names the next command.
3. Change nothing. Do not edit a file, run another command, or start the next command the report names.
