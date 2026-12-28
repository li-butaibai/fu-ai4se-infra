---
name: fu-context
description: 没有正在做的 Story 时，把一次小变更写进已沉淀 docs。整次迭代收尾请用 fu-sync-feature。
---

# 小改动写回 docs

## 何时用

一次小变更只需改已沉淀 `docs/` 的一小处，并且没有正在做的 Story。  
**整次迭代收尾**请用 `fu-sync-feature`，不要用本 Skill 代替。

开始前先对 Workspace 与涉及的 `repo/<repo>/` 执行 `git fetch` 并检查 `git status`：判断远端是否有更新、本地是否有未提交改动；需要更新或存在未提交改动时先告知并询问人是否同步最新代码，经人同意后再快进拉取，不丢本地改动。

## 规则

- 已存在行为以代码为准。
- `docs/intake/` 不能当验收标准。
- 半成品留在分支或 `features/<milestone>/feature_<name>/`；主线 `docs/` 只收已审增量。
- 做某个 Story 时撞见、本次又不改的文档差距，记在该 Story 的决策记录里。

## 结束

本次合入的 `docs/` 与代码指向同一次变更。

机器衔接：`fu-context` 随时可做，不看五环进度，也不能用来代替 `fu-sync-feature`。
