---
name: install-fu-ai4se-infra
description: 把 fu-ai4se-infra 安装或升级到指定 Workspace。用户说初始化 workspace、安装 infra、升级 harness 时使用。
---

# 安装 / 升级 fu-ai4se-infra

## 安装

确认 **Workspace 目录**（不要默认装到当前 Infra 仓库里）。

```bash
./install.sh <workspace 目录> --name "项目名" --tools claude,cursor,opencode,codex
./install.sh <workspace 目录> --name "项目名" --tools claude,cursor,opencode,codex --dry-run
```

工具可写 `claude`、`claudecode`、`cursor`、`opencode`、`codex`，可多选。

## 升级

```bash
./upgrade.sh <workspace 目录>           # 只展示
./upgrade.sh <workspace 目录> --yes     # 写入托管区
```

## 装完

在 Workspace 运行 `.workspace/scripts/verify-workspace.sh`，由人提交推送。

路径约定见 Infra 仓库 `installer/placeholders.md`。Skill 清单见 `installer/catalog.json`。
