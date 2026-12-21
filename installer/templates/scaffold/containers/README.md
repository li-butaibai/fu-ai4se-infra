# 服务代码

每个服务是独立的 Git 仓库，用 submodule 挂到这里：

```bash
git submodule add <仓库地址> containers/<repo>
```

目录名只区分仓库，不再按前端或后端分层。这个仓库是什么、怎么构建、怎么测试，写在该仓自己的 README 里。

文档和 Skill 只放在 Workspace 根目录，不要装进服务仓。
