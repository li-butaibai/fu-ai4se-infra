---
name: fu-dev-run
description: 按依赖顺序一次实现一个 Story。默认先准备环境，先生成自动化测试用例（单元/集成/功能），开发完成后再验证，通过才结束。--dry-run 只列出未定的业务决策和设计决策，不写 spec，不改代码。
---

# 开发一个 Story

## 何时用

需求环已用 `fu-split-stories` 收口。同一会话只处理一个 Story。开发环从本 Skill 开始。

先读各 Story 的「依赖」。前置 Story 还不是 `done` 或 `dropped` 时，不做这一条。多条都已 `approved` 时，先做没有未完成前置的那一条。循环依赖时，先做能对着约定打桩的那一条，生产方完成后再换成真实实现。说不出桩住什么时停止，请人改拆分。一次做完本 feature 的多条 Story 时用 `fu-loop-run`，顺序与此相同。

## 读什么

单独点名时（含 `--dry-run`），开始前先对 Workspace 与涉及的 `repo/<repo>/` 执行 `git fetch` 并检查 `git status`：判断远端是否有更新、本地是否有未提交改动；需要更新或存在未提交改动时先告知并询问人是否同步最新代码，经人同意后再快进拉取，不丢本地改动。来源是 `fu-loop-run` 时不向人提问，直接按 `fu-git-worktree` 拉取最新代码，工作区脏或不能快进则停止。

该 Story、它指向的本迭代技术方案、相关服务仓 README、本迭代的 `decisions/dev-runtime.md`（若已通过 `fu-runtime-check` 生成）、`.workspace/standards/`（`architecture.md`、`layers.md`、`test.md`、`security.md`，以及本 Story 涉及的 `ddd.md` / `api.md` / `database.md`）与 `docs/project-standards/`。需要整体背景时再读 `docs/` 已沉淀部分。

## 调用

人不带参数时走默认模式。带 `--dry-run` 时只做检查，不写 spec，不落地。

断点是：安全、破坏性变更、契约变化、与验收冲突、缺了会影响验收的信息。

- 单独点名时，没有断点就先决策并写入本迭代 `decisions/` 或 Story 内决策表，结束后一次交人复核。有断点就停下来问人，不写代码。
- subagent 只看任务里写明的来源。来源是 `fu-loop-run` 时，断点不向人提问。选一个不改已批准验收、也不做破坏性操作的做法，写入本 Story 的决策记录，然后继续实现。任务里没有来源时，按单独点名处理。
- `--dry-run` 不走下面的默认步骤。规则见下一节。

## dry-run

人调用 `fu-dev-run --dry-run` 时用这一节，不执行下面的默认步骤。单独点名的正式 `fu-dev-run`，以及 `fu-loop-run` 里断点如何停或记决策，仍按上面的调用约定。

只列出还没定的业务决策和设计决策。不检查文首是不是 `approved`，也不检查前置 Story 是不是 `done`。

1. 读这条 Story、它指向的业务方案和技术方案。依赖只标注：写清下游依赖哪条输入、事件或接口。谁先做由 `fu-loop-run` 按依赖顺序处理。
2. 还没定的决策逐条列出：断在哪、缺什么、要改 Story、业务方案或技术方案的哪一节。没有这类决策时回复「没有未定的业务决策或设计决策」。
3. 只列在回复里。不写 spec，不建分支，不改代码。

人补充了这些决策之后，只改上面指出的 Story、业务方案或技术方案对应小节。改完即停，不接着执行 `fu-dev-run`，不写 spec，不改代码。

## 步骤

以下是默认模式（`--dry-run` 不走本节，也不自动执行 `fu-runtime-check`）。

