# 迭代工作区

按里程碑或版本分目录，每个 feature 再占一层：

```text
features/20270130/feature_activity/
  business/
  technical/
  stories/
  prototypes/
  decisions/
  worktrees/          # 本 feature 的服务仓 worktree，不进 Git
```

从 `features/_template/` 复制到 `features/<milestone>/feature_<name>/`。迭代结束后运行 `fu-sync-feature`，把该留下的内容同步进 `docs/`。已结束的目录可移到 `features/_done/<milestone>/feature_<name>/`。
