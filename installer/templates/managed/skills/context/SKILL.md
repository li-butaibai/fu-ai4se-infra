---
name: context
description: 处理 docs/pending-sync 零散草稿，或与单次代码变更一起更新已沉淀 docs；整次迭代收尾请用 sync-feature。
---

# 零散上下文晋升

## 何时用

`docs/pending-sync/` 有条目，或一次小变更只需改已沉淀 `docs/` 的一小处。  
**整次迭代收尾**请用 `sync-feature`，不要用本 Skill 代替。

## 规则

- 已存在行为以代码为准。
- `docs/intake/` 不能当验收标准。
- 半成品留在分支或 `features/<milestone>/feature_<name>/`；主线 `docs/` 只收已审增量。
- 处理完的 `pending-sync` 条目关闭或删除。

## 结束

本次合入的 `docs/` 与代码指向同一次变更。

机器衔接：`context` 随时可做，不看五环进度，也不能用来代替 `sync-feature`。
