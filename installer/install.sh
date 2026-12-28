#!/usr/bin/env bash
# 把 fu-ai4se-infra 装进一个新的或已有的 Workspace 目录。
#
# 用法：
#   ./install.sh <workspace 目录> --name "项目名" --tools claude,cursor
#
#   --name     项目名称。终端里省略时会询问
#   --tools    逗号分隔。接受 claude（或 claudecode）、cursor，可多选
#   省略 Workspace 目录时，在终端里询问
#   --force    覆盖已存在的托管文件（自管区仍不覆盖）
#   --dry-run  只打印将要发生的改动，不写文件
#   --list     列出 catalog 中的 Skill 并退出

set -euo pipefail

INSTALLER_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib.sh
source "$INSTALLER_DIR/lib.sh"

INFRA_ROOT="$(infra_root)"
INFRA_VERSION="$(read_version "$INFRA_ROOT/VERSION")"
MANAGED="$INSTALLER_DIR/templates/managed"
SCAFFOLD="$INSTALLER_DIR/templates/scaffold"
CATALOG="$INSTALLER_DIR/catalog.json"

usage() {
  sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'
  exit "${1:-0}"
}

FORCE=0
DRY_RUN=0
LIST_ONLY=0
TARGET=""
PROJECT_NAME="${PROJECT_NAME:-}"
TOOLS_RAW="${TOOLS:-}"

while [ $# -gt 0 ]; do
  case "$1" in
    --name)
      PROJECT_NAME="${2:-}"
      shift
      ;;
    --name=*)
      PROJECT_NAME="${1#--name=}"
      ;;
    --tools)
      TOOLS_RAW="${2:-}"
      shift
      ;;
    --tools=*)
      TOOLS_RAW="${1#--tools=}"
      ;;
    --force) FORCE=1 ;;
    --dry-run) DRY_RUN=1 ;;
    --list) LIST_ONLY=1 ;;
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

if [ "$LIST_ONLY" -eq 1 ]; then
  if command -v python3 >/dev/null 2>&1; then
    python3 - <<PY
import json
from pathlib import Path
data = json.loads(Path("$CATALOG").read_text(encoding="utf-8"))
for group, items in data["groups"].items():
    print(f"[{group}]")
    for item in items:
        deps = ", ".join(item.get("dependsOn") or []) or "-"
        print(f"  {item['name']}: {item['description']} (depends: {deps})")
PY
  else
    echo "需要 python3 才能 --list。Skill 目录："
    ls "$MANAGED/skills"
  fi
  exit 0
fi

if [ -z "$TARGET" ] && [ -t 0 ]; then
  printf 'Workspace 目录: '
  IFS= read -r TARGET
fi

if [ -z "$TARGET" ]; then
  echo "错误：缺少 Workspace 目录。" >&2
  usage 1
fi

if [ -z "$PROJECT_NAME" ] && [ -t 0 ]; then
  printf '项目名称: '
  IFS= read -r PROJECT_NAME
fi

if [ -z "$PROJECT_NAME" ]; then
  echo "错误：缺少项目名称（--name）。" >&2
  exit 1
fi

case "$PROJECT_NAME" in
  *"/"*|*$'\n'*)
    echo "错误：项目名称不能包含斜杠或换行。" >&2
    exit 1
    ;;
esac

if [ -z "$TOOLS_RAW" ] && [ -t 0 ]; then
  printf '工具（claude,cursor，可多选）[claude,cursor]: '
  IFS= read -r TOOLS_RAW
  TOOLS_RAW="${TOOLS_RAW:-claude,cursor}"
fi
TOOLS_RAW="${TOOLS_RAW:-claude,cursor}"
TOOLS_LABEL="$(normalize_tools "$TOOLS_RAW")"

old_ifs="$IFS"
IFS=','
for tool in $TOOLS_LABEL; do
  if [ -z "$tool" ]; then
    continue
  fi
  if ! valid_tool "$tool"; then
    echo "错误：暂不支持工具「${tool}」。可以写 claude、claudecode 或 cursor。" >&2
    exit 1
  fi
done
IFS="$old_ifs"

if [ -d "$TARGET" ]; then
  HOST_MODE="$(detect_host "$TARGET")"
  REPOS_DIR="$(detect_repos_dir "$TARGET")"
else
  HOST_MODE="standalone"
  REPOS_DIR="repo"
fi
NAV_FILE="$(nav_file_for_host "$HOST_MODE")"

if [ "$DRY_RUN" -eq 1 ]; then
  echo "安装 fu-ai4se-infra ${INFRA_VERSION} → ${TARGET}"
  echo "项目：${PROJECT_NAME}"
  echo "工具：${TOOLS_LABEL}"
  echo "宿主模式：${HOST_MODE}（导航：${NAV_FILE}，代码仓目录：${REPOS_DIR}/）"
  echo "（dry-run：不写文件）"
  echo "将写入托管区：.workspace/（skills、standards、scripts、harness）与 ${NAV_FILE}、工具投影。该目录不进入 Git。"
  if [ "$HOST_MODE" = "qabirc" ]; then
    echo "Qabirc 共存保护：不覆写根 AGENTS.md / docs/agents.md；Skills 按 fu-* 逐项软链并保留已有 Skills；.gitignore 幂等追加托管忽略块（不忽略 /AGENTS.md）。"
  fi
  echo "将初始化自管区（若缺失）：docs/ features/ ${REPOS_DIR}/ 等 scaffold"
  echo "将写入清单：.workspace/harness/fu-ai4se-infra.json 与 project.json（若缺失）"
  exit 0
fi

