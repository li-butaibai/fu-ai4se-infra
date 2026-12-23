---
status: draft
type: user-story
---

# Story 标题

- 类型：`user-story` 或 `tech-story`
- 状态：`draft` → `ready-for-review` → `approved` → `done`（不做则 `dropped`）。`approved` 才能进入开发环。
- 业务设计：
- 技术方案：

## 业务上下文

## 验收标准

每条验收是一个场景，标题写成 `AC1：`、`AC2：`，在本 Story 内从 1 连续编号。User Story 和 Tech Story 都用 Given / When / Then。一条只写一个可观察结果。

### AC1：场景名称

- Given
- When
- Then

### AC2：场景名称

- Given
- When
- Then

## 依赖

- 依赖：无，或写出所依赖的 Story
- 解耦约定：下游只用的输入、事件或接口。没有依赖则写「无」

## 技术约束

## 决策记录

做到一半发现文档和代码不一致、而本 Story 不改它时，加一行。选择写「本次不处理：差在哪里」。这不是 ADR。

| 选择 | 谁做的 | 理由 |
|---|---|---|
