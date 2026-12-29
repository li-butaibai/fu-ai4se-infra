# fu-ai4se-infra 需求 Discovery

状态：**已定稿 v1.2.36**（代码库落点 `repo/`；feature worktree 落在该 feature 的 `worktrees/`）。  
日期：2026-12-15（Asia/Shanghai）  
对照参考：[InspireChina/ai4se-harness-suite](https://github.com/InspireChina/ai4se-harness-suite) v0.4.1 —— **仅作参考，另起 Infra。**

---

## 0. 本阶段目标

对齐范围与边界；不写实现代码。v1.2 以六类工作场景校准端到端过程。

| # | 场景 | 本文 |
|---|---|---|
| 1 | TL 从 Infra 安装并初始化 Workspace | §3、§9、§11 |
| 2 | BA 原始资料入库 → 模块化业务详细设计 → 原型 → 人审 | §4.1 |
| 3 | 技术架构高阶方案 → 线下人审 | §4.2 |
| 4 | 双设计通过后拆 Story → 串行开发 Loop | §4.3 |
| 5 | 质量 Loop：用例/计划/报告/回流 | §4.4 |
| 6 | 运维修复 + 上下文发布；Infra upgrade | §4.5、§4.6、§9 |

---

## 1. 这是什么

fu-ai4se-infra：与业务无关的可安装工程基础设施（Skill、Rules、模板、目录约定、机械门禁、安装/升级脚本）。  
第一期交付方法论文物；**MVP = 绿场项目从 0→1**（项目进入 Phase 2+ 后，**以代码为 as-built 唯一基线**，见 §4.6）。

不是：代码一次性生成器、自建工单/CI/监控产品、多工具文件锁引擎。

---

## 2. 三层与形态

| 层 | 职责 |
|---|---|
| **Infra** | 发方法论；`install` / `upgrade`；托管区可覆盖 |
| **Workspace** | 项目元仓：上下文 + harness；团队共享；从这里开 AI 工具 |
| **Service** | `repo/<repo>/` 下独立 git（submodule）；数量与单体/微服务不写死；**README 自描述**，不按前端/后端/移动端拆父目录 |

---

## 3. Workspace 结构（安装产物）

```
<workspace>/
  AGENTS.md                 # 导航地图 ONLY；由 install 生成，不进 Git
  .workspace/               # Infra 安装内容，gitignore，upgrade 可覆盖
    skills/
    harness/                # 安装清单与版本
    overlay/
    standards/              # 默认工程规矩
    scripts/                # verify、check-handoff、check-prototypes
    local/                  # 个人
  docs/                     # 进 Git：用户沉淀的上下文
    intake/
    business/
    technical/
    project-standards/      # 自管：本项目自定义规范
    test-cases/
    ops/
  features/                 # 迭代进行中的上下文（与 docs 并列）
    <milestone>/            # 里程碑或版本，如 20270130
      feature_<name>/
        business/
        technical/
        stories/
        prototypes/
        decisions/
        qa/                 # 本迭代测试计划与用例；报告与长期回归用例沉淀 docs/test-cases/
        worktrees/          # 本 feature 的服务仓 worktree，不进 Git
  repo/                     # submodule 落点
```

**`docs/` vs `features/`：**

| | `docs/` | `features/<milestone>/feature_<name>/` |
|---|---|---|
| 存什么 | 项目整体、已沉淀、跨迭代仍有效的上下文 | **当前迭代**的设计、Story、原型、决策 |
| 何时写 | 迭代结束后由同步 Skill 写入；ops/test 等日常也可直接写 | 迭代进行中（业务设计→技术方案→拆 Story→开发） |
| 是否团队主线真理 | 主分支上已同步的正文是 | 过程区；未同步前不是整体上下文 |

迭代结束后用人审过的 `sync-feature`（或等价 Skill）把本迭代该留下的内容同步进 `docs/business/`、`docs/technical/` 等；`features/<milestone>/feature_<name>/` 可保留作过程档案，或移入 `features/_done/<milestone>/feature_<name>/`。进行中不要把半成品直接当 `docs/` 主线。

**上下文预算**：`AGENTS.md` 只导航。开发时优先加载 **当前 `features/<milestone>/feature_<name>/` 的单个 Story** + 它指向的切片；需要整体背景时再读 `docs/` 已沉淀部分。禁止默认全量。

**产物状态**：`raw` → `draft` → `ready-for-review` → `approved`。迭代内批准用于进入下一门禁；**写入 `docs/` 整体上下文**还要经过迭代结束同步。

**`intake/` vs `features/`**：`intake/` 是人自己放入并提交的客户原始材料，没有对应 Skill。`features/<milestone>/feature_<name>/` 是一个 feature 的工作区。两者都不是已同步的整体真理。做 Story 时撞见、本次又不改的文档差距，记在该 Story 的决策记录里。没有正在做的 Story 时，用 `context` 直接改 `docs/`。

**`.workspace/standards/`（Infra → Workspace）**：install 写入，upgrade 可覆盖，不要手改，并且整个 `.workspace/` 不进 Git。克隆 Workspace 后要再跑一次 install，才会有 Skill 和默认规矩。首期预置：

```
standards/
  architecture.md   layers.md   naming.md   test.md   adr.md
  templates/
```

本项目已沉淀的 API、库表、集成与已采纳决策在 **`docs/technical/`**；进行中的方案先写在 **`features/<milestone>/feature_<name>/technical/`**。

**两层规范：**

| 层 | 位置 | 谁维护 | 升级 |
|---|---|---|---|
| 默认工程规矩 | `.workspace/standards/` | Infra | 可覆盖，不进 Git |
| 本项目自定义规范 | `docs/project-standards/` | 项目团队 | 不覆盖，进 Git |
| 团队级增量 | Infra overlay → `.workspace/overlay/` | Infra | 可覆盖，不进 Git |

冲突时以 `project-standards/` 为准。能机械检查的约束要落到可执行校验。

---

## 4. 端到端过程（按场景）

```
[场景1] Infra install → Workspace 首提交
    ↓
[场景2] intake 入库 → 定范围/MVP → 业务方案（不含视觉稿）→ BA自检 → 多方人审
    ↓
[场景3] 高阶技术方案（API/集成/数据与领域/流程/ADR）→ 线下人审
    ↓
[场景4] 拆 User Story + Tech Story（AC+技术约束进每个 Story）→ 按依赖串行开发
    ↓
        测绿 → 决策落盘 → 开发人审代码与决策 → 人合主分支 → CI/CD 到开发/测试环境
    ↓
[场景5] QA 用例与计划 →（环境就绪后）执行与报告 → 迭代复盘回流规范
    ↓
[场景6] 线上问题调研/修复/记录 → 上下文与代码同节奏发布
    ↕
[随时] Infra upgrade（人决定是否升）；各 Loop 可并行，跨阶段靠门禁
```

**设计端 = 两部分**：① 业务方案（场景2）② 高阶技术架构设计（场景3）。两者都有**人工门禁**；AI 流程只承认门禁存在，**不实现线下评审会产品**。界面用 `ba-ux-design` 在方案写出后另做，默认 HTML，也可 Figma 等，不挡住场景3和拆 Story。

**Story 拆分是需求环的最后产出。** 业务详细设计与高阶技术方案都评审通过之后，用 `split-stories` 拆出 User Story 与 Tech Story（含 AC 与技术约束）。开发环从这些 Story 开始，不在需求环里写代码。

---

### 4.0 门禁三类

| 类型 | 例子 |
|---|---|
| 文档/流程 | 状态字段、`approved`、提问/决策日志 |
| 机械硬约束 | 单测、集成测、架构测试（如 ArchUnit）、verify 脚本、原型/模板完整性检查 |
| 人工 | 业务设计评审、技术方案评审、开发对 AI 决策与代码的评审、合主分支、QA 放行判断 |

人把文首 `status` 改成 `approved` / `done` 之后，机器才放行下一环。Workspace 用 `.workspace/scripts/check-handoff.sh <milestone> <name>` 查看；加上 Skill 名时，开着退出 0，关着退出 1。AI 不自己把状态改成 `approved`。

| 环 | 机器放行条件 |
|---|---|
| 需求环 · `ba-ux-design` | `business/` 里已有方案文件。不要求 `approved`，也不挡住技术方案和拆 Story |
| 需求环 · `technical-design` | `features/<milestone>/feature_<name>/business/` 里每份方案都是 `approved` |
| 需求环 · `split-stories` | 业务设计与技术方案都是 `approved` |
| 开发环 · `dev-run` | 至少一条 Story 为 `approved`；一次一个 |
| 质量环 · `fu-qa-design` | Story 已拆出且不再是 `draft`；与开发环并行。执行报告另等人确认测试环境 |
| 质量环 · `fu-qa-scan` | `qa/` 已存在 `qa-cases-*.md`（可选）；基于测试用例对实现代码只读静态扫描潜在 Bug |
| 运维环 · `ops` | 不看本迭代进度 |
| 知识环 · `sync-feature` | 每条 Story 都是 `done` 或 `dropped` |

---

### 4.1 场景2：业务设计（原「需求 Loop」主体）

#### 4.1.1 原始资料（intake）

人把客户侧零散、不完整、甚至矛盾的原始材料（会议纪要、立项材料、讨论记录等）放入 `docs/intake/`，并自己提交。没有收入材料的 Skill。  
需要参考外部资料、行业标准、技术方案或竞品做法来启发思路时，可用通用可选 Skill `fu-research`（两段式：默认先确认调研对象与维度再开搜，带 `--no-pause` 不中断；迭代内落在 `decisions/research-<topic>.md`，跨迭代落在 `docs/intake/research-<topic>.md`）。  
**规则**：intake 与 `fu-research` 调研报告都**不是**已批准需求；下游 Skill 可读，但不得跳过设计与人审直接当 AC。

#### 4.1.2 范围与模块切分

与客户对齐项目范围与 MVP 后，按**业务场景/业务模块**拆分（支付、活动、卡券、用户、通知等——举例）。  
产出：范围/MVP 说明 + 模块索引（进行中写在 `features/<milestone>/feature_<name>/`；沉淀后同步进 `docs/business/`）。

#### 4.1.3 业务详细设计说明书（按模块或整体+索引）

落在 `features/<milestone>/feature_<name>/business/`。写边界和流程之前，先对照 `repo/` 里这块的现有实现。

整个 feature 按这个顺序写，再进入单个功能：

1. 业务背景：平台是什么、谁用、为什么做、业务价值。讲 why，不写本次差距。
2. 需求背景：这次要解决谁的什么问题，其中包含相对代码基线的差距，以及「本次不做」。
3. 功能列表：功能名加一句话。每一行对应下面一个「功能：」节，名称一致。
4. 核心业务对象定义：每个对象写业务含义和属性。属性只写中文业务属性名，不写数据库列名、英文键名和数据类型；业务含义里写清含义与业务口径（必填、唯一、取值范围或枚举；外部强约定的导入表头或对接编码可注明）。属性确认只写「已确认」或「待定」。没有对象写「无」。
5. 核心业务对象生命周期与状态：每个对象写清何时生成、何时被使用、何时消亡，每阶段落点必须是本方案的「功能：」节、「现有能力」、「外部提供」或「本次不做」；消亡只写业务口径（归档、过期、禁用、删除及能否恢复/历史展示/同名重建，或永久保留），不写软删/物理删等存储实现；有状态的对象再写状态集合、转移规则，以及编辑、登录、删除、禁用时的约束。没有状态转移的对象在状态处写「无状态转移」，生命周期照写。

删除、禁用、状态、数据归属、是否必填，以及删除正在被使用的对象怎么办，是业务口径，必须在本方案里写死。还有「待定」或要等客户确认时，回到 `ba-drill-me`，不写成等技术方案评审。表结构、token 实现、响应封装留到技术方案。

一个 feature 有多个功能时，下面按功能各写一遍：

1. 功能边界  
2. 功能流程。有分支、状态变化或多于一个角色时，用 Mermaid 画业务流程图，步骤文字仍保留。不画页面、布局和控件。直线的两三步不画图  
3. 界面操作  
4. 必要校验  
5. 示例。金额、时间、库存、状态组合、权限差异或计算规则无法只靠条文判定时，写一到两个具体输入和可观察到的结果。简单功能写「无」。不在这里穷举场景  
6. 必要依赖  

「本次不做」只点名客户确认不做的，以及明确不属于本迭代的，不展开成功能。没有就写「无」。差距表右列仍然只收确认要补的。

并满足 BA 对「完整、全面」的模板要求（实现阶段用 Skill + 模板固化）。`ba-solution-design` 送到人审前自检完整性和合理性：业务背景写清平台、角色和价值；功能列表与每个「功能：」节一一对应；核心对象有定义、属性、生命周期（生成 / 使用 / 消亡）和状态转移，每阶段落点明确且与对应功能闭环，属性、生命周期和状态里没有「待定」；删除、禁用、状态、数据归属、必填已写成业务口径；差距表覆盖客户确认要补的项，确认不做的写入「本次不做」，有分支的流程有流程图，复杂规则有示例，每个功能各段都有内容，并且方案是在现有能力上补差距。自检不通过保持 `draft`。界面仍由 `ba-ux-design` 另做。

#### 4.1.4 界面设计

业务方案写出之后，用 `ba-ux-design` 单独做，不必和方案同一轮完成。落在 `features/<milestone>/feature_<name>/prototypes/`。

- 分两段执行：第一段先写 `prototypes/ba-ux-index.md`（信息架构：导航与入口、页面层级与跳转、功能合并与信息承载；以及页面清单，把 `business/*.md` 每个 `## 功能：` 映射到具体页面/弹窗或 `无界面`），跑 `check-prototypes.sh <milestone> <name> --ia-only` 后**默认停下来等人确认**；第二段再按确认后的结构逐页生成原型（`ba-ux-<page>.md` / `.html`）。带 `--no-pause` 时不中断，按同样顺序一次画完。
- 默认画成可在浏览器打开的 HTML，覆盖主流程和主要校验失败状态。
- 部分场景改用 Figma 或其他工具。链接、画板和供开发对照的版本写在 `prototypes/`，并在 `index.md` 里登记，不只留在对话里。
- 视觉规范由项目写在 `docs/project-standards/vi.md`。已定义则新界面遵循它，并对照 `repo/` 里已有界面，能复用的组件就复用。未定义时先问人：先写 VI，或本轮只按现有实现来画。不自己编一套视觉。
- 完成后运行 `.workspace/scripts/check-prototypes.sh <milestone> <name>` 做机械校验（信息架构非空、功能全覆盖、不把有界面标为无界面、说明与 HTML 落盘、HTML 页间无死链）；不通过则保持 `draft`。

这一步不改业务方案的 `status`，也不作为技术方案和拆 Story 的放行条件。

#### 4.1.5 以现有代码为基线

`ba-solution-design` 开始时就读 `repo/` 里这块的实现，并把结果写进业务方案开头，而不是另写一份可跳过的差距稿。

- 已经存在的行为以代码为准。方案先写业务背景，再写需求背景。需求背景里写差距：现有能力，以及本次要补上的。不写看过哪些文件。
- 例如现有 SLA 不能配置，本次增加可配置；现有 SLA 不能暂停，本次支持暂停。代码里还没有的能力，现有能力写「还没有」。
- 意图还没落地时，以人批准后的方案指导开发。不属于本迭代的差距在需求背景的「本次不做」里点名，不写成功能。做 Story 时若撞见且本次不改，记在该 Story 的决策记录里。  

#### 4.1.6 人审门禁（业务）

BA 自检 → 提交 Workspace → 与客户业务、客户 ID、内部技术架构师/TL 等评审（线下）。  
通过后状态 → `approved`，才进入场景3。

---

### 4.2 场景3：高阶技术方案

输入：本迭代已批准的业务详细设计（`features/<milestone>/feature_<name>/business/`）、`repo/` 现有代码与 `.workspace/standards/architecture.md`、`layers.md`。  
由技术架构师 / TL 用 `technical-design` 在**需求环内**写完，产出到 **`features/<milestone>/feature_<name>/technical/`**，**统一拆为四份 `tech-` 前缀文档**：`tech-overview.md`（切片索引、模块划分与依赖图、系统集成、核心流程时序、关键决策）、`tech-domain.md`（写路径务实 DDD 领域层 + 读路径 CQRS 查询模型）、`tech-database.md`（表结构、ER 图、出站适配与消亡落法）、`tech-api.md`（API 契约、响应封装与错误码）；某项无改动时不建对应文件并在 `tech-overview.md` 标明原因，便于后续按切片精准加载。这一步不是开发环的开始。**至少覆盖**：

1. **模块划分与架构边界**（涉及的 `repo/<repo>/`、限界上下文/业务模块边界、依赖方向；禁止循环依赖和跨模块直连对方库表；多模块/多仓/外部集成时画 Mermaid `flowchart` 模块依赖图）  
2. **领域层设计（写路径 · 务实 DDD）与查询模型（读路径 · CQRS）**（聚合根、实体/值对象、领域不变量、命令与事务边界、领域事件、出站端口，领域不依赖 Web/ORM/适配器，**领域对象与数据库表/PO 严格分离、不机械 1:1 对应**；简单边缘能力可显式标注减层；读路径走轻量查询模型。有聚合关系画 `classDiagram`，有多状态转移画 `stateDiagram-v2`）  
3. **持久化与表结构**（按存储与查询设计表结构、索引与唯一约束，领域聚合 ↔ PO/表的组装与转换留在出站持久化适配器，并接住业务方案中核心对象的消亡口径与同名重建约束；多表关联画 `erDiagram`）  
4. **API 契约与错误码**（前后端与外部交互契约轮廓、鉴权/token、响应封装与失败分支错误码）  
5. **系统集成设计**（集成点、同步/异步协议、幂等、重试与降级）  
6. **核心/复杂业务流程**（跨模块/跨服务/含事务边界或异步事件的核心链路，用 Mermaid `sequenceDiagram` 画时序图并标清失败回滚路径，图旁保留步骤文字）  
7. **关键架构决策（ADR）**（缓存、MQ、一致性、并发控制等）  

送到人审前自检：已对照现有代码与六边形分层规范、模块无循环依赖、写路径聚合与不变量清晰、持久化接住消亡口径、复杂结构与流程按需配齐 Mermaid UML 图、错误码覆盖全部跨 API 失败分支、未擅改业务口径；有一条不通过保持 `draft`。

每个会跨过 API 的失败分支在技术方案里有一行错误码：稳定且不重复的编码、对应哪条业务失败、调用方看到的结果、能否重试。成功路径不编错误码。不同失败不用同一个码。业务上为什么失败以已批准业务方案为准。错误码、HTTP 状态、响应里怎么放这个码在技术方案里定。不用「系统错误」当作唯一错误，不留「待定」。业务方案有失败分支而这里没有对应错误码时，技术方案保持 `draft`。

**方案评审**：内外部线下评审；AI 流程只保留人工门禁，不内建评审会系统。  
通过后 → `approved`，才进入需求环最后一步：Story 拆分。拆完才进入开发环。

默认技术取向（第一期）：Java + Vue；**务实六边形 + 读写分离（CQRS）**（写走领域，读可走查询模型）；库 MySQL 或 PostgreSQL 项目自选。

---

### 4.3 场景4：需求环收口（Story）与开发环

#### 4.3.1 Story 拆分（需求环最后产出）

- 同时产出 **User Story** 与 **Tech Story**（落在 `features/<milestone>/feature_<name>/stories/`，并指向本迭代 `technical/` 相关切片）  
- 每条在验收之前写故事句：作为 <某类用户>，我想要 <做某事>，以便 <获得某种价值>。User Story 和 Tech Story 都写。角色用具体的人，不用笼统的「用户」。Tech Story 的角色可以是开发、测试或运维。价值要能看出为什么做。少了这句，或角色、动作、价值有一项为空，保持 `draft`
- 每个 Story 自包含：业务上下文摘要、故事句、**Given / When / Then 验收**、相关技术/架构约束与方案指针（避免开发时吞整个大模块）。标题写成 `AC1：`、`AC2：`。一条验收只写一个可观察结果  
- 按可以单独开发并交付的一块能力拆成一个 Story。同一块能力里的多个场景写成该 Story 的多条验收，不按验收条数拆 Story。例如 SLA 计算这个 feature 拆成配置管理、计算规则、临期和过期通知三个 Story；配置的新增、删除、启用、禁用留在配置管理这一个 Story 里
- 拆分时识别 Story 之间的依赖。有依赖则在边界写清下游只用的输入、事件或接口，下游验收以此为 Given，不包含上游的内部规则。这份依赖就是实现顺序：`dev-run` 一次做一个，前置未完成则不做。`loop-run` 做完本 feature 的多条 Story 时也按它。循环依赖用打桩解开：先约定共用的输入、事件或接口，一边对着桩实现，生产方完成后再换成真实实现。说不出桩住什么时停止，请人改拆分。
- 拆分必须满足 INVEST。Independent：下游只依赖已写明的输入、事件或接口，循环依赖必须说得出桩住什么。Negotiable：`approved` 之前故事句和验收可以改，故事不写表结构、token、响应封装。Valuable：必须有故事句。Estimable：边界、依赖、验收足够判断工作量，业务口径还有「待定」的不往下拆。Small：按能单独开发并交付的一块能力拆，一次做不完再拆。Testable：每条验收是 Given / When / Then，只写一个可观察结果，不写「支持」「优化」。有一条不过就保持 `draft`
- 标成 `ready-for-review` 之前必须同时具备 DoR：故事句三项都有内容、验收可测、依赖已写明或写了「无」、业务口径没有「待定」、指向本迭代技术方案、小到可以一次做完

#### 4.3.2 单 Story 执行节奏

1. 准备基础环境：要改的 `repo/<repo>/` 先核对默认分支是否已是远端最新，不是则快进更新，再创建 feature 分支和 worktree。更新失败或工作区不干净时停止  
2. 在这套最新代码上写 spec 的实现范围和架构约束，并先生成要验证的自动化测试用例，记进 spec（层级只写「单元」「集成」或「功能」）。覆盖按验收和失败分支算，没有行覆盖率门槛：单元测领域不变量与命令路径失败分支，API 测试落在集成（入站适配器与持久化端口），前后端可本地启动时再写功能测试。这一步不实现业务行为。断点是安全、破坏性变更、契约变化、与验收冲突、缺了会影响验收的信息。有断点就停下问人，不写业务代码。没有断点就在已建好的 worktree 里继续  
3. 实现业务代码，使这些自动化用例能够通过。不把用例改弱来迁就实现。遵守 `architecture.md`、`layers.md` 与 `docs/project-standards/`  
4. 开发完成后用各仓 README 列出的测试命令验证先生成的用例。本 Story 改到的前端和后端都能在本地启动、且不依赖拉不起来的外部系统时，按 README 启动服务再跑 spec 里的功能测试（请求打到真实接口）。依赖拉不起来时，只跑不依赖它的单元和集成测试，跑不了的功能测试记入决策，不假装通过  
5. 已生成且能在本机执行的自动化用例全部通过，`dev-run` 才结束，才允许推远端「可评审」。未通过则修后再验证，不结束  
6. 汇总 AI 自动决策 + 人工选择决策，交开发评审  
7. 开发：**读代码、读决策、改不合理处** → 人合主分支（**禁止自动 merge**）→ CI/CD 部署到开发/测试环境  

`dev-run --dry-run` 不执行上面的落地步骤。它只列出还没定的业务决策和设计决策：断在哪、缺什么、要改 Story、业务方案或技术方案的哪一节。不检查文首是不是 `approved`，也不检查前置 Story 是不是 `done`。依赖只标注，写清下游依赖哪条输入、事件或接口；谁先做由 `loop-run` 按依赖顺序处理。不写 spec，不建分支，不改代码。人补充这些决策后，只改 dry-run 指出的对应小节，改完即停，不接着执行 `dev-run`，不写 spec，不改代码。单独点名的正式 `dev-run`，以及 `loop-run` 里断点如何停或记决策，仍按上面的落地步骤。

`loop-run` 指定一个 feature，或该 feature 里的 Story 清单，按依赖顺序自动走上面的落地步骤。只做 `approved` 的 Story。每一条 Story 的 `dev-run` 交给一个新的 subagent，父流程只排顺序和收结果。没有 subagent 时停止。进度写在 `decisions/loop-run.md`：启动 subagent 前把当前 Story 标成进行中。进程中断后文件仍在，再次点名从第一条未完成的 Story 接着做。单独点名 `dev-run` 时，断点停下来问人。`loop-run` 在交给 subagent 的任务里写明来源 `loop-run`。subagent 只认这个来源：有来源则断点不中断，选一个不改已批准验收、也不做破坏性操作的做法，写入决策记录后继续，父流程再记入进度文件。没写来源就按单独点名，断点停下来问人。说不出桩、代码库不能快进时仍停止，并把该行标成已停止。同一条 feature 分支上一条接一条。不创建 MR，不把 `status` 改成 `done`。  

Workspace 当前分支的 add、commit、`pull --rebase`、冲突处理和 push 用共用 Skill `git-submit`。它不合并主分支。

改 `repo/<repo>/` 之前先准备基础环境：`git fetch` 后，默认分支落后于远端时快进更新，不能快进或工作区不干净则停止。然后再用 `git-worktree` 从这条最新的默认分支建 `feature/<milestone>/<name>`，检出到该 feature 的 `features/<milestone>/feature_<name>/worktrees/<repo>/`。代码、自动化测试和评审都在这个目录。完成后推送该分支，删除本地 worktree。MR 由人提交。`repo/<repo>/` 原来的检出不切到 feature 分支。

用户要添加代码库时，用 `add-repo` 执行 `git submodule add <url> repo/<name>`。  

#### 4.3.3 本地可测性

Workspace 应约定（模板/脚本，第一期能到什么程度写进实现）：如何启动触达服务及依赖（DB / Redis / MQ 等）。有条件则本地拉起后跑通；无条件则降级为单仓/单机可测范围并显式记录。

#### 4.3.4 双模式开关

| 模式 | 行为 |
|---|---|
| A 遇规即停 | 安全、破坏性迁移、契约变更、与 AC 冲突等必须中断 |
| B 先自动后复核 | 决策强制落盘，阶段末人审调整 |

---

### 4.4 场景5：质量 Loop

输入：已批准业务设计、Story/AC、技术方案；以及部署到测试环境的构建。

AI 辅助（第一期，Skill `fu-qa-design` + `qa.md`）：

1. 设计可测性扫描（AC 可观察、失败有错误码、状态/权限写清）  
2. 测试计划与**覆盖矩阵**（每条 AC + 每个跨 API 失败分支；API 与功能列全量再验，测业务可观察结果，不测实现；不因开发自动化已绿而跳过）  
3. API / 功能用例拆分，落本迭代 `features/<milestone>/feature_<name>/qa/` 只维护一份；功能用例强制标注 Playwright（或同等工具）可行性，不另拆目录；冒烟只在覆盖矩阵勾选  
4. 环境就绪后：执行与**测试报告**（矩阵结论、问题归属 feature/story），报告归档 `docs/test-cases/reports/`；长期回归用例迭代结束按模块沉淀 `docs/test-cases/cases/<module>/`  

人工：QA 自审、与相关角色沟通、是否正式评审与放行 —— 线下，流程上保留门禁认知。

报告与缺陷：

- 第一期**强制**测试报告（含问题归属到 feature/story、处理情况）  
- Bug 须有承载工具，但**不强制**绑定某一家（Jira/Excel/其他）；集成点预留，项目自选  
- 每迭代最终报告：测出的问题、遗留、非问题、原因、改进建议  
- **回流**：TL/BA/PM/QA/Dev 据此决定改哪些工程规矩、Skill、门禁。改默认规矩走 Infra 再 upgrade；只本项目偏离的写 `project-standards/`。不直接改托管 `standards/`。

研发侧「测绿才推」与质量侧「测试环境全量再验 + 报告」分工保留；质量知识必须落盘供优化。

---

### 4.5 场景6：运维 Loop

1. Skill 引导：要调研哪些信息、如何调研（日志、复现、影响面）  
2. 能打通生产观测更好；不能则**人收集后交给 AI**  
3. 修复并记录：根因、修法、是否 ADR、若为非问题也要记录便于复发时快速回复  
4. 收回 `docs/ops/`，并按 §4.6 与代码变更一同进入团队上下文  

第一期：目录 + 模板 + 收回门禁 + 轻量 Skill；不做监控/工单产品。

---

### 4.6 上下文 Loop（完善发布策略）

**真理分层**：

| 对象 | 谁说了算 |
|---|---|
| 已实现行为（as-built） | **代码**为唯一基线；对齐结果经人审后写入 `business/` / `technical/` / `ops/` |
| 迭代进行中的设计与 Story | **`features/<milestone>/feature_<name>/`**；迭代结束经同步 Skill 进入 `docs/` |
| 文档↔代码、本次不改的差距 | 记在正在做的 Story 决策记录里。迭代结束由 `sync-feature` 决定写入 `docs/` 或留给下一次 feature。没有 Story 时用 `context` 直接改 `docs/` |
| 已批准且已同步的意图 | **`docs/business/` / `docs/technical/`**；迭代内未同步前以 `features/<milestone>/feature_<name>/` 中 `approved` 为准指导本迭代开发 |
| 原始讨论 | `intake/`，可引用不可当验收依据 |
| 本地会话/半成品分支 | 分身，不是团队真理 |

**何时写入团队 Workspace 主线**：

- 不在「开发做到一半」时把未稳定上下文合进主分支干扰他人  
- 与**对应代码变更同一发布节奏**：本地先改 → 测绿/修复确认 → 代码 MR + 本迭代 `features/<milestone>/feature_<name>/` 增量一并评审  
- **迭代结束**：跑同步 Skill，把该留下的设计/决策/索引写入 `docs/`，人审后再合主线；不要把未同步的半成品 `feature` 内容直接当成整体上下文  
- 做 Story 时撞见、本次又不改的文档差距，记在该 Story 的决策记录。迭代结束由同步 Skill 决定写入 `docs/` 或留给下一次 feature  

**建议固定汇合点**（可并行 Loop，但汇合要有节拍）：

1. 迭代内：业务设计 / 技术方案 `approved`（仍在 `features/<milestone>/feature_<name>/`）  
2. 每个 Story 合入（代码 + 该 Story 决策，文档仍主要在 `features/<milestone>/feature_<name>/`）  
3. **迭代结束同步**：`features/<milestone>/feature_<name>/` → `docs/`（人审）  
4. 迭代质量报告合入 `docs/test-cases/`  
5. 线上修复合入（代码 + `docs/ops/`）  
6. Infra `upgrade` 后托管区变更合入  

冲突：不按 AI 工具裁断；推荐单人单工具；多工具自行处理。

---

## 5. Git 与 worktree

- Workspace 一仓；服务多仓 submodule 于 `repo/<repo>/`  
- 各 feature 的服务仓 worktree 落在 `features/<milestone>/feature_<name>/worktrees/<repo>/`，不进 Git  
- Feature：同名分支；先子仓再 Workspace（文档+指针）  
- Worktree 用于并行，不代替分支  
- 主分支合入：**人审后人合**  

---

## 6. 团队协作

Workspace 共享 Skill、规范、上下文。个人 `.workspace/local/` 与 `*.local.md` 可忽略。  
BA / 架构 / 开发 / QA / 运维可处于不同 Loop，靠门禁与汇合点协同。

---

## 7. 第一期 MVP 范围

### 做

- Infra：`install`（场景1）+ **`upgrade`（场景6延伸）** + 托管/自管区  
- Workspace 骨架、导航 `AGENTS.md`、Skill、机械门禁  
- 场景2–6 的进出与门禁；Story 串行；决策落盘  
- 工具首发：**Claude Code + Cursor**（安装器 UI **支持多选**，便于以后加 Codex 等，但 MVP 深适配仅前两者；内核工具中立）  
- 栈：Java + Vue；务实六边形 + CQRS  
- 原型：业务方案之后单独做。默认 HTML，部分场景可用 Figma 等，链接和对照说明落在 `prototypes/`  
- ops 轻量落盘；质量报告落盘；upgrade 展示 changelog / 变更范围 / 由人决定是否升  

### 不做

- 自建工单、流水线产品、监控产品；强制某 Bug 系统  
- iOS / React / Python / Android 专项；五工具深度适配  
- 完整 L4 引擎（L3 必达，Skill 易串联到 L4）  
- 存量陌生老项目一次性 Brownfield 专线（但 **本项目 Phase2+ 的代码基线对齐要做**）  
- 端分类父目录；写死服务个数  

---

## 8. 与 harness-suite

另起 Infra；借鉴安装器、docs 分类、嵌套仓、skill 清单、L3/L4 叙事。  
目录命名与 suite 不同：suite 用 `architecture/` + `features/`；本文用 **`business/` + `technical/`**，与「设计端两段」对齐。  
规则与过程以本文场景为准（尤其：intake、双设计后人拆 Story、代码为 as-built、upgrade、HTML 原型）。

---

## 9. 安装与升级（场景1 + upgrade）

### 9.1 install

1. Clone Infra（如 GitHub 上的 fu-ai4se-infra 仓）  
2. 执行 install/init，指定未来 Workspace 目录  
3. 输入项目名等基本信息  
4. **多选**目标工具（MVP 深支持 Claude Code、Cursor；选项可扩展）  
5. 写入目录结构、托管 Skill/规则/模板、按工具格式投影、生成导航与清单  
6. TL 将 Workspace **首提交并推远端**，团队只克隆 Workspace（及 submodule 协议）  

### 9.2 upgrade

1. 脚本拉 Infra 远端，比较 Workspace 已装版本与清单  
2. 展示：是否有升级、变更范围、CHANGELOG、风险摘要  
3. **人决定**是否升级  
4. 仅覆盖 **Infra 托管区**；自管区不覆盖，冲突则报告  

| 区 | 升级 |
|---|---|
| 托管：`.workspace/`（Skill、门禁脚本、standards） | 可覆盖，gitignore |
| 自管：`docs/` 下业务正文（含 `business/`、`technical/`、`project-standards/`、`intake/`、`test-cases/`、`ops/`）、`features/`、`repo/` | 不覆盖 |

---

## 10. 已决摘要（v1.2.6）

| 项 | 结论 |
|---|---|
| 仓策略 | 另起 Infra；suite 参考 |
| 布局 | `repo/<repo>` submodule；README 自描述；feature worktree 在该 feature 的 `worktrees/<repo>/` |
| 整体 vs 迭代 | **`docs/`** = 项目整体已沉淀上下文；**`features/<milestone>/feature_<name>/`** = 迭代进行中；结束后 Skill 同步进 docs |
| docs 内命名 | 沉淀用 **`business/`** + **`technical/`**；不用 suite 的 architecture/features |
| 中间态 | 迭代过程在 `features/<milestone>/feature_<name>/`。本次不改的文档差距记在 Story 决策记录。不设常驻 `facts/` 或 `pending-sync/` |
| standards | **Infra 提供并装进 Workspace**；托管、可升级覆盖；含 architecture/layers/naming/test/adr 与 `templates/` |
| 项目规范 | **`docs/project-standards/`** 自管；upgrade 不覆盖；与 `standards/` 冲突时以项目规范为准 |
| 设计端 | 业务详细设计 + 高阶技术方案；均人审 |
| Story | **双设计通过后再拆**；User+Tech；AC+技术约束；串行单 Story |
| 原型 | 与业务方案拆开。默认 HTML，也可 Figma 等。不挡住技术方案和拆 Story |
| as-built | 代码为准；人审后回流到 business/technical/ops |
| 研发 | 双模式；测绿才推；人合主分支 |
| 质量 | 用例/计划/报告；Bug 工具不绑死；迭代回流 |
| 运维 | 调研引导 + 记录收回 |
| 上下文 | 与代码同节奏发布；主线不收半成品 |
| 安装升级 | install + upgrade；人决定升 |
| 工具/栈 | Claude Code+Cursor 深做；Java+Vue；绿场 MVP |
| 成熟度 | L3；可串联 L4 |

---

## 11. 场景适合性结论（评审用）

整体过程**合适**，作为 AI4SE 主路径成立。相对 v1.1，场景校准后必须坚持的修正：

1. **Story 后置**到双设计批准之后（避免无技术约束的 Story 或过载 Feature 上下文）。  
2. **intake 分区**与 **approved** 状态，防止原始纪要污染验收。  
3. **代码为 as-built 唯一 Source**，Phase2+ 强制差距识别。  
4. **install + upgrade** 与托管/自管写进产品面。  
5. **上下文与代码同 MR/同发布节奏**，禁止半成品污染主线。  
6. 本地依赖可拉起性、串行 Story、界面原型（默认 HTML，可 Figma）、质量报告回流 —— 写入范围，不建成外部 SaaS。

---

## 12. 锁版记录

- v1.0：另起 Infra、submodule、ops 轻量。  
- v1.1：机械门禁、需求前置、双模式、工具栈收窄、托管区。  
- **v1.2**：六场景校准；设计双段；Story 时机；intake；HTML 原型；代码为准；上下文发布；upgrade。  
- **v1.2.1**：`architecture` → `technical`，`features` → `business`。  
- **v1.2.2**：废除常驻 `facts/`；改为待审中间态，人审后晋升到对应文档。  
- **v1.2.3**：中间态目录定名为 `docs/pending-sync/`。  
- **v1.2.4**：`.workspace/standards/` 由 Infra 安装进 Workspace，属托管区。  
- **v1.2.5**：本项目自定义规范放 `docs/project-standards/`（自管）；`.workspace/overlay/` 仅作 Infra 团队级增量落点。  
- **v1.2.6**：`docs/` 只承载整体沉淀；新增根目录 `feature/` 承载迭代上下文；迭代结束用 Skill 同步进 docs。  
- **v1.2.7**：`split-stories` 定为需求环最后产出；开发环从单 Story 实现开始。  
- **v1.2.8**：`loop-` 只表示整环批量、自动端到端。单步 Skill 使用 `intake`、`split-stories`、`dev-story` 这类名字。  
- **v1.2.9**：业务侧单步加 `ba-`（`ba-intake`、`ba-grill`、`ba-business-design`）。`technical-design` 由架构/TL 在需求环内完成，之后才是 `split-stories`。  
- **v1.2.10**：五环衔接看文首 `status`。`check-handoff` 判定下一步能不能开始；质量环与开发环可并行，运维环独立，整次同步要等 Story 收尾。  
- **v1.2.11**：不提供 `ba-intake`。原始材料由人放入 `docs/intake/` 并自己提交。迭代工作区改为 `features/<milestone>/feature_<name>/`，例如 `features/20270130/feature_activity/`。  
- **v1.2.12**：共用 `git-submit` 提交 Workspace 当前分支（add、commit、pull --rebase、冲突、push）。不合并主分支。各环需要提交时调用它。  
- **v1.2.13**：服务仓开发用 `git-worktree`。先建对应 feature 分支和独立 worktree，在其中开发、测试、评审，再推远端并清理本地 worktree。MR 由人提交。  
- **v1.2.14**：代码库落点改为 `src/<repo>/`。用户说添加代码库时，用 `add-repo` 以 submodule 挂入。  
- **v1.2.15**：Infra 安装内容统一放进 `.workspace/`，并加入 gitignore。`docs/` 只留用户沉淀的业务、技术和项目规范。
- **v1.2.16**：业务方案与界面设计拆开。`ba-solution-design` 只写方案；`ba-ux-design` 在方案之后画界面，默认 HTML，部分场景可用 Figma 等。界面不挡住技术方案和拆 Story。
- **v1.2.17**：`ba-solution-design` 以现有代码为基线。业务方案第一部分是需求背景，其中写已经具备的能力和本次要补的差距，然后才写边界和流程。
- **v1.2.18**：Story 验收用 Given / When / Then。标题写成 `AC1：`、`AC2：`。User Story 与 Tech Story 相同。一条只写一个可观察结果。
- **v1.2.19**：`split-stories` 按可单独开发并交付的一块能力拆分。同一块能力里的多个场景写成该 Story 的多条验收。
- **v1.2.20**：拆分时识别 Story 依赖。有依赖则约定下游只用的输入、事件或接口，不把上游内部实现写进下游验收。开发仍按依赖顺序，一次一个。
- **v1.2.21**：Story 上的依赖就是实现顺序。`dev-story` 一次做一个，前置未完成则跳过。以后用 loop 做完本 feature 的全部 Story 时按同一顺序。当前不提供这个 loop。
- **v1.2.22**：循环依赖用打桩解开。先约定共用的输入、事件或接口，一边对着桩实现，生产方完成后再换成真实实现。说不出桩住什么时，请人改拆分。
- **v1.2.23**：`ba-drill-me` 在现有能力上主动向客户提问，补全要做和明确不做的需求。客户未确认的不算需求。含糊到无法理解时仍用 `ba-grill`。
- **v1.2.24**：`ba-grill` 并入 `ba-drill-me`。同一个 Skill 先把含糊诉求问清楚，再基于现有能力向客户提问，补全要做和明确不做的需求。
- **v1.2.25**：`ba-solution-design` 送到人审前自检完整性和合理性。不通过则保持 `draft`。`approved` 仍由人改。
- **v1.2.26**：`ba-ux-design` 遵循 `docs/project-standards/vi.md`，并对照现有界面实现。VI 未定义时先问人，不自己编一套视觉。
- **v1.2.27**：去掉 `docs/pending-sync/`。做 Story 时撞见、本次又不改的文档差距，记在该 Story 的决策记录，不写成 ADR。没有正在做的 Story 时，用 `context` 直接改 `docs/`。
- **v1.2.28**：`dev-story` 先依据 Story 和技术方案写 spec，其中包含自动化测试设计。没有断点再同步实现业务代码和测试代码。前后端都能在本地启动、且不依赖拉不起来的外部系统时，启动服务做功能测试。测试通过后才推远端。
- **v1.2.29**：开发一条 Story 的第一步是准备基础环境。要改的代码库先核对并更新到远端最新，再创建 feature 分支和 worktree。不能快进或工作区不干净时停止。spec 和代码都在这套最新代码上进行。
- **v1.2.30**：开发环 Skill 由 `dev-story` 改名为 `dev-run`。门禁和上下游引用使用新名字。
- **v1.2.31**：`dev-run` 默认落地。`--dry-run` 只检查现在写 spec 会遇到哪些断点，并列出要改的 Story 或设计位置。不写 spec，不改文件，不建分支，不改代码。
- **v1.2.32**：新增 `loop-run`。按依赖自动实现一个 feature 的全部已批准 Story，或指定清单。实现取舍由 AI 记录。安全、破坏性变更、改验收、说不出桩、代码库不能快进时停止。不创建 MR，不合主分支，不把 Story 改成 `done`。
- **v1.2.33**：`loop-run` 的每一条 `dev-run` 交给一个新的 subagent。父流程只排顺序和收结果。没有 subagent 时停止。
- **v1.2.34**：`loop-run` 的队列和当前 Story 写在 `decisions/loop-run.md`。每条开始前标成进行中。中断后再次点名，从第一条未完成的 Story 接着做。
- **v1.2.35**：单独点名 `dev-run` 时，断点停下来问人。`loop-run` 里的断点不中断，记成决策后继续。说不出桩或代码库不能快进时仍停止。
- **v1.2.36**：代码库落点由 `src/<repo>/` 改为 `repo/<repo>/`。各 feature 的服务仓 worktree 落在 `features/<milestone>/feature_<name>/worktrees/<repo>/`，不再用根目录 `.worktrees/`。
- **v1.2.37**：业务方案补三项。需求背景写「本次不做」，只点名、不展开成功能。功能流程在有分支、状态变化或多于一个角色时用 Mermaid 画业务流程图，直线流程不画，不画页面。金额、时间、库存、状态组合、权限差异或计算规则配一到两个示例，简单功能写「无」。界面仍由 `ba-ux-design` 另做。
- **v1.2.38**：业务方案在需求背景之前增加业务背景。功能节之前增加功能列表，与每个「功能：」节一一对应。增加核心业务对象的定义、属性和状态转移；属性或状态仍是「待定」时不得送审。删除、禁用、状态、数据归属、必填是业务口径，必须在业务方案里定。表结构、token 实现、响应封装留到技术方案。
- **v1.2.39**：Story 在验收之前写「作为…我想要…以便…」，User Story 和 Tech Story 都写；角色、动作或价值为空则保持 `draft`。拆分必须满足 INVEST 和 DoR，有一条不过就保持 `draft`。技术方案为每个跨过 API 的失败分支写稳定错误码，对不上业务失败分支时保持 `draft`。`dev-run --dry-run` 只看未定的业务决策和设计决策，不检查 `approved` 或前置是否 `done`；人补充后只改指出的文档小节，不执行 `dev-run`。
- **v1.2.40**：`dev-run` 在写业务代码之前先生成本 Story 的自动化测试用例（层级统一为「单元」「集成」「功能」，其中 API 测试落在集成；按验收和失败分支覆盖，无行覆盖率门槛）。开发完成后用各仓 README 的测试命令验证，已生成且能在本机执行的用例未通过时，本步不结束，不推远端。`--dry-run` 仍不写用例、不改代码。
- **v1.2.41**：`ba-solution-design` 模板与自检增加核心业务对象生命周期（生成 / 使用 / 消亡）核对：每阶段必须落到本方案「功能：」节、「现有能力」、「外部提供」或「本次不做」，并与对应功能正文闭环；无状态对象也要写生命周期。缺阶段或落点悬空时保持 `draft`。
- **v1.2.42**：收紧 `ba-solution-design` 的业务/技术边界：核心业务对象只写中文业务属性名与业务口径，不写数据库列名、英文键名和数据类型；生命周期的「消亡」只写业务口径（归档、过期、禁用、删除及能否恢复/历史展示/同名重建，或永久保留），不写软删/物理删等存储实现。
- **v1.2.43**：`ba-ux-design` 升级为两段式并补齐页面完整性校验：第一段先按模板 `ui-prototype-index.md` 写出 `prototypes/index.md`（含信息架构：导航与入口、页面层级与跳转、功能合并与信息承载，以及把 `business/*.md` 每个 `## 功能：` 映射到页面或 `无界面` 的页面清单），默认停下等人确认后再画页（带 `--no-pause` 可不中断一次画完）；新增托管脚本 `.workspace/scripts/check-prototypes.sh`（支持 `--ia-only` 与全量模式）校验信息架构、功能全覆盖、无界面核对、文件落盘及 HTML 页间无死链，不通过则保持 `draft`。
- **v1.2.44**：新增通用外部与竞品调研 Skill `fu-research` 及模板 `research-report.md`（可选，不挡门禁）。采用两段式：默认先对齐调研对象（直接竞品/邻近参考/标杆）与对比维度再开搜，带 `--no-pause` 不中断；迭代内落 `decisions/research-<topic>.md`，跨迭代落 `docs/intake/research-<topic>.md`。内置工具中立降级、不可信源防注入、事实/厂商自称/推断/建议分离，以及「不建议照搬的点 + 盲区待确认问题」收口；报告仅作参考输入，不等于已批准需求。
- **v1.2.45**：升级 `technical-design` 并将技术方案统一拆为四份独立文档（`tech-overview.md`、`tech-domain.md`、`tech-database.md`、`tech-api.md`，无改动项不建并在总览标明原因），先对照 `repo/` 现有代码与 `architecture.md`/`layers.md`；明确模块边界与禁循环依赖、写路径务实 DDD 领域层（聚合根、领域不变量、命令/事务、出站端口，领域对象与数据库表/PO 严格分离、不机械 1:1 对应、转换落在出站适配器；允许边缘能力显式减层）、读路径 CQRS 查询模型、持久化表结构（接住业务消亡口径）、按需 Mermaid UML 图（`flowchart`、`classDiagram`、`stateDiagram-v2`、`sequenceDiagram`、`erDiagram`）以及跨文件一致性自检。
- **v1.2.46**：全量统一文档与模板文件名前缀规范（写入 `standards/naming.md`）：业务与 UX 用 `ba-`（`ba-solution.md`、`ba-ux-index.md`、`ba-ux-page.md`、`ba-drill-notes.md`）、技术与 ADR 用 `tech-`（`tech-overview/domain/database/api/adr.md`）、研发用 `dev-`（`dev-story.md`、`dev-story-spec.md`、`dev-loop-run.md`）、质量用 `qa-`（`qa-test-report.md`）、运维用 `ops-`、外部调研用 `research-`；`check-prototypes.sh` 与 `upgrade.sh` 兼容旧文件名并自动清理升级残留旧模板。
- **v1.2.47**：本项目托管的全部 16 个 Skill 统一增加 `fu-` 前缀（取中国传统文化中的「福」），如 `fu-start-feature`、`fu-ba-solution-design`、`fu-dev-run`、`fu-loop-run` 等；同步 `catalog.json`、`AGENTS.md` / `CLAUDE.md`、`check-handoff.sh`、`verify-workspace.sh` 及全部交叉引用，`upgrade.sh` 升级时自动清理改名前的 15 个旧 Skill 目录。
- **v1.2.48**：`fu-loop-run` 明确要求启动前先在 Workspace 根 `git pull --ff-only` 拉取最新代码，且每条 Story 执行前按 `fu-git-worktree` 拉取服务仓最新代码；`fu-git-worktree` 补齐本地与远端均已有 `feature/<milestone>/<name>` 分支时，检出 worktree 后立即 `git merge --ff-only origin/feature/<milestone>/<name>` 对齐远端最新提交的规则。
- **v1.2.49**：其余单步 Skill 及 `AGENTS.md` 门禁统一增加执行前代码同步检查：开始前先 `git fetch` 与 `git status` 判断 Workspace（及本次涉及的 `repo/<repo>/`）是否需要更新、本地是否有未提交改动，告知现状并询问人是否同步最新代码，经人同意后再快进拉取，不丢本地改动。
- **v1.2.50**：`fu-ops` 启动即向人询问并确认线上对应的发布分支或 Tag，问题调研与根因分析一律基于该指定发布版本源码（而非最新开发主干）进行，改代码修复前确认修复基线与是否回流其他分支；同步升级 `fu-git-worktree`（与 `fu-start-feature`），通用支持基于默认分支或指定的 `release/*` 分支 / Tag 直接创建 `feature/` 或 `hotfix/` 独立 worktree（无需切换 `repo/<repo>/` 原检出）。
- **v1.2.51**：补齐 `.workspace/standards/` 工程规范与机械检查 Harness：新增 `ddd.md`、`api.md`、`database.md`、`security.md` 四份短清单规则（跨项目通用红线，不绑具体技术选型），补强 `test.md` 用例设计维度与自动化测试反模式红线，扩充 `ArchUnitHexagonal.java` 锁住入站不越层直连持久化与读路径不调用写仓储；在 `fu-technical-design`、`fu-dev-run` 按需加载与自检，在 `scaffold/docs/project-standards/README.md` 给出项目级选型必选清单，并纳入 `verify-workspace.sh` 与冒烟检查。
- **v1.2.52**：质量环对 API 与功能做业务场景**全量再验**（可观察结果，不测实现）：每条 AC 与每个跨 API 失败分支在质量侧均有对应用例，不因开发自动化已绿而跳过；功能用例强制评估 Playwright（或同等工具）可行性并分流到 `e2e-cases` / `manual-cases`；新增 `qa.md`、`qa-plan` / `qa-cases` 模板与覆盖矩阵自检；`qa-cases` 强制「从 AC/失败分支展开」检查表（主成功、等价类、边界、状态转移、权限归属、幂等、决策表高风险组合），适用无用例则保持 `draft`；报告含矩阵结论与环境；计划可与开发并行，执行与报告在构建进测试环境之后。
- **v1.2.53**：质量环产物目录对齐两层上下文：计划与用例改落本迭代 `features/<milestone>/feature_<name>/qa/` 只维护一份，功能用例自动化可行性只在用例内标注、冒烟只在矩阵勾选，不再分流抄写到 `e2e-cases` / `manual-cases` / `smoking-cases`；报告归档 `docs/test-cases/reports/qa-report-<milestone>-<feature>.md`，长期回归用例迭代结束由 `fu-sync-feature` 按模块沉淀到 `docs/test-cases/cases/<module>/`。新增质量环静态扫描 Skill `fu-qa-scan` 与模板 `qa-scan-report.md`（只读追踪代码、带源码行号证据，并反向回填用例缺口）。同时收紧 `fu-qa-design` / `qa.md` / `qa-cases.md` 覆盖硬约束：先逐字段定口径再写用例、边界值须显式枚举临界点（禁只写「超限」）、格式校验必含改名欺骗与直调绕过（区分扩展名与魔数）、权限/归属拆细 5 项（含跨关联资源归属与直调伪造参数）、状态机绕过与幂等并发（TOCTOU）固定入表；功能用例确立真实使用者视角（从业务角色与任务出发而非代码分支反推，写清角色/目标/操作路径，真实误操作如填错、漏填、退出重进、重复提交为必查维度）；同时补齐业务语义防漏三步：可测性扫描加「字段语义不变量清单」（含跨入口关联实体前提）、展开表「边界值」升格为「语义边界（语义约束+临界点）」、写完用例后必做一轮「常识反向扫描」。

下一步：实现随安装器演进。本文件不写业务代码。
