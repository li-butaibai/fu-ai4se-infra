#!/usr/bin/env bash
# 查看某个 feature 的五环衔接：哪一步的机器门禁已开。
# 不启动 Skill，不判断测试是否变绿，也不代替人审。
#
# 用法：
#   .workspace/scripts/check-handoff.sh <milestone> <name>
#   .workspace/scripts/check-handoff.sh <milestone> <name> <skill>
#
# 给出 Skill 时：门禁开着退出 0，关着退出 1。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"

usage() {
  echo "用法：.workspace/scripts/check-handoff.sh <milestone> <name> [skill]" >&2
  exit 2
}

[ "$#" -ge 2 ] && [ "$#" -le 3 ] || usage
MILESTONE="$1"
NAME="$2"
SKILL="${3:-}"

case "$NAME" in
  feature_*) NAME="${NAME#feature_}" ;;
esac

case "$MILESTONE" in
  *[!A-Za-z0-9._-]*|.*|-*|*..*|_template|_done|"")
    echo "错误：里程碑或版本目录只使用字母、数字、点、下划线和短横线，例如 20270130。" >&2
    exit 2
    ;;
esac

case "$NAME" in
  *[!a-z0-9-]*|"")
    echo "错误：feature 名称只使用小写、数字和短横线。" >&2
    exit 2
    ;;
esac

FEATURE_PATH="features/${MILESTONE}/feature_${NAME}"
FEATURE="$ROOT/$FEATURE_PATH"
if [ ! -d "$FEATURE" ]; then
  echo "错误：没有 ${FEATURE_PATH}/ 。先运行 fu-start-feature。" >&2
  exit 2
fi

front_status() {
  awk '
    BEGIN { fm = 0 }
    /^---$/ { fm++; if (fm == 2) exit; next }
    fm == 1 && /^status:/ {
      sub(/^status:[[:space:]]*/, "")
      sub(/[[:space:]]*$/, "")
      print
      exit
    }
  ' "$1"
}

