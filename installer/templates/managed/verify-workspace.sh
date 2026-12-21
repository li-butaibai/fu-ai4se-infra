#!/usr/bin/env bash
# 检查 Workspace 骨架是否还在。不跑业务测试。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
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

need_dir .agents/skills
need_dir .agents/harness
need_dir .agents/overlay
need_dir .agents/local
need_dir docs/intake
need_dir docs/business
need_dir docs/technical
need_dir docs/pending-sync
need_dir docs/standards/templates
need_dir docs/project-standards
need_dir docs/test-cases
need_dir docs/ops
need_dir features
need_dir features/_template/business
need_dir features/_template/technical
need_dir features/_template/stories
need_dir containers
need_dir scripts

need_file AGENTS.md
need_file .agents/harness/ai4se-infra.json
need_file .agents/harness/project.json
need_file docs/standards/architecture.md
need_file docs/standards/layers.md
need_file docs/standards/naming.md
need_file docs/standards/test.md
need_file docs/standards/adr.md
need_file docs/standards/templates/adr.md
need_file .agents/skills/dev-story/SKILL.md
need_file .agents/skills/sync-feature/SKILL.md
need_file .agents/skills/start-feature/SKILL.md
need_file .agents/skills/ba-grill/SKILL.md
need_file .agents/skills/ba-business-design/SKILL.md
need_file .agents/skills/technical-design/SKILL.md
need_file .agents/skills/git-submit/SKILL.md
need_file .agents/skills/git-worktree/SKILL.md
need_file scripts/check-handoff.sh
need_file .agents/harness/catalog.json
need_file features/README.md
need_dir docs/test-cases/e2e-cases
need_dir docs/test-cases/reports

if [ -f "$ROOT/AGENTS.md" ]; then
  lines="$(wc -l < "$ROOT/AGENTS.md" | tr -d ' ')"
  if [ "$lines" -gt 200 ]; then
    echo "AGENTS.md 有 ${lines} 行，导航应保持在 200 行以内。" >&2
    fail=1
  fi
fi

if [ "$fail" -ne 0 ]; then
  echo "Workspace 形状检查未通过。" >&2
  exit 1
fi

echo "Workspace 形状检查通过。"
