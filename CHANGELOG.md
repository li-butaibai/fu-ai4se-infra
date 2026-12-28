# 变更记录

仓库根 [`VERSION`](VERSION) 是 Infra 版本。Workspace 里 `.workspace/harness/fu-ai4se-infra.json` 的 `version` 与它对齐时，表示托管区来自这一版。

## [0.1.36] - 2026-12-28

- 加固开发环推送前质量关口：新增默认工程规范 `.workspace/standards/code-review.md`（同步登记到 `standards/README.md` 与 `verify-workspace.sh`），包含：
  - **7 维度推送前结构化 Code Review 自审清单**：契约与错误码对齐（对照 `tech-api.md`）、架构与分层边界、安全与权限边界、事务/并发/幂等、边界与异常处理、自动化测试有效性、Diff 整洁度；
  - **数据库迁移（DDL / 数据变更）护栏**：强制向后兼容「先扩后缩」、大表与锁表风险评估、禁止改历史迁移脚本与写明回滚策略；凡破坏性或不可逆 DDL 一律走断点（`fu-loop-run` 禁止静默放行破坏性迁移）。
- 更新 `fu-dev-run`（在测试全绿与 `git push` 之间新增步骤 7 自审关口，有阻塞项修复后重跑全部测试）、`fu-loop-run`、`dev-story-spec.md`（增加「推送前自审与 DB 迁移检查」记录区）与导航 `AGENTS.md` 门禁。

## [0.1.35] - 2026-12-28

- 新增 Qabirc 宿主工作区无损共存支持（检测到 `.qabirc/workspace.yaml` 自动进入 `qabirc` 宿主模式，原有 `standalone` 模式保持 100% 兼容）：
  - **保护宿主 `AGENTS.md`**：`qabirc` 模式下不覆写根 `AGENTS.md` / `docs/agents.md`，改将导航写入 Qabirc 官方扩展文件 `AGENTS.local.md`，`CLAUDE.md` 与 `.cursor/rules/ai4se.mdc` 通过 `{{NAV_FILE}}` 占位符自动指向对应导航。
  - **Skills 逐项软链投影**：当 `.claude/skills` 或 `.cursor/skills` 已是真实目录或处于 `qabirc` 模式时，按 `fu-*` 逐项创建软链（并同步投影至 `.agents/skills/fu-*`），彻底修复 `ln -sfn` 在已有真实目录内生成损坏嵌套软链的问题，完整保留宿主原有 Skill。
  - **`upgrade.sh` 保护 `.agents/skills/`**：仅在非 `qabirc` 宿主且存在旧版 `.agents/harness/ai4se-infra.json` 迁移残留时才清理旧 `.agents/` 目录，绝不误删 Qabirc 原生 Skills。
  - **`.gitignore` 幂等追加托管忽略块**：自动追加 `.workspace/`、`.cursor/`、`/CLAUDE.md`、`/AGENTS.local.md`、`features/**/worktrees/`（不忽略 `/AGENTS.md`），防止 Qabirc `git.auto_commit` 误提交托管文件。
  - **兼容 `repos/` 服务仓目录**：在 `.workspace/harness/project.json` 记录 `host` 与 `reposDir`（已有 `repos/` 时不强建重复 `repo/`），同步适配 `verify-workspace.sh`、`AGENTS.md`（`{{REPOS_DIR}}`）与 `fu-git-worktree`。
- 在 `installer/tests/install-smoke.sh` 补齐 Qabirc 宿主共存安装与升级冒烟验证。

## [0.1.34] - 2026-12-28

- `fu-ops` 启动排查时先向人询问并确认线上对应的发布分支或 Tag（如 `release/*`、生产分支或线上 Tag），**问题调研与根因分析一律基于该指定发布版本源码进行**（而非最新开发主干）；确认需要改代码修复时再确认修复基线及是否回流其他分支，不自行猜测；同步更新 `ops-incident.md` 模板记录调研与修复基线。
- 升级 `fu-git-worktree` 通用支持指定基线：常规迭代默认用 `origin/HEAD`，若人或 feature `README.md` 指定了 `release/*` 分支或 Tag，无需切换 `repo/<repo>/` 原检出即可在 `git fetch --tags` 后直接基于 `origin/<指定基线>`（或 Tag）拉出 `feature/<milestone>/<name>`（或 `fu-ops` 的 `hotfix/<date>-<slug>`）独立 worktree；同步更新 `fu-start-feature` 与 `catalog.json`。

