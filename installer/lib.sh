#!/usr/bin/env bash
# Shared helpers for install.sh and upgrade.sh. Bash 3.2+.

set -euo pipefail

infra_root() {
  cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd
}

read_version() {
  sed -n '1s/[[:space:]]*$//p' "$1"
}

json_escape() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

sed_escape() {
  printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'
}

render_to() {
  src="$1"
  dest="$2"
  name_esc="$(sed_escape "$PROJECT_NAME")"
  ver_esc="$(sed_escape "$INFRA_VERSION")"
  tools_esc="$(sed_escape "$TOOLS_LABEL")"
  mkdir -p "$(dirname "$dest")"
  sed \
    -e "s/{{PROJECT_NAME}}/${name_esc}/g" \
    -e "s/{{INFRA_VERSION}}/${ver_esc}/g" \
    -e "s/{{TOOLS}}/${tools_esc}/g" \
    "$src" > "$dest"
}

copy_file() {
  src="$1"
  dest="$2"
  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"
}

copy_tree_overwrite() {
  src_root="$1"
  dest_root="$2"
  find "$src_root" -type f | while IFS= read -r src; do
    rel="${src#"$src_root"/}"
    copy_file "$src" "$dest_root/$rel"
  done
}

copy_tree_if_missing() {
  src_root="$1"
  dest_root="$2"
  find "$src_root" -type f | while IFS= read -r src; do
    rel="${src#"$src_root"/}"
    dest="$dest_root/$rel"
    if [ -e "$dest" ]; then
      printf '保留自管文件 %s\n' "$rel"
    else
      copy_file "$src" "$dest"
      printf '初始化 %s\n' "$rel"
    fi
  done
}

valid_tool() {
  case "$1" in
    claude|cursor|opencode|codex) return 0 ;;
    *) return 1 ;;
  esac
}

normalize_tools() {
  raw="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -d ' ')"
  out=""
  old_ifs="$IFS"
  IFS=','
  for tool in $raw; do
    [ -z "$tool" ] && continue
    case "$tool" in
      claude|claudecode|claude-code|claude_code) tool="claude" ;;
      opencode|open-code|open_code) tool="opencode" ;;
      codex|codex-cli|codex_cli|openai-codex) tool="codex" ;;
    esac
    case ",${out}," in
      *,"${tool}",*) ;;
      *)
        if [ -z "$out" ]; then
          out="$tool"
        else
          out="${out},${tool}"
        fi
        ;;
    esac
  done
  IFS="$old_ifs"
  printf '%s' "$out"
}

write_project_json() {
  dest="$1"
  if [ -f "$dest" ]; then
    printf '保留 %s\n' ".workspace/harness/project.json"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  cat > "$dest" <<EOF
{
  "name": "$(json_escape "$PROJECT_NAME")",
  "tools": "$(json_escape "$TOOLS_LABEL")"
}
EOF
}

read_project_field() {
  file="$1"
  key="$2"
  sed -n "s/.*\"${key}\"[[:space:]]*:[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p" "$file" | head -1
}

write_manifest() {
  dest="$1"
  mkdir -p "$(dirname "$dest")"
  now="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  cat > "$dest" <<EOF
{
  "module": "fu-ai4se-infra",
  "version": "$(json_escape "$INFRA_VERSION")",
  "projectName": "$(json_escape "$PROJECT_NAME")",
  "tools": "$(json_escape "$TOOLS_LABEL")",
  "installedAt": "${now}"
}
EOF
}

link_skills_for_tools() {
  root="$1"
  tools="$2"
  case ",$tools," in
    *,claude,*)
      mkdir -p "$root/.claude"
      ln -sfn ../.workspace/skills "$root/.claude/skills"
      printf '投影 Claude Code：.claude/skills\n'
      ;;
  esac
  case ",$tools," in
    *,cursor,*)
      mkdir -p "$root/.cursor"
      ln -sfn ../.workspace/skills "$root/.cursor/skills"
      printf '投影 Cursor：.cursor/skills\n'
      ;;
  esac
  case ",$tools," in
    *,opencode,*)
      mkdir -p "$root/.opencode"
      ln -sfn ../.workspace/skills "$root/.opencode/skills"
      printf '投影 OpenCode：.opencode/skills（导航使用根 AGENTS.md）\n'
      ;;
  esac
  case ",$tools," in
    *,codex,*)
      mkdir -p "$root/.agents"
      ln -sfn ../.workspace/skills "$root/.agents/skills"
      printf '投影 Codex：.agents/skills（导航使用根 AGENTS.md）\n'
      ;;
  esac
}

render_navigation() {
  root="$1"
  managed="$2"
  tools="$3"
  render_to "$managed/AGENTS.md" "$root/AGENTS.md"
  case ",$tools," in
    *,claude,*)
      render_to "$managed/CLAUDE.md" "$root/CLAUDE.md"
      ;;
  esac
  case ",$tools," in
    *,cursor,*)
      render_to "$managed/cursor-ai4se.mdc" "$root/.cursor/rules/ai4se.mdc"
      ;;
  esac
}
