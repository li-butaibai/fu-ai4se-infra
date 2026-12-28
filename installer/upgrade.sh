#!/usr/bin/env bash
# 将已安装的 Workspace 升到当前 Infra 版本。不加 --yes 时只展示，不写文件。
#
# 用法：
#   ./upgrade.sh <workspace 目录>
#   ./upgrade.sh <workspace 目录> --yes
#   --offline  不尝试更新 Infra 自己的检出

set -euo pipefail

INSTALLER_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib.sh
source "$INSTALLER_DIR/lib.sh"

INFRA_ROOT="$(infra_root)"
INFRA_VERSION="$(read_version "$INFRA_ROOT/VERSION")"
MANAGED="$INSTALLER_DIR/templates/managed"

usage() {
  sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'
  exit "${1:-0}"
}

YES=0
OFFLINE=0
TARGET=""

while [ $# -gt 0 ]; do
  case "$1" in
    --yes) YES=1 ;;
    --offline) OFFLINE=1 ;;
    -h|--help) usage 0 ;;
    -*)
      echo "未知参数: $1" >&2
      usage 1
      ;;
    *)
      if [ -n "$TARGET" ]; then
        echo "多余的参数: $1" >&2
        usage 1
      fi
      TARGET="$1"
      ;;
  esac
  shift
done

if [ -z "$TARGET" ] || [ ! -d "$TARGET" ]; then
  echo "错误：Workspace 目录不存在。" >&2
  usage 1
fi

if [ "$OFFLINE" -ne 1 ] && git -C "$INFRA_ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if git -C "$INFRA_ROOT" remote get-url origin >/dev/null 2>&1; then
    echo "更新 Infra 检出（git pull --ff-only）"
    git -C "$INFRA_ROOT" pull --ff-only
    INFRA_VERSION="$(read_version "$INFRA_ROOT/VERSION")"
  else
    echo "Infra 没有 origin，使用当前检出 ${INFRA_VERSION}。"
  fi
fi

PROJECT_ROOT="$(cd "$TARGET" && pwd)"
MANIFEST="$PROJECT_ROOT/.workspace/harness/fu-ai4se-infra.json"
PROJECT_JSON="$PROJECT_ROOT/.workspace/harness/project.json"
LEGACY_MANIFEST="$PROJECT_ROOT/.workspace/harness/ai4se-infra.json"
OLD_MANIFEST="$PROJECT_ROOT/.agents/harness/ai4se-infra.json"
OLD_PROJECT_JSON="$PROJECT_ROOT/.agents/harness/project.json"

if [ ! -f "$MANIFEST" ] && [ -f "$LEGACY_MANIFEST" ]; then
  MANIFEST="$LEGACY_MANIFEST"
elif [ ! -f "$MANIFEST" ] && [ -f "$OLD_MANIFEST" ]; then
  MANIFEST="$OLD_MANIFEST"
fi
if [ ! -f "$PROJECT_JSON" ] && [ -f "$OLD_PROJECT_JSON" ]; then
  PROJECT_JSON="$OLD_PROJECT_JSON"
fi

if [ ! -f "$MANIFEST" ] || [ ! -f "$PROJECT_JSON" ]; then
  echo "错误：这里还不是已安装的 Workspace。请先运行 install.sh。" >&2
  exit 1
fi

INSTALLED="$(read_project_field "$MANIFEST" version)"
PROJECT_NAME="$(read_project_field "$PROJECT_JSON" name)"
TOOLS_LABEL="$(read_project_field "$PROJECT_JSON" tools)"
HOST_MODE="$(read_project_field "$PROJECT_JSON" host)"
REPOS_DIR="$(read_project_field "$PROJECT_JSON" reposDir)"
[ -z "$HOST_MODE" ] && HOST_MODE="$(detect_host "$PROJECT_ROOT")"
[ -z "$REPOS_DIR" ] && REPOS_DIR="$(detect_repos_dir "$PROJECT_ROOT")"
NAV_FILE="$(nav_file_for_host "$HOST_MODE")"

if [ -z "$PROJECT_NAME" ] || [ -z "$TOOLS_LABEL" ]; then
  echo "错误：.workspace/harness/project.json 缺少 name 或 tools。" >&2
  exit 1
fi

echo "已安装：${INSTALLED}"
echo "当前包：${INFRA_VERSION}"
echo "宿主模式：${HOST_MODE}（导航：${NAV_FILE}，代码仓目录：${REPOS_DIR}/）"

if [ "$INSTALLED" = "$INFRA_VERSION" ]; then
  echo "已是当前版本，未改文件。"
  exit 0
fi