# 汇总一个目录里除 README 外的 markdown。结果写入调用方给定的变量名。
# 取值：missing | approved | pending
summarize_docs() {
  local dir="$1"
  local outvar="$2"
  local file base st found=0 pending=0
  if [ -d "$dir" ]; then
    for file in "$dir"/*.md; do
      [ -f "$file" ] || continue
      base="$(basename "$file")"
      [ "$base" = "README.md" ] && continue
      found=1
      st="$(front_status "$file")"
      [ "$st" = "approved" ] || pending=1
    done
  fi
  if [ "$found" -eq 0 ]; then
    printf -v "$outvar" '%s' missing
  elif [ "$pending" -eq 0 ]; then
    printf -v "$outvar" '%s' approved
  else
    printf -v "$outvar" '%s' pending
  fi
}

STORY_TOTAL=0
STORY_DRAFT=0
STORY_REVIEW=0
STORY_APPROVED=0
STORY_DONE=0
STORY_DROPPED=0
STORY_OTHER=0

if [ -d "$FEATURE/stories" ]; then
  for file in "$FEATURE/stories"/*.md; do
    [ -f "$file" ] || continue
    base="$(basename "$file")"
    [ "$base" = "README.md" ] && continue
    STORY_TOTAL=$((STORY_TOTAL + 1))
    st="$(front_status "$file")"
    case "$st" in
      draft) STORY_DRAFT=$((STORY_DRAFT + 1)) ;;
      ready-for-review) STORY_REVIEW=$((STORY_REVIEW + 1)) ;;
      approved) STORY_APPROVED=$((STORY_APPROVED + 1)) ;;
      done) STORY_DONE=$((STORY_DONE + 1)) ;;
      dropped) STORY_DROPPED=$((STORY_DROPPED + 1)) ;;
      *) STORY_OTHER=$((STORY_OTHER + 1)) ;;
    esac
  done
fi

summarize_docs "$FEATURE/business" BUSINESS
summarize_docs "$FEATURE/technical" TECHNICAL

requirements_closed=0
if [ "$STORY_TOTAL" -gt 0 ] && [ "$STORY_DRAFT" -eq 0 ] && [ "$STORY_OTHER" -eq 0 ]; then
  requirements_closed=1
fi

dev_open=0
if [ "$STORY_APPROVED" -gt 0 ]; then
  dev_open=1
fi

sync_open=0
if [ "$STORY_TOTAL" -gt 0 ] && [ $((STORY_DONE + STORY_DROPPED)) -eq "$STORY_TOTAL" ]; then
  sync_open=1
fi

qa_cases_exist=0
if [ -d "$FEATURE/qa" ]; then
  for file in "$FEATURE/qa"/qa-cases-*.md; do
    [ -f "$file" ] || continue
    qa_cases_exist=1
    break
  done
fi

gate() {
  local skill="$1"
  case "$skill" in
    fu-ops|fu-context)
      echo open
      ;;
    fu-start-feature)
      echo closed
      ;;
    fu-research|fu-ba-drill-me|fu-ba-solution-design|fu-runtime-check)
      echo open
      ;;
    fu-ba-ux-design)
      if [ "$BUSINESS" != "missing" ]; then echo open; else echo closed; fi
      ;;
    fu-technical-design)
      if [ "$BUSINESS" = "approved" ]; then echo open; else echo closed; fi
      ;;
    fu-split-stories)
      if [ "$BUSINESS" = "approved" ] && [ "$TECHNICAL" = "approved" ]; then echo open; else echo closed; fi
      ;;
    fu-dev-run|fu-loop-run)
      if [ "$dev_open" -eq 1 ]; then echo open; else echo closed; fi
      ;;
    fu-qa-design)
      if [ "$requirements_closed" -eq 1 ]; then echo open; else echo closed; fi
      ;;
    fu-qa-scan)
      if [ "$qa_cases_exist" -eq 1 ]; then echo open; else echo closed; fi
      ;;
    fu-sync-feature)
      if [ "$sync_open" -eq 1 ]; then echo open; else echo closed; fi
      ;;
    *)
      echo unknown
      ;;
  esac
}

reason() {
  local skill="$1"
  case "$skill" in
    fu-start-feature) echo "${FEATURE_PATH}/ 已存在，不要覆盖" ;;
    fu-research) echo "可选；调研外部资料、竞品或技术方案提供思路（仅参考输入，不等于需求）。不改变后续门禁" ;;
    fu-ba-drill-me) echo "可选；先问清含糊，再基于现有能力向客户补全需求。不改变后续门禁" ;;
    fu-ba-solution-design) echo "工作区已在；人把业务方案 status 改为 approved 后才放行技术方案" ;;
    fu-ba-ux-design)
      if [ "$BUSINESS" != "missing" ]; then
        echo "已有业务方案，可以后做界面；不挡住技术方案"
      else
        echo "还没有业务方案文件"
      fi
      ;;
    fu-technical-design)
      if [ "$BUSINESS" = "approved" ]; then
        echo "业务设计已 approved"
      else
        echo "业务设计尚未全部 approved（当前 ${BUSINESS}）"
      fi
      ;;
    fu-split-stories)
      if [ "$BUSINESS" = "approved" ] && [ "$TECHNICAL" = "approved" ]; then
        echo "双设计都已 approved"
      else
        echo "业务设计 ${BUSINESS}，技术方案 ${TECHNICAL}"
      fi
      ;;
    fu-runtime-check) echo "可选；扫描代码库本地运行环境并逐步引导完善，落盘 decisions/dev-runtime.md 供 fu-dev-run 复用（不阻塞门禁）" ;;
    fu-dev-run)
      if [ "$dev_open" -eq 1 ]; then
        echo "有 ${STORY_APPROVED} 条 Story 为 approved；一次只做一个"
      else
        echo "没有 status 为 approved 的 Story"
      fi
      ;;
    fu-loop-run)
      if [ "$dev_open" -eq 1 ]; then
        echo "有 ${STORY_APPROVED} 条 Story 为 approved；按依赖自动做完指定范围"
      else
        echo "没有 status 为 approved 的 Story"
      fi
      ;;
    fu-qa-design)
      if [ "$requirements_closed" -eq 1 ]; then
        echo "Story 已拆出，可以写计划；执行报告等构建进入测试环境，由人判断"
      else
        echo "还没有可测的 Story"
      fi
      ;;
    fu-qa-scan)
      if [ "$qa_cases_exist" -eq 1 ]; then
        echo "可选；qa/ 已有测试用例，可基于用例对 feature 实现代码做只读静态扫描"
      else
        echo "qa/ 下还没有 qa-cases-*.md 测试用例，先运行 fu-qa-design"
      fi
      ;;
    fu-ops) echo "上线后的事件，不看本迭代是否走完；改代码仍走 fu-dev-run" ;;
    fu-sync-feature)
      if [ "$sync_open" -eq 1 ]; then
        echo "每条 Story 都是 done 或 dropped"
      else
        echo "还有 Story 未收尾（共 ${STORY_TOTAL}，done ${STORY_DONE}，dropped ${STORY_DROPPED}）"
      fi
      ;;
    fu-context) echo "只处理零散写回，不代替 fu-sync-feature" ;;
    *) echo "未知 Skill" ;;
  esac
}

if [ -n "$SKILL" ]; then
  state="$(gate "$SKILL")"
  if [ "$state" = "unknown" ]; then
    echo "错误：未知 Skill ${SKILL}" >&2
    exit 2
  fi
  echo "${SKILL} ${state}：$(reason "$SKILL")"
  [ "$state" = "open" ]
  exit $?
fi

label() {
  local state="$1"
  if [ "$state" = "open" ]; then echo "开启"; else echo "关闭"; fi
}

echo "${FEATURE_PATH}"
echo "业务设计 ${BUSINESS}；技术方案 ${TECHNICAL}；Story ${STORY_TOTAL}（draft ${STORY_DRAFT}，ready-for-review ${STORY_REVIEW}，approved ${STORY_APPROVED}，done ${STORY_DONE}，dropped ${STORY_DROPPED}）"
echo
echo "需求环"
for skill in fu-research fu-ba-drill-me fu-ba-solution-design fu-ba-ux-design fu-technical-design fu-split-stories; do
  printf '  %-24s %s  %s\n' "$skill" "$(label "$(gate "$skill")")" "$(reason "$skill")"
done
echo "开发环"
printf '  %-24s %s  %s\n' fu-runtime-check "$(label "$(gate fu-runtime-check)")" "$(reason fu-runtime-check)"
printf '  %-24s %s  %s\n' fu-dev-run "$(label "$(gate fu-dev-run)")" "$(reason fu-dev-run)"
printf '  %-24s %s  %s\n' fu-loop-run "$(label "$(gate fu-loop-run)")" "$(reason fu-loop-run)"
echo "质量环"
printf '  %-24s %s  %s\n' fu-qa-design "$(label "$(gate fu-qa-design)")" "$(reason fu-qa-design)"
printf '  %-24s %s  %s\n' fu-qa-scan "$(label "$(gate fu-qa-scan)")" "$(reason fu-qa-scan)"
echo "运维环"
printf '  %-24s %s  %s\n' fu-ops "$(label "$(gate fu-ops)")" "$(reason fu-ops)"
echo "知识环"
for skill in fu-sync-feature fu-context; do
  printf '  %-24s %s  %s\n' "$skill" "$(label "$(gate "$skill")")" "$(reason "$skill")"
done
