---
name: fu-split-stories
description: 需求环的最后一步。双设计批准后拆出 User Story 与 Tech Story，作为交给开发环的产出。
---

# 拆分 Story（需求环收口）

## 何时用

同一 `features/<milestone>/feature_<name>/` 下业务设计与技术方案都是 `approved`。缺任何一份时停止。本步是需求环的最后产出，不写代码。

开始前先在 Workspace 根 `git fetch` 并检查 `git status`：判断远端是否有更新、本地是否有未提交改动；需要更新或存在未提交改动时先告知并询问人是否同步最新代码，经人同意后再快进拉取（`git pull --ff-only`），不丢本地改动。

## 怎么拆、拆多大

按可以单独开发并交付的一块能力拆成一个 Story。同一块能力里的多个场景写成这个 Story 的 `AC1：`、`AC2：`，不要拆成多个 Story。

另一块可以单独交付的能力，另起一个 Story。不要把整个 feature 收成一个 Story。

例如 feature 是 SLA 计算，拆成三个 Story：

1. SLA 配置管理。新增、删除、启用、禁用里的各个场景，都是这个 Story 的 AC。
2. SLA 计算。每条计算规则写一条 AC。
3. SLA 临期和过期通知。单独一个 Story。

## 依赖与解耦

拆的时候标出 Story 之间谁依赖谁。没有依赖就写「无」。

有依赖时，在边界写清下游只用的约定：一份输入、一个事件，或一个接口。下游 Story 的验收用这个约定做 Given，不把上游的新增、删除或内部规则写进自己的 AC。上游 Story 负责产生这个约定。

例如：

- 计算依赖配置。约定是「一条已启用的 SLA 规则」。计算的 Given 写已有这条规则，不把配置的新增和删除写进计算 Story。
- 通知依赖计算。约定是「临期或到期事件」。通知的 Given 写已收到该事件，不在通知 Story 里重写计算规则。

开发仍按依赖顺序，一次只做一个 Story。后做的 Story 对着约定开发，不读前一个 Story 的内部实现。

这份依赖就是实现顺序。`fu-dev-run` 一次做一条。`fu-loop-run` 一次做完本 feature 的多条时，也先做「依赖」为无或前置已完成的，再做下游。

循环依赖用打桩解开。先写出双方共用的那份输入、事件或接口，其中一边对着桩实现，生产方完成后再换成真实实现。桩必须满足下游 Given 里的约定。说不出要桩住什么时，停止并请人改拆分。

## 故事句

每条 Story 在验收标准之前写：

作为 <某类用户>，我想要 <做某事>，以便 <获得某种价值>。

User Story 和 Tech Story 都写这句。角色用具体的人，不用笼统的「用户」。Tech Story 的角色可以是开发、测试或运维。价值要能看出为什么做。少了这句，或角色、动作、价值有一项为空，保持 `draft`。

## INVEST

拆分必须同时满足下面六条。有一条不过就保持 `draft`，不标 `ready-for-review`。

- Independent：下游只依赖已写明的输入、事件或接口，不把上游内部规则写进自己的验收。循环依赖必须说得出桩住什么。
- Negotiable：`approved` 之前故事句和验收可以改。故事不写表结构、token、响应封装。
- Valuable：必须有上面的「作为…我想要…以便…」。
- Estimable：边界、依赖、验收足够判断工作量。业务口径还有「待定」的不往下拆。
- Small：按能单独开发并交付的一块能力拆。同一能力的多个场景留在同一 Story 的多条验收里。一次做不完再拆。
- Testable：每条验收是 Given / When / Then，只写一个可观察结果。不写「支持」「优化」。

## DoR

标成 `ready-for-review` 之前必须同时具备：故事句三项都有内容、验收可测、依赖已写明或写了「无」、业务口径没有「待定」、指向本迭代技术方案、小到可以一次做完。缺任何一项就保持 `draft`。

## 产出

在 `features/<milestone>/feature_<name>/stories/` 为每个 Story 复制 `.workspace/standards/templates/dev-story.md`（文件名用 `dev-story-<nnn>-<slug>.md`）。

- 同时包含 `user-story` 与需要的 `tech-story`
- 每个 Story 自带故事句、业务摘要、Given / When / Then 验收、技术约束，并指向本迭代 technical 切片。标题写成 `AC1：`、`AC2：`，在本 Story 内从 1 连续编号。一条验收只写一个可观察结果，不写「支持」「优化」这类无法判定的句子
- 标出依赖顺序；一次开发只做一个 Story
- 按模板末尾的自检核对 INVEST 和 DoR

## 结束

`features/<milestone>/feature_<name>/stories/` 已齐。INVEST 和 DoR 都过的 Story，文首 `status` 为 `ready-for-review`。有一条不过的保持 `draft`。需求环到此结束。人把要开发的 Story 改为 `approved` 后，开发环才从 `fu-dev-run` 开始，一次只做一个。Story 仍留在 `features/<milestone>/feature_<name>/`，不在本步写入 `docs/`。

机器衔接：开始前跑 `.workspace/scripts/check-handoff.sh <milestone> <name> fu-split-stories`。双设计缺一份 `approved` 就停止。
