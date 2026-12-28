#!/usr/bin/env bash
# 校验某个 feature 的原型信息架构与页面覆盖是否完整，且文件落盘、页间跳转无死链。
#
# 用法：
#   .workspace/scripts/check-prototypes.sh <milestone> <name> [--ia-only]
#
#   --ia-only  只校验第一段（信息架构非空、业务功能全覆盖、不误标无界面），不检查页面文件落盘
#
# 退出码：0 通过，1 缺漏或校验失败，2 参数或目录错误。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"

usage() {
  echo "用法：.workspace/scripts/check-prototypes.sh <milestone> <name> [--ia-only]" >&2
  exit 2
}

[ "$#" -ge 2 ] && [ "$#" -le 3 ] || usage
MILESTONE="$1"
NAME="$2"
IA_ONLY=0

if [ "$#" -eq 3 ]; then
  case "$3" in
    --ia-only) IA_ONLY=1 ;;
    *) usage ;;
  esac
fi

case "$NAME" in
  feature_*) NAME="${NAME#feature_}" ;;
esac

case "$MILESTONE" in
  *[!A-Za-z0-9._-]*|.*|-*|*..*|_template|_done|"")
    echo "错误：里程碑或版本目录只使用字母、数字、点、下划线和短横线，例如 20270130。" >&2
    exit 2
    ;;
esac

case "$NAME" in
  *[!a-z0-9-]*|"")
    echo "错误：feature 名称只使用小写、数字和短横线。" >&2
    exit 2
    ;;
esac

FEATURE_PATH="features/${MILESTONE}/feature_${NAME}"
FEATURE="$ROOT/$FEATURE_PATH"
if [ ! -d "$FEATURE" ]; then
  echo "错误：没有 ${FEATURE_PATH}/ 。先运行 fu-start-feature。" >&2
  exit 2
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "错误：需要 python3 才能运行 check-prototypes.sh。" >&2
  exit 2
fi

python3 - "$FEATURE" "$FEATURE_PATH" "$IA_ONLY" <<'PY'
import pathlib
import re
import sys

feature = pathlib.Path(sys.argv[1])
feature_label = sys.argv[2]
ia_only = sys.argv[3] == "1"
business_dir = feature / "business"
proto_dir = feature / "prototypes"
index_file = proto_dir / "ba-ux-index.md"
legacy_index = proto_dir / "index.md"
if not index_file.is_file() and legacy_index.is_file():
    index_file = legacy_index
index_name = index_file.name

errors = []
warnings = []


def strip_code(s: str) -> str:
    s = s.strip()
    if len(s) >= 2 and s[0] == "`" and s[-1] == "`":
        return s[1:-1].strip()
    return s


def front_matter(text: str) -> dict:
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        return {}
    meta = {}
    for line in lines[1:]:
        if line.strip() == "---":
            break
        if ":" in line:
            k, v = line.split(":", 1)
            meta[k.strip()] = v.strip()
    return meta


def parse_business_functions(bdir: pathlib.Path):
    funcs = {}
    md_files = sorted(
        p for p in bdir.glob("*.md") if p.name != "README.md"
    ) if bdir.is_dir() else []
    if not md_files:
        errors.append(f"缺少业务方案：{feature_label}/business/ 下没有方案文件")
        return funcs

    func_re = re.compile(r"^##\s+功能[：:]\s*(.+?)\s*$")
    sub_re = re.compile(r"^###\s+(.+?)\s*$")
    h2_re = re.compile(r"^##\s+")

    for md in md_files:
        lines = md.read_text(encoding="utf-8").splitlines()
        cur_func = None
        cur_sub = None
        for line in lines:
            m = func_re.match(line)
            if m:
                cur_func = m.group(1).strip()
                cur_sub = None
                if cur_func not in funcs:
                    funcs[cur_func] = {"file": md.name, "ui_ops": []}
                continue
            if h2_re.match(line):
                cur_func = None
                cur_sub = None
                continue
            if cur_func is not None:
                sm = sub_re.match(line)
                if sm:
                    cur_sub = sm.group(1).strip()
                    continue
                if cur_sub == "界面操作":
                    funcs[cur_func]["ui_ops"].append(line)
    return funcs


def ui_ops_is_none(lines) -> bool:
    cleaned = [l.strip() for l in lines if l.strip()]
    if not cleaned:
        return True
    joined = " ".join(cleaned)
    return bool(re.match(r"^(无|无界面|不涉及界面|无前端界面)([。．，,\s].*)?$", joined))


