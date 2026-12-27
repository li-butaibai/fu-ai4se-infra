---
status: draft
mode: html
---

人审通过后把 `status` 改为 `approved`。AI 不要自己改成 `approved`。`mode` 默认是 `html`；改用 Figma 或其他工具时写成 `figma` 或工具名。

# 界面名称

- 对应业务方案：
- 对应功能：
- 画法：
- 视觉依据：`docs/project-standards/vi.md`，或「现有实现」

本说明与对应原型文件须在同目录 `ba-ux-index.md`（信息架构与页面清单）里登记，并用 `.workspace/scripts/check-prototypes.sh <milestone> <name>` 校验完整性。

## 原型

`html`：可打开的 HTML 与本说明放在 `features/<milestone>/feature_<name>/prototypes/`，这里写相对路径。

`figma` 或其他工具：写链接、文件或画板名称，以及供开发对照的版本。

## 覆盖的操作

对照业务方案里的界面操作，列出本原型已经覆盖的，以及还没画的。
