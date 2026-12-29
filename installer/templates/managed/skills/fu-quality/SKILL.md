---
name: fu-quality
description: 依据适用的已审批设计和 Story 编写测试计划与测试报告，标出问题所属的 feature 或 story。
---

# 质量

## 何时用

本迭代 `features/<milestone>/feature_<name>/` 中适用的设计与 Story 已可供测试。执行结果要等对应构建进入测试环境后再写。报告进 `docs/test-cases/`；设计正文仍在 `features/<milestone>/feature_<name>/`，迭代结束再同步。

开始前先在 Workspace 根 `git fetch` 并检查 `git status`：判断远端是否有更新、本地是否有未提交改动；需要更新或存在未提交改动时先告知并询问人是否同步最新代码，经人同意后再快进拉取（`git pull --ff-only`），不丢本地改动。

## 产出

- 测试计划与给人执行的用例：`docs/test-cases/`（文件名以 `qa-` 开头，如 `qa-plan-<milestone>.md`、`qa-cases-<module>.md`）
- 迭代报告：复制 `.workspace/standards/templates/qa-test-report.md`（文件名用 `qa-report-<milestone>.md`）

报告要写明测出的问题、遗留、非问题、原因，以及问题属于哪个 feature 或 story。

缺陷用哪个外部工具跟踪由项目自定。报告本身必须留在仓库里。

## 回流

若要修改所有项目的默认规矩，记录成给 Infra 的变更建议，不要手改 `.workspace/standards/`。只影响本项目的规矩写入 `docs/project-standards/`。

## 结束

计划或报告已落盘。是否放行由人决定。

机器衔接：`.workspace/scripts/check-handoff.sh <milestone> <name> fu-quality` 在 Story 已拆出（不再是 `draft`）时开启，用来写计划和用例。执行报告要等构建进入测试环境，这一步脚本不检查。质量环不挡住 `fu-dev-run`。

读取 Feature 类型与 stories/delivery-plan.md（如有），按责任 AC 核对集成和清理范围。技术卡使用已确认的技术目标代替 BA。排除交付计划、README 和 *-spec.md，不能将其作为 Story。按 check-handoff.sh 判断门禁。
