#!/usr/bin/env python3
"""Validate a feature delivery plan without executing Markdown or loading plugins."""
import re
import sys
from pathlib import Path


def require(condition, message):
    if not condition:
        raise ValueError(message)


def rows(text, title, columns):
    section = re.search(r'^## ' + re.escape(title) + r'[ \t]*\n(.*?)(?=^## |\Z)', text, re.M | re.S)
    require(section, '缺少章节 ' + title)
    data = []
    for line in section[1].splitlines():
        if not line.strip().startswith('|'):
            continue
        fields = [s.strip() for s in line.strip().strip('|').split('|')]
        require(len(fields) == columns, f'{title} 列数错误：{line}')
        if all(re.fullmatch(':?-+:?', f) for f in fields):
            continue
        require(all(f and f not in ('-', '待填', '待定', 'TODO') for f in fields), f'{title} 未填：{line}')
        data.append(fields)
    require(len(data) >= 2, title + ' 缺少数据行')
    return data[1:]


def validate(feature):
    folder = feature / 'stories'
    plan = (folder / 'delivery-plan.md').read_text(encoding='utf8')
    for title in ('最小可运行链路', '反向验收'):
        section = re.search(r'^## ' + title + r'[ \t]*\n(.*?)(?=^## |\Z)', plan, re.M | re.S)
        require(section and section[1].strip() and '待填' not in section[1], '缺少' + title)
    stories, links, dependencies = {}, {}, {}
    for path in sorted(folder.glob('dev-story-*.md')):
        if path.name.endswith('-spec.md'):
            continue
        match = re.fullmatch(r'dev-story-(\d{3})-[a-z0-9-]+\.md', path.name)
        require(match, 'Story 文件名错误：' + path.name)
        sid = match[1]
        require(sid not in stories, 'Story 编号重复：' + sid)
        body = path.read_text(encoding='utf8')
        header = re.match(r'---\n(.*?)\n---(?:\n|$)', body, re.S)
        require(header, path.name + ' 缺少文首')
        status = re.findall(r'^status: *(\S+) *$', header[1], re.M)
        require(len(status) == 1 and status[0] in ('draft', 'ready-for-review', 'approved', 'done', 'dropped'),
                path.name + ' 状态错误')
        links[path.name] = sid
        if status[0] == 'dropped':
            stories[sid] = 0
            continue
        acs = re.findall(r'^### AC(\d+)[：:]', body, re.M)
        require(acs and acs == [str(i+1) for i in range(len(acs))], sid + ' AC 缺失或不连续')
        stories[sid] = len(acs)
        dep = re.findall(r'^- 依赖：[ \t]*(.+)$', body, re.M)
        require(len(dep) == 1, sid + ' 必须有一行依赖')
        dependencies[sid] = dep[0].strip()

    graph = {}
    for sid, raw in dependencies.items():
        graph[sid] = set()
        if raw == '无':
            continue
        for item in re.split('[、,，]', raw):
            m = re.fullmatch(r'\[[^]]+\]\((?:\./)?([^)]+)\)', item.strip())
            require(m and m[1] in links, f'{sid} 无效依赖：{item}')
            graph[sid].add(links[m[1]])

    visited = set()
    def visit(sid, stack):
        require(sid not in stack, '循环依赖：' + ' → '.join(stack + [sid]))
        if sid in visited:
            return
        for dep in graph.get(sid, ()):
            visit(dep, stack + [sid])
        visited.add(sid)
    for sid in graph:
        visit(sid, [])

    def owner(ref):
        m = re.fullmatch(r'(\d{3})/AC([1-9]\d*)', ref)
        require(m and int(m[2]) <= stories.get(m[1], 0), '无效或已取消的 Story/AC：' + ref)
        return m[1]

    def ids(line):
        parts = [s.strip() for s in line.split(',')]
        require(all(parts) and len(parts) == len(set(parts)), '清单为空或重复：' + line)
        return set(parts)

    inventory = re.findall(r'^需求清单：[ \t]*(.+)$', plan, re.M)
    require(len(inventory) == 1, '需要一行需求清单')
    expected = ids(inventory[0])
    outputs = {}
    for oid, name, actor, entry, result, ref in rows(plan, '最终交付物', 6):
        require(oid not in outputs, '重复交付物：' + oid)
        owner(ref)
        outputs[oid] = ref

    coverage, mapped, used = set(), set(), set()
    for reqs, oid, design, ref, check in rows(plan, '需求追踪与完成标准', 5):
        require(oid in outputs, '未知交付物：' + oid)
        require(re.fullmatch(r'tech-[a-z0-9-]+\.md', design) and
                (feature / 'technical' / design).is_file(), '缺少技术切片：' + design)
        coverage.update(ids(reqs))
        used.add(owner(ref))
        mapped.add((oid, ref))
    require(expected == coverage, '需求漏映射或未登记：' + ','.join(sorted(expected ^ coverage)))
    for pair in outputs.items():
        require(pair in mapped, '交付物没有对应完成标准：' + pair[0])
    require(used == set(graph), 'Story 未进入追踪表：' + ','.join(sorted(set(graph) - used)))

    participants = set()
    for component, provider, consumer, ref in rows(plan, '集成责任', 4):
        require(provider in graph and consumer in graph, '无效提供或消费方：' + component)
        participants.update((provider, consumer, owner(ref)))
    require(participants == set(graph), '缺少集成责任：' + ','.join(sorted(set(graph) - participants)))
    transitions = rows(plan, '过渡方案', 5)
    for temporary, intro, replacement, condition, ref in transitions:
        if [temporary, intro, replacement, condition, ref] == ['无'] * 5:
            require(len(transitions) == 1, '无过渡项不能与其他项混用')
            continue
        require('无' not in (temporary, replacement, condition), '过渡项缺少下线安排：' + temporary)
        require(intro in graph, '无效引入卡：' + temporary)
        owner(ref)
    print(f'交付结构通过：{len(outputs)} 项交付物，{len(expected)} 项需求，{len(graph)} 张有效 Story')


if __name__ == '__main__':
    if len(sys.argv) != 2:
        sys.exit('用法：python3 check-delivery.py features/<milestone>/feature_<name>')
    try:
        validate(Path(sys.argv[1]))
    except (ValueError, OSError) as exc:
        sys.exit('交付检查失败：' + str(exc))
