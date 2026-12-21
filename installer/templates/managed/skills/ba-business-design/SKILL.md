---
name: ba-business-design
description: 在 features/<milestone>/feature_<name>/ 编写本迭代业务详细设计与 HTML 原型。人审通过前不得当作研发输入。
---

# 业务详细设计

## 何时用

范围和 MVP 已对齐，原始材料在 `docs/intake/`。已选定本迭代目录 `features/<milestone>/feature_<name>/`。

## 读什么

- `docs/intake/` 里与本迭代有关的材料
- 已沉淀的 `docs/business/`（只读相关切片）
- 若代码已有实现：读相关代码；已存在行为以代码为准

## 产出

在 `features/<milestone>/feature_<name>/business/` 写详细设计，复制 `.workspace/standards/templates/business-module.md`。每个功能写清边界、流程、界面操作、校验、依赖。

有界面时，在 `features/<milestone>/feature_<name>/prototypes/` 生成可打开的 HTML。

与已沉淀文档或代码不一致时，记到 `docs/pending-sync/` 或本迭代 `decisions/`，不要假装已经对齐。

## 结束

状态最多到 `ready-for-review`。人审通过后把文首 `status` 改为 `approved`。下一步 `technical-design`。本步不拆 Story，也不写入 `docs/business/`（那是迭代结束同步的事）。

机器衔接：`.workspace/scripts/check-handoff.sh <milestone> <name> technical-design` 只有在本目录全部业务设计都是 `approved` 时才通过。AI 不要自己改成 `approved`。
