# fu-ai4se-infra

面向 AI 辅助软件工程（AI4SE）的可安装工程基础设施，与具体业务解耦。装进业务项目的 Workspace 后，通过统一的目录约定、五环 Skill、工程规范与机器门禁，让人和 AI 在同一份可信上下文上协作交付。

当前版本见 [`VERSION`](VERSION)，变更记录见 [`CHANGELOG.md`](CHANGELOG.md)。

## 安装后会得到什么

执行 `install.sh` 后，会在目标业务项目的 Workspace 中铺出：

- **两层上下文目录**：`docs/`（项目整体沉淀）、`features/<milestone>/feature_<name>/`（当前迭代工作区）与 `repo/`（服务代码仓挂载点）
- **多工具导航与投影**：根目录 `AGENTS.md`，以及按 `--tools` 生成的 Claude Code / Cursor / OpenCode / Codex 投影
- **托管 Skill、规范与门禁**：`.workspace/` 下的五环 Skill、默认工程规矩与模板、清单（`.workspace/harness/catalog.json`）、自检（`.workspace/scripts/verify-workspace.sh`）和环间门禁（`.workspace/scripts/check-handoff.sh`）
- **托管与自管隔离**：自管区只在文件不存在时初始化；后续用 `upgrade.sh` 升级时只更新 `.workspace/` 托管区，不覆盖业务正文与项目规范

## 设计理念：为什么是这 5 个环

AI 编程时代，写代码本身不再是最慢的环节；真正拖垮交付的往往是三件事：**上下文散落失真**（需求在聊天里、规矩在人脑里、AI 每次靠猜）、**无边界乱改**（没对齐代码基线就动手、改弱测试迁就实现、半成品污染长期文档）、以及**交付与线上断层**。

`fu-ai4se-infra` 不造黑盒自动编排平台，而是把软件工程拆成 **4 个端到端交付主环 + 1 个横切全流程的知识环**，用显式文档状态（`draft → ready-for-review → approved → done`）、机器门禁脚本和人工审批点，划清「AI 高速产出」与「人守住决策与合入」的边界：

1. **① 需求环 — 先收敛契约，再写代码**：原始材料不等于已批准需求。先对齐现有代码基线，再依次定稿业务方案、界面信息架构与原型、四分技术方案（概览 / 领域 / 数据库 / 接口与错误码），最后拆出满足 INVEST 与 DoR 的 Story，避免 AI 带着歧义盲写。
2. **② 开发环 — 隔离执行、测试先行、全绿才推**：先确认本地运行环境（缺 `dev-runtime.md` 自动触发 `fu-runtime-check`），在独立 `git worktree` 中开发不污染主干检出；先写 Spec 与自动化用例（单元 / 集成 / 功能）再写业务代码，全仓约定测试全绿才推远端分支，MR 永远由人合入。
3. **③ 质量环 — 两阶段并行验收，缺陷精准溯源**：Story 拆出即可与开发并行编写测试计划与人工用例（不挡开发），待开发合入构建进测后执行验收并输出留存仓库的迭代报告，问题逐条标明所属 `feature / story`，由人决定是否放行上线。
4. **④ 运维环 — 按线上发布基线定因与热修闭环**：线上故障独立触发，先向人确认生产实际运行的 `release/*` 分支或 Tag，**绝不拿最新开发主干猜线上**；按确认基线定因、在独立 `hotfix` worktree 补回归用例修复，全绿后由人评审合入并按需回流。
5. **⑤ 知识环（横切全流程） — 隔离半成品与整体真理，让上下文越用越准**：只跑前四个环会导致知识散落在旧迭代里。知识环把进行中草稿隔离在 `features/`，迭代收尾经人审增量同步进 `docs/`（`fu-sync-feature`），零散小改单点写回（`fu-context`），长期取舍升格为 ADR，项目规范沉淀进 `docs/project-standards/`——保证下一轮迭代时，人和 AI 都站在最新、可信的事实之上。

## 五环流程与架构图

![00 · 五环端到端总览](docs/assets/00-五环端到端总览.png)

<details>
<summary>展开查看各环详图与 Workspace 目录结构（01 ~ 06）</summary>

### 01 · 需求环详图
![01 · 需求环详图](docs/assets/01-需求环详图.png)

### 02 · 开发环与 Git 隔离
![02 · 开发环与 Git 隔离](docs/assets/02-开发环与Git隔离.png)

### 03 · 质量环详图
![03 · 质量环详图](docs/assets/03-质量环详图.png)

### 04 · 运维环与线上热修流程
![04 · 运维环与线上热修流程](docs/assets/04-运维环与线上热修流程.png)

### 05 · 知识环详图
![05 · 知识环详图](docs/assets/05-知识环详图.png)

### 06 · Workspace 目录与权责边界
![06 · Workspace 目录与权责边界](docs/assets/06-Workspace目录与权责边界.png)

</details>

## 安装

```bash
./install.sh --list
./install.sh /path/to/my-workspace --name "项目名" --tools claude,cursor --dry-run
./install.sh /path/to/my-workspace --name "项目名" --tools claude,cursor
```

`--tools` 可多选，接受 `claude`（也可写成 `claudecode`）、`cursor`、`opencode` 与 `codex`。省略目录、`--name` 或 `--tools` 且在终端里运行时，脚本会询问。

各工具投影：

- `claude`：`.claude/skills` + `CLAUDE.md`
- `cursor`：`.cursor/skills` + `.cursor/rules/ai4se.mdc`
- `opencode`：`.opencode/skills`（原生读取根 `AGENTS.md`）
- `codex`：`.agents/skills`（原生读取根 `AGENTS.md`）

装完后在 Workspace 里执行 `.workspace/scripts/verify-workspace.sh`。通过后由人提交并推到 Git。

## 校验本仓库

```bash
./.agents/verify.sh
./.agents/verify.sh --fast
```

## 升级

```bash
./upgrade.sh /path/to/my-workspace
./upgrade.sh /path/to/my-workspace --yes
```

不加 `--yes` 只展示版本差异和变更记录，不写文件。确认后只会覆盖托管区。若 Infra 仓库配置了 `origin`，升级前会先 `git pull --ff-only`。

## 托管与自管

| 托管（upgrade 可覆盖） | 自管（不覆盖） |
|---|---|
| `.workspace/`（Skill、默认规矩、门禁脚本、导航）。不进 Git | `docs/` 下业务正文、`features/`、`repo/` |