mkdir -p "$TARGET"
PROJECT_ROOT="$(cd "$TARGET" && pwd)"
MANIFEST="$PROJECT_ROOT/.workspace/harness/fu-ai4se-infra.json"
PROJECT_JSON="$PROJECT_ROOT/.workspace/harness/project.json"
HOST_MODE="$(detect_host "$PROJECT_ROOT")"
REPOS_DIR="$(detect_repos_dir "$PROJECT_ROOT")"

if [ -f "$PROJECT_JSON" ]; then
  PROJECT_NAME="$(read_project_field "$PROJECT_JSON" name)"
  TOOLS_LABEL="$(read_project_field "$PROJECT_JSON" tools)"
  SAVED_HOST="$(read_project_field "$PROJECT_JSON" host)"
  SAVED_REPOS="$(read_project_field "$PROJECT_JSON" reposDir)"
  [ -n "$SAVED_HOST" ] && HOST_MODE="$SAVED_HOST"
  [ -n "$SAVED_REPOS" ] && REPOS_DIR="$SAVED_REPOS"
  if [ -z "$PROJECT_NAME" ] || [ -z "$TOOLS_LABEL" ]; then
    echo "错误：已有 project.json 缺少 name 或 tools。" >&2
    exit 1
  fi
fi
NAV_FILE="$(nav_file_for_host "$HOST_MODE")"

if [ -f "$MANIFEST" ]; then
  installed="$(read_project_field "$MANIFEST" version)"
  if [ "$installed" != "$INFRA_VERSION" ] && [ "$FORCE" -ne 1 ]; then
    echo "Workspace 已安装 Infra ${installed}，当前包是 ${INFRA_VERSION}。请运行 upgrade.sh，或显式加上 --force。" >&2
    exit 1
  fi
fi

echo "安装 fu-ai4se-infra ${INFRA_VERSION} → ${PROJECT_ROOT}"
echo "项目：${PROJECT_NAME}"
echo "工具：${TOOLS_LABEL}"
echo "宿主模式：${HOST_MODE}（导航：${NAV_FILE}，代码仓目录：${REPOS_DIR}/）"

HAD_GITIGNORE=0
[ -f "$PROJECT_ROOT/.gitignore" ] && HAD_GITIGNORE=1

mkdir -p \
  "$PROJECT_ROOT/.workspace/skills" \
  "$PROJECT_ROOT/.workspace/harness" \
  "$PROJECT_ROOT/.workspace/overlay" \
  "$PROJECT_ROOT/.workspace/local" \
  "$PROJECT_ROOT/.workspace/standards" \
  "$PROJECT_ROOT/.workspace/scripts" \
  "$PROJECT_ROOT/docs/intake" \
  "$PROJECT_ROOT/docs/business" \
  "$PROJECT_ROOT/docs/technical" \
  "$PROJECT_ROOT/docs/project-standards" \
  "$PROJECT_ROOT/docs/test-cases" \
  "$PROJECT_ROOT/docs/ops" \
  "$PROJECT_ROOT/features" \
  "$PROJECT_ROOT/$REPOS_DIR"

if [ "$FORCE" -eq 1 ] || [ ! -f "$MANIFEST" ]; then
  copy_tree_overwrite "$MANAGED/skills" "$PROJECT_ROOT/.workspace/skills"
  copy_tree_overwrite "$MANAGED/standards" "$PROJECT_ROOT/.workspace/standards"
  copy_tree_overwrite "$MANAGED/overlay" "$PROJECT_ROOT/.workspace/overlay"
  copy_file "$MANAGED/verify-workspace.sh" "$PROJECT_ROOT/.workspace/scripts/verify-workspace.sh"
  copy_file "$MANAGED/check-handoff.sh" "$PROJECT_ROOT/.workspace/scripts/check-handoff.sh"
  copy_file "$MANAGED/check-prototypes.sh" "$PROJECT_ROOT/.workspace/scripts/check-prototypes.sh"
  chmod +x "$PROJECT_ROOT/.workspace/scripts/verify-workspace.sh" "$PROJECT_ROOT/.workspace/scripts/check-handoff.sh" "$PROJECT_ROOT/.workspace/scripts/check-prototypes.sh"
  copy_file "$CATALOG" "$PROJECT_ROOT/.workspace/harness/catalog.json"
  render_navigation "$PROJECT_ROOT" "$MANAGED" "$TOOLS_LABEL" "$HOST_MODE"
  link_skills_for_tools "$PROJECT_ROOT" "$TOOLS_LABEL" "$HOST_MODE"
else
  echo "托管区已存在且版本相同，未覆盖。需要重写托管文件时加 --force，或使用 upgrade.sh。"
fi

if [ "$REPOS_DIR" != "repo" ]; then
  copy_tree_if_missing "$SCAFFOLD" "$PROJECT_ROOT" "repo"
else
  copy_tree_if_missing "$SCAFFOLD" "$PROJECT_ROOT"
fi

if [ "$HOST_MODE" = "qabirc" ]; then
  ensure_gitignore_block "$PROJECT_ROOT" "$HOST_MODE"
elif [ "$HAD_GITIGNORE" -eq 1 ] && ! grep -q '^\.workspace/' "$PROJECT_ROOT/.gitignore"; then
  ensure_gitignore_block "$PROJECT_ROOT" "$HOST_MODE"
fi

write_project_json "$PROJECT_ROOT/.workspace/harness/project.json"
write_manifest "$MANIFEST"

if [ ! -d "$PROJECT_ROOT/.git" ] && command -v git >/dev/null 2>&1; then
  git -C "$PROJECT_ROOT" init -q
  echo "已 git init。提交与推送由人完成。"
fi

echo "完成。下一步：在 Workspace 里运行 .workspace/scripts/verify-workspace.sh，通过后提交。"
