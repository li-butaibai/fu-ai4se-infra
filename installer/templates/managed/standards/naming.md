# 命名与注释

## Java

- 包名全小写，按领域概念划分，不按技术层次把所有命令堆进一个 `service` 包
- 命令与查询使用不同的类型名，避免一个对象同时承担写入和展示
- 端口用业务语言命名，适配器名体现技术（如 `Jdbc`、`Http`）

## Vue

- 页面、组件、接口封装分目录
- 接口封装的文件名与资源对应，不把全部请求放进一个文件

## 注释

代码能表达的名称和结构不写注释。注释只保留读者无法从代码看出的原因、约束或坑。不写复述代码的注释。

## 文档文件名前缀

Workspace 里的设计与过程文档统一按角色/环加前缀（`.workspace/standards/templates/` 下的模板文件同步遵循）：

| 前缀 | 归属 | 产出文件名示例 |
|---|---|---|
| `ba-` | 业务方案、追问与界面原型 | `business/ba-<module>.md`、`decisions/ba-drill-notes.md`、`prototypes/ba-ux-index.md`、`prototypes/ba-ux-<page>.md` / `.html` |
| `tech-` | 技术方案与 ADR | `technical/tech-overview.md`、`tech-domain.md`、`tech-database.md`、`tech-api.md`、`decisions/tech-adr-<nnn>-<slug>.md` |
| `dev-` | 研发 Story、Spec、Runtime 与 Loop 进度 | `stories/dev-story-<nnn>-<slug>.md`、`dev-story-<nnn>-<slug>-spec.md`、`decisions/dev-runtime.md`、`decisions/dev-loop-run.md` |
| `qa-` | 质量计划、用例、静态扫描与报告 | 本迭代 `features/<milestone>/feature_<name>/qa/qa-plan.md`、`qa-cases-*-api.md` / `qa-cases-*-func.md`、`qa-scan-report.md`；报告 `docs/test-cases/reports/qa-report-<milestone>-<feature>.md`；长期回归 `docs/test-cases/cases/<module>/qa-cases-*.md`；模板含 `qa-plan.md`、`qa-cases.md`、`qa-scan-report.md`、`qa-test-report.md` |
| `ops-` | 线上问题记录 | `docs/ops/ops-<date>-<slug>.md` |
| `research-` | 外部与竞品调研 | `decisions/research-<topic>.md`、`docs/intake/research-<topic>.md` |

## 文档状态

设计与 Story 在文首标明 `status`：`draft`、`ready-for-review`、`approved`。
