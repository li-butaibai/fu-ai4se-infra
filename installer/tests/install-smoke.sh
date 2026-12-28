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
test -f "$WORK/.workspace/standards/code-review.md"
test -f "$WORK/docs/project-standards/README.md"
test -f "$WORK/docs/project-standards/vi.md"
grep -q '未定义' "$WORK/docs/project-standards/vi.md"
test -f "$WORK/features/README.md"
test -f "$WORK/.workspace/skills/fu-sync-feature/SKILL.md"
test -f "$WORK/.workspace/skills/fu-start-feature/SKILL.md"
test -f "$WORK/.workspace/skills/fu-research/SKILL.md"
test -f "$WORK/.workspace/skills/fu-ba-drill-me/SKILL.md"
test ! -e "$WORK/.workspace/skills/ba-grill"
test ! -e "$WORK/.workspace/skills/ba-drill-me"
test -f "$WORK/.workspace/skills/fu-ba-solution-design/SKILL.md"
test -f "$WORK/.workspace/skills/fu-ba-ux-design/SKILL.md"
test -f "$WORK/.workspace/standards/templates/research-report.md"
test -f "$WORK/.workspace/standards/templates/ba-solution.md"
test -f "$WORK/.workspace/standards/templates/ba-ux-page.md"
test -f "$WORK/.workspace/standards/templates/ba-ux-index.md"
test -f "$WORK/.workspace/standards/templates/tech-overview.md"
test -f "$WORK/.workspace/standards/templates/tech-domain.md"
test -f "$WORK/.workspace/standards/templates/tech-database.md"
test -f "$WORK/.workspace/standards/templates/tech-api.md"
test -f "$WORK/.workspace/standards/templates/tech-adr.md"
test -f "$WORK/.workspace/standards/templates/dev-story.md"
test -f "$WORK/.workspace/standards/templates/dev-story-spec.md"
test -f "$WORK/.workspace/standards/templates/dev-loop-run.md"
test -f "$WORK/.workspace/standards/templates/qa-test-report.md"
test -f "$WORK/.workspace/standards/templates/ops-incident.md"
test -f "$WORK/.workspace/skills/fu-technical-design/SKILL.md"
test -f "$WORK/.workspace/skills/fu-split-stories/SKILL.md"
test -f "$WORK/.workspace/skills/fu-dev-run/SKILL.md"
test -f "$WORK/.workspace/skills/fu-loop-run/SKILL.md"
test -f "$WORK/.workspace/skills/fu-quality/SKILL.md"
test -f "$WORK/.workspace/skills/fu-ops/SKILL.md"
test -f "$WORK/.workspace/skills/fu-context/SKILL.md"
test -f "$WORK/.workspace/skills/fu-git-submit/SKILL.md"
test -f "$WORK/.workspace/skills/fu-git-worktree/SKILL.md"
test -f "$WORK/.workspace/skills/fu-add-repo/SKILL.md"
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
printf '%s\n' "$list_out" | grep -q fu-sync-feature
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
test -x "$WORK/.workspace/scripts/check-prototypes.sh"

mkdir -p "$WORK/features/20270130/feature_plain" "$WORK/features/20270130/feature_activity/business" "$WORK/features/20270130/feature_activity/technical" "$WORK/features/20270130/feature_activity/stories"
"$WORK/.workspace/scripts/check-handoff.sh" 20270130 plain fu-research >/dev/null
if "$WORK/.workspace/scripts/check-handoff.sh" 20270130 plain fu-ba-ux-design; then
  echo "没有业务方案时不应开始界面设计" >&2
  exit 1
fi
printf '%s\n' '---' 'status: draft' '---' '# b' > "$WORK/features/20270130/feature_activity/business/module.md"
if "$WORK/.workspace/scripts/check-handoff.sh" 20270130 activity fu-technical-design; then
  echo "draft 业务设计不应放行技术方案" >&2
  exit 1
fi
"$WORK/.workspace/scripts/check-handoff.sh" 20270130 activity fu-ba-ux-design >/dev/null
printf '%s\n' '---' 'status: approved' '---' '# b' > "$WORK/features/20270130/feature_activity/business/module.md"
printf '%s\n' '---' 'status: approved' '---' '# t' > "$WORK/features/20270130/feature_activity/technical/design.md"
"$WORK/.workspace/scripts/check-handoff.sh" 20270130 activity fu-split-stories >/dev/null
printf '%s\n' '---' 'status: approved' 'type: user-story' '---' '# s' > "$WORK/features/20270130/feature_activity/stories/s1.md"
test ! -e "$WORK/.workspace/skills/dev-story"
"$WORK/.workspace/scripts/check-handoff.sh" 20270130 activity fu-dev-run >/dev/null
"$WORK/.workspace/scripts/check-handoff.sh" 20270130 activity fu-loop-run >/dev/null
if "$WORK/.workspace/scripts/check-handoff.sh" 20270130 activity fu-sync-feature; then
  echo "未收尾不应放行同步" >&2
  exit 1
