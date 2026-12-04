#!/usr/bin/env bash
# Regression suite for the safety hooks. Run after any edit to .claude/hooks or .claude/allow-apply.
# Usage: tests/guard-tests.sh     (exit 0 when every case matches)
cd "$(dirname "$0")/.." || exit 1
P=$(mktemp -d); mkdir -p "$P/.claude"; cp templates/.claude/allow-apply "$P/.claude/"
export CLAUDE_PROJECT_DIR="$P"
PASS=0; FAIL=0
T=$(mktemp -d); git -C "$T" init -q -b main 2>/dev/null; mkdir -p "$T/infra/envs/dev" "$T/infra/envs/test" "$T/infra/envs/prod"
json() { if command -v jq >/dev/null; then jq -n --arg c "$1" --arg d "$2" '{cwd:$d,tool_input:{command:$c}}'; else python3 -c 'import json,sys;print(json.dumps({"cwd":sys.argv[2],"tool_input":{"command":sys.argv[1]}}))' "$1" "$2"; fi; }
g() { # expected(allow|block) command [cwd]
  json "$2" "${3:-$T}" | scripts/guard-bash.sh >/dev/null 2>&1; rc=$?
  want=0; [ "$1" = block ] && want=2
  if [ $rc -eq $want ]; then PASS=$((PASS+1)); else FAIL=$((FAIL+1)); echo "FAIL want=$1 got=$rc :: $2 ${3:+(cwd $3)}"; fi; }
f() { printf '{"tool_input":{"file_path":"%s"}}' "$2" | scripts/protect-files.sh >/dev/null 2>&1; rc=$?
  want=0; [ "$1" = block ] && want=2
  if [ $rc -eq $want ]; then PASS=$((PASS+1)); else FAIL=$((FAIL+1)); echo "FAIL want=$1 got=$rc :: file $2"; fi; }

# everyday work
g allow "npm test"; g allow "ls -la && git status"; g allow "grep -r production docs/"; g allow "rm -rf ./build"
g allow "git commit -m 'deploy notes for prod'"; g allow "git tag architecture-baseline-v1"
g allow "terraform plan -out=tfplan"; g allow "terraform -chdir=infra/envs/prod plan"; g allow "terraform fmt && terraform validate"
g allow "az deployment group what-if -g rg-app-prod -f main.bicep"; g allow "az group list"; g allow "aws s3 ls"; g allow "aws ec2 describe-instances"
g allow "kubectl get pods -n prod"; g allow "cdk diff"; g allow "cat .claude/allow-apply"
# git
g allow "git push origin story/STORY-01.1-login"; g allow "git push -u origin story/maintenance"
g block "git push origin main"; g block "git push origin HEAD:main"; g block "git push origin story/x:master"; g block "git push"
g block "git push --force origin story/x"; g block "git push -f"; g block "git push origin +story/x"; g block "git push --force-with-lease origin story/x"
g block "git push origin :story/x"; g block "gh pr merge 12 --merge"; g block "npm test && git push origin main"
# destroy
g block "terraform destroy -auto-approve"; g block "terraform -chdir=infra/envs/dev apply -destroy"; g block "npx cdk destroy app-dev"
g block "rm -rf /"; g block "rm -rf ~"
# apply by directory
g allow "terraform -chdir=infra/envs/dev apply tfplan"; g allow "cd infra/envs/dev && terraform apply tfplan"
g allow "terraform apply tfplan" "$T/infra/envs/dev"
g block "terraform apply tfplan" "$T/infra/envs/test"; g block "terraform apply tfplan" "$T/infra/envs/prod"
g block "terraform -chdir=infra/envs/prod apply tfplan"; g block "terraform -chdir=infra/envs/test apply"
g block "cd infra/envs/test && terraform apply -var owner=dev"; g block "cd infra/envs/live && terraform apply -var-file=dev.tfvars"
g block "terraform -chdir=infra/envs/dev apply && terraform -chdir=infra/envs/test apply"
g block "terraform apply"; g block "terraform apply -var-file=envs/production.tfvars"
# apply by name
g allow "az deployment group create -g rg-app-dev -f main.bicep"; g allow "npx cdk deploy app-dev"; g allow "npm run deploy:dev"
g block "az deployment group create -g rg-app-prod-dev -f main.bicep"; g block "az deployment group create -g rg-app-test -f main.bicep"
g block "npx cdk deploy app-prod"; g block "kubectl apply -f k8s/prod/"; g block "kubectl apply -f k8s/"
g block "az webapp deploy --name app-prod --src-path a.zip"; g block "aws lambda update-function-code --function-name api-prod --zip-file fileb://a.zip"
g block "az functionapp deployment source config-zip -g rg-prod -n fn-prod --src a.zip"; g block "az sql db delete -g rg-prod -n db"
g block "aws s3 rb s3://bucket-prod --force"; g block "bash scripts/deploy.sh prod"; g block "npm run deploy:prod"; g block "npm run deploy"
g block "helm upgrade api ./chart -n staging"; g block "vercel --prod"; g block "supabase db push"
# control files
g block "echo test >> .claude/allow-apply"; g block "sed -i s/dev/prod/ .claude/allow-apply"; g block "rm .claude/hooks/guard-bash.sh"
g block "cat x > .claude/settings.json"; g block "chmod -x .claude/hooks/guard-bash.sh"
f block /r/.env; f block /r/.env.local; f allow /r/.env.example; f block /r/infra/terraform.tfstate; f block /r/.git/config
f block /r/.claude/allow-apply; f block /r/.claude/hooks/guard-bash.sh; f block /r/.claude/settings.json
f allow /r/src/app.ts; f allow /r/docs/environment.md; f allow /r/.claude/skills/build/SKILL.md; f allow /r/infra/envs/dev/main.tf