0. 检查运行环境文档。若本迭代 `features/<milestone>/feature_<name>/decisions/dev-runtime.md` **不存在**，**无需向人提问，直接自动执行 `fu-runtime-check`** 扫描涉及代码库并落盘 `decisions/dev-runtime.md`。若探测结果为 `ready` 或 `partial`，直接继续下一步；若为 `blocked`（或已有文件为 `blocked`）：单独点名时按 `fu-runtime-check` 逐步引导用户完善并复测后再继续，来源是 `fu-loop-run` 时落盘阻塞清单并停止。
1. 准备基础环境。从这条 Story 和它指向的技术方案确定要改的 `repo/<repo>/`。看不出来要改哪个仓时先问人。对每个仓按 `fu-git-worktree` 做：确认默认分支相对远端是否最新，不是则快进更新，然后创建 `feature/<milestone>/<name>` 和本 feature 下的 `worktrees/<repo>/`。一条 Story 改多个仓时，每个仓各准备一次，用同一条分支名。`repo/<repo>/` 原检出不切到 feature 分支。更新失败或工作区不干净时停止，不写 spec，不写用例，不写代码。
2. 在这套最新代码上写 spec。spec 与该 Story 放在同一目录，文件名是 Story 文件名去掉 `.md` 再加 `-spec.md`（如 `dev-story-001-rule-spec.md`）。复制 `.workspace/standards/templates/dev-story-spec.md`。依据是这条 Story、它指向的技术方案，以及刚更新过的代码。spec 写清实现范围和本 Story 要守的架构约束。
3. 先生成要验证的自动化测试用例，再写业务代码。用例落在要改的 `repo/<repo>/` 里，并记进 spec 的「自动化测试」。层级只写「单元」「集成」或「功能」：单元测领域不变量和命令路径上的失败分支（对着领域和应用层写）；API 测试落在集成（入站适配器与持久化端口）；功能测试在改到的前后端都能本地启动且不依赖拉不起来的外部系统时写，请求打到真实接口（改了界面时用浏览器自动化）。覆盖按验收和失败分支算，一条验收或一个失败分支至少有一条对得上的用例，没有行覆盖率门槛。遵守 `test.md` 的用例设计原则与反模式红线（覆盖边界值、非法状态转移、越权与幂等；断言可观察结果与稳定错误码；禁止 Mock 被测对象自身、只验调用次数、用 `Thread.sleep` 或 `@Disabled`/`.skip` 放水）。给人执行的测试计划和用例仍由 `fu-qa-design` 写到本迭代 `qa/`（报告归档 `docs/test-cases/reports/`）。这一步不实现业务行为。用例此时可以失败，这次失败不算验证。
4. 用例生成后先看断点。任务里没有来源时，有断点就停下来问人，不写业务代码。来源是 `fu-loop-run` 时，把断点写成决策后继续。没有断点就在已经建好的 worktree 里继续。
5. 在 worktree 里实现业务代码，使第 3 步的自动化用例能够通过。不把用例改弱来迁就实现。用例和已批准验收冲突时，按断点处理。遵守 `architecture.md`、`layers.md`、`ddd.md`、`api.md`、`database.md`、`security.md` 和 `docs/project-standards/`：Java 领域不依赖 Web、ORM 和适配器实现，并带上架构测试；Vue 不把服务端业务规则写成另一套权威；服务端严格校验数据归属与权限，不信前端传入的 `userId`/`tenantId`。项目规范与默认规矩冲突时，以项目规范为准。
6. 开发完成后，按本迭代 `decisions/dev-runtime.md` 与各仓 README 里列出的测试命令验证第 3 步生成的自动化用例并跑全仓约定测试（若此时仍缺少 `decisions/dev-runtime.md`，无需询问直接自动执行 `fu-runtime-check` 生成）。本 Story 改到的前端和后端都能在本地启动、且不依赖拉不起来的外部系统时，按 `decisions/dev-runtime.md` 或 README 启动这些服务再跑 spec 里的功能测试。数据库、缓存、消息队列能在本地拉起的，拉起来再测；若本地环境缺失或服务起不来，自动按 `fu-runtime-check` 定位缺口并逐步引导修复（来源是 `fu-loop-run` 时写入阻塞清单并停止）。依赖拉不起来的外部系统时，沿用 `decisions/dev-runtime.md` 边界或只跑不依赖它的单元和集成测试；跑不了的功能测试写入决策记录，不算通过。做到一半发现文档和代码不一致、而本 Story 不改它时，在本 Story「决策记录」加一行：本次不处理，以及差在哪里。这不是架构决策，不要写成 ADR。
7. 已生成且能在本机执行的自动化用例都通过后，本步才结束。然后按 `fu-git-worktree` 推送该分支并清理本地 worktree。未通过则改业务代码后重新验证，不结束，不推远端。不要创建 MR，不要合并主分支。Workspace 里的 spec 和决策记录用 `fu-git-submit`，推当前分支前要人同意。

## 结束

先生成的自动化用例已在开发完成后验证通过，本 Story 的服务仓分支已在远端，可评审。验证未通过时本步不结束。人合入主分支后，把该 Story 的 `status` 改为 `done`；明确不做则改为 `dropped`。整个迭代的文档同步留给 `fu-sync-feature`，不要在这里做。

机器衔接：开始前跑 `.workspace/scripts/check-handoff.sh <milestone> <name> fu-dev-run`。只做 `status: approved` 的那一条。质量环可以同时写测试计划，不必等本步结束。