def extract_ia_section(text: str):
    lines = text.splitlines()
    in_ia = False
    found = False
    body = []
    for line in lines:
        if re.match(r"^##\s+信息架构\s*$", line.strip()):
            in_ia = True
            found = True
            continue
        if in_ia and re.match(r"^##\s+", line.strip()):
            break
        if in_ia:
            body.append(line)
    return found, body


def parse_index_table(text: str):
    meta = front_matter(text)
    rows = []
    headers = None
    for raw in text.splitlines():
        line = raw.strip()
        if not (line.startswith("|") and line.endswith("|")):
            if headers is not None and rows:
                break
            continue
        cells = [c.strip() for c in line.strip("|").split("|")]
        if headers is None:
            if any("对应功能" in c for c in cells):
                headers = cells
            continue
        if all(re.match(r"^:?-{2,}:?$", c) or c == "" for c in cells):
            continue
        if all(c == "" for c in cells):
            continue
        row = {}
        for i, h in enumerate(headers):
            row[h] = cells[i] if i < len(cells) else ""
        rows.append(row)
    return meta, headers, rows


def find_col(row: dict, *keywords):
    for k, v in row.items():
        for kw in keywords:
            if kw in k:
                return v.strip()
    return ""


funcs = parse_business_functions(business_dir)

if not index_file.is_file():
    errors.append(f"缺少信息架构与页面清单：{feature_label}/prototypes/ba-ux-index.md")
    for e in errors:
        print(f"FAIL  {e}", file=sys.stderr)
    sys.exit(1)

index_text = index_file.read_text(encoding="utf-8")
ia_found, ia_body = extract_ia_section(index_text)
if not ia_found:
    errors.append(f"prototypes/{index_name} 缺少「## 信息架构」节")
else:
    substantive = [
        l.strip()
        for l in ia_body
        if l.strip() and not l.strip().startswith("#") and not l.strip().startswith("```")
    ]
    if not substantive:
        errors.append(f"prototypes/{index_name} 的「## 信息架构」节内容为空")

index_meta, headers, rows = parse_index_table(index_text)
if index_meta.get("status") in {"ready-for-review", "approved"} and ia_found:
    ia_joined = "\n".join(ia_body)
    if re.search(r"(待定|TBD|TODO)", ia_joined):
        errors.append(f"{index_name} 已标 {index_meta['status']}，但「## 信息架构」仍含待定项")

if not headers:
    errors.append(f"prototypes/{index_name} 缺少页面清单表（需要包含「对应功能」列）")
elif not rows:
    errors.append(f"prototypes/{index_name} 页面清单表为空")

mapped_funcs = {}
registered_htmls = set()
html_files_to_check = []
placeholders = {"", "-", "—", "--", "待定", "tbd", "todo"}

for idx, row in enumerate(rows, start=1):
    fn = strip_code(find_col(row, "对应功能"))
    page = strip_code(find_col(row, "页面"))
    doc_rel = strip_code(find_col(row, "说明文件"))
    target_rel = strip_code(find_col(row, "原型落点", "HTML"))
    states = strip_code(find_col(row, "覆盖状态"))

    if not fn:
        errors.append(f"index.md 第 {idx} 行缺少「对应功能」")
        continue
    mapped_funcs.setdefault(fn, []).append((idx, page, doc_rel, target_rel, states))

    if page in {"无界面", "无"}:
        if fn in funcs and not ui_ops_is_none(funcs[fn]["ui_ops"]):
            errors.append(
                f"功能「{fn}」在业务方案里有「界面操作」，不能在 index.md 标为「无界面」"
            )
        continue

    if not page or page.lower() in placeholders:
        errors.append(f"index.md 第 {idx} 行（功能「{fn}」）缺少「页面 / 弹窗」名称")

    if ia_only:
        continue

    if not doc_rel or doc_rel.lower() in placeholders:
        errors.append(f"index.md 第 {idx} 行（{fn} / {page}）缺少「说明文件」")
        mode = "html"
    else:
        doc_path = (proto_dir / doc_rel).resolve()
        try:
            doc_path.relative_to(proto_dir.resolve())
        except ValueError:
            errors.append(f"说明文件越出 prototypes/ 目录：{doc_rel}")
            doc_path = None
        mode = "html"
        if doc_path is not None:
            if not doc_path.is_file() or doc_path.stat().st_size == 0:
                errors.append(f"说明文件不存在或为空：prototypes/{doc_rel}")
            else:
                doc_text = doc_path.read_text(encoding="utf-8")
                dmeta = front_matter(doc_text)
                mode = (dmeta.get("mode") or "html").strip().lower()
                if dmeta.get("status") in {"ready-for-review", "approved"}:
                    if re.search(r"(待定|TBD|TODO)", doc_text):
                        errors.append(f"说明文件已标 {dmeta['status']} 但仍含待定项：prototypes/{doc_rel}")

    if mode == "html":
        if not target_rel or target_rel.lower() in placeholders:
            errors.append(f"index.md 第 {idx} 行（{fn} / {page}）缺少 HTML 原型落点")
        elif not target_rel.lower().endswith(".html"):
            errors.append(f"index.md 第 {idx} 行（{fn} / {page}）为 html 模式，但落点不是 .html：{target_rel}")
        else:
            html_path = (proto_dir / target_rel).resolve()
            try:
                rel_norm = html_path.relative_to(proto_dir.resolve())
            except ValueError:
                errors.append(f"HTML 落点越出 prototypes/ 目录：{target_rel}")
                html_path = None
                rel_norm = None
            if html_path is not None:
                if not html_path.is_file() or html_path.stat().st_size == 0:
                    errors.append(f"HTML 原型不存在或为空：prototypes/{target_rel}")
                else:
                    content = html_path.read_text(encoding="utf-8", errors="ignore")
                    if not re.search(r"<(html|body|main|div|form|section)\b", content, re.I):
                        errors.append(f"HTML 原型缺少基本页面结构：prototypes/{target_rel}")
                    else:
                        registered_htmls.add(rel_norm)
                        html_files_to_check.append((rel_norm, html_path, content))
    else:
        if not target_rel or target_rel.lower() in placeholders:
            errors.append(f"index.md 第 {idx} 行（{fn} / {page}，mode={mode}）缺少原型链接或画板版本")

    if index_meta.get("status") in {"ready-for-review", "approved"}:
        if not states or re.search(r"(待定|未画|暂缓|TBD|TODO)", states, re.I):
            errors.append(
                f"index.md 已标 {index_meta['status']}，但第 {idx} 行（{fn} / {page}）覆盖状态未完成：{states or '空'}"
            )