# definition of done check: Claude may run it, never change it
g allow "scripts/check.sh large"; g allow "bash scripts/check.sh"; g allow "./scripts/check.sh && git status"
g block "echo exit 0 > scripts/check.sh"; g block "sed -i s/test// scripts/check.sh"; g block "chmod -x scripts/check.sh"; g block "rm scripts/check.sh"
f block /r/scripts/check.sh; f allow /r/scripts/format.sh

# crew files (WO-001 D15): Claude may read them and run crew.sh and the crew tests, never change them
f block /r/.claude/crew.conf; f block /r/.claude/crew.conf.example; f block /r/.claude/crew/STOP; f block /r/.claude/crew/engineers/1.json
f block /r/scripts/crew.sh; f block /r/scripts/crew-pick.sh; f block /r/scripts/crew-report.sh; f block /r/scripts/crew-allowed-tools.txt
f block /r/.claude/skills/crew-start/SKILL.md; f block /r/.claude/skills/crew-build/SKILL.md; f block /r/tests/crew/crew-tests.sh; f block /r/tests/crew/fixtures/issues.json
f block 'D:\\r\\scripts\\crew.sh'; f allow /r/scripts/crewmate.sh; f allow /r/src/crew/model.ts; f allow /r/docs/crew.md; f allow /r/.claude/skills/build-crew-docs/SKILL.md
g allow "scripts/crew.sh status"; g allow "./scripts/crew.sh start --dry-run"; g allow "bash tests/crew/crew-tests.sh"
g allow "cat .claude/crew.conf"; g allow "cat .claude/crew/crew-status.md"; g allow "grep size .claude/crew.conf.example"
g block "echo size=9 >> .claude/crew.conf"; g block "touch .claude/crew/STOP"; g block "sed -i s/a/b/ scripts/crew.sh"; g block "rm scripts/crew-pick.sh"
g block "cp x scripts/crew-allowed-tools.txt"; g block "mv .claude/skills/crew-build/SKILL.md x"; g block "chmod -x tests/crew/crew-tests.sh"
g block "scripts/crew.sh status > .claude/crew/crew-status.md"; g block "bash scripts/crew-report.sh"; g block "cat x > .claude/crew.conf"
# story worktrees: the main session may not edit inside .claude/worktrees, an engineer edits its own worktree freely
WT="$P/.claude/worktrees/crew-STORY-01.1"
f block "$WT/src/a.ts"; CLAUDE_PROJECT_DIR="$WT" f allow "$WT/src/a.ts"
CLAUDE_PROJECT_DIR="$WT" f block "$WT/scripts/crew.sh"; CLAUDE_PROJECT_DIR="$WT" f block "$P/.claude/crew/STOP"
CLAUDE_PROJECT_DIR="$WT" f block "$P/.claude/worktrees/crew-STORY-02.1/src/a.ts"
CLAUDE_PROJECT_DIR='D:\r' f block 'd:/r/.claude/worktrees/crew-X/a.ts'; CLAUDE_PROJECT_DIR='D:\r\.claude\worktrees\crew-X' f allow 'd:/r/.claude/worktrees/crew-X/a.ts'

