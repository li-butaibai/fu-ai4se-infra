# 路径与占位符约定

安装进 Workspace 的 Skill 使用相对路径（相对 Workspace 根）。`.workspace/` 由 install 生成，不进 Git。  
渲染时仅替换导航类文件中的 `{{PROJECT_NAME}}`、`{{INFRA_VERSION}}`、`{{TOOLS}}`、`{{NAV_FILE}}`（独立模式为 `AGENTS.md`，Qabirc 宿主模式为 `AGENTS.local.md`）、`{{REPOS_DIR}}`（默认 `repo`，Qabirc 宿主已有 `repos/` 时为 `repos`）。

| 约定路径 | 含义 |
|---|---|
| `AGENTS.md` | 导航地图 |
| `.workspace/skills/` | 托管 Skill |
| `docs/` | 项目整体已沉淀上下文 |
| `docs/intake/` | 客户原始材料 |
| `docs/business/` | 已同步的业务沉淀 |
| `docs/technical/` | 已同步的技术方案 / ADR |
| `.workspace/standards/` | Infra 默认工程规矩（托管） |
| `docs/project-standards/` | 本项目自定义规范 |
| `docs/test-cases/` | 测试计划、用例、报告 |
| `docs/ops/` | 线上问题记录 |
| `features/<milestone>/feature_<name>/` | 当前迭代工作区 |
| `features/_template/` | 新迭代复制用模板 |
| `features/_done/` | 已结束迭代档案（可选） |
| `repo/<repo>/` | 服务仓 submodule |
| `features/<milestone>/feature_<name>/worktrees/<repo>/` | 该 feature 的服务仓 worktree（不进 Git） |
| `.workspace/scripts/verify-workspace.sh` | Workspace 形状检查 |

与 ai4se-harness-suite 的差异：不使用 `docs/features` / `docs/facts` / `docs/architecture` 作为主路径；迭代过程在 `features/<milestone>/feature_<name>/`，沉淀在 `docs/`。
