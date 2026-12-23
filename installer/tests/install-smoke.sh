#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
# shellcheck source=../lib.sh
source "$ROOT/installer/lib.sh"
test "$(normalize_tools 'ClaudeCode')" = "claude"
test "$(normalize_tools 'claudecode,cursor')" = "claude,cursor"
WORK="$ROOT/.tmp-install-test"
rm -rf "$WORK"

"$ROOT/install.sh" "$WORK" --name "示例项目" --tools claude,cursor

test -f "$WORK/AGENTS.md"
test -f "$WORK/CLAUDE.md"
test -f "$WORK/.cursor/rules/ai4se.mdc"
test -L "$WORK/.claude/skills"
test -L "$WORK/.cursor/skills"
test -f "$WORK/.workspace/standards/layers.md"
test -f "$WORK/docs/project-standards/README.md"
test -f "$WORK/docs/project-standards/vi.md"
grep -q '未定义' "$WORK/docs/project-standards/vi.md"
test -f "$WORK/features/README.md"
test -f "$WORK/.workspace/skills/sync-feature/SKILL.md"
test -f "$WORK/.workspace/skills/start-feature/SKILL.md"
test -f "$WORK/.workspace/skills/ba-drill-me/SKILL.md"
test ! -e "$WORK/.workspace/skills/ba-grill"
test -f "$WORK/.workspace/skills/ba-solution-design/SKILL.md"
test -f "$WORK/.workspace/skills/ba-ux-design/SKILL.md"
test -f "$WORK/.workspace/standards/templates/ui-prototype.md"
test -f "$WORK/.workspace/standards/templates/story-spec.md"
test -f "$WORK/.workspace/standards/templates/loop-run.md"
test -f "$WORK/.workspace/skills/technical-design/SKILL.md"
test -f "$WORK/.workspace/skills/git-submit/SKILL.md"
test -f "$WORK/.workspace/skills/git-worktree/SKILL.md"
test -f "$WORK/.workspace/skills/add-repo/SKILL.md"
test -f "$WORK/repo/README.md"
test ! -e "$WORK/src"
grep -q 'features/\*\*/worktrees/' "$WORK/.gitignore"
grep -q '.workspace/' "$WORK/.gitignore"
test ! -e "$WORK/docs/standards"
test ! -e "$WORK/docs/pending-sync"
test -f "$WORK/.workspace/harness/catalog.json"
test -d "$WORK/features/_template/stories"
test -d "$WORK/docs/test-cases/e2e-cases"
list_out="$("$ROOT/install.sh" --list)"
printf '%s\n' "$list_out" | grep -q sync-feature
if printf '%s\n' "$list_out" | grep -q ba-intake; then
  echo "清单里不应再有 ba-intake" >&2
  exit 1
fi
dry_out="$("$ROOT/install.sh" "$WORK-dry" --name "dry" --tools claude --dry-run)"
printf '%s\n' "$dry_out" | grep -q 'dry-run'
test ! -e "$WORK-dry"
test -x "$WORK/.workspace/scripts/verify-workspace.sh"
grep -q "示例项目" "$WORK/AGENTS.md"
"$WORK/.workspace/scripts/verify-workspace.sh"
test -x "$WORK/.workspace/scripts/check-handoff.sh"

mkdir -p "$WORK/features/20270130/feature_plain" "$WORK/features/20270130/feature_activity/business" "$WORK/features/20270130/feature_activity/technical" "$WORK/features/20270130/feature_activity/stories"
if "$WORK/.workspace/scripts/check-handoff.sh" 20270130 plain ba-ux-design; then
  echo "没有业务方案时不应开始界面设计" >&2
  exit 1
fi
printf '%s\n' '---' 'status: draft' '---' '# b' > "$WORK/features/20270130/feature_activity/business/module.md"
if "$WORK/.workspace/scripts/check-handoff.sh" 20270130 activity technical-design; then
  echo "draft 业务设计不应放行技术方案" >&2
  exit 1
fi
"$WORK/.workspace/scripts/check-handoff.sh" 20270130 activity ba-ux-design >/dev/null
printf '%s\n' '---' 'status: approved' '---' '# b' > "$WORK/features/20270130/feature_activity/business/module.md"
printf '%s\n' '---' 'status: approved' '---' '# t' > "$WORK/features/20270130/feature_activity/technical/design.md"
"$WORK/.workspace/scripts/check-handoff.sh" 20270130 activity split-stories >/dev/null
printf '%s\n' '---' 'status: approved' 'type: user-story' '---' '# s' > "$WORK/features/20270130/feature_activity/stories/s1.md"
test ! -e "$WORK/.workspace/skills/dev-story"
"$WORK/.workspace/scripts/check-handoff.sh" 20270130 activity dev-run >/dev/null
test -f "$WORK/.workspace/skills/loop-run/SKILL.md"
"$WORK/.workspace/scripts/check-handoff.sh" 20270130 activity loop-run >/dev/null
if "$WORK/.workspace/scripts/check-handoff.sh" 20270130 activity sync-feature; then
  echo "未收尾不应放行同步" >&2
  exit 1
fi
printf '%s\n' '---' 'status: done' 'type: user-story' '---' '# s' > "$WORK/features/20270130/feature_activity/stories/s1.md"
"$WORK/.workspace/scripts/check-handoff.sh" 20270130 activity sync-feature >/dev/null

printf '\nPROJECT_MARKER\n' >> "$WORK/docs/project-standards/README.md"
printf '\nMANAGED_MARKER\n' >> "$WORK/.workspace/standards/layers.md"

"$ROOT/install.sh" "$WORK" --name "不应改名" --tools cursor
grep -q "示例项目" "$WORK/.workspace/harness/project.json"
grep -q "claude,cursor" "$WORK/.workspace/harness/project.json"
grep -q "PROJECT_MARKER" "$WORK/docs/project-standards/README.md"

python3 - <<PY
import json
p = "$WORK/.workspace/harness/fu-ai4se-infra.json"
data = json.load(open(p))
data["version"] = "0.0.0"
json.dump(data, open(p, "w"))
PY

"$ROOT/upgrade.sh" "$WORK" --offline | grep -q "未写入"
grep -q "MANAGED_MARKER" "$WORK/.workspace/standards/layers.md"

"$ROOT/upgrade.sh" "$WORK" --offline --yes
grep -q "PROJECT_MARKER" "$WORK/docs/project-standards/README.md"
if grep -q "MANAGED_MARKER" "$WORK/.workspace/standards/layers.md"; then
  echo "托管文件在升级后仍保留手改内容" >&2
  exit 1
fi
"$WORK/.workspace/scripts/verify-workspace.sh"

echo "install smoke passed"
