# 测试用例与报告

质量环（`fu-qa-design`）对本迭代 AC 与跨 API 失败分支做 **API + 功能** 业务场景全量再验。细则见 `.workspace/standards/qa.md`。

| 子目录 / 文件 | 用途 |
|---|---|
| `qa-plan-*.md` | 测试计划与覆盖矩阵（模板 `qa-plan.md`） |
| `qa-cases-*.md` | API / 功能用例汇编（模板 `qa-cases.md`） |
| `e2e-cases/` | 可 Playwright（或同等工具）自动化的功能步骤 |
| `manual-cases/` | 不可自动化的功能用例 |
| `smoking-cases/` | 从全量用例勾选的放行前最短子集 |
| `dev-self-cases/` | 可选：开发 spec 自动化索引对照 |
| `reports/` | 迭代测试报告（模板 `qa-test-report.md`） |

报告模板：`.workspace/standards/templates/qa-test-report.md`（产物文件名以 `qa-` 开头）。
