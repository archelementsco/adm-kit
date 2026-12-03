#!/usr/bin/env bash
# PreToolUse hook for Bash. Exit 2 blocks the call and sends stderr back to Claude.
#
# What it does
#   1. Splits the command on && || ; | and newlines and judges every part on its own.
#   2. Never allows: destroy, force push, push to main or master, PR merge, recursive delete of root or home.
#   3. Treats cloud and deploy commands that change state as "mutating". A mutating command runs only when
#      its target environment is listed in .claude/allow-apply. The environment comes from the directory
#      (-chdir=, a cd earlier in the command, or the shell's working directory) when that names envs/<name>.
#      Otherwise it comes from environment words in the command itself. Production is never allowed.
#   4. Stops Bash from changing the kit's own control files, including scripts/check.sh. Running check.sh is allowed.
#
# This is a seatbelt. Scripts, SDK calls, and tools it has never heard of get past it.
# The real controls are dev only credentials in this shell and branch protection on the remote.

INPUT=$(cat)
if command -v jq >/dev/null 2>&1; then
  CMD=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // empty')
  HOOK_CWD=$(printf '%s' "$INPUT" | jq -r '.cwd // empty')
else
  CMD=$(printf '%s' "$INPUT" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))')
  HOOK_CWD=$(printf '%s' "$INPUT" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("cwd",""))')
fi
[ -z "$CMD" ] && exit 0

ROOT="${CLAUDE_PROJECT_DIR:-.}"
ALLOW_FILE="$ROOT/.claude/allow-apply"
S='[[:space:]]'

block() { echo "Blocked by delivery kit guard: $1" >&2; echo "Command part: $SEG" >&2; exit 2; }
has()   { printf '%s' "$1" | grep -Eq -- "$2"; }
hasi()  { printf '%s' "$1" | grep -Eiq -- "$2"; }

ALLOWED=""
if [ -f "$ALLOW_FILE" ]; then
  while IFS= read -r line; do
    line="${line%%#*}"; line="$(printf '%s' "$line" | tr -d '[:space:]' | tr '[:upper:]' '[:lower:]')"
    [ -n "$line" ] && ALLOWED="$ALLOWED $line"
  done < "$ALLOW_FILE"
fi
PROD_WORDS="prod prd production live"
ENV_WORDS="dev development test tst qa uat stage staging stg sandbox sbx preprod nonprod $ALLOWED"

in_list() { for w in $2; do [ "$w" = "$1" ] && return 0; done; return 1; }
words()   { printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '\n'; }
env_from_path() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed -n 's#.*envs\{0,1\}/\([a-z0-9_-]*\).*#\1#p' | head -1; }

is_mutating() {
  local s="$1"
  has "$s" "(^|$S)(terraform|tofu)($S|$)" && has "$s" "$S(apply|import|taint|untaint)($S|$)|${S}state$S+(rm|mv|push)|${S}workspace$S+(select|new|delete)" && return 0
  has "$s" "(^|$S)pulumi($S.*)?$S(up|refresh|import|cancel)($S|$)" && return 0
  has "$s" "(^|$S)(npx$S+)?cdk$S+(deploy|bootstrap|import)" && return 0
  has "$s" "(^|$S)sam$S+(deploy|sync|delete)" && return 0
  has "$s" "(^|$S)az$S" && has "$s" "$S(create|update|delete|deploy|set|start|stop|restart|import|publish|purge|up|config-zip|add|remove|assign|swap|scale|restore|failover|rotate|regenerate)($S|$)" && ! has "$s" "${S}what-if($S|$)" && return 0
  has "$s" "(^|$S)aws$S" && has "$s" "$S(create|update|delete|put|deploy|run|start|stop|terminate|remove|modify|attach|detach|publish|invoke|register|deregister|rb|rm|mb|mv|sync|cp|restore|reboot|tag|untag|associate|disassociate|enable|disable|set|add|send|execute|import|rotate)(-[a-z0-9-]+)?($S|$)" && return 0
  has "$s" "(^|$S)gcloud$S" && has "$s" "$S(create|update|delete|deploy|set|add|remove|start|stop|restart|import|patch|resize|rollback|submit|add-iam-policy-binding|set-iam-policy)($S|$)" && return 0
  has "$s" "(^|$S)kubectl($S.*)?$S(apply|delete|create|patch|replace|scale|rollout|set|edit|annotate|label|drain|cordon|uncordon|taint|exec|cp)($S|$)" && return 0
  has "$s" "(^|$S)helm$S+(install|upgrade|uninstall|delete|rollback)" && return 0
  has "$s" "(^|$S)func$S+azure$S+functionapp$S+publish" && return 0
  has "$s" "(^|$S)(npx$S+)?(vercel|netlify)($S+(deploy|--prod|promote|rollback|rm|remove|env)|$S*$)" && return 0
  has "$s" "(^|$S)(npx$S+)?supabase$S+(db$S+(push|reset)|functions$S+(deploy|delete)|secrets$S+(set|unset)|migration$S+(up|repair))" && return 0
  has "$s" "(^|$S)(npx$S+)?(serverless|sls)$S+(deploy|remove)" && return 0
  has "$s" "(^|$S)(npm|pnpm|yarn|bun)$S+(run$S+)?[a-z:_-]*(deploy|release|provision|publish|migrate)[a-z0-9:_-]*" && return 0
  has "$s" "(^|$S)make$S+[a-z:_-]*(deploy|release|provision|apply|destroy)" && return 0
  has "$s" "(^|$S|/)[a-zA-Z0-9_.-]*(deploy|provision|release|cutover|migrate)[a-zA-Z0-9_.-]*\.(sh|ps1|py|js|ts)($S|$)" && return 0
  has "$s" "(^|$S)docker$S+push|(^|$S)gh$S+(workflow$S+run|release$S+create|secret$S+set|variable$S+set)" && return 0
  return 1
}

