---
name: fu-technical-design
description: 需求环内的高阶技术方案（模块化边界、务实 DDD 领域层、CQRS、表结构、API/错误码与按需 UML 图）。业务设计 approved 之后、拆 Story 之前，由架构/TL 写完。
---

# 高阶技术方案

## 何时用

本迭代业务设计在 `features/<milestone>/feature_<name>/business/` 且状态为 `approved`。

## 读什么

开始前先对 Workspace 与涉及的 `repo/<repo>/` 执行 `git fetch` 并检查 `git status`：判断远端是否有更新、本地是否有未提交改动；需要更新或存在未提交改动时先告知并询问人是否同步最新代码，经人同意后再快进拉取，不丢本地改动。

写方案之前先看规范与现有代码，不凭空设计：

1. 本迭代已批准的业务设计（`features/<milestone>/feature_<name>/business/`），以及如有相关调研 `decisions/research-*.md`。
2. `repo/` 里相关服务仓的现有包结构、模块划分、已有库表、接口封装与组件风格（只读相关部分，不要全量加载）。
3. `.workspace/standards/architecture.md`、`layers.md`、`ddd.md`、`api.md`、`database.md`、`security.md`、`naming.md`，以及 `docs/project-standards/`（冲突时以项目规范为准）和 `docs/technical/` 里真正依赖的已沉淀切片。
4. 不改代码。

## 产出

写入 `features/<milestone>/feature_<name>/technical/`，**统一拆为四份 `tech-` 前缀文档**，分别从 `.workspace/standards/templates/` 复制：

| 文件 | 模板 | 负责什么 |
|---|---|---|
| `tech-overview.md` | `tech-overview.md` | 切片索引、模块划分与边界、模块依赖图、系统集成、核心业务流程时序图、关键架构决策 |
| `tech-domain.md` | `tech-domain.md` | 写路径务实 DDD 领域层（聚合、类图、领域不变量、命令与状态机图、出站端口）+ 读路径 CQRS 查询模型 |
| `tech-database.md` | `tech-database.md` | 持久化表结构与 ER 图、出站持久化适配（领域聚合 ↔ PO/表）、消亡口径落法与迁移策略 |
| `tech-api.md` | `tech-api.md` | API 契约、响应封装与鉴权、跨 API 失败分支错误码表 |

某一项在本迭代确实无改动（例如纯前端无库表改动）时，可不建对应文件，但必须在 `tech-overview.md` 的切片表里明写「无改动（原因）」。超大跨子域 feature 可按模块加后缀细分（如 `tech-domain-<module>.md`），文件仍平铺在 `technical/` 并保持 `tech-` 前缀。

### 模块化组织

- 必须在 `tech-overview.md` 明确每个模块的职责边界、对外接口/事件与依赖方向；**禁止循环依赖，禁止跨模块直连对方库表**。
- 拆分后的独立切片供后续 `fu-split-stories` 和 `fu-dev-run` 按需精准引用（如前端 Story 只指向 `tech-api.md`，迁移 Story 只指向 `tech-database.md`）。

### 务实 DDD 领域层与 CQRS

- **写路径（Domain）**：必须明确聚合根、聚合内实体/值对象、事务边界（一事务一聚合，跨聚合只用 ID 引用）、**领域不变量**（直接对接 `test.md` 的单元测试与错误码）、应用层命令与领域服务、领域事件、以及领域定义的出站端口。**领域对象不是数据库表**：领域模型按业务不变量与行为设计，不把 PO / ORM `@Entity` 当领域对象，不混入 ORM 注解、外键列或纯存储字段；领域不得依赖 Web、ORM 和适配器实现。
- **边缘能力减层**：简单配置或边缘 CRUD 可显式标注「可减层」以减少样板，但依赖方向不变。
- **读路径（CQRS Query）**：复杂列表、检索或统计可走轻量查询模型 / DTO 直接组装返回，不必为了读去还原聚合根；查询路径禁止修改领域状态。
- **持久化与表结构**：数据库表按存储、索引与查询演进设计，不强求与领域对象 1:1 对应（单聚合可落多表，值对象可展平为列或 JSON）；领域聚合与 PO / 数据表之间的转换放在出站持久化适配器里完成。写清索引与唯一约束，并接住业务方案里核心对象的「消亡」口径（如归档表、软删字段、过期清理策略，以及删除后同名重建与唯一索引的兼容方案）。

### 按需画 Mermaid UML 图

