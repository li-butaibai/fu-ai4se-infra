# AI4SE Infra

与具体业务无关的工程基础设施。装进业务项目的 Workspace 后，人和 AI 共用同一份项目上下文。

范围以 [`docs/discovery/AI4SE-Infra-需求-Discovery.md`](docs/discovery/AI4SE-Infra-需求-Discovery.md) v1.2.6 为准。当前版本见 [`VERSION`](VERSION)。

## 现在能做什么

`0.1.1` 在安装骨架之上，对照 harness-suite 补了 catalog、自检、dry-run 与开迭代 / 拷问 Skill：

- 铺出 Workspace：`docs/`（整体沉淀）+ `features/<milestone>/feature_<name>/`（迭代进行中）
- 导航 `AGENTS.md` 与 Claude Code / Cursor 投影
- 默认工程规矩、Loop Skill、`scripts/verify-workspace.sh`、`.agents/harness/catalog.json`
- 自管区只在文件不存在时初始化

Skill 是 L3 步骤说明，供人在工具里点名执行，不是自动编排引擎。

## 安装

```bash
./install.sh --list
./install.sh /path/to/my-workspace --name "项目名" --tools claude,cursor --dry-run
./install.sh /path/to/my-workspace --name "项目名" --tools claude,cursor
```

`--tools` 可多选，接受 `claude`（也可写成 `claudecode`）与 `cursor`。省略目录、`--name` 或 `--tools` 且在终端里运行时，脚本会询问。

装完后在 Workspace 里执行 `scripts/verify-workspace.sh`。通过后由人提交并推到 Git。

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
| `.agents/skills/`、`.agents/overlay/`、`docs/standards/`、`scripts/verify-workspace.sh`、导航文件 | `docs/` 下业务正文、`features/`、`containers/` |
