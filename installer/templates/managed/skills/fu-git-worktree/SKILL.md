---
name: fu-git-worktree
description: 先把服务仓默认分支更新到远端最新，再创建 feature 分支和独立 worktree。完成后推送分支并清理本地 worktree。不创建 MR。
---

# 服务仓 feature worktree

在 `repo/<repo>/` 里开发时用本 Skill。Workspace 自己的提交用 `fu-git-submit`。

## 何时用

开始改某个服务仓之前，先准备基础环境。对应的 feature 是 `features/<milestone>/feature_<name>/`。

## 准备基础环境

1. 进入 `repo/<repo>/`。这个检出保持原分支，不要在这里切到 feature 分支。
2. 有未提交改动时停止。不要在脏工作区上更新。
3. `git fetch`。默认分支用 `origin/HEAD` 指向的那一条。当前检出不是这条默认分支时停止，告诉人现在在哪一条，请人决定是否先回到默认分支。不要为了更新切到 feature 分支。
4. 当前提交已经等于 `origin/<默认分支>` 时，代码已是最新。落后时在这条默认分支上 `git merge --ff-only origin/<默认分支>`。不能快进，或本地有远端没有的提交时停止，把两边的差异告诉人。不要 `reset --hard`，不要 `--force`。
5. 这次更新只前进服务仓里的默认分支检出。不要为此把子模块指针提交进 Workspace。
6. 默认分支已是最新之后，再创建 feature 分支和 worktree。分支名是 `feature/<milestone>/<name>`。独立目录是该 feature 下的 `features/<milestone>/feature_<name>/worktrees/<repo>/`。
7. 分支还不存在时：

```bash
git worktree add -b "feature/<milestone>/<name>" \
  "<workspace>/features/<milestone>/feature_<name>/worktrees/<repo>" \
  "origin/<默认分支>"
```

远端已有该分支时：

- 本地尚无该分支：`git worktree add -b "feature/<milestone>/<name>" "<目录>" "origin/feature/<milestone>/<name>"`
- 本地已有该分支：`git worktree add "<目录>" "feature/<milestone>/<name>"`，随后进入该 worktree 执行 `git merge --ff-only "origin/feature/<milestone>/<name>"` 对齐远端最新提交；不能快进或出现分叉时停止并告知人，不要 `reset --hard`，不要 `--force`。

目录或分支已在别的 worktree 检出时停止，不要覆盖。

同一条分支不能同时出现在两个目录。所以分支只在这个新目录里检出。

## 在 worktree 里做

代码、自动化测试和评审都在 `features/<milestone>/feature_<name>/worktrees/<repo>/`。测试命令以该仓 README 为准，失败就不推。

提交、`pull --rebase` 和冲突处理按 `fu-git-submit` 的规则，但仓库是这个 worktree，不是 Workspace 根。

## 完成

1. 在 worktree 里 `git push -u origin HEAD`。不要 `--force`。
2. 工作区干净后，回到 `repo/<repo>/` 执行 `git worktree remove <目录>`。还有未提交改动时停止，不要 `--force`。
3. 把远端分支名告诉人。MR 由人自己提交。不要创建或合并 MR，不要合并主分支。

## 不要做

- 不要在 `repo/<repo>/` 的原检出里改 feature 代码
- 不要把 `features/**/worktrees/` 提交进 Workspace
- 不要在清理 worktree 之前删掉远端分支

