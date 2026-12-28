---
name: fu-git-submit
description: 提交并推送 Workspace 当前分支。包含 add、commit、pull --rebase、处理冲突和 push。不合并主分支。
---

# 提交 Workspace

其他 Skill 要提交 Workspace 仓库时调用本 Skill。服务仓的开发、推送和清理用 `fu-git-worktree`，不在这里做。

## 何时用

Workspace 根仓库有要留下的改动，例如 `docs/`、`features/`、导航或子模块指针。人已经同意这次可以推当前分支。

## 步骤

1. 在 Workspace 根看 `git status`、`git diff` 和最近几条 `git log`。确认当前分支。当前在主分支上时先停下来问人，不要把未评审的改动直接推上主分支。
2. `git add` 只加入这次要提交的文件。不要加入 `.env`、凭证、`*.local.md`、`.workspace/local/`。
3. `git commit`。说明为什么改。钩子失败就修好再提交一次。不要 `--no-verify`。不要 amend，除非人明确要求，且这次提交是刚做的、还没有推送。
4. `git pull --rebase`。当前分支没有上游时，先 `git fetch`，再变基到远端默认分支，并告诉人变基到了哪一条。不要变基主分支。
5. 出现冲突时停在冲突上：`git status` 列出文件，读两边后按这次改动的意图改完，`git add` 已解决的文件，再 `git rebase --continue`。不要 `rebase --skip`，不要整文件用 `--ours` 或 `--theirs` 盖掉。人要求放弃这次变基时用 `git rebase --abort`。
6. `git push`。没有上游时用 `git push -u origin HEAD`。不要 `--force`。不要合并主分支。

服务仓的代码要先在 `repo/<repo>/` 里提交并推送。Workspace 这次只在需要时记录已经推送过的子模块指针。

## 结束

当前分支已在远端，工作区对这次改动是干净的。若停在钩子失败或冲突，说明卡在哪一个文件。

## 不要做

- 不要自动合并主分支
- 不要提交密钥或个人本地文件
- 不要在服务仓目录里把本 Skill 的命令跑到错误的仓库