## [0.1.33] - 2026-12-28

- 本项目托管的全部 16 个 Skill 统一增加 `fu-` 前缀（取中国传统文化中的「福」）：`fu-start-feature`、`fu-research`、`fu-ba-drill-me`、`fu-ba-solution-design`、`fu-ba-ux-design`、`fu-technical-design`、`fu-split-stories`、`fu-dev-run`、`fu-loop-run`、`fu-quality`、`fu-ops`、`fu-sync-feature`、`fu-context`、`fu-git-submit`、`fu-git-worktree`、`fu-add-repo`。
- 同步更新 `installer/catalog.json`、导航 `AGENTS.md` / `CLAUDE.md`、全部 Skill 交叉引用、模板与脚手架说明、`check-handoff.sh`、`check-prototypes.sh` 与 `verify-workspace.sh`（覆盖全部 16 个 `fu-` Skill）。
- `upgrade.sh` 升级时自动清理改名前的 15 个旧托管 Skill 目录，避免已安装 Workspace 在 Claude Code / Cursor 中出现新旧重复 Skill。
- `fu-loop-run` 增加「先拉最新代码」要求：启动前先在 Workspace 根 `git pull --ff-only` 确保读到最新 Story 与设计；每条 Story 的 subagent 执行前按 `fu-git-worktree` 拉取服务仓最新代码；同时补齐 `fu-git-worktree` 在本地与远端均已有 `feature/<milestone>/<name>` 分支时，检出 worktree 后必须快进对齐 `origin/feature/<milestone>/<name>` 最新提交的规则。
- 其余单步 Skill（及 `AGENTS.md` 门禁）统一增加执行前同步检查：开始前先 `git fetch` 与 `git status` 判断 Workspace（及涉及的 `repo/<repo>/`）是否有远端更新或本地未提交改动，先告知现状并询问人是否同步最新代码，经人同意后再快进拉取，不丢本地改动（`fu-dev-run` 在 `fu-loop-run` 派发时仍不提问直接拉取）。

## [0.1.32] - 2026-12-27

- 新增通用外部与竞品调研 Skill `fu-research` 与报告模板 `research-report.md`（可选，不改变后续门禁）：服务业务方案、信息架构/交互与外部技术方案启发。
- `fu-research` 采用两段式（默认先确认分档参考对象与对比维度再开搜，`--no-pause` 不中断）；迭代内落在 `decisions/research-<topic>.md`，跨迭代落在 `docs/intake/research-<topic>.md`；强制来源链接与日期、不可信源防注入、事实/厂商自称/推断/建议分离、每对象必填「不建议照搬的点」，并收口产出备选思路与可供 `ba-drill-me` 追问客户的盲区清单。
- 升级 `technical-design` 并将技术方案统一拆为四份独立文档（`tech-overview.md`、`tech-domain.md`、`tech-database.md`、`tech-api.md`，无改动项不建并在 `tech-overview.md` 标无）：要求先读 `repo/` 现有代码与 `architecture.md`/`layers.md`；明确模块边界与禁循环依赖；拆分写路径务实 DDD 领域层（聚合根、领域不变量、命令与事务、出站端口，明确领域对象与数据库表/PO 分离、不机械 1:1 对应、转换留在出站适配器，支持边缘能力显式减层）、读路径 CQRS 查询模型与持久化表结构（接住业务消亡口径）；增加按需 Mermaid UML 图（`flowchart`、`classDiagram`、`stateDiagram-v2`、`sequenceDiagram`、`erDiagram`）与跨文件一致性「写完自检」。
- 全量统一 Workspace 产出文档与 `.workspace/standards/templates/` 模板文件名前缀规范（写入 `standards/naming.md`）：`ba-`、`tech-`、`dev-`、`qa-`、`ops-`、`research-`；同步各 Skill、脚手架说明、`verify-workspace.sh`、`check-prototypes.sh`（兼容旧名 `prototypes/index.md`）与 `upgrade.sh`（自动清理改名前的旧托管模板）。

