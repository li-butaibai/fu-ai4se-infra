# 原型

界面用 `ba-ux-design`，在业务方案之后分两段完成。

1. 先从 `.workspace/standards/templates/ui-prototype-index.md` 复制出 `index.md`，完成「信息架构」与「页面清单」并运行 `.workspace/scripts/check-prototypes.sh <milestone> <name> --ia-only`；默认停下来等人确认后再画页面（带 `--no-pause` 时不中断）。
2. 确认后再按清单逐页放可打开的 HTML（或 Figma 等链接与对照说明，单页说明从 `.workspace/standards/templates/ui-prototype.md` 复制），完成后运行 `.workspace/scripts/check-prototypes.sh <milestone> <name>` 校验完整性。
