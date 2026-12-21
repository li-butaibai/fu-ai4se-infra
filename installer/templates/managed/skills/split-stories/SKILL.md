---
name: split-stories
description: 需求环的最后一步。双设计批准后拆出 User Story 与 Tech Story，作为交给开发环的产出。
---

# 拆分 Story（需求环收口）

## 何时用

同一 `features/<milestone>/feature_<name>/` 下业务设计与技术方案都是 `approved`。缺任何一份时停止。本步是需求环的最后产出，不写代码。

## 产出

在 `features/<milestone>/feature_<name>/stories/` 为每个 Story 复制 `.workspace/standards/templates/story.md`。

- 同时包含 `user-story` 与需要的 `tech-story`
- 每个 Story 自带业务摘要、可判定 AC、技术约束，并指向本迭代 technical 切片
- 标出依赖顺序；一次开发只做一个 Story

## 结束

`features/<milestone>/feature_<name>/stories/` 已齐，每条都有 AC 和技术约束，文首 `status` 为 `ready-for-review`。需求环到此结束。人把要开发的 Story 改为 `approved` 后，开发环才从 `dev-story` 开始，一次只做一个。Story 仍留在 `features/<milestone>/feature_<name>/`，不在本步写入 `docs/`。

机器衔接：开始前跑 `.workspace/scripts/check-handoff.sh <milestone> <name> split-stories`。双设计缺一份 `approved` 就停止。
