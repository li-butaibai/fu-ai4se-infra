---
name: fu-ba-ux-design
description: 业务方案之后分两段画界面：先产出信息架构与页面清单（默认停下等确认），确认后再逐页生成原型并校验完整性。带 --no-pause 时不中断一次画完。
---

# 界面设计

## 何时用

`features/<milestone>/feature_<name>/business/` 里已经有业务方案。可以等方案写完再画，不必和 `fu-ba-solution-design` 同一轮做完。没有业务方案文件时停止。

## 读什么

开始前先对 Workspace 与涉及的 `repo/<repo>/` 执行 `git fetch` 并检查 `git status`：判断远端是否有更新、本地是否有未提交改动；需要更新或存在未提交改动时先告知并询问人是否同步最新代码，经人同意后再快进拉取，不丢本地改动。

1. 本迭代业务方案里的功能列表、核心业务对象定义与生命周期、功能流程和界面操作。已有原型时先读 `prototypes/`，在其上改。
2. `docs/project-standards/vi.md`。文件不存在，或仍写着「未定义」，视为没有 VI。
3. `repo/` 里本功能已经有的界面：导航菜单、页面、共用组件和现有样式。新界面要能接上这些实现，不另起一套对不上的控件。

## 调用

本步分两段：**第一段先做信息架构与页面清单（不画页面）**，**第二段再按清单逐页生成原型**。

- **默认（不带参数）**：
  - 首次进入或人还在调整结构时，完成第一段后**停下来请人确认** `prototypes/ba-ux-index.md`，不要直接画 HTML。
  - 人确认 `prototypes/ba-ux-index.md` 后（回复确认或再次点名 `fu-ba-ux-design`），进入第二段逐页生成说明与原型。
- **`--no-pause`**：仍按两段顺序执行，写完 `prototypes/ba-ux-index.md` 并通过第一段校验后不中断，直接接着执行第二段画完所有页面。

无论哪种模式，AI 都不要把 `status` 改成 `approved`。

## 没有 VI 时

先停下来问人，二选一：

- 先写 `docs/project-standards/vi.md`，删掉「未定义」。写好之前不画。
- 本轮按现有界面实现来画。原型里写「视觉依据：现有实现」。只使用代码里已经有的色彩、字体、间距和组件，不新造一套。

人还没选时不画。

## 有 VI 时

新界面遵循 `vi.md`。同时对照现有实现：能复用的组件就复用。现有实现和 VI 冲突时，新界面按 VI，并在原型说明里记下冲突，不把整站改掉。原型里写「视觉依据：docs/project-standards/vi.md」。

## 产出

落在 `features/<milestone>/feature_<name>/prototypes/`，严格按两段完成：

### 第一段：信息架构与页面清单（先对齐，不画页面）

1. 复制 `.workspace/standards/templates/ba-ux-index.md` 到 `features/<milestone>/feature_<name>/prototypes/ba-ux-index.md`。
2. 先写「信息架构」三小节，与业务方案和 `repo/` 现有界面结构对齐：
   - **导航与入口**：挂在现有系统的哪个菜单/路由下、各角色可见哪些入口；不新增一级菜单时明说。
   - **页面层级与跳转**：用树状列表或简短 Mermaid 图写清主页面、详情页、弹窗、抽屉之间的进入与返回路径，消除孤岛页。只改单个现有页或加一个小弹窗时，写清挂载点与触发关系即可，不硬画整站地图。
   - **功能合并与信息承载**：决定哪些业务功能合在同一页（如列表行内操作 + 弹窗/抽屉）、哪些拆成独立页，写清每页展示哪些核心业务对象属性、提供哪些状态操作（对齐业务对象的生成 / 使用 / 消亡）。
3. 再写「页面清单」表：把 `business/*.md` 里的每一个 `## 功能：名称` 映射到具体页面、弹窗或角色视图；纯后台功能没有界面时在「页面 / 弹窗」列写 `无界面`。不要漏掉任何功能。
4. 运行 `.workspace/scripts/check-prototypes.sh <milestone> <name> --ia-only` 校验信息架构非空、功能全覆盖且无误标 `无界面`。
5. **默认模式下在此停止**，把 `prototypes/ba-ux-index.md` 交人确认结构与页面拆分；人确认后再进入第二段。带 `--no-pause` 时不停止，直接进入第二段。

### 第二段：逐页生成原型与完整性校验

1. 严格按照已确认的 `prototypes/ba-ux-index.md`（导航结构、页面拆分、页间跳转路径、对象属性与状态口径），为清单里除 `无界面` 外的每一行复制 `.workspace/standards/templates/ba-ux-page.md` 写说明文件（命名 `ba-ux-<page>.md`），并在文首标明 `mode`：
   - 默认 `html`：写出可在浏览器打开的 HTML（命名 `ba-ux-<page>.html`），路径记在说明文件和 `ba-ux-index.md` 的「原型落点」里。多页之间导航菜单与跳转路径必须与 `ba-ux-index.md` 一致；页面要能走完方案里的主流程，并包含该界面的主要校验失败状态。
   - 人指定 Figma 或其他工具时：`mode` 写成 `figma` 或工具名，记下链接、文件或画板名称、供开发对照的版本。说明与链接仍放在 `prototypes/`，并在 `ba-ux-index.md` 里登记。不要只在对话里给一个链接。
2. 运行 `.workspace/scripts/check-prototypes.sh <milestone> <name>`，核对信息架构、功能全覆盖、文件真实落盘、页间跳转无死链。

方案里写了、原型还没覆盖的操作，在对应说明文件里列出来，并在 `ba-ux-index.md` 的「覆盖状态」注明暂缓。

## 写完自检

把 `ba-ux-index.md` 或各页说明标成 `ready-for-review` 之前先自检。有一条不通过就保持 `draft`，列出缺的页面或问题，补齐后再送审：

- `prototypes/ba-ux-index.md` 已写清「信息架构」（导航与入口、页面层级与跳转、功能合并与信息承载），且没有孤岛页
- `business/*.md` 里的每一个 `## 功能：` 都在 `prototypes/ba-ux-index.md` 至少有一行，功能名完全一致
- 业务方案里写了「界面操作」的功能都拆到了具体页面/弹窗，没有偷懒标成 `无界面`
- 各页面的菜单、跳转路径、对象属性名称与状态操作和 `ba-ux-index.md` 及业务方案一致
- 清单里的说明文件和 `html` 原型都已真实落盘且非空，页间相对链接没有指向不存在的页面
- `.workspace/scripts/check-prototypes.sh <milestone> <name>` 退出 0
- 每个有界面的页面都覆盖了主流程与主要校验失败状态，没有未处理的「待定」或「还没画的」项

## 结束

状态最多到 `ready-for-review`。人要改成 `approved` 时自己改。本步不改业务方案的 `status`，也不打开或关闭技术方案、拆 Story。

机器衔接：`.workspace/scripts/check-handoff.sh <milestone> <name> fu-ba-ux-design` 在已有业务方案文件时通过；页面完整性用 `.workspace/scripts/check-prototypes.sh <milestone> <name>` 校验。方案还是 `draft` 也可以画。AI 不要自己把状态改成 `approved`。