## [0.1.31] - 2026-12-27

- `ba-ux-design` 升级为两段式并补齐页面完整性校验：新增 `ui-prototype-index.md` 模板，第一段先产出 `prototypes/index.md`（信息架构：导航与入口、页面层级与跳转、功能合并与信息承载；以及每个 `## 功能：` 对应的页面清单），默认停下等人确认后再逐页画原型（带 `--no-pause` 时不中断一次画完），并补齐「写完自检」。
- 新增托管校验脚本 `.workspace/scripts/check-prototypes.sh`（支持 `--ia-only` 第一段校验与全量校验）：自动校验信息架构非空、业务方案功能全覆盖、禁止把有界面操作的功能标成 `无界面`、说明与 HTML 真实落盘、以及 HTML 页间相对跳转无死链。

## [0.1.30] - 2026-12-27

- 收紧 `ba-solution-design` 业务/技术边界：核心业务对象只写中文业务属性名与业务口径，不写数据库列名、英文键名和数据类型；生命周期的「消亡」只写业务口径（能否恢复、历史引用如何展示、同名能否重建，或永久保留），不写软删/物理删等存储实现，并纳入送审前自检。

## [0.1.29] - 2026-12-26

- `dev-run` 在写业务代码之前先生成本 Story 的自动化测试用例，开发完成后再验证，通过才结束、才推远端。
- 统一测试口径：层级只写「单元」「集成」「功能」（API 测试落在集成：入站适配器与持久化端口），按验收和失败分支覆盖，不设行覆盖率门槛；具体框架和命令以各服务仓 README 为准。
- `ba-solution-design` 模板与自检增加核心业务对象生命周期（生成 / 使用 / 消亡）核对：每阶段必须落到本方案「功能：」节、「现有能力」、「外部提供」或「本次不做」，无状态对象也需写清；缺阶段或落点悬空时保持 `draft`。

## [0.1.28] - 2026-12-26

- Story 在验收之前写「作为…我想要…以便…」。User Story 和 Tech Story 都写。角色、动作或价值为空则保持 `draft`。
- `split-stories` 必须满足 INVEST 和 DoR。有一条不过就保持 `draft`，不标 `ready-for-review`。
- 技术方案为每个跨过 API 的失败分支写稳定错误码。业务方案有失败分支而这里没有对应错误码时保持 `draft`。
- `dev-run --dry-run` 只列出未定的业务决策和设计决策，不检查 `approved` 或前置是否 `done`。人补充后只改指出的小节，不接着执行 `dev-run`。

## [0.1.27] - 2026-12-26

- 业务方案模板在需求背景之前增加业务背景，并增加功能列表、核心业务对象定义、状态与转移。
- 属性和状态仍有「待定」，或把删除、禁用、状态、数据归属、必填挂到技术方案时，`ba-solution-design` 保持 `draft`。表结构、token 实现、响应封装仍留到技术方案。

## [0.1.26] - 2026-12-23

- 工程名由 `AI4SE Infra` 改为 `fu-ai4se-infra`（清单改为 `.workspace/harness/fu-ai4se-infra.json`，升级时自动迁移旧版 `ai4se-infra.json`）。
- 代码库目录由 `src/` 改为 `repo/`。`add-repo`、导航与门禁同步更新。
- 服务仓 worktree 落在对应 feature 的 `features/<milestone>/feature_<name>/worktrees/<repo>/`，不再用根目录 `.worktrees/`。

## [0.1.25] - 2026-12-21

- 单独点名 `dev-run` 时，断点仍停下来问人。`loop-run` 交给 subagent 的任务里写明来源 `loop-run`，断点记成决策后继续。没写来源就按单独点名处理。说不出桩或代码库不能快进时仍停止。

## [0.1.24] - 2026-12-21

