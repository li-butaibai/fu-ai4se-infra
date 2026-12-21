---
name: dev-run
description: 按依赖顺序一次实现一个 Story。默认先准备环境再写 spec，没有断点就落地代码和测试。--dry-run 只检查做 spec 会遇到哪些断点，不写 spec，不改文件。
---

# 开发一个 Story

## 何时用

需求环已用 `split-stories` 收口。同一会话只处理一个 Story。开发环从本 Skill 开始。

先读各 Story 的「依赖」。前置 Story 还不是 `done` 或 `dropped` 时，不做这一条。多条都已 `approved` 时，先做没有未完成前置的那一条。循环依赖时，先做能对着约定打桩的那一条，生产方完成后再换成真实实现。说不出桩住什么时停止，请人改拆分。一次做完本 feature 的多条 Story 时用 `loop-run`，顺序与此相同。

## 读什么

该 Story、它指向的本迭代技术方案、相关服务仓 README、`.workspace/standards/`（至少 `architecture.md`、`layers.md`、`test.md`）与 `docs/project-standards/`。需要整体背景时再读 `docs/` 已沉淀部分。

## 调用

人不带参数时走默认模式。带 `--dry-run` 时只做检查，不写 spec，不落地。

断点是：安全、破坏性变更、契约变化、与验收冲突、缺了会影响验收的信息。

- 单独点名时，没有断点就先决策并写入本迭代 `decisions/` 或 Story 内决策表，结束后一次交人复核。有断点就停下来问人，不写代码。
- subagent 只看任务里写明的来源。来源是 `loop-run` 时，断点不向人提问。选一个不改已批准验收、也不做破坏性操作的做法，写入本 Story 的决策记录，然后继续实现。任务里没有来源时，按单独点名处理。
- `--dry-run` 不写这些决策，也不改 Story 或设计。

## dry-run

人调用 `dev-run --dry-run` 时用这一节，不执行下面的默认步骤。

1. 同样先确认这条 Story 已 `approved`，前置已收尾。从 Story 和技术方案确定要改的 `src/<repo>/`。看不出来要改哪个仓时，这条本身就是断点，写在检查结果里。
2. 对每个仓只做 `git fetch`，阅读 `origin/HEAD` 指向的默认分支上的代码。不合并，不创建 feature 分支，不创建 worktree，不改 `src/<repo>/` 的检出。
3. 对照 Story、技术方案和这份代码，检查若现在写 spec 会遇到哪些断点。不写 spec，不写 `*-spec.md`，不改 Story，不改业务方案或技术方案，不改 `docs/`，不写决策记录，不改代码。
4. 没有断点时回复「无断点，可以按默认模式写 spec 并落地」。
5. 有断点时逐条列出：断在哪、缺什么信息、要改 Story 的哪一节或业务方案、技术方案的哪一节。只列在回复里，不改文件。

## 步骤

以下是默认模式。

1. 准备基础环境。从这条 Story 和它指向的技术方案确定要改的 `src/<repo>/`。看不出来要改哪个仓时先问人。对每个仓按 `git-worktree` 做：确认默认分支相对远端是否最新，不是则快进更新，然后创建 `feature/<milestone>/<name>` 和 `.worktrees/<repo>/<milestone>-<name>/`。一条 Story 改多个仓时，每个仓各准备一次，用同一条分支名。`src/<repo>/` 原检出不切到 feature 分支。更新失败或工作区不干净时停止，不写 spec，不写代码。
2. 在这套最新代码上写 spec。spec 与该 Story 放在同一目录，文件名是 Story 文件名去掉 `.md` 再加 `-spec.md`。复制 `.workspace/standards/templates/story-spec.md`。依据是这条 Story、它指向的技术方案，以及刚更新过的代码。
3. spec 写清实现范围、本 Story 要守的架构约束，以及自动化测试用例。用例覆盖这条 Story 的验收和失败分支，层级是单元、集成，或功能。给人执行的测试计划和报告仍由 `quality` 写。
4. 写完 spec 先看断点。任务里没有来源时，有断点就停下来问人，不写代码。来源是 `loop-run` 时，把断点写成决策后继续。没有断点就在已经建好的 worktree 里继续。
5. 在 worktree 里同步实现业务代码和对应的测试代码。同一轮写完，不先交一版没有这些测试的业务代码。遵守 `architecture.md`、`layers.md` 和 `docs/project-standards/`：Java 领域不依赖 Web、ORM 和适配器实现，并带上架构测试；Vue 不把服务端业务规则写成另一套权威。项目规范与默认规矩冲突时，以项目规范为准。
6. 跑各仓 README 中的测试。本 Story 改到的前端和后端都能在本地启动、且不依赖拉不起来的外部系统时，按 README 启动这些服务，跑通 spec 里的功能测试。数据库、缓存、消息队列按 README 能在本地拉起的，拉起来再测。依赖拉不起来的外部系统时，只跑本机可测的单元和集成，缺口写入决策记录。做到一半发现文档和代码不一致、而本 Story 不改它时，在本 Story「决策记录」加一行：本次不处理，以及差在哪里。这不是架构决策，不要写成 ADR。
7. 测试通过后，按 `git-worktree` 推送该分支并清理本地 worktree。失败则修，不要推远端。不要创建 MR，不要合并主分支。Workspace 里的 spec 和决策记录用 `git-submit`，推当前分支前要人同意。

## 结束

本 Story 的服务仓分支已在远端，可评审。人合入主分支后，把该 Story 的 `status` 改为 `done`；明确不做则改为 `dropped`。整个迭代的文档同步留给 `sync-feature`，不要在这里做。

机器衔接：开始前跑 `.workspace/scripts/check-handoff.sh <milestone> <name> dev-run`。只做 `status: approved` 的那一条。质量环可以同时写测试计划，不必等本步结束。
