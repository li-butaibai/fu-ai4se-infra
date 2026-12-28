---
name: fu-start-feature
description: 从 features/_template 复制出 features/<milestone>/feature_<name>/，开始一次迭代工作区。
---

# 开始迭代工作区

## 何时用

准备开始一个 feature，尚无对应目录。原始材料由人放进 `docs/intake/` 并自己提交。

## 做什么

0. **先检查是否需要同步代码**：在 Workspace 根 `git fetch` 并看 `git status`，判断远端是否有更新、本地是否有未提交改动；需要更新或存在未提交改动时先告知并询问人是否同步最新代码，经人同意后再快进拉取（`git pull --ff-only`），不丢本地改动。
1. 与人确认里程碑或版本目录（如 `20270130`）和名称（短横线小写，如 `activity`）。
2. 目标路径是 `features/<milestone>/feature_<name>/`。已存在则停止，不要覆盖。
3. 复制 `features/_template/` 到该路径。里程碑目录没有时一并建出。
4. 改写该目录的 `README.md`：目标、范围、里程碑、参与角色，以及服务仓基线分支（若不从默认分支开发，写明 `release/*` 等指定基线）。
5. 后续 Skill 只读写这一条 `feature_<name>`。

## 结束

工作区已就绪。需求还没问完整时用 `fu-ba-drill-me`：先问清含糊，再基于现有能力向客户问要补什么。然后 `fu-ba-solution-design`。界面用 `fu-ba-ux-design`，可以后做。

机器衔接：目录已存在时 `.workspace/scripts/check-handoff.sh <milestone> <name> fu-start-feature` 会拒绝覆盖。建好后用不带 Skill 名的同一命令看五环哪一步开着。