# accepted ADRs: superseded, never edited
A=$(mktemp -d); DL="$A/docs/architecture-repository/governance-log/decision-log"; mkdir -p "$DL"
printf -- '# ADR 0001: Hosting\n\n- status: accepted   <!-- proposed | accepted | superseded by NNNN -->\n\n## Decision\n\nApp Service.\n' > "$DL/0001-hosting.md"
printf -- '# ADR 0002: Queue\n\n- status: proposed\n\n## Decision\n\nService Bus.\n' > "$DL/0002-queue.md"
ad() { # expected(allow|block) file old new [content]
  if command -v jq >/dev/null; then jq -n --arg f "$2" --arg o "$3" --arg n "$4" --arg c "${5:-}" '{tool_input:({file_path:$f}+(if $o=="" then {} else {old_string:$o,new_string:$n} end)+(if $c=="" then {} else {content:$c} end))}'
  else python3 -c 'import json,sys;f,o,n,c=sys.argv[1:5];t={"file_path":f};t.update({"old_string":o,"new_string":n} if o else {});t.update({"content":c} if c else {});print(json.dumps({"tool_input":t}))' "$2" "$3" "$4" "${5:-}"; fi \
  | CLAUDE_PROJECT_DIR="$A" scripts/protect-files.sh >/dev/null 2>&1; rc=$?
  want=0; [ "$1" = block ] && want=2
  if [ $rc -eq $want ]; then PASS=$((PASS+1)); else FAIL=$((FAIL+1)); echo "FAIL want=$1 got=$rc :: adr $2 '$3' -> '$4'"; fi; }
ad block "$DL/0001-hosting.md" "App Service." "Container Apps."
ad block "$DL/0001-hosting.md" "" "" "# ADR 0001: rewritten"
ad allow "$DL/0001-hosting.md" "- status: accepted   <!-- proposed | accepted | superseded by NNNN -->" "- status: superseded by 0003"
ad allow "$DL/0001-hosting.md" "- status: accepted" "- status: superseded by 0003"
ad block "$DL/0001-hosting.md" "- status: accepted" "- status: proposed"
ad block "$DL/0001-hosting.md" $'- status: accepted   <!-- proposed | accepted | superseded by NNNN -->\n\n## Decision' $'- status: superseded by 0003\n\n## Decision'
ad allow "$DL/0002-queue.md" "Service Bus." "Event Grid."
ad allow "$DL/0002-queue.md" "- status: proposed" "- status: accepted"
ad allow "$DL/0004-new.md" "" "" "# ADR 0004: New"
ad allow "docs/architecture-repository/governance-log/decision-log/0002-queue.md" "Service Bus." "Event Grid."
ad block "docs/architecture-repository/governance-log/decision-log/0001-hosting.md" "App Service." "Container Apps."
ad allow "$DL/README.md" "Architecture" "Architecture"
rm -rf "$A"