echo
echo "将覆盖的托管区："
echo "  .workspace/skills/"
echo "  .workspace/overlay/"
echo "  .workspace/standards/"
echo "  .workspace/scripts/verify-workspace.sh"
echo "  .workspace/scripts/check-handoff.sh"
echo "  .workspace/scripts/check-prototypes.sh"
echo "  ${NAV_FILE}，以及已选工具的投影（${TOOLS_LABEL}）"
echo
echo "不会覆盖："
echo "  docs/business docs/technical docs/project-standards"
echo "  docs/intake docs/test-cases docs/ops"
echo "  features/ ${REPOS_DIR}/"
if [ "$HOST_MODE" = "qabirc" ]; then
  echo "  AGENTS.md docs/agents.md .qabirc/ .agents/skills/（Qabirc 宿主文件保持原样）"
fi
echo
echo "变更记录："
sed -n '1,80p' "$INFRA_ROOT/CHANGELOG.md"
echo

if [ "$YES" -ne 1 ]; then
  echo "未写入。确认升级请加 --yes。"
  exit 0
fi

copy_tree_overwrite "$MANAGED/skills" "$PROJECT_ROOT/.workspace/skills"
copy_tree_overwrite "$MANAGED/standards" "$PROJECT_ROOT/.workspace/standards"
copy_tree_overwrite "$MANAGED/overlay" "$PROJECT_ROOT/.workspace/overlay"
copy_file "$MANAGED/verify-workspace.sh" "$PROJECT_ROOT/.workspace/scripts/verify-workspace.sh"
copy_file "$MANAGED/check-handoff.sh" "$PROJECT_ROOT/.workspace/scripts/check-handoff.sh"
copy_file "$MANAGED/check-prototypes.sh" "$PROJECT_ROOT/.workspace/scripts/check-prototypes.sh"
chmod +x "$PROJECT_ROOT/.workspace/scripts/verify-workspace.sh" "$PROJECT_ROOT/.workspace/scripts/check-handoff.sh" "$PROJECT_ROOT/.workspace/scripts/check-prototypes.sh"
copy_file "$INSTALLER_DIR/catalog.json" "$PROJECT_ROOT/.workspace/harness/catalog.json"
render_navigation "$PROJECT_ROOT" "$MANAGED" "$TOOLS_LABEL" "$HOST_MODE"
link_skills_for_tools "$PROJECT_ROOT" "$TOOLS_LABEL" "$HOST_MODE"
if [ "$HOST_MODE" = "qabirc" ]; then
  ensure_gitignore_block "$PROJECT_ROOT" "$HOST_MODE"
fi
write_manifest "$PROJECT_ROOT/.workspace/harness/fu-ai4se-infra.json"
rm -f "$PROJECT_ROOT/.workspace/harness/ai4se-infra.json"

rm -rf "$PROJECT_ROOT/docs/standards"
if [ "$HOST_MODE" != "qabirc" ] && [ -f "$PROJECT_ROOT/.agents/harness/ai4se-infra.json" ]; then
  rm -rf "$PROJECT_ROOT/.agents/skills" \
    "$PROJECT_ROOT/.agents/overlay" \
    "$PROJECT_ROOT/.agents/harness"
fi
rm -f "$PROJECT_ROOT/scripts/verify-workspace.sh" "$PROJECT_ROOT/scripts/check-handoff.sh"
rm -f \
  "$PROJECT_ROOT/.workspace/standards/templates/business-module.md" \
  "$PROJECT_ROOT/.workspace/standards/templates/ui-prototype.md" \
  "$PROJECT_ROOT/.workspace/standards/templates/ui-prototype-index.md" \
  "$PROJECT_ROOT/.workspace/standards/templates/technical-design.md" \
  "$PROJECT_ROOT/.workspace/standards/templates/story.md" \
  "$PROJECT_ROOT/.workspace/standards/templates/story-spec.md" \
  "$PROJECT_ROOT/.workspace/standards/templates/loop-run.md" \
  "$PROJECT_ROOT/.workspace/standards/templates/test-report.md" \
  "$PROJECT_ROOT/.workspace/standards/templates/adr.md"

rm -rf \
  "$PROJECT_ROOT/.workspace/skills/start-feature" \
  "$PROJECT_ROOT/.workspace/skills/ba-drill-me" \
  "$PROJECT_ROOT/.workspace/skills/ba-solution-design" \
  "$PROJECT_ROOT/.workspace/skills/ba-ux-design" \
  "$PROJECT_ROOT/.workspace/skills/technical-design" \
  "$PROJECT_ROOT/.workspace/skills/split-stories" \
  "$PROJECT_ROOT/.workspace/skills/dev-run" \
  "$PROJECT_ROOT/.workspace/skills/loop-run" \
  "$PROJECT_ROOT/.workspace/skills/quality" \
  "$PROJECT_ROOT/.workspace/skills/ops" \
  "$PROJECT_ROOT/.workspace/skills/sync-feature" \
  "$PROJECT_ROOT/.workspace/skills/context" \
  "$PROJECT_ROOT/.workspace/skills/git-submit" \
  "$PROJECT_ROOT/.workspace/skills/git-worktree" \
  "$PROJECT_ROOT/.workspace/skills/add-repo"

echo "已升到 ${INFRA_VERSION}。自管区未改。.workspace 不进入 Git。"