- `loop-run` 把队列和当前 Story 写在 `decisions/loop-run.md`。每条开始前就标成进行中。进程中断后，再次点名从第一条未完成的 Story 接着做。

## [0.1.23] - 2026-12-21

- `loop-run` 里每一条 Story 的 `dev-run` 交给一个新的 subagent。父流程只排顺序和收结果。没有 subagent 时停止，不在父流程里把多条做完。

## [0.1.22] - 2026-12-21

- 新增 `loop-run`。指定一个 feature，或该 feature 里的 Story 清单，按依赖顺序自动实现。实现中的取舍由 AI 决定，写入 Story 决策记录和 `decisions/loop-run.md`。安全、破坏性变更、改验收、说不出桩、代码库不能快进时停止。不创建 MR，不把 Story 改成 `done`。

## [0.1.21] - 2026-12-21

- `dev-run` 增加 `--dry-run`。只检查现在写 spec 会遇到哪些断点，并列出缺什么、要改 Story 或设计的哪一节。不写 spec，不改文件，不建 feature 分支，不改代码。

## [0.1.20] - 2026-12-21

- 开发环 Skill 由 `dev-story` 改名为 `dev-run`。`check-handoff` 和上下游引用使用新名字。

## [0.1.19] - 2026-12-21

- 开发一条 Story 前先准备基础环境。要改的代码库核对默认分支是否已是远端最新，不是则快进更新，再创建 feature 分支和 worktree。不能快进或工作区不干净时停止。spec 和代码都在这套最新代码上进行。

## [0.1.18] - 2026-12-21

- `dev-story` 先依据 Story 和技术方案写 spec，其中包含自动化测试设计。没有断点就在同一轮实现业务代码和测试代码，并遵守架构规范。前后端都能在本地启动、且不依赖拉不起来的外部系统时，启动服务跑功能测试。测试通过后才推远端。

## [0.1.17] - 2026-12-21

- 去掉 `docs/pending-sync/`。做 Story 时撞见、本次又不改的文档差距，记在该 Story 的决策记录里，不写成 ADR。没有正在做的 Story 时，用 `context` 直接改已沉淀的 `docs/`。已有该目录的 Workspace 升级时不会删除。

## [0.1.16] - 2026-12-21

- `ba-ux-design` 读 `docs/project-standards/vi.md`，并对照现有界面实现。VI 未定义时先问人：先写 VI，或本轮只按现有实现来画。

## [0.1.15] - 2026-12-21

- `ba-solution-design` 送到人审前自检完整性和合理性。差距要覆盖客户确认要补的项，每个功能五段都要有内容，并且方案是在现有能力上补差距。不通过则保持 `draft`。

## [0.1.14] - 2026-12-21

- 新增 `ba-drill-me`，并收掉单独的 `ba-grill`。先把含糊诉求问清楚，再基于现有能力向客户提问，把确认要补和明确不做的需求记入 `decisions/drill-notes.md`。客户未确认的不算需求。

## [0.1.13] - 2026-12-21

- `split-stories` 识别 Story 之间的依赖。有依赖时在边界约定下游只用的输入、事件或接口，不把上游内部实现写进下游验收。
- 这份依赖就是实现顺序。`dev-story` 一次做一个，前置未完成则不做。以后用 loop 做完本 feature 的全部 Story 时按同一顺序。当前不提供这个 loop。
- 循环依赖用打桩解开。先约定共用的输入、事件或接口，一边对着桩实现，生产方完成后再换成真实实现。

## [0.1.12] - 2026-12-21

- Story 验收改为 Given / When / Then，标题写成 `AC1：`、`AC2：`。User Story 与 Tech Story 用同一结构，一条只写一个可观察结果。
- `split-stories` 按可单独交付的能力拆分。同一块能力里的多个场景写成该 Story 的多条验收。

## [0.1.11] - 2026-12-21

- 业务方案与界面设计拆开。`ba-solution-design` 只写方案；`ba-ux-design` 在方案之后画界面，默认 HTML，部分场景可用 Figma 等。界面不挡住技术方案和拆 Story。
- `ba-solution-design` 写方案前先读现有代码。业务方案第一部分是需求背景，其中写明已经具备的能力，以及本次要补上的差距。