fi
printf '%s\n' '---' 'status: done' 'type: user-story' '---' '# s' > "$WORK/features/20270130/feature_activity/stories/s1.md"
"$WORK/.workspace/scripts/check-handoff.sh" 20270130 activity fu-sync-feature >/dev/null

# 原型完整性校验冒烟
cat > "$WORK/features/20270130/feature_activity/business/module.md" <<'EOF'
---
status: approved
---
# 活动模块

## 功能：活动管理

### 界面操作
管理员在列表页查看活动，点击新建弹窗填写表单。

## 功能：定时过期

### 界面操作
无
EOF
mkdir -p "$WORK/features/20270130/feature_activity/prototypes"
if "$WORK/.workspace/scripts/check-prototypes.sh" 20270130 activity >/dev/null 2>&1; then
  echo "缺少 prototypes/ba-ux-index.md 时不应通过校验" >&2
  exit 1
fi
cat > "$WORK/features/20270130/feature_activity/prototypes/ba-ux-index.md" <<'EOF'
---
status: draft
---
# 信息架构与页面清单

## 页面清单

| 对应功能 | 角色 | 页面 / 弹窗 | 说明文件 | 原型落点 | 覆盖状态 |
|---|---|---|---|---|---|
| 活动管理 | 管理员 | 活动列表页 | `ba-ux-activity-list.md` | `ba-ux-activity-list.html` | 主流程、校验失败 |
| 定时过期 | 系统 | 无界面 | — | — | — |
EOF
if "$WORK/.workspace/scripts/check-prototypes.sh" 20270130 activity --ia-only >/dev/null 2>&1; then
  echo "缺少信息架构节时不应通过 --ia-only 校验" >&2
  exit 1
fi
cat > "$WORK/features/20270130/feature_activity/prototypes/ba-ux-index.md" <<'EOF'
---
status: draft
---
# 信息架构与页面清单

## 信息架构

### 导航与入口
挂在运营后台「营销管理 -> 活动管理」下，管理员可见。

## 页面清单

| 对应功能 | 角色 | 页面 / 弹窗 | 说明文件 | 原型落点 | 覆盖状态 |
|---|---|---|---|---|---|
| 活动管理 | 管理员 | 无界面 | — | — | — |
EOF
if "$WORK/.workspace/scripts/check-prototypes.sh" 20270130 activity --ia-only >/dev/null 2>&1; then
  echo "漏功能且有界面标无界面时不应通过校验" >&2
  exit 1
fi
cat > "$WORK/features/20270130/feature_activity/prototypes/ba-ux-index.md" <<'EOF'
---
status: draft
---
# 信息架构与页面清单

## 信息架构

### 导航与入口
挂在运营后台「营销管理 -> 活动管理」下，管理员可见。

### 页面层级与跳转
活动列表页 -> 新建活动弹窗。

### 功能合并与信息承载
活动管理的查看与新建合在列表页及弹窗中完成。

## 页面清单

| 对应功能 | 角色 | 页面 / 弹窗 | 说明文件 | 原型落点 | 覆盖状态 |
|---|---|---|---|---|---|
| 活动管理 | 管理员 | 活动列表页 | `ba-ux-activity-list.md` | `ba-ux-activity-list.html` | 主流程、校验失败 |
| 定时过期 | 系统 | 无界面 | — | — | — |
EOF
"$WORK/.workspace/scripts/check-prototypes.sh" 20270130 activity --ia-only >/dev/null
if "$WORK/.workspace/scripts/check-prototypes.sh" 20270130 activity >/dev/null 2>&1; then
  echo "尚未生成页面文件时全量校验不应通过" >&2
  exit 1
fi
cat > "$WORK/features/20270130/feature_activity/prototypes/ba-ux-activity-list.md" <<'EOF'
---
status: ready-for-review
mode: html
---
# 活动列表页
EOF
cat > "$WORK/features/20270130/feature_activity/prototypes/ba-ux-activity-list.html" <<'EOF'
<!doctype html><html><body><a href="ba-ux-missing-detail.html">详情</a></body></html>
EOF
sed -i.bak 's/^status: draft$/status: ready-for-review/' "$WORK/features/20270130/feature_activity/prototypes/ba-ux-index.md"
rm -f "$WORK/features/20270130/feature_activity/prototypes/ba-ux-index.md.bak"
if "$WORK/.workspace/scripts/check-prototypes.sh" 20270130 activity >/dev/null 2>&1; then
  echo "HTML 存在死链时不应通过校验" >&2
  exit 1
fi
cat > "$WORK/features/20270130/feature_activity/prototypes/ba-ux-activity-list.html" <<'EOF'
<!doctype html><html><body><main>活动列表</main></body></html>
EOF
"$WORK/.workspace/scripts/check-prototypes.sh" 20270130 activity >/dev/null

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

mkdir -p "$WORK/.workspace/skills/dev-run" "$WORK/.workspace/skills/ba-solution-design"
touch "$WORK/.workspace/skills/dev-run/SKILL.md" "$WORK/.workspace/skills/ba-solution-design/SKILL.md"

