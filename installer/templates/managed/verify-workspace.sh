#!/usr/bin/env bash
# 检查 Workspace 骨架是否还在。不跑业务测试。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
fail=0

need_dir() {
  if [ ! -d "$ROOT/$1" ]; then
    echo "缺少目录 $1" >&2
    fail=1
  fi
}

need_file() {
  if [ ! -f "$ROOT/$1" ]; then
    echo "缺少文件 $1" >&2
    fail=1
  fi
}

read_field() {
  sed -n "s/.*\"$2\"[[:space:]]*:[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p" "$1" | head -1
}

PROJECT_JSON="$ROOT/.workspace/harness/project.json"
HOST_MODE="standalone"
REPOS_DIR="repo"
if [ -f "$PROJECT_JSON" ]; then
  h="$(read_field "$PROJECT_JSON" host)"
  r="$(read_field "$PROJECT_JSON" reposDir)"
  [ -n "$h" ] && HOST_MODE="$h"
  [ -n "$r" ] && REPOS_DIR="$r"
fi
if [ "$HOST_MODE" = "qabirc" ]; then
  NAV_FILE="AGENTS.local.md"
else
  NAV_FILE="AGENTS.md"
fi

need_dir .workspace/skills
need_dir .workspace/harness
need_dir .workspace/overlay
need_dir .workspace/local
need_dir docs/intake
need_dir docs/business
need_dir docs/technical
need_dir .workspace/standards/templates
need_dir docs/project-standards
need_dir docs/test-cases
need_dir docs/ops
need_dir features
need_dir features/_template/business
need_dir features/_template/technical
need_dir features/_template/stories
need_dir "$REPOS_DIR"

need_file "$NAV_FILE"
need_file .workspace/harness/fu-ai4se-infra.json
need_file .workspace/harness/project.json
need_file .workspace/standards/architecture.md
need_file .workspace/standards/layers.md
need_file .workspace/standards/naming.md
need_file .workspace/standards/test.md
need_file .workspace/standards/code-review.md
need_file .workspace/standards/adr.md
need_file .workspace/standards/templates/ba-solution.md
need_file .workspace/standards/templates/ba-ux-index.md
need_file .workspace/standards/templates/ba-ux-page.md
need_file .workspace/standards/templates/tech-overview.md
need_file .workspace/standards/templates/tech-domain.md
need_file .workspace/standards/templates/tech-database.md
need_file .workspace/standards/templates/tech-api.md
need_file .workspace/standards/templates/tech-adr.md
need_file .workspace/standards/templates/dev-story.md
need_file .workspace/standards/templates/dev-story-spec.md
need_file .workspace/standards/templates/dev-loop-run.md
need_file .workspace/standards/templates/qa-test-report.md
need_file .workspace/standards/templates/ops-incident.md
need_file .workspace/standards/templates/research-report.md
need_file .workspace/skills/fu-start-feature/SKILL.md
need_file .workspace/skills/fu-research/SKILL.md
need_file .workspace/skills/fu-ba-drill-me/SKILL.md
need_file .workspace/skills/fu-ba-solution-design/SKILL.md
need_file .workspace/skills/fu-ba-ux-design/SKILL.md
need_file .workspace/skills/fu-technical-design/SKILL.md
need_file .workspace/skills/fu-split-stories/SKILL.md
need_file .workspace/skills/fu-dev-run/SKILL.md
need_file .workspace/skills/fu-loop-run/SKILL.md
need_file .workspace/skills/fu-quality/SKILL.md
need_file .workspace/skills/fu-ops/SKILL.md
need_file .workspace/skills/fu-sync-feature/SKILL.md
need_file .workspace/skills/fu-context/SKILL.md
need_file .workspace/skills/fu-git-submit/SKILL.md
need_file .workspace/skills/fu-git-worktree/SKILL.md
need_file .workspace/skills/fu-add-repo/SKILL.md
need_file .workspace/scripts/check-handoff.sh
need_file .workspace/scripts/check-prototypes.sh
need_file .workspace/harness/catalog.json
need_file features/README.md
need_dir docs/test-cases/e2e-cases
need_dir docs/test-cases/reports

if [ -f "$ROOT/$NAV_FILE" ]; then
  lines="$(wc -l < "$ROOT/$NAV_FILE" | tr -d ' ')"
  if [ "$lines" -gt 200 ]; then
    echo "${NAV_FILE} 有 ${lines} 行，导航应保持在 200 行以内。" >&2
    fail=1
  fi
fi

if [ "$fail" -ne 0 ]; then
  echo "Workspace 形状检查未通过。" >&2
  exit 1
fi

echo "Workspace 形状检查通过。"
