---
name: technical-design
description: 需求环内的高阶技术方案。业务设计 approved 之后、拆 Story 之前，由架构/TL 写完。
---

# 高阶技术方案

## 何时用

本迭代业务设计在 `features/<milestone>/feature_<name>/business/` 且状态为 `approved`。

## 读什么

只读本迭代业务设计，以及 `docs/technical/` 里真正依赖的已沉淀切片。不要全量加载。

## 产出

写入 `features/<milestone>/feature_<name>/technical/`，结构用 `.workspace/standards/templates/technical-design.md`。必须覆盖 API、集成、数据与领域、复杂流程、关键决策。

需要长期保留的决策可先写在 `features/<milestone>/feature_<name>/decisions/`；同步进 `docs/` 时再进入 `docs/technical/adr/`。

## 结束

状态最多到 `ready-for-review`。人审通过后把文首 `status` 改为 `approved`。本步在需求环内结束，下一步仍是需求环的 `split-stories`。开发环不从这里开始。

机器衔接：开始前跑 `.workspace/scripts/check-handoff.sh <milestone> <name> technical-design`。业务设计未全部 `approved` 时停止。人把技术方案改为 `approved` 之后，`split-stories` 才开启。AI 不要自己改成 `approved`。
