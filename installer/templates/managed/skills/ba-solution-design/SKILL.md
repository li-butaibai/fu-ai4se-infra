---
name: ba-solution-design
description: 先对照现有代码，再编写本迭代业务方案。界面另用 ba-ux-design，可以后做。人审通过前不得当作研发输入。
---

# 业务方案

## 何时用

范围和 MVP 已对齐，原始材料在 `docs/intake/`。已选定本迭代目录 `features/<milestone>/feature_<name>/`。

本步只写业务方案，不画界面。

## 读什么

写任何方案之前，先看现有代码。

1. 在 `src/` 里读本 feature 这块已经实现的行为，用来判断代码基线。文档里不列看过哪些文件。
2. 再读 `docs/intake/` 里与本迭代有关的材料，以及 `docs/business/` 的相关切片。有 `decisions/drill-notes.md` 时读它。需求背景里「本次要补上」只收客户确认的部分。文档和代码不一致时，以代码为准。
3. 不改代码。

## 产出

在 `features/<milestone>/feature_<name>/business/` 写方案，复制 `.workspace/standards/templates/business-module.md`。

「需求背景」整个 feature 写一份：先写这次要解决谁的什么问题，再在其中写「相对代码基线的差距」。左列是现有能力，右列是本次要补上。代码里还没有的能力，左列写「还没有」。

一个 feature 里有多个功能时，从「功能：名称」起每个功能各写一节。每节只写该功能的边界、流程、界面操作、校验、依赖，并且对着背景里的差距写。不要把多个功能的流程混在同一节。界面不在方案里画，后用 `ba-ux-design` 按功能补。

例如做服务 SLA：先看现有 SLA 计算已经能做什么。现有不能配置，本次就写增加可配置；现有不能暂停，本次就写支持暂停。

操作写成业务语言：谁在什么步骤做什么、成功和失败各看到什么。视觉布局、颜色和控件样式留给 `ba-ux-design`。

不属于本迭代的零散差距，记到 `docs/pending-sync/`。

## 写完自检

送到 `ready-for-review` 之前先自检。有一条不通过就保持 `draft`，列出缺的地方，问人后再改。

完整性：

- 需求背景写了这次要解决谁的什么问题
- 差距表每一行都有现有能力和本次要补上。`drill-notes.md` 里确认要补的都有一行，确认不做的不出现
- 右列的每一块能力都有对应的「功能：」节
- 每个功能的边界、流程、界面操作、必要校验、必要依赖都写了内容，不是空标题
- 界面操作写了谁、在哪一步、成功和失败各看到什么

合理性：

- 右列是在左列现有能力上补的差距，不是抛开现状重做一套
- 功能正文只覆盖这些差距，不夹带客户没确认的能力
- 功能之间同一规则不互相矛盾。一个功能用到另一个功能的结果时，写在必要依赖里
- 没有「支持」「优化」「友好」这类无法判定的句子
- 必要校验对得上流程里的失败分支

## 结束

状态最多到 `ready-for-review`。人审通过后把文首 `status` 改为 `approved`。下一步可以是 `technical-design`。界面准备好了再用 `ba-ux-design`，不必和本步同一轮做完。本步不拆 Story，也不写入 `docs/business/`。

机器衔接：`.workspace/scripts/check-handoff.sh <milestone> <name> technical-design` 只有在本目录全部业务方案都是 `approved` 时才通过。`ba-ux-design` 在已有业务方案文件后即可开始，不要求 `approved`，也不挡住技术方案。AI 不要自己改成 `approved`。
