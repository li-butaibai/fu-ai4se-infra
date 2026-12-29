"""Exercise installed scripts after upgrade."""
import shutil
import subprocess
import sys
from pathlib import Path

root = Path(sys.argv[1])
feature = root / 'features/20270130/feature_delivery'
shutil.copytree(root / 'features/_template', feature)
scripts = root / '.workspace/scripts'
stories = feature / 'stories'
readme = feature / 'README.md'
design = feature / 'technical/tech-overview.md'
plan = stories / 'delivery-plan.md'
story = stories / 'dev-story-001-entry.md'


def gate(step, expected=0):
    result = subprocess.run([scripts / 'check-handoff.sh', '20270130', 'delivery', step],
                            text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    assert result.returncode == expected, (step, result.stdout)
    return result.stdout


def invalid(value, reason):
    plan.write_text(value)
    assert reason in gate('fu-dev-run', 1), reason
    gate('fu-split-stories')


assert 'feature_type: business' in readme.read_text()
gate('fu-technical-design', 1)
readme.write_text('# 示例\nfeature_type: technical\n')
gate('fu-technical-design', 1)
for bad in ('typo', 'technical\nfeature_type: technical'):
    readme.write_text(f'---\nfeature_type: {bad}\n---\n')
    gate('fu-technical-design', 2)
readme.write_text('---\nfeature_type: technical\n---\n')
gate('fu-ba-solution-design', 1)
gate('fu-ba-ux-design', 1)
gate('fu-technical-design')
gate('fu-split-stories', 1)
design.write_text('# Example\n---\nstatus: approved\n---\n')
gate('fu-split-stories', 1)
design.write_text('---\nstatus: draft\n---\n')
gate('fu-split-stories', 1)
design.write_text('---\nstatus: approved\n---\n')
gate('fu-split-stories')
card = '---\nstatus: approved\ntype: tech-story\n---\n### AC1：验收\n- 依赖：无\n'
story.write_text(card)
(stories / 'dev-story-001-entry-spec.md').write_text('实施说明')
gate('fu-dev-run', 1)
valid = """需求清单：Q1
## 最小可运行链路
提交到结果回传
## 最终交付物
| ID | 名称 | 谁 | 入口 | 结果 | 验收 |
| D1 | 构建 | 开发 | 提交 | 回传 | 001/AC1 |
## 需求追踪与完成标准
| 需求 | 交付 | 设计 | 卡 | 验证 |
| Q1 | D1 | tech-overview.md | 001/AC1 | 实际回传成功 |
## 集成责任
| 模块 | 提供 | 消费 | 验收 |
| 构建 | 001 | 001 | 001/AC1 |
## 过渡方案
| 临时 | 引入 | 替代 | 条件 | 清理 |
| 无 | 无 | 无 | 无 | 无 |
## 反向验收
提交后真实结果可见。
"""
invalid(valid.replace('清单：Q1', '清单：Q1,Q2'), '需求漏映射')
invalid(valid.replace('001/AC1', '001/AC9'), '无效')
invalid(valid.replace('tech-overview', 'tech-missing'), '缺少技术切片')
invalid(valid.replace('构建 | 001', '构建 | 002'), '无效提供')
invalid(valid.replace('无 | 无 | 无 | 无 | 无', '旧版 | 001 | 新版 | 通过 | 003/AC1'), '无效')
invalid(valid.replace('D1 | 构建', 'D2 | 构建'), '未知交付物')
invalid(valid.replace('构建 | 001 | 001', '构建 | 001 | 009'), '无效提供')
invalid(valid.replace('## 反向验收', '## 漏掉了'), '缺少反向验收')
plan.write_text(valid)
story.write_text(card.replace('无', '[自引](dev-story-001-entry.md)'))
assert '循环依赖' in gate('fu-loop-run', 1)
story.write_text(card.replace('无', '[缺失](unknown.md)'))
assert '无效依赖' in gate('fu-dev-run', 1)
story.write_text(card.replace('approved', 'ready-for-review'))
gate('fu-dev-run', 1)
story.write_text(card)
gate('fu-dev-run')
gate('fu-loop-run')
gate('fu-quality')
story.write_text(card.replace('approved', 'done'))
gate('fu-sync-feature')
readme.write_text('---\nfeature_type: business\n---\n')
gate('fu-split-stories', 1)
gate('fu-sync-feature', 1)
(feature / 'business/ba-test.md').write_text('---\nstatus: approved\n---\n')
gate('fu-split-stories')
gate('fu-sync-feature')
print('delivery gates passed')