图用来暴露结构漏洞，不为凑数而画；图旁边保留关键文字约束：

- **模块/组件依赖图（`flowchart`）**：涉及多模块、多服务仓或外部集成时必须画。
- **领域类图（`classDiagram`）**：核心写路径存在多个实体/值对象/聚合关系时必须画。
- **状态机图（`stateDiagram-v2`）**：聚合存在多状态转移时必须画，并与业务方案状态口径一致。
- **核心链路时序图（`sequenceDiagram`）**：跨模块、跨服务，或含事务边界/异步事件/外部回调的核心流程必须画，标出失败回滚路径。
- **ER 图（`erDiagram`）**：新增或改造多张关联表时画。
- 简单单表直线 CRUD 可不画图。

### 业务口径红线与错误码

删除、禁用、状态、数据归属、是否必填，以及核心对象的生命周期与消亡业务口径，以已批准的业务方案为准。本步不改这些口径。本步决定表结构、token 实现和响应封装。

每个会跨过 API 的失败分支写一行错误码。成功路径不编错误码。

| 列 | 写什么 |
|---|---|
| 错误码 | 稳定编码，不重复 |
| 何时出现 | 对应哪条业务失败 |
| 调用方看到什么 | 结果，不是文案样式 |
| 能否重试 | 可以、不可以，或只在什么条件下可以 |

不同失败不用同一个码。业务上为什么失败以已批准业务方案为准。错误码、HTTP 状态、响应里怎么放这个码在本方案里定。不用「系统错误」当作唯一错误。不留「待定」。业务方案有失败分支而这里没有对应错误码时，保持 `draft`。

需要长期保留的决策可先写在 `features/<milestone>/feature_<name>/decisions/tech-adr-<nnn>-<slug>.md`；同步进 `docs/` 时再进入 `docs/technical/adr/`。

## 写完自检

送到 `ready-for-review` 之前先自检。有一条不通过就保持 `draft`，列出缺的地方，补齐后再送审：

- 已对照 `repo/` 现有代码与 `architecture.md`、`layers.md`、`ddd.md`、`api.md`、`database.md`、`security.md` 及 `docs/project-standards/`，领域层不依赖 Web、ORM 和适配器实现
- `tech-overview.md` 已写清切片索引（无改动项明写原因）、涉及的 `repo/<repo>/` 与模块边界；跨模块/多仓已画出模块依赖图，无循环依赖，无跨模块直连对方库表
- `tech-domain.md` 写路径已明确聚合根、实体/值对象、领域不变量、命令与事务边界、出站端口（含时间/ID 等非确定性依赖端口）；领域对象与数据库表/PO 明确分离（不把 `@Entity` / PO 当领域对象、不机械按表 1:1 建模，转换落在出站适配器）；读路径已写清查询模型（可减层的边缘能力满足 `ddd.md` 门槛并已显式标注）
- `tech-database.md` 已遵守 `database.md`（避开 SQL 保留字、金额不用浮点、迁移安全），并接住业务方案中核心对象的生命周期与消亡口径（包括删除后历史引用与同名重建的唯一约束处理）
- 跨模块、聚合关系、多状态转移、复杂事务/异步链路与多表关联已按需配齐对应的 Mermaid UML 图，且图旁保留关键文字约束
- `tech-api.md` 已遵守 `api.md` 与 `security.md`（HTTP 状态码语义、幂等与并发控制、时间与金额/大整数表示、认证与服务端数据归属校验），并为业务方案的每个跨 API 失败分支写了稳定、不重复的错误码，无「待定」，没有用「系统错误」充当唯一错误
- **跨文件一致**：`tech-domain.md` 的每条领域不变量都能在 `tech-api.md` 找到对应错误码；`tech-domain.md` 的每个聚合都在 `tech-database.md` 有持久化适配说明；`tech-overview.md` 的模块与时序调用与其他三份文件一致
- 未擅自修改已批准业务方案的业务口径

## 结束

状态最多到 `ready-for-review`。人审通过后把文首 `status` 改为 `approved`。本步在需求环内结束，下一步仍是需求环的 `fu-split-stories`。开发环不从这里开始。

机器衔接：开始前跑 `.workspace/scripts/check-handoff.sh <milestone> <name> fu-technical-design`。业务设计未全部 `approved` 时停止。人把技术方案改为 `approved` 之后，`fu-split-stories` 才开启。AI 不要自己改成 `approved`。
