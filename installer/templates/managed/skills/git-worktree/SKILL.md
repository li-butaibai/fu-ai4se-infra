---
name: git-worktree
description: 为 containers 里的服务仓创建 feature 分支和独立 worktree，在其中开发和测试，完成后推送分支并清理本地 worktree。不创建 MR。
---

# 服务仓 feature worktree

在 `containers/<repo>/` 里开发时用本 Skill。Workspace 自己的提交用 `git-submit`。

## 何时用

开始改某个服务仓。对应的 feature 是 `features/<milestone>/feature_<name>/`。

## 建工作区

1. 进入 `containers/<repo>/`。这个检出保持原分支，不要在这里切到 feature 分支。
2. `git fetch`。默认分支用 `origin/HEAD` 指向的那一条。
3. 分支名是 `feature/<milestone>/<name>`。独立目录是 Workspace 根下的 `.worktrees/<repo>/<milestone>-<name>/`。
4. 分支还不存在时：

```bash
git worktree add -b "feature/<milestone>/<name>" \
  "<workspace>/.worktrees/<repo>/<milestone>-<name>" \
  "origin/<默认分支>"
```

远端已有该分支时，改为 `git worktree add <目录> feature/<milestone>/<name>`。目录或分支已在别的 worktree 检出时停止，不要覆盖。

同一条分支不能同时出现在两个目录。所以分支只在这个新目录里检出。

## 在 worktree 里做

代码、自动化测试和评审都在 `.worktrees/<repo>/<milestone>-<name>/`。测试命令以该仓 README 为准，失败就不推。

提交、`pull --rebase` 和冲突处理按 `git-submit` 的规则，但仓库是这个 worktree，不是 Workspace 根。

## 完成

1. 在 worktree 里 `git push -u origin HEAD`。不要 `--force`。
2. 工作区干净后，回到 `containers/<repo>/` 执行 `git worktree remove <目录>`。还有未提交改动时停止，不要 `--force`。
3. 把远端分支名告诉人。MR 由人自己提交。不要创建或合并 MR，不要合并主分支。

## 不要做

- 不要在 `containers/<repo>/` 的原检出里改 feature 代码
- 不要把 `.worktrees/` 提交进 Workspace
- 不要在清理 worktree 之前删掉远端分支
