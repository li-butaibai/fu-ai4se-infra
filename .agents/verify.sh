#!/usr/bin/env bash
# 验证本 Infra 仓库（不是 Workspace）。
#
# 用法：
#   ./.agents/verify.sh
#   ./.agents/verify.sh --fast

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

FAILED=0
PASSED=0

ok() { PASSED=$((PASSED + 1)); printf '  OK  %s\n' "$1"; }
bad() { FAILED=$((FAILED + 1)); printf '  FAIL  %s\n' "$1"; }

printf '\n1. Bash 语法\n'
while IFS= read -r f; do
  if bash -n "$f" 2>/dev/null; then ok "$f"; else bad "$f"; bash -n "$f" || true; fi
done < <(find . -name '*.sh' -not -path './.git/*' -not -path './.tmp-install-test/*' | sort)

printf '\n2. VERSION 与 CHANGELOG\n'
VER="$(sed -n '1s/[[:space:]]*$//p' VERSION)"
if grep -q "\\[${VER}\\]" CHANGELOG.md; then
  ok "CHANGELOG 含 [${VER}]"
else
  bad "CHANGELOG 缺少 [${VER}]"
fi

printf '\n3. Skill 目录名与 name 一致\n'
if command -v python3 >/dev/null 2>&1; then
  python3 - <<'PY'
import pathlib, re, sys
root = pathlib.Path('installer/templates/managed/skills')
bad = []
for md in sorted(root.glob('*/SKILL.md')):
    text = md.read_text(encoding='utf-8')
    m = re.search(r'^name:\s*(\S+)', text, re.M)
    if not m:
        print(f'  FAIL  {md} 缺少 name')
        bad.append(md)
        continue
    name = m.group(1)
    if name != md.parent.name:
        print(f'  FAIL  {md} name={name} 目录={md.parent.name}')
        bad.append(md)
    else:
        print(f'  OK  {name}')
sys.exit(1 if bad else 0)
PY
  if [ $? -eq 0 ]; then PASSED=$((PASSED + 1)); else FAILED=$((FAILED + 1)); fi
else
  printf '  SKIP  无 python3\n'
fi

printf '\n4. catalog 覆盖全部托管 Skill\n'
if command -v python3 >/dev/null 2>&1; then
  python3 - <<'PY'
import json, pathlib, sys
catalog = json.loads(pathlib.Path('installer/catalog.json').read_text(encoding='utf-8'))
named = set()
for group in catalog['groups'].values():
    for item in group:
        named.add(item['name'])
dirs = {p.parent.name for p in pathlib.Path('installer/templates/managed/skills').glob('*/SKILL.md')}
missing = sorted(dirs - named)
extra = sorted(named - dirs)
if missing:
    print('  FAIL  catalog 缺少', ', '.join(missing))
if extra:
    print('  FAIL  catalog 多出', ', '.join(extra))
if not missing and not extra:
    print(f'  OK  {len(dirs)} 个 skill 与 catalog 一致')
    sys.exit(0)
sys.exit(1)
PY
  if [ $? -eq 0 ]; then PASSED=$((PASSED + 1)); else FAILED=$((FAILED + 1)); fi
else
  printf '  SKIP  无 python3\n'
fi

printf '\n5. 托管模板仅允许已知占位符\n'
if command -v python3 >/dev/null 2>&1; then
  python3 - <<'PY'
import pathlib, re, sys
allowed = {'PROJECT_NAME', 'INFRA_VERSION', 'TOOLS', 'NAV_FILE', 'REPOS_DIR'}
bad = []
root = pathlib.Path('installer/templates/managed')
for p in sorted(root.rglob('*')):
    if not p.is_file():
        continue
    text = p.read_text(encoding='utf-8', errors='ignore')
    for m in re.finditer(r'\{\{([A-Z0-9_]+)\}\}', text):
        if m.group(1) not in allowed:
            bad.append(f'{p}: {{{{{m.group(1)}}}}}')
if bad:
    for b in bad:
        print('  FAIL ', b)
    sys.exit(1)
print('  OK  仅 PROJECT_NAME / INFRA_VERSION / TOOLS / NAV_FILE / REPOS_DIR')
sys.exit(0)
PY
  if [ $? -eq 0 ]; then PASSED=$((PASSED + 1)); else FAILED=$((FAILED + 1)); fi
else
  printf '  SKIP  无 python3\n'
fi

printf '\n6. 安装冒烟\n'
if [ "${1:-}" = "--fast" ]; then
  printf '  SKIP  --fast\n'
else
  if ./installer/tests/install-smoke.sh; then
    ok "install-smoke.sh"
    rm -rf .tmp-install-test
  else
    bad "install-smoke.sh"
  fi
fi

printf '\n结果：通过 %s，失败 %s\n' "$PASSED" "$FAILED"
[ "$FAILED" -eq 0 ]
