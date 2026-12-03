---
name: init
description: Add the Arch Elements ADM kit files to an existing repo that did not start from the adm-project-template. Copies the Architecture Repository, CLAUDE.md, and the allow list without overwriting anything.
disable-model-invocation: true
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/install-templates.sh")
---

# Add the kit to this repo

1. Run `"${CLAUDE_PLUGIN_ROOT}/scripts/install-templates.sh"` and show the architect which files were added and which were kept.
2. If CLAUDE.md already existed, offer to merge the kit's rules into it. Ask with AskUserQuestion before changing it.
3. Recommend these entries for the project's `.claude/settings.json`, which a plugin cannot set: deny rules `Read(./.env)`, `Read(./.env.*)`, `Read(./**/*.tfstate)`, `Edit(./.claude/allow-apply)`, `Edit(./.claude/settings.json)`, `Edit(./scripts/check.sh)`, and the marketplace and plugin entries from the adm-project-template's settings file so the plugin stays enabled for this repo.
4. Do not commit. Tell the architect to review and commit.
5. Next step: `/adm:preliminary`, or `/adm:lean-start` for Small work.
