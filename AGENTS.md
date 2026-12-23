# fu-ai4se-infra（本仓库）

本仓库是基础设施，不是业务 Workspace。改这里的模板和脚本，再通过 `install` / `upgrade` 进入业务项目。

## 读什么

| 目的 | 文件 |
|---|---|
| 已锁范围 | `docs/discovery/fu-ai4se-infra-需求-Discovery.md` |
| 怎么装 | `README.md`、`install.sh` |
| Skill 清单 | `installer/catalog.json` |
| 路径约定 | `installer/placeholders.md` |
| 托管文件从哪来 | `installer/templates/managed/` |
| 只铺一次的说明 | `installer/templates/scaffold/` |
| 自检 | `.agents/verify.sh` |
| 版本 | `VERSION`、`CHANGELOG.md` |

## 不要做

- 不要把业务项目的设计文档写进本仓库
- 不要在 Workspace 里手改 `.workspace/standards/`；要改默认规矩就改本仓库再升级
- 本项目特有的规范放进该 Workspace 的 `docs/project-standards/`
