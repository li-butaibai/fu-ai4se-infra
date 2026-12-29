---
status: draft
type: user-story
---

# Story 标题

- 类型：`user-story` 或 `tech-story`
- 状态：`draft` → `ready-for-review` → `approved` → `done`（不做则 `dropped`）。`approved` 才能进入开发环。
- 需求依据（业务设计或已确认的技术目标）：
- 技术方案：

## 业务上下文

## 故事

作为 <某类用户>，我想要 <做某事>，以便 <获得某种价值>。

User Story 和 Tech Story 都写这句。角色用具体的人，不用笼统的「用户」。Tech Story 的角色可以是开发、测试或运维。价值要能看出为什么做。少了这句，或角色、动作、价值有一项为空，保持 `draft`。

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

- 依赖：无，或写 [001](dev-story-001-example.md)，多个链接用顿号分隔
- 解耦约定：下游只用的输入、事件或接口。没有依赖则写「无」

## 交付与集成

- 交付物及可观察增量：
- 消费者与输入约定：
- 集成责任 Story/AC 及真实入口：
- 过渡方案、替代与清理责任（无则写无）：
- 追踪：[交付计划](delivery-plan.md)

## 技术约束

## 决策记录

做到一半发现文档和代码不一致、而本 Story 不改它时，加一行。选择写「本次不处理：差在哪里」。这不是 ADR。

| 选择 | 谁做的 | 理由 |
|---|---|---|

## 自检

标成 `ready-for-review` 之前，INVEST 和 DoR 都要过。有一条不过就保持 `draft`。

INVEST：

- Independent：下游只依赖已写明的输入、事件或接口，不把上游内部规则写进自己的验收。有循环依赖时，说得出桩住什么。
- Negotiable：`approved` 之前故事句和验收可以改。故事不写表结构、token、响应封装。
- Valuable：故事句写了角色、动作和价值，三项都有内容。
- Estimable：边界、依赖、验收足够判断工作量。业务口径还有「待定」的，不往下拆。
- Small：这一条是能单独开发并交付的一块能力。同一能力的多个场景留在本 Story 的多条验收里。
- Testable：每条验收是 Given / When / Then，只写一个可观察结果。没有「支持」「优化」。

DoR：故事句三项都有内容；验收可测；依赖已写明或写了「无」；业务口径没有「待定」；指向本迭代技术方案；小到可以一次做完。
