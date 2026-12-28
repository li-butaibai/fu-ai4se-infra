# 服务代码

每个服务是独立的 Git 仓库，用 submodule 挂到这里：

```bash
git submodule add <仓库地址> repo/<repo>
```

用户说「给我添加这个代码库」时，用 `fu-add-repo` 完成上面这件事。

目录名只区分仓库，不再按前端或后端分层。这个仓库是什么、怎么构建、怎么测试，写在该仓自己的 README 里。

开发时不要改这个检出上的代码。用 `fu-git-worktree` 建 feature 分支，在对应迭代的 `features/<milestone>/feature_<name>/worktrees/<repo>/` 里做。

文档和 Skill 只放在 Workspace 根目录，不要装进服务仓。