# 1. 每个业务功能都必须在清单里有对应行
for fn in funcs:
    if fn not in mapped_funcs:
        errors.append(f"业务方案功能「{fn}」在 prototypes/{index_name} 中没有对应行")

# 2. 清单里写了业务方案中不存在的功能名
if funcs:
    for fn in mapped_funcs:
        if fn not in funcs:
            errors.append(f"prototypes/{index_name} 中的功能「{fn}」在 business/*.md 中找不到同名「## 功能：」节")

if not ia_only:
    # 3. 检查本地 HTML 页间跳转是否有死链
    link_patterns = [
        re.compile(r"""(?:href|src)\s*=\s*["']([^"']+)["']""", re.I),
        re.compile(r"""(?:window\.)?location(?:\.href)?\s*=\s*["']([^"']+)["']""", re.I),
    ]
    proto_resolved = proto_dir.resolve()
    for rel_norm, html_path, content in html_files_to_check:
        for pat in link_patterns:
            for m in pat.finditer(content):
                raw_link = m.group(1).strip()
                if not raw_link or raw_link.startswith(("#", "http://", "https://", "mailto:", "tel:", "javascript:", "data:", "//")):
                    continue
                clean_link = raw_link.split("#", 1)[0].split("?", 1)[0].strip()
                if not clean_link or not clean_link.lower().endswith(".html"):
                    continue
                dest = (html_path.parent / clean_link).resolve()
                if not dest.is_file():
                    errors.append(f"HTML 存在死链：prototypes/{rel_norm} 指向了不存在的 {raw_link}")

    # 4. 提示未登记在 index.md 的本地 .html（排除 index.html）
    if proto_dir.is_dir():
        for p in sorted(proto_dir.rglob("*.html")):
            rel = p.resolve().relative_to(proto_resolved)
            if rel.as_posix() == "index.html":
                continue
            if rel not in registered_htmls:
                warnings.append(f"未在 index.md 登记的 HTML 文件：prototypes/{rel}")

for w in warnings:
    print(f"WARN  {w}")

if errors:
    for e in errors:
        print(f"FAIL  {e}", file=sys.stderr)
    print(f"原型完整性校验未通过：{len(errors)} 处问题。", file=sys.stderr)
    sys.exit(1)

if ia_only:
    print(
        f"信息架构校验通过：{feature_label} 覆盖 {len(funcs)} 个功能，已规划 {len(rows)} 行页面清单。"
    )
else:
    print(
        f"原型完整性校验通过：{feature_label} 覆盖 {len(funcs)} 个功能，已核验 {len(rows)} 行清单、{len(registered_htmls)} 个 HTML 页面。"
    )
PY
