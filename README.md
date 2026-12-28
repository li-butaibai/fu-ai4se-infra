# fu-ai4se-infra

与具体业务无关的工程基础设施。装进业务项目的 Workspace 后，人和 AI 共用同一份项目上下文。

范围以 [`docs/discovery/fu-ai4se-infra-需求-Discovery.md`](docs/discovery/fu-ai4se-infra-需求-Discovery.md) 为准。当前版本见 [`VERSION`](VERSION)。

## 现在能做什么

`0.1.1` 在安装骨架之上，对照 harness-suite 补了 catalog、自检、dry-run 与开迭代 / 拷问 Skill：

- 铺出 Workspace：`docs/`（整体沉淀）+ `features/<milestone>/feature_<name>/`（迭代进行中）
- 导航 `AGENTS.md` 与 Claude Code / Cursor / OpenCode / Codex 投影
- 默认工程规矩、Loop Skill、`.workspace/scripts/verify-workspace.sh`、`.workspace/harness/catalog.json`
- 自管区只在文件不存在时初始化

Skill 是 L3 步骤说明，供人在工具里点名执行，不是自动编排引擎。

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
