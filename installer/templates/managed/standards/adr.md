# 架构决策记录怎么写

迭代内决策可先写在 `features/<milestone>/feature_<name>/decisions/`。同步进整体上下文后，长期正文放在 `docs/technical/adr/`，不要把已采纳决策堆在本文件。

每条记录包含：

- 状态：提议 / 已采纳 / 已替代
- 背景
- 决策
- 后果

模板：`templates/tech-adr.md`。产出文件名用 `tech-adr-<nnn>-<slug>.md`。

开发过程中由 AI 先做的选择记在该 Story 的决策记录里。升级为团队长期决策时，再写成一条 ADR，并把状态设为待评审。人接受之后才是已采纳。

文档和代码对不上、而本 Story 不去改它，只在该 Story 的决策记录里写「本次不处理」。这不是架构决策，不要写成 ADR。
