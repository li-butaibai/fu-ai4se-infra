---
name: ba-ux-design
description: 业务方案之后画界面。默认用可打开的 HTML；部分场景改用 Figma 或其他设计工具。
---

# 界面设计

## 何时用

`features/<milestone>/feature_<name>/business/` 里已经有业务方案。可以等方案写完再画，不必和 `ba-solution-design` 同一轮做完。没有业务方案文件时停止。

## 读什么

本迭代业务方案里的流程和界面操作。已有原型时先读 `prototypes/`，在其上改，不要另起一套对不上的界面。

## 产出

落在 `features/<milestone>/feature_<name>/prototypes/`。每个界面复制 `.workspace/standards/templates/ui-prototype.md`，并在文首标明 `mode`。

- 默认 `html`：写出可在浏览器打开的 HTML，路径写在说明里。页面要能走完方案里的主流程，并包含该界面的主要校验失败状态。
- 人指定 Figma 或其他工具时：`mode` 写成 `figma` 或工具名，记下链接、文件或画板名称、供开发对照的版本。说明与链接仍放在 `prototypes/`。不要只在对话里给一个链接。

方案里写了、原型还没覆盖的操作，在说明里列出来。

## 结束

状态最多到 `ready-for-review`。人要改成 `approved` 时自己改。本步不改业务方案的 `status`，也不打开或关闭技术方案、拆 Story。

机器衔接：`.workspace/scripts/check-handoff.sh <milestone> <name> ba-ux-design` 在已有业务方案文件时通过。方案还是 `draft` 也可以画。AI 不要自己把状态改成 `approved`。