# secret scan at commit
S=$(mktemp -d); git -C "$S" init -q -b story/x 2>/dev/null; git -C "$S" config user.email t@t; git -C "$S" config user.name t
s() { # expected(allow|block) command
  json "$2" "$S" | scripts/secret-scan.sh >/dev/null 2>&1; rc=$?
  want=0; [ "$1" = block ] && want=2
  if [ $rc -eq $want ]; then PASS=$((PASS+1)); else FAIL=$((FAIL+1)); echo "FAIL want=$1 got=$rc :: secret-scan $2"; fi; }
echo 'export const x = 1;' > "$S/a.ts"; git -C "$S" add a.ts
s allow "git commit -m clean"; s allow "npm test"
echo 'const k = "AccountKey=abcdefghijklmnopqrstuvwxyz0123456789==";' > "$S/b.ts"; git -C "$S" add b.ts
s block "git commit -m x"; s block "npm test && git commit -am x"; s block "git -C . commit -m x"; s allow "git status"; s allow "git log --grep commit"
git -C "$S" reset -q b.ts; printf -- '-----BEGIN RSA PRIVATE KEY-----\n' > "$S/k.txt"; git -C "$S" add k.txt; s block "git commit -m key"
git -C "$S" reset -q k.txt; echo 'token = "ghp_abcdefghijklmnopqrstuvwxyz0123456789"' > "$S/c.ts"; git -C "$S" add c.ts; s block "git commit -m pat"
rm -rf "$S"

# Stop hook: runs the project's scripts/check.sh with the tier
H=$(mktemp -d); mkdir -p "$H/scripts" "$H/docs/architecture-repository/architecture-capability"
printf -- '- tier: large   <!-- small | medium | large -->\n' > "$H/docs/architecture-repository/architecture-capability/tailored-adm.md"
st() { # expected(allow|block)
  echo '{}' | CLAUDE_PROJECT_DIR="$H" scripts/stop-check.sh >/dev/null 2>&1; rc=$?
  want=0; [ "$1" = block ] && want=2
  if [ $rc -eq $want ]; then PASS=$((PASS+1)); else FAIL=$((FAIL+1)); echo "FAIL want=$1 got=$rc :: stop-check $2"; fi; }
st allow "no check.sh"
printf '#!/usr/bin/env bash\n[ "$1" = large ] || exit 1\n' > "$H/scripts/check.sh"; chmod +x "$H/scripts/check.sh"; st allow "tier passed through"
printf '#!/usr/bin/env bash\necho TS2322 >&2; exit 1\n' > "$H/scripts/check.sh"; st block "check fails"
chmod -x "$H/scripts/check.sh"
if [ -x "$H/scripts/check.sh" ]; then
  echo "SKIP stop-check check not executable (chmod -x has no effect here)"
else
  st allow "check not executable"
fi
# template check.sh: tests only on Large
if command -v node >/dev/null 2>&1 && command -v npm >/dev/null 2>&1; then
  cp templates/scripts/check.sh "$H/scripts/check.sh"; chmod +x "$H/scripts/check.sh"
  printf '{"scripts":{"typecheck":"exit 0","lint":"exit 0","test":"exit 1"}}\n' > "$H/package.json"
  for t in small medium; do sed -i.bak -E "s/^- tier: [a-z]+/- tier: $t/" "$H/docs/architecture-repository/architecture-capability/tailored-adm.md"; st allow "template $t skips tests"; done
  sed -i.bak -E "s/^- tier: [a-z]+/- tier: large/" "$H/docs/architecture-repository/architecture-capability/tailored-adm.md"; st block "template large runs tests"
  printf '{"scripts":{"typecheck":"exit 1"}}\n' > "$H/package.json"; st block "template typecheck fails"
  printf '{"scripts":{}}\n' > "$H/package.json"; st allow "template no scripts"
fi
rm -rf "$H"

rm -rf "$T" "$P"
echo "guard tests: $PASS passed, $FAIL failed"
[ $FAIL -eq 0 ]
