---
name: fu-loop-run
description: 按依赖顺序自动实现一个 feature 里全部已批准的 Story，或指定的 Story 清单。启动及每条 fu-dev-run 前先拉最新代码，每一条交给一个 subagent。进度写在 decisions/dev-loop-run.md，中断后可接着做。
---

# 自动实现多条 Story

## 何时用

人点名 `fu-loop-run`，并给出一个 feature：`features/<milestone>/feature_<name>/`。也可以同时给出这个 feature 里的 Story 清单。

没给清单时，做该 feature 里每条 `status: approved` 的 Story。给了清单时，只做点名的那些，而且它们也必须是 `approved`。`done` 和 `dropped` 跳过。`draft` 和 `ready-for-review` 不实现，也不要把它们改成 `approved`。

开发环里一次做一条仍用 `fu-dev-run`。本 Skill 只是按依赖把多条串起来。

## 先拉最新代码

启动 `fu-loop-run` 之前，先在 Workspace 根拉取当前分支最新代码（`git pull --ff-only`；当前分支没有上游时先 `git fetch` 确认），确保读到的是最新的 Story、业务方案与技术方案。Workspace 工作区不干净、不能快进，或本地有未推送提交时停止，不要 `reset --hard`，不要 `--force`。

在派发第一条 subagent 之前，检查本迭代的 `decisions/dev-runtime.md`：

- 若文件**不存在**：**无需向人提问，父流程直接自动执行一次 `fu-runtime-check`** 扫描涉及代码库并落盘 `decisions/dev-runtime.md`（避免后续每条 subagent 重复扫描）。
- 若文首 `status` 为 `ready` 或 `partial`：直接开始按依赖派发 subagent，各 subagent 的 `fu-dev-run` 直接复用其中的启动、测试命令与测试边界声明。
- 若文首 `status` 为 `blocked`：停止并输出待修复清单，等环境就绪后再批量执行。

之后每条 Story 在交给 subagent 执行 `fu-dev-run` 时，都要先按 `fu-git-worktree` 拉取相关服务仓的最新代码（`git fetch` 并快进默认分支；若远端已有 `feature/<milestone>/<name>`，检出 worktree 后也要先快进拉取 `origin/feature/<milestone>/<name>` 最新提交），再写 spec、用例和业务代码。

## 进度

进度文件是 `features/<milestone>/feature_<name>/decisions/dev-loop-run.md`（若已有旧名 `decisions/loop-run.md` 则接着用），从 `.workspace/standards/templates/dev-loop-run.md` 复制。父流程在启动 subagent 之前就把文件写好。人看这份文件就知道当前做到哪一条。进程停了，文件还在。

开始时：

- 没有这份文件：按顺序写全队列。待做的标「待做」，本轮不做的标「跳过」并写明原因。状态写「进行中」，当前先空着。
- 已有文件且状态是「进行中」或「已停止」：接着做。人这次给的范围和文件里的范围不一致时停止，请人决定接着原进度，还是明确要求重开。
- 状态已是「已完成」：停止并告诉人。人明确要求重开时，先把现有文件改名为 `dev-loop-run-<更新时间>.md`，再写一份新的 `dev-loop-run.md`。

恢复时从第一条「进行中」或「已停止」的 Story 做。没有这两种时，做第一条「待做」。标成「已实现」或「跳过」的不重做。

每次改文件都更新「更新时间」和「当前」。交给 subagent 之前，把该行改成「进行中」，「当前」写成这条 Story。subagent 还没返回时文件停在这里，就是死在这一条。返回后把该行改成「已实现」或「已停止」，并写上分支或原因。全部行都是「已实现」或「跳过」时，状态改成「已完成」，当前清空。

## 顺序

按各 Story 的「依赖」排序。前置已是 `done` 或 `dropped`，或者本轮已经实现并推送，才做下一条。循环依赖沿用 `fu-dev-run`：先做能对着约定打桩的那一条，生产方完成后再换成真实实现。说不出桩住什么时停止，请人改拆分。

点名的 Story 依赖一条不在清单里、且还没 `done` 或 `dropped` 的 Story 时，能命名桩就打桩并记录，然后继续。不能命名就停止。

## 每一条怎么做

父流程只排顺序、收结果、决定下一条或停止。每一条 Story 的 `fu-dev-run` 交给一个新的 subagent，一条一个。当前工具没有 subagent 时停止，不要在父流程里把多条 Story 做完。

交给 subagent 的只有：feature 路径、这一条 Story 的路径、相关仓的 `feature/<milestone>/<name>` 是否已经推送过，以及来源 `fu-loop-run`。来源必须写在任务里。subagent 只做这一条，走 `fu-dev-run` 的默认步骤：先拉最新代码并准备基础环境、先生成自动化测试用例（单元/集成/功能）、再实现业务代码、开发完成后验证这些用例，通过后才推远端。断点按来源 `fu-loop-run` 记成决策后继续。不要走 `--dry-run`，不要做其他 Story。

同一条分支上一条接一条。本轮该仓已经推过 `feature/<milestone>/<name>` 时，告诉 subagent 接着这条分支做，按 `fu-git-worktree` 里「远端已有该分支」处理并先快进拉取 `origin/feature/<milestone>/<name>` 最新提交。不要从默认分支重新建一条。

subagent 结束后，父流程只保留它的结果：已实现并推送，或停止及原因；本条自动决策；推送的分支名。不把 subagent 的实现过程留在父流程里。

## 遇到问题

单独点名 `fu-dev-run` 时，断点停下来问人。本 Skill 里不要停。subagent 遇到安全、破坏性变更、契约变化、与验收冲突、缺了会影响验收的信息时，选一个做法继续实现：不改已批准的验收和设计正文，不做破坏性操作。选择、谁做的、理由写入这条 Story 的「决策记录」，谁做的写 AI。父流程再追加到进度文件的「记录」。这条做完后继续下一条。

多种做法都满足现有验收时，同样由 subagent 选一种并记录，不要问人。

这些情况仍停止，不替人做决定：

- 说不出要桩住什么
- 代码库工作区不干净、不能快进，或本地有远端没有的提交

停止前先把进度文件写成：该行「已停止」，状态「已停止」，「当前」仍是这条 Story，原因写在说明和「记录」里。不要 `reset --hard`，不要 `--force`。后面还没做的 Story 保持「待做」。再次点名 `fu-loop-run` 就从这条接着做。

## 结束

列出本轮已实现、跳过和停在哪一条。服务仓分支已推送，可评审。不创建 MR，不合并主分支。Story 的 `status` 保持 `approved`，等人合入后再改为 `done`。整个迭代的文档同步留给 `fu-sync-feature`。

机器衔接：开始前跑 `.workspace/scripts/check-handoff.sh <milestone> <name> fu-loop-run`。至少要有一条 `approved` 的 Story。

读取 Feature 类型与 stories/delivery-plan.md（如有），按责任 AC 核对集成和清理范围。技术卡使用已确认的技术目标代替 BA。排除交付计划、README 和 *-spec.md，不能将其作为 Story。按 check-handoff.sh 判断门禁。
