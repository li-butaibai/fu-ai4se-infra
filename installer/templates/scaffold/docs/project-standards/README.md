# 本项目规范

只在本项目偏离 `.workspace/standards/` 时往这里写。升级不会覆盖本目录。

视觉识别写在 `vi.md`。没写之前，`fu-ba-ux-design` 不会自己编一套视觉。

与 `.workspace/standards/` 冲突时，以本目录为准，并在相关条目里点名冲突的默认文件。

能自动检查的约束，要在对应服务仓里落成测试或校验脚本。

## 项目级必选清单（按需补充）

`.workspace/standards/` 只写跨项目通用的工程红线；以下项目特定选型建议在本目录明确（避免每次技术方案和开发靠猜）：

- **数据库与迁移**：MySQL 还是 PostgreSQL、主键策略（雪花 / UUID / 自增）、迁移工具（Flyway / Liquibase）及脚本命名
- **API 响应与鉴权**：统一响应体字段名（如 `code/message/data` 或 RFC 7807）、错误码前缀约定、鉴权方案（JWT / Session / Sa-Token）
- **代码与模块减层清单**：哪些边缘模块允许按 `ddd.md` 减层、各仓测试与静态检查命令差异
- **视觉规范**：`vi.md`（色板、排版、组件库与交互约定）
