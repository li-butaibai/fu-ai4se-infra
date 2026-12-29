---
name: fu-sync-feature
description: 迭代结束后，将 features/<milestone>/feature_<name>/ 中应沉淀的内容同步更新到 docs/，经人审后成为项目整体上下文。
---

# 迭代结束：同步到 docs

## 何时用

本迭代目标 Story 已合入或明确收尾，准备更新项目整体上下文。

## 读什么

开始前先对 Workspace 与涉及的 `repo/<repo>/` 执行 `git fetch` 并检查 `git status`：判断远端是否有更新、本地是否有未提交改动；需要更新或存在未提交改动时先告知并询问人是否同步最新代码，经人同意后再快进拉取，不丢本地改动。

只读 `features/<milestone>/feature_<name>/` 与将要改动的 `docs/` 目标路径。对照代码，已存在行为以代码为准。

## 做什么

1. 列出本迭代应进入整体上下文的条目（业务沉淀、技术方案要点、已确认的界面原型路径或链接、已采纳 ADR、索引更新等）。
2. 把内容写入 `docs/business/`、`docs/technical/`（及必要的 `docs/ops/` / 索引），避免无审阅的整目录覆盖。
3. 质量沉淀：确认本迭代报告已在 `docs/test-cases/reports/qa-report-<milestone>-<feature>.md`；把 `qa/` 里要长期复用的回归用例按模块更新到 `docs/test-cases/cases/<module>/`（并入既有模块用例，不按迭代另存一份）。未执行或仍为草稿的用例不沉淀，只在本迭代 `qa/` 留作过程档案。
4. 与 `docs/` 旧文冲突时：以代码和本迭代已批准结论为准，在同步说明里写清取舍。
5. 看各 Story 决策记录里标成「本次不处理」的差距。要改正文的写入 `docs/`，留给下一次 feature 的写进同步记录。
6. 在 `features/<milestone>/feature_<name>/` 留下同步记录（同步了什么、刻意未同步什么）；可选移到 `features/_done/<milestone>/feature_<name>/`。
7. **请人审阅**同步 diff。人同意后用 `fu-git-submit` 提交并推当前分支。合入主分支仍由人做。

## 不要做

- 不要把草稿、未批准 Story、仅临时打桩说明原样倒进 `docs/`
- 不要在开发做到一半时跑本 Skill 污染整体上下文
- 不要手改 `.workspace/standards/`

## 结束

`docs/` 已反映本迭代沉淀；`features/<milestone>/feature_<name>/` 状态明确（进行中档案或 `_done`）。整体导航仍以 `AGENTS.md` 为准。

机器衔接：开始前跑 `.workspace/scripts/check-handoff.sh <milestone> <name> fu-sync-feature`。还有 Story 不是 `done` 或 `dropped` 时停止。零散写回用 `fu-context`，不要用本步。
