# 默认工程规矩

这些文件由 Infra 安装，升级时覆盖。不要在 Workspace 里手改。

| 文件 | 内容 |
|---|---|
| `architecture.md` | 代码仓放法、依赖方向、读写分离 |
| `layers.md` | Java 与 Vue 各层允许和禁止的事，以及 ArchUnit 机械检查 |
| `ddd.md` | 务实 DDD 聚合边界、封装与不变量、端口化、CQRS 与减层门槛 |
| `api.md` | HTTP 语义、错误码红线、幂等并发、数据表示与兼容性 |
| `database.md` | 表命名与类型红线、消亡与唯一索引兼容、索引与安全迁移 |
| `security.md` | 认证越权、服务端数据归属校验、注入防护与敏感信息红线 |
| `naming.md` | 命名、注释、文档前缀与文档状态 |
| `test.md` | 三层自动化测试、用例设计原则、反模式红线与推远端门禁 |
| `qa.md` | 质量环 API/功能全量再验、覆盖矩阵、Playwright 可行性与和开发环边界 |
| `adr.md` | 决策记录怎么写；长期正文在 `docs/technical/adr/` |
| `templates/` | 复制后使用的模板（含 `ArchUnitHexagonal.java`） |

本项目额外规矩写在 `docs/project-standards/`。冲突时以项目规范为准。