CTX="$HOOK_CWD"
SEGS="$(printf '%s\n' "$CMD" | awk '{gsub(/&&|\|\||;|\|/,"\n"); print}')"
while IFS= read -r SEG || [ -n "$SEG" ]; do
  SEG="$(printf '%s' "$SEG" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
  [ -z "$SEG" ] && continue

  # A cd changes where the following parts run.
  if has "$SEG" "^cd$S+"; then
    D="$(printf '%s' "$SEG" | sed -E "s/^cd[[:space:]]+//; s/^[\"']//; s/[\"']\$//")"
    case "$D" in /*) CTX="$D" ;; *) CTX="$CTX/$D" ;; esac
    continue
  fi

  # 1. Never allowed.
  has "$SEG" "(^|$S)(terraform|tofu)($S.*)?(${S}destroy($S|$)|-destroy)|(^|$S)(npx$S+)?cdk$S+destroy|(^|$S)pulumi$S+destroy" \
    && block "destroy is never run by Claude. Run it yourself if you mean it."
  has "$SEG" "(^|$S)rm$S+-[a-zA-Z]*[rR][a-zA-Z]*$S+(-[a-zA-Z]+$S+)*(/|~|\\\$HOME|/\*|~/\*)($S|$)" \
    && block "recursive delete of root or home."
  if has "$SEG" "(^|$S)git$S+(-[a-zA-Z]$S+[^[:space:]]+$S+)*push($S|$)"; then
    has "$SEG" "$S(--force|--force-with-lease[^[:space:]]*|-f|--mirror|--delete|-d)($S|$)|$S\+[^[:space:]]+|$S:[^[:space:]]+" \
      && block "force push, mirror, and remote branch delete are never run by Claude."
    has "$SEG" "($S|:|/)(main|master)($S|$)" \
      && block "pushing to main or master. Push the story branch and open a pull request."
    ARGS="$(printf '%s' "$SEG" | sed -E "s/.*push//" | tr ' ' '\n' | grep -Ev '^-|^$' | wc -l | tr -d ' ')"
    if [ "$ARGS" -lt 2 ]; then
      BR="$(git -C "${CTX:-$ROOT}" symbolic-ref --short HEAD 2>/dev/null || git -C "$ROOT" symbolic-ref --short HEAD 2>/dev/null)"
      case "$BR" in main|master|"") block "git push without a branch name while on '${BR:-unknown}'. Name the story branch." ;; esac
    fi
  fi
  has "$SEG" "(^|$S)gh$S+pr$S+merge" \
    && block "merging a pull request is the architect's approval. Ask the architect to merge."

  # 2. The kit's own controls, including the crew files (WO-001 D15). Reading is fine, and running
  #    scripts/check.sh, scripts/crew.sh, and the crew tests is fine. Anything else is blocked.
  if has "$SEG" "^(bash$S+|sh$S+)?(\./)?(scripts/check\.sh|scripts/crew\.sh|tests/crew/crew-tests\.sh)($S|$)" && ! has "$SEG" ">"; then continue; fi
  if has "$SEG" "\.claude/(allow-apply|hooks|settings)|scripts/check\.sh|\.claude/crew(\.conf|/)|\.claude/skills/crew-|scripts/crew(\.sh|-[A-Za-z0-9_-]+\.(sh|txt))|tests/crew/"; then
    FIRST="$(printf '%s' "$SEG" | awk '{print $1}')"
    case "$FIRST" in
      cat|grep|ls|head|tail|wc|less|file|stat|diff) has "$SEG" ">" && block "writing to the kit's control files." ;;
      *) block "changing or running the kit's control files (.claude/allow-apply, hooks, settings, scripts/check.sh, and the crew files). The architect edits these." ;;
    esac
  fi

  # 3. Mutating cloud and deploy commands.
  if is_mutating "$SEG"; then
    CHDIR="$(printf '%s' "$SEG" | sed -n "s/.*-chdir=\([^[:space:]]*\).*/\1/p")"
    WHERE="${CHDIR:-$CTX}"
    for w in $(words "$SEG $WHERE"); do
      in_list "$w" "$PROD_WORDS" && block "this targets production ('$w'). Production changes go through the pipeline with approval, or through the architect's own terminal."
    done
    DIR_ENV="$(env_from_path "$WHERE")"
    if [ -n "$DIR_ENV" ]; then
      in_list "$DIR_ENV" "$ALLOWED" || block "the working directory targets environment '$DIR_ENV', which is not in .claude/allow-apply. Hand the plan to the architect."
    else
      FOUND=""
      for w in $(words "$SEG"); do in_list "$w" "$ENV_WORDS" && FOUND="$FOUND $w"; done
      [ -z "$FOUND" ] && block "this changes cloud or deployed state and names no environment. Name an environment from .claude/allow-apply, or hand it to the architect."
      for w in $FOUND; do
        in_list "$w" "$ALLOWED" || block "this targets environment '$w', which is not in .claude/allow-apply. Hand it to the architect."
      done
    fi
  fi
done <<EOF
$SEGS
EOF

exit 0
