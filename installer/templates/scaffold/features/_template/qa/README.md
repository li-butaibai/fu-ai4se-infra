# 本迭代测试计划与用例

质量环（`fu-qa-design`）在本目录维护本迭代的测试计划与用例，只维护一份：

- `qa-plan.md`：从 `.workspace/standards/templates/qa-plan.md` 复制，含覆盖矩阵与冒烟勾选。
- `qa-cases-<module>-api.md` / `qa-cases-<module>-func.md`：从 `.workspace/standards/templates/qa-cases.md` 复制。功能用例的自动化可行性在用例内标注（可 Playwright / 不可自动化及原因 / 待定），不另拆目录。
- `qa-scan-report.md`（可选）：用例生成后由 `fu-qa-scan` 基于用例对实现代码做只读静态扫描的潜在 Bug 报告（从 `.workspace/standards/templates/qa-scan-report.md` 复制）。

迭代结论写成报告归档到 `docs/test-cases/reports/qa-report-<milestone>-<feature>.md`；要长期复用的回归用例在迭代结束时由 `fu-sync-feature` 按模块沉淀到 `docs/test-cases/cases/<module>/`。
