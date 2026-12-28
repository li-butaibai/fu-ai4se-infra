---
name: fu-git-worktree
description: 先把服务仓基线（默认分支或指定的 release/* 分支 / Tag）更新到远端最新，再创建 feature 或 hotfix 分支和独立 worktree。完成后推送分支并清理本地 worktree。不创建 MR。
---

# 服务仓独立 worktree

在 `repo/<repo>/` 里开发或热修时用本 Skill（若 `.workspace/harness/project.json` 的 `reposDir` 指定了其他目录如 Qabirc 工作区的 `repos`，以 `<reposDir>/<repo>/` 为准）。Workspace 自己的提交用 `fu-git-submit`。

## 何时用

开始改某个服务仓之前，先准备基础环境。常规迭代对应的 feature 是 `features/<milestone>/feature_<name>/`；线上热修来自 `fu-ops`。

## 确定基线引用

- **常规迭代**：默认基线为 `origin/HEAD` 指向的默认分支（`origin/<默认分支>`）。若人明确指定了发布分支/Tag（如 `release/v2.1`），或该 feature 的 `README.md` 写明了基线分支，则以 `origin/<指定基线>`（或指定 Tag）作为 `<基线引用>`。
- **线上热修（`fu-ops`）**：不默认用 `origin/HEAD`，必须以人确认的发布分支或 Tag 作为 `<基线引用>`。

## 准备基础环境

1. 进入 `repo/<repo>/`。这个检出保持原分支，不要在这里切到 feature 或 hotfix 分支。
2. 有未提交改动时停止。不要在脏工作区上更新。
3. 执行 `git fetch --tags` 拉取远端最新分支与 Tag。
4. 基线核对与更新：
   - **使用默认分支时**：确认 `repo/<repo>/` 当前检出是 `origin/HEAD` 指向的默认分支（不是则停止并告诉人当前在哪条分支，请人决定是否先切回）。当前提交落后于 `origin/<默认分支>` 时执行 `git merge --ff-only origin/<默认分支>`；不能快进或本地有远端没有的提交时停止，把两边差异告诉人。不要 `reset --hard`，不要 `--force`。
   - **使用指定的 `release/*` 分支或 Tag 时**：不需要切换 `repo/<repo>/` 原检出；确认 `git fetch --tags` 后 `origin/<指定基线>` 或该 Tag 存在（不存在则停止并请人核对名称）。
5. 以上更新不把子模块指针提交进 Workspace。
6. 基线确认最新后，创建目标分支和独立 worktree：
   - 常规迭代：分支名默认 `feature/<milestone>/<name>`，独立目录是 `features/<milestone>/feature_<name>/worktrees/<repo>/`。
   - 线上热修（`fu-ops`）：分支名默认 `hotfix/<date>-<slug>`（或人指定的分支名），独立目录放在 `.workspace/local/worktrees/<repo>-<date>-<slug>/` 或对应迭代的 `worktrees/`（均不进 Git）。
7. 目标分支在远端还不存在时，基于 `<基线引用>` 创建：

```bash
git worktree add -b "<目标分支>" \
  "<worktree 目录>" \
  "<基线引用>"
```

远端已有该 `<目标分支>` 时：

- 本地尚无该分支：`git worktree add -b "<目标分支>" "<worktree 目录>" "origin/<目标分支>"`
- 本地已有该分支：`git worktree add "<worktree 目录>" "<目标分支>"`，随后进入该 worktree 执行 `git merge --ff-only "origin/<目标分支>"` 对齐远端最新提交；不能快进或出现分叉时停止并告知人，不要 `reset --hard`，不要 `--force`。

目录或分支已在别的 worktree 检出时停止，不要覆盖。

同一条分支不能同时出现在两个目录。所以分支只在这个新目录里检出。

## 在 worktree 里做

代码、自动化测试和评审都在该独立 worktree 内完成。测试命令以该仓 README 为准，失败就不推。

提交、`pull --rebase` 和冲突处理按 `fu-git-submit` 的规则，但仓库是这个 worktree，不是 Workspace 根。

## 完成

1. 在 worktree 里 `git push -u origin HEAD`。不要 `--force`。
2. 工作区干净后，回到 `repo/<repo>/` 执行 `git worktree remove <worktree 目录>`。还有未提交改动时停止，不要 `--force`。
3. 把远端分支名（以及需要合并/回流的目标分支）告诉人。MR 由人自己提交。不要创建或合并 MR，不要合并主分支。

## 不要做

- 不要在 `repo/<repo>/` 的原检出里改业务或热修代码
- 不要把 `features/**/worktrees/` 或 `.workspace/local/worktrees/` 提交进 Workspace
- 不要在清理 worktree 之前删掉远端分支
