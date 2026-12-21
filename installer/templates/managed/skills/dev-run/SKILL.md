---
name: dev-story
description: 按依赖顺序一次实现 features/<milestone>/feature_<name>/ 中的一个 Story，测绿后才推远端，不自动合并主分支。
---

# 开发一个 Story

## 何时用

需求环已用 `split-stories` 收口。同一会话只处理一个 Story。开发环从本 Skill 开始。

先读各 Story 的「依赖」。前置 Story 还不是 `done` 或 `dropped` 时，不做这一条。多条都已 `approved` 时，先做没有未完成前置的那一条。循环依赖时，先做能对着约定打桩的那一条，生产方完成后再换成真实实现。说不出桩住什么时停止，请人改拆分。以后用 loop 一次做完本 feature 的全部 Story，也按这个顺序，当前不提供这个 loop。

## 读什么

该 Story、它指向的本迭代业务/技术切片、相关服务仓 README、`.workspace/standards/` 与 `docs/project-standards/`。需要整体背景时再读 `docs/` 已沉淀部分。

## 模式

- `stop`：安全、破坏性变更、契约变化、与 AC 冲突时停下来问人
- `record`：先决策并写入本迭代 `decisions/` 或 Story 内决策表，结束后一次交人复核

## 步骤

1. 缺会影响验收的信息时先问。
2. 用 `git-worktree` 为要改的 `src/<repo>/` 建立 feature 分支和独立目录。代码、自动化测试和评审都在那个目录里做。
3. 无法端到端时只完成本机可测部分并记录缺口。做到一半发现文档和代码不一致、而本 Story 不改它时，在本 Story「决策记录」加一行：本次不处理，以及差在哪里。这不是架构决策，不要为此另开目录，也不要写成 ADR。
4. 跑该仓 README 中的测试；失败则修，不要推远端。
5. 决策落盘后请开发者审代码与决策。人同意后，按 `git-worktree` 推送该分支并清理本地 worktree。不要创建 MR，不要合并主分支。Workspace 自己的文档改动再用 `git-submit`。

## 结束

本 Story 可评审。人合入主分支后，把该 Story 的 `status` 改为 `done`；明确不做则改为 `dropped`。整个迭代的文档同步留给 `sync-feature`，不要在这里做。

机器衔接：开始前跑 `.workspace/scripts/check-handoff.sh <milestone> <name> dev-story`。只做 `status: approved` 的那一条。质量环可以同时写测试计划，不必等本步结束。
