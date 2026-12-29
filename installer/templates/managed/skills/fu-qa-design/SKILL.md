---
name: fu-qa-design
description: 质量环对 API 与功能做业务场景全量再验。Story 拆出后写计划与用例；构建进测试环境后再执行并写报告。不因开发自动化已绿而跳过。
---

# 质量设计

## 何时用

本迭代 `features/<milestone>/feature_<name>/` 中 Story 已拆出且不再是 `draft`。可与 `fu-dev-run` 并行写**计划与用例**。**执行与报告**要等对应构建进入测试环境后再做。

开始前先在 Workspace 根 `git fetch` 并检查 `git status`：判断远端是否有更新、本地是否有未提交改动；需要更新或存在未提交改动时先告知并询问人是否同步最新代码，经人同意后再快进拉取（`git pull --ff-only`），不丢本地改动。

读：已批准业务设计、Story/AC、`technical/tech-api.md`（及本迭代相关 technical 切片）、`.workspace/standards/qa.md` 与 `test.md` 中质量相关约定。需要时读开发 `*-spec.md` 作对照，不因此删减质量覆盖。

## 口径（必须遵守）

- **全量再验**：每条 AC、以及 `tech-api.md` 每个跨 API 业务失败分支，质量侧都有对得上的 API 与功能用例（无界面时功能列按下方矩阵规则）。不允许「开发已绿就跳过」。
- **测业务可观察结果**：Given / When / Then；断言状态、调用方可见返回、稳定错误码。不测实现细节。
- **本版只做 API + 功能**；不重写单元/领域单测（仍归 `fu-dev-run`）。
- 细则见 `.workspace/standards/qa.md`。

## 阶段 A：计划与用例（可与开发并行）

### 1. 设计可测性扫描

写计划前先扫：

- 每条 AC 是否有可观察结果
- 业务失败是否在 `tech-api.md` 有稳定错误码
- 状态、权限、数据归属是否写清

不可测或缺口记入计划的「设计风险 / 待确认」；严重时停下请人补业务或技术方案，不在坏契约上堆用例。

### 2. 写测试计划

复制 `.workspace/standards/templates/qa-plan.md`，落到 `docs/test-cases/`（如 `qa-plan-<milestone>.md` 或按 feature 命名）。写清范围、风险、准入/准出、环境假设，以及**覆盖矩阵**（见模板）。

覆盖矩阵：

| 行 | 列 |
|---|---|
| 每条 AC；每个跨 API 失败分支 | `API用例`、`功能用例`、可选`冒烟勾选` |

每一行的 API 列与功能列都不能空。业务方案该功能「界面操作」为「无」时，功能列可写 `N/A（无界面）`，须与方案一致；API 列仍必填。

### 3. 拆并写用例

复制 `.workspace/standards/templates/qa-cases.md`。可按模块拆成多份（如 `qa-cases-<module>-api.md`、`qa-cases-<module>-func.md`），或一份内分 API / 功能两节。

先填模板里的**「从 AC / 失败分支展开」表**：矩阵每一行勾选主成功、等价类、边界、合法/非法状态转移、权限归属、幂等（不适用标 N/A + 原因）；再按勾选结果写 API/功能用例，并把用例号填回展开表。多条件时用决策表只抽高风险组合。适用维度无对应用例则保持 `draft`。

- **API**：测试环境接口；AC 成功路径 + 失败分支（错误码、权限/归属、冲突、非法状态）。断言稳定错误码与可观察结果；成功路径不编错误码。
- **功能**：用户可感知端到端场景。每条必须标注自动化可行性：
  - `可 Playwright`（或项目同等工具）→ 步骤写入 `docs/test-cases/e2e-cases/`，尽量与后续脚本同构；不在本 Skill 强制选定具体框架。
  - `不可自动化` → `docs/test-cases/manual-cases/` + 原因。
  - `待定` → 保持 `draft`，补环境信息后再执行。
- 一条 = 一个场景、一个可观察结果。跨 Story 旅程单独成条；Given 只用已写明的输入、事件或接口。
- 冒烟从全量用例中勾选最短子集，写入 `smoking-cases/` 或计划中的冒烟列，不另定覆盖口径。

### 4. 计划与用例自检

送到人审或开执行前：

- 矩阵无空格（无界面功能列仅允许规范内的 `N/A`）
- **展开表**每一行：适用维度均有用例号，或已标 N/A 且有原因（见 `qa-cases.md` 自检）
- 每条用例能追溯到 Story + AC 或错误码/失败分支，并标明展开来源
- 功能用例均已标注自动化可行性；「可」的在 `e2e-cases/`，「不可」的在 `manual-cases/` 且有原因
- 无不测实现、无「支持/优化」式不可判定句

不通过则保持 `draft`。

## 阶段 B：执行与报告（构建进测试环境之后）

1. 确认测试环境构建与准入条件（见计划）。
2. 按计划执行 API 与功能用例（含冒烟勾选）。开发自测全绿不代替本步。
3. 复制 `.workspace/standards/templates/qa-test-report.md`，写成 `docs/test-cases/reports/qa-report-<milestone>.md`（或计划约定名）。写明：环境与范围、矩阵执行结论、执行了哪些用例、问题表（**所属 feature / story**）、遗留、非问题、原因与后续改进。

缺陷用哪个外部工具由项目自定。报告必须留在仓库里。

## 回流

改所有项目的默认规矩 → 记给 Infra，不要手改 `.workspace/standards/`。只影响本项目 → `docs/project-standards/`。

## 结束

计划与用例已落盘；环境就绪后报告已落盘。是否放行由人决定。质量环不挡住 `fu-dev-run`。

机器衔接：`.workspace/scripts/check-handoff.sh <milestone> <name> fu-qa-design` 在 Story 已拆出（不再是 `draft`）时开启。脚本不检查报告是否已写、也不检查矩阵是否填满——由本 Skill 自检与人审约束。