"$ROOT/upgrade.sh" "$WORK" --offline --yes
grep -q "PROJECT_MARKER" "$WORK/docs/project-standards/README.md"
test ! -e "$WORK/.workspace/skills/dev-run"
test ! -e "$WORK/.workspace/skills/ba-solution-design"
if grep -q "MANAGED_MARKER" "$WORK/.workspace/standards/layers.md"; then
  echo "托管文件在升级后仍保留手改内容" >&2
  exit 1
fi
"$WORK/.workspace/scripts/verify-workspace.sh"

# Qabirc 宿主共存冒烟
QWORK="$ROOT/.tmp-install-test-qabirc"
rm -rf "$QWORK"
mkdir -p "$QWORK/.qabirc" "$QWORK/.agents/skills/brainstorming" "$QWORK/.claude/skills" "$QWORK/repos/demo-svc"
cat > "$QWORK/.qabirc/workspace.yaml" <<'EOF'
version: 0.3
workspace:
  name: qabirc-smoke
EOF
cat > "$QWORK/AGENTS.md" <<'EOF'
<!-- qabirc:generated workspace.agents format=6 -->
# QABIRC_ORIGINAL_AGENTS
EOF
printf '%s\n' '---' 'name: brainstorming' '---' '# Qabirc Skill' > "$QWORK/.agents/skills/brainstorming/SKILL.md"
ln -s ../../.agents/skills/brainstorming "$QWORK/.claude/skills/brainstorming"
cat > "$QWORK/.gitignore" <<'EOF'
# >>> Qabirc workspace managed ignore rules >>>
.qabirc/runtime/
repos/
# <<< Qabirc workspace managed ignore rules <<<
EOF

qdry="$("$ROOT/install.sh" "$QWORK" --name "Qabirc演示" --tools claude,cursor --dry-run)"
printf '%s\n' "$qdry" | grep -q '宿主模式：qabirc'
printf '%s\n' "$qdry" | grep -q 'AGENTS.local.md'
test ! -e "$QWORK/.workspace"

"$ROOT/install.sh" "$QWORK" --name "Qabirc演示" --tools claude,cursor

# 校验 Qabirc 原文件无损
grep -q 'QABIRC_ORIGINAL_AGENTS' "$QWORK/AGENTS.md"
test -f "$QWORK/AGENTS.local.md"
grep -q 'repos/<repo>/' "$QWORK/AGENTS.local.md"
grep -q 'AGENTS.local.md' "$QWORK/CLAUDE.md"
grep -q 'AGENTS.local.md' "$QWORK/.cursor/rules/ai4se.mdc"
test ! -d "$QWORK/repo"
test -f "$QWORK/.agents/skills/brainstorming/SKILL.md"
test -L "$QWORK/.claude/skills/brainstorming"
test ! -L "$QWORK/.claude/skills"
test ! -e "$QWORK/.claude/skills/skills"
test -L "$QWORK/.claude/skills/fu-start-feature"
test -f "$QWORK/.claude/skills/fu-start-feature/SKILL.md"
test -L "$QWORK/.cursor/skills/fu-ops"
test -f "$QWORK/.cursor/skills/fu-ops/SKILL.md"
test -L "$QWORK/.agents/skills/fu-dev-run"
test -f "$QWORK/.agents/skills/fu-dev-run/SKILL.md"

# 校验 .gitignore 幂等追加且不忽略 /AGENTS.md
grep -q 'Qabirc workspace managed ignore rules' "$QWORK/.gitignore"
grep -q 'fu-ai4se-infra managed ignore rules' "$QWORK/.gitignore"
grep -q '^/AGENTS.local.md$' "$QWORK/.gitignore"
if grep -q '^/AGENTS.md$' "$QWORK/.gitignore"; then
  echo "Qabirc 模式不应忽略 /AGENTS.md" >&2
  exit 1
fi
"$QWORK/.workspace/scripts/verify-workspace.sh"

# 校验 Qabirc 模式下 upgrade.sh 不删 .agents/skills/ 且保持幂等
python3 - <<PY
import json
p = "$QWORK/.workspace/harness/fu-ai4se-infra.json"
data = json.load(open(p))
data["version"] = "0.0.0"
json.dump(data, open(p, "w"))
PY
"$ROOT/upgrade.sh" "$QWORK" --offline --yes
grep -q 'QABIRC_ORIGINAL_AGENTS' "$QWORK/AGENTS.md"
test -f "$QWORK/.agents/skills/brainstorming/SKILL.md"
test -L "$QWORK/.claude/skills/brainstorming"
test -f "$QWORK/.agents/skills/fu-start-feature/SKILL.md"
test "$(grep -c '>>> fu-ai4se-infra managed ignore rules >>>' "$QWORK/.gitignore")" -eq 1
"$QWORK/.workspace/scripts/verify-workspace.sh"
rm -rf "$QWORK"

echo "install smoke passed"
