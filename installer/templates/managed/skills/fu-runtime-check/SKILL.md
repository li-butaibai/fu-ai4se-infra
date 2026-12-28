---
name: fu-runtime-check
description: 扫描本迭代涉及代码库运行所需的本地 runtime 环境（工具链、中间件、配置、端口与测试命令），发现问题时逐步引导用户完善并复测，最终生成 decisions/dev-runtime.md 供 fu-dev-run 使用。
---

# 运行环境扫描与引导

## 何时用

进入 `fu-dev-run` 或 `fu-loop-run` 之前，或本地启动服务、跑集成/功能测试遇到环境缺失、版本不匹配、依赖起不来时使用。

本 Skill 为开发环可选前置，不阻塞 `fu-dev-run` 门禁；生成后的 `features/<milestone>/feature_<name>/decisions/dev-runtime.md` 会被 `fu-dev-run` 与 `fu-loop-run` 直接读取复用。**当 `fu-dev-run`（默认模式）或 `fu-loop-run` 需要使用 `decisions/dev-runtime.md` 但文件不存在时，会自动调用本 Skill，无需先询问用户。**

单独点名时，开始前先对 Workspace 与涉及的 `repo/<repo>/` 执行 `git fetch` 并检查 `git status`：判断远端是否有更新、本地是否有未提交改动；需要更新或存在未提交改动时先告知并询问人是否同步最新代码，经人同意后再快进拉取，不丢本地改动。

### 被 `fu-dev-run` / `fu-loop-run` 自动调用时

- 调用方已完成代码同步检查时，不再重复弹窗询问代码同步。
- 本机实测全部必选依赖均就绪（`ready`）或仅存在已明确的外部不可拉起系统（`partial`）时，**直接静默落盘 `decisions/dev-runtime.md` 并返回调用方继续执行**，不要停下来向用户确认。
- 仅在探测出真实必选阻塞项（`缺失` / `版本不匹配` / `未启动` / `端口冲突` / `缺配置`）时，才切入步骤 4：单独 `fu-dev-run` 触发时一步一步引导用户完善并复测；`fu-loop-run` 触发时落盘 `status: blocked` 与待修复清单后停止交人处理（仍严禁擅自全局安装软件或写入真实密钥）。

## 步骤

### 1. 确定目标代码库范围

- 优先读取 `features/<milestone>/feature_<name>/technical/tech-overview.md` 与 `stories/*.md`，确认本迭代涉及哪些 `repo/<repo>/`。
- 若需求环尚未完成或未明确列出仓名，则扫描 `repo/` 下全部代码库（可先向人确认范围）。

### 2. 静态扫描各仓 Runtime 需求

逐仓只读扫描以下来源（存在哪些读哪些）：

- `README.md`、构建与版本声明（`pom.xml`、`build.gradle*`、`package.json`、`.nvmrc`、`.node-version`、`.java-version`、`.sdkmanrc`、`pyproject.toml`、`go.mod`、`Makefile` 等）
- 容器与运行配置（`Dockerfile`、`docker-compose*.yml`、`application*.yml` / `.properties`、`.env.example` 等）

汇总 5 类运行要素：

1. **工具链与版本**：JDK / Maven / Gradle / Node / pnpm / Python / Go / 浏览器自动化驱动（如 Playwright / Chrome）等。
2. **中间件与基础设施**：数据库、缓存、消息队列、Docker / Colima 等及本地启动方式。
3. **配置与环境变量**：必填环境变量名与本地配置模板（**只记录变量名与是否已配置，绝不输出或写入真实密钥、口令或 token**）。
4. **服务端口与拓扑**：各服务端口、启动顺序、健康检查地址、前后端本地代理/联调地址。
5. **测试命令与外部依赖边界**：单元、集成、功能测试命令；明确哪些外部系统无法在本地拉起。

### 3. 实测本机环境（只读探测）

逐项检测本机现状，不擅自安装软件、不改系统全局配置：

- 工具链版本是否安装且满足要求
- Docker / 数据库 / 缓存 / 消息队列是否运行且端口可达
- 服务默认端口是否存在冲突占用
- 必填环境变量或本地 `.env` 是否已存在（只判断非空，不回显值）

每项标记为：`OK`、`缺失`、`版本不匹配`、`未启动`、`端口冲突`、`缺配置` 或 `外部不可拉起（可跳过）`。

### 4. 一步一步引导用户完善 Runtime

存在任何非 `OK`（且非明确可跳过的外部系统）问题时：

1. 按依赖顺序排成待修复清单（通常先工具链 → 再容器/中间件 → 再配置/环境变量 → 再端口/服务启动 → 最后跑冒烟测试）。
2. **一次只推进一个问题**：
   - 说明当前缺什么、影响哪个代码库；
   - 给出清晰可执行的修复步骤或命令（或指出需要从哪个渠道获取本地配置）；
   - 如涉及安装依赖、拉起容器或写入本地文件，必须等人执行或明确同意后再操作；
   - 用户确认完成后立即重新探测该项，验证变为 `OK` 再进入下一项。
3. 若人确认某项外部依赖或服务本轮不在本机拉起，不再反复追问，标记为「本地不拉起」并明确写入测试边界声明。
4. 若某仓 `README.md` 缺少构建、启动或测试命令，向人指出缺口并建议补充到该仓 `README.md`。

### 5. 落盘 `decisions/dev-runtime.md`

复制 `.workspace/standards/templates/dev-runtime.md` 到 `features/<milestone>/feature_<name>/decisions/dev-runtime.md`（已存在则原地更新），写清：

- 文首 `status`：
  - `ready`：涉及代码库的工具链、必选中间件、配置与测试命令均已就绪
  - `partial`：单元/集成测试环境就绪，但存在已确认无法本地拉起的外部依赖（已写清测试边界）
  - `blocked`：仍有必选运行阻塞项未解决（`fu-loop-run` 遇到 `blocked` 应先停止提醒）
- 工具链检查表、中间件拓扑、各仓构建/启动/测试命令表、已解决与遗留问题清单，以及供 `fu-dev-run` 直接消费的**测试边界声明**。

**安全红线**：`decisions/dev-runtime.md` 会进入 Workspace Git，严禁写入任何真实密码、API Key、Token、私钥或生产连接串（只写环境变量名、脱敏占位符或本地默认开发配置引用）。

## 结束

`features/<milestone>/feature_<name>/decisions/dev-runtime.md` 已落盘且状态明确；必要时经人同意后用 `fu-git-submit` 提交。

机器衔接：`.workspace/scripts/check-handoff.sh <milestone> <name> fu-runtime-check` 在 feature 目录存在时即开启，不阻塞 `fu-dev-run`。
