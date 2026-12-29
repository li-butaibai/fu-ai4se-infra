# {{PROJECT_NAME}}

本文件只做导航。规范、设计和事实都在下面的目录里，按当前任务打开对应的那一份，不要把整个仓库读进会话。

Infra {{INFRA_VERSION}}。已投影工具：{{TOOLS}}。

## 两层上下文

| 层 | 目录 | 含义 |
|---|---|---|
| 项目整体 | `docs/` | 已沉淀、跨迭代仍有效的上下文 |
| 当前迭代 | `features/<milestone>/feature_<name>/` | 进行中的设计、Story、原型、决策；结束后再同步进 `docs/` |

## 按任务打开

| 正在做 | 只读 |
|---|---|
| 客户原始材料 | `docs/intake/` |
| 本迭代业务设计 / 原型 / Story | `features/<milestone>/feature_<name>/` 下对应子目录 |
| 本迭代技术方案 | `features/<milestone>/feature_<name>/technical/` |
| 一个 Story 的开发 | 该 Story 文件，以及它指向的本迭代切片 |
| 已沉淀的整体背景 | `docs/business/`、`docs/technical/` |
| 默认工程规矩 | `.workspace/standards/` |
| 本项目额外规矩 | `docs/project-standards/`（冲突时以这里为准） |
| 本迭代测试计划 / 用例 | `features/<milestone>/feature_<name>/qa/` |
| 测试报告 / 长期回归用例 | `docs/test-cases/reports/`、`docs/test-cases/cases/` |
| 线上问题 | `docs/ops/` |
| 服务代码 | `repo/<repo>/` 与该仓 README |

## 五环

需求环：`fu-start-feature` →（可选 `fu-research` / `fu-ba-drill-me`）→ `fu-ba-solution-design` → `fu-technical-design` → `fu-split-stories`。界面用 `fu-ba-ux-design`，在业务方案之后单独做，不挡住技术方案和拆 Story。默认画成可打开的 HTML，也可以是 Figma 等。原始材料由人放入 `docs/intake/` 并自己提交；`fu-research` 产出的外部/竞品调研同样仅作参考输入，不等于已批准需求。

| 环 | 何时能开始 | 依据 |
|---|---|---|
| 需求环 · 技术方案 | 业务方案文首都是 `approved` | 人审，AI 不自批 |
| 需求环 · 界面 `fu-ba-ux-design` | `business/` 里已有方案文件 | 先出信息架构与清单（默认等确认，`--no-pause` 不中断）；不挡住技术方案和拆 Story |
| 需求环 · 拆 Story | 业务设计与技术方案都是 `approved` | 同上 |
| 开发环 · 环境检查 `fu-runtime-check` | feature 目录已建（缺失时自动触发） | 扫描涉及代码库本地 runtime 并落盘 `decisions/dev-runtime.md`；`fu-dev-run` / `fu-loop-run` 缺该文件时无需询问直接自动执行 |
| 开发环 `fu-dev-run` | 有 Story 为 `approved` | 一次一条。`--dry-run` 只列未定的业务和设计决策 |
| 开发环 `fu-loop-run` | 有 Story 为 `approved` | 每条 `fu-dev-run` 一个 subagent。进度在 `decisions/dev-loop-run.md`，可接着做 |
| 质量环 `fu-qa-design` | Story 已拆出且不再是 `draft` | 并行写计划与 API/功能全量再验用例；执行报告等测试环境 |
| 质量环 · 静态扫描 `fu-qa-scan` | `qa/` 已有 `qa-cases-*.md` | 可选；基于测试用例对 feature 实现代码做只读静态扫描，识别潜在 Bug 落盘 `qa/qa-scan-report.md` |
| 运维环 `fu-ops` | 线上事件 | 不看本迭代进度；改代码仍走 `fu-dev-run` |
| 知识环 `fu-sync-feature` | 每条 Story 都是 `done` 或 `dropped` | 零散写回用 `fu-context` |

看门禁：`.workspace/scripts/check-handoff.sh <milestone> <name>`。只问一步：再加 Skill 名，开着退出 0，关着退出 1。

Skill 在 `.workspace/skills/`，清单见 `.workspace/harness/catalog.json`，全部统一以 `fu-` 开头。单步由人点名一次做一步；业务侧单步用 `fu-ba-` 前缀；`fu-loop-` 前缀表示整环批量、自动端到端，当前提供 `fu-loop-run`。

提交 Workspace 用 `fu-git-submit`：add、commit、`pull --rebase`、处理冲突、push。它不合并主分支。

改 `repo/<repo>/` 用 `fu-git-worktree`：建 `feature/<milestone>/<name>` 分支和本 feature 下的 `worktrees/<repo>/`，在其中开发和测试，推送分支后清理本地 worktree。MR 由人提交。

用户要添加代码库时用 `fu-add-repo`，以 submodule 挂到 `repo/<name>/`。

## 门禁

- 执行前同步代码：`fu-loop-run` 启动前直接拉取 Workspace 最新代码（`git pull --ff-only`），且每条 Story 执行前按 `fu-git-worktree` 拉取服务仓最新代码；**其他单步 Skill** 开始前先 `git fetch` 判断 Workspace（及本次涉及的 `repo/<repo>/`）是否需要更新、检查本地是否有未提交改动，告知现状并**询问人是否同步最新代码**，经人同意后再快进拉取（不 `reset --hard`、不 `--force`、不丢未提交改动）
- 形状：`.workspace/scripts/verify-workspace.sh`
- 五环衔接：`.workspace/scripts/check-handoff.sh <milestone> <name>`
- 原型完整性：`.workspace/scripts/check-prototypes.sh <milestone> <name>`
- 推远端前：被改服务仓 README 所写自动化测试全部通过
- 禁止自动合并主分支
- 不要手改 `.workspace/standards/`；本项目规范写 `docs/project-standards/`
- 不要把未同步的 `features/` 半成品当成 `docs/` 整体真理

## 状态

设计与 Story：`draft` → `ready-for-review` → `approved`。迭代内 `approved` 用于进入下一门禁；写入 `docs/` 还要经过迭代结束同步。
