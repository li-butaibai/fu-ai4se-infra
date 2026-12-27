# 本迭代技术方案

统一拆为四份 `tech-` 前缀文档，分别从 `.workspace/standards/templates/` 复制：

- `tech-overview.md`：切片索引、模块划分与依赖图、系统集成、核心链路时序、关键决策
- `tech-domain.md`：写路径务实 DDD 领域层 + 读路径 CQRS 查询模型
- `tech-database.md`：持久化表结构、ER 图、出站适配与消亡口径落法
- `tech-api.md`：API 契约、响应封装与错误码表

某项无改动时不建对应文件，在 `tech-overview.md` 切片表里明写原因。