## [0.1.10] - 2026-12-21

- Infra 安装内容改到 `.workspace/`，并写入 Workspace 的 `.gitignore`。`docs/` 只保留用户沉淀的业务上下文、技术上下文和 `project-standards/`。

## [0.1.9] - 2026-12-21

- 代码库目录从 `containers/` 改为 `src/`。
- 新增 `add-repo`：用户要添加代码库时，用 `git submodule add` 挂到 `src/<name>/`。

## [0.1.8] - 2026-12-21

- 新增 `git-worktree`：为 `containers/<repo>/` 创建 `feature/<milestone>/<name>` 和 `.worktrees/` 独立目录，在其中开发并推送分支，然后清理本地 worktree。不创建 MR。

## [0.1.7] - 2026-12-21

- 新增共用 Skill `git-submit`：提交并推送 Workspace 当前分支，包含 add、commit、`pull --rebase`、处理冲突和 push。不合并主分支。

## [0.1.6] - 2026-12-21

- 去掉 `ba-intake`。原始材料由人放入 `docs/intake/` 并自己提交。
- 迭代工作区改为 `features/<milestone>/feature_<name>/`，例如 `features/20270130/feature_activity/`。`check-handoff` 改为接收里程碑和名称。

## [0.1.5] - 2026-12-21

- 五环衔接改由文首 `status` 判定。`scripts/check-handoff.sh <feature-id> [skill]` 查看或检查某一步能不能开始。
- 技术方案要业务设计全部 `approved`；拆 Story 要双设计都 `approved`；开发环要有 `approved` 的 Story；知识环整次同步要每条 Story 为 `done` 或 `dropped`。
- 质量环在 Story 拆出后即可写计划，与开发环并行。运维环不看本迭代进度。

## [0.1.4] - 2026-12-21

- 业务侧单步改为 `ba-intake`、`ba-grill`、`ba-business-design`。
- `technical-design` 明确在需求环内完成，写完才进入 `split-stories`；开发环仍从 `dev-story` 开始。

## [0.1.3] - 2026-12-21

- 单步 Skill 去掉 `loop-` 前缀。`loop-` 只留给整环批量、自动端到端，当前不交付这类 Skill。

## [0.1.2] - 2026-12-21

- `loop-split-stories` 定为需求环最后产出；`loop-technical-design` 与它同属需求环
- 开发环从 `loop-dev-story` 开始

## [0.1.1] - 2026-12-21

对照 ai4se-harness-suite 补齐 harness 工程化能力（目录模型仍按本仓库 Discovery）：

- `installer/catalog.json`：Skill 分组、时机、产出、依赖
- `installer/placeholders.md`：路径约定
- `.agents/verify.sh`：Infra 自检（bash、VERSION/CHANGELOG、skill 名、catalog、占位符、冒烟）
- `install.sh --dry-run` / `--list`
- 新增 `loop-start-feature`、`loop-grill`；安装时写入 `.agents/harness/catalog.json`
- `docs/test-cases/` 细分 e2e / manual / smoking / dev-self / reports
- Infra 侧安装说明 Skill：`.agents/skills/install-ai4se-infra`

## [0.1.0] - 2026-12-21

第一刀实现：安装与升级，以及 Workspace 骨架。

- `install`：创建 Workspace，写入目录、导航、托管规范、Loop 入口 Skill、形状检查；按所选工具投影 Claude Code / Cursor
- `upgrade`：有 `origin` 时先快进拉取；展示变更后由人确认；只覆盖托管区
- **`docs/`** 承载项目整体沉淀；**`feature/<id>/`** 承载迭代进行中上下文；`loop-sync-feature` 在迭代结束同步进 docs
- 自管区（`docs/` 业务正文、`feature/`、`containers/` 等）首次只铺说明，再次安装或升级不覆盖
- 默认工程规矩按务实六边形 + 读写分离（CQRS），栈为 Java 与 Vue
