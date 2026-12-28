---
name: fu-add-repo
description: 用户要添加代码库时，把该 Git 仓库以 submodule 挂到 Workspace 的 repo/<name>/。
---

# 添加代码库

用户在 Workspace 里说「给我添加这个代码库」，或给出一个 Git 地址要放进本项目时，用本 Skill。

## 做什么

0. **先检查是否需要同步代码**：在 Workspace 根 `git fetch` 并看 `git status`，判断远端是否有更新、本地是否有未提交改动；需要更新或存在未提交改动时先告知并询问人是否同步最新代码，经人同意后再快进拉取（`git pull --ff-only`），不丢本地改动。
1. 确认当前目录是 Workspace 根：能看到 `AGENTS.md` 和 `.workspace/harness/fu-ai4se-infra.json`。
2. 向人确认仓库地址。地址是 `https://`、`ssh://` 或 `git@` 开头的 Git URL。
3. 目录名默认取仓库名，去掉末尾 `.git`，并改成小写、数字和短横线。人指定了名字就用那个名字。名字里不能有斜杠。
4. 目标路径是 `repo/<name>/`。该路径已存在时停止，不要覆盖。
5. 在 Workspace 根执行：

```bash
git submodule add <url> "repo/<name>"
```

6. 看 `git status`。变更应是 `.gitmodules` 和 `repo/<name>`。服务仓里不写 Skill，也不写 `.workspace/standards/`。

提交这次 Workspace 变更时用 `fu-git-submit`。推送前等人同意。

## 不要做

- 不要把仓库 clone 成普通目录
- 不要加到 `repo/` 以外的父目录
- 不要按前端、后端或移动端再套一层目录

