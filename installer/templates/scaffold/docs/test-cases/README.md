# 测试报告与长期回归用例

这里只放**已沉淀**的质量产物。本迭代的测试计划与用例写在 `features/<milestone>/feature_<name>/qa/`（`qa-plan.md`、`qa-cases-*.md`），跟 Story 同生命周期，由质量环（`fu-qa-design`）维护一份，不按执行方式另拆目录。细则见 `.workspace/standards/qa.md`。

| 子目录 | 用途 |
|---|---|
| `reports/` | 迭代测试报告（模板 `qa-test-report.md`），文件名 `qa-report-<milestone>-<feature>.md`，须含矩阵执行结论、环境/构建与问题所属 feature / story |
| `cases/<module>/` | 迭代结束经 `fu-sync-feature` 按模块沉淀的长期回归用例（并入既有模块文件，不按迭代另存一份）；未执行或草稿用例不进这里 |

冒烟只是计划覆盖矩阵里从全量用例勾选的最短子集，不另存目录。
