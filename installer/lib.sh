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

detect_host() {
  if [ -f "$1/.qabirc/workspace.yaml" ]; then
    printf '%s' "qabirc"
  else
    printf '%s' "standalone"
  fi
}

detect_repos_dir() {
  if [ -d "$1/repos" ] && [ ! -d "$1/repo" ]; then
    printf '%s' "repos"
  else
    printf '%s' "repo"
  fi
}

nav_file_for_host() {
  if [ "${1:-standalone}" = "qabirc" ]; then
    printf '%s' "AGENTS.local.md"
  else
    printf '%s' "AGENTS.md"
  fi
}

render_to() {
  src="$1"
  dest="$2"
  name_esc="$(sed_escape "$PROJECT_NAME")"
  ver_esc="$(sed_escape "$INFRA_VERSION")"
  tools_esc="$(sed_escape "$TOOLS_LABEL")"
  nav_esc="$(sed_escape "${NAV_FILE:-AGENTS.md}")"
  repos_esc="$(sed_escape "${REPOS_DIR:-repo}")"
  mkdir -p "$(dirname "$dest")"
  sed \
    -e "s/{{PROJECT_NAME}}/${name_esc}/g" \
    -e "s/{{INFRA_VERSION}}/${ver_esc}/g" \
    -e "s/{{TOOLS}}/${tools_esc}/g" \
    -e "s/{{NAV_FILE}}/${nav_esc}/g" \
    -e "s/{{REPOS_DIR}}/${repos_esc}/g" \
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
  skip_prefix="${3:-}"
  find "$src_root" -type f | while IFS= read -r src; do
    rel="${src#"$src_root"/}"
    if [ -n "$skip_prefix" ]; then
      case "$rel" in
        "${skip_prefix}"/*) continue ;;
      esac
    fi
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
    claude|cursor) return 0 ;;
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
  "tools": "$(json_escape "$TOOLS_LABEL")",
  "host": "$(json_escape "${HOST_MODE:-standalone}")",
  "reposDir": "$(json_escape "${REPOS_DIR:-repo}")"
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

link_skills_dir() {
  root="$1"
  target_dir="$2"
  rel_prefix="$3"
  host="${4:-standalone}"
  if [ "$host" = "qabirc" ] || { [ -d "$target_dir" ] && [ ! -L "$target_dir" ]; }; then
    mkdir -p "$target_dir"
    for existing in "$target_dir"/fu-*; do
      [ -L "$existing" ] || continue
      name="$(basename "$existing")"
      if [ ! -d "$root/.workspace/skills/$name" ]; then
        rm -f "$existing"
      fi
    done
    for skill_dir in "$root/.workspace/skills"/*; do
      [ -d "$skill_dir" ] || continue
      name="$(basename "$skill_dir")"
      ln -sfn "${rel_prefix}/${name}" "$target_dir/${name}"
    done
  else
    mkdir -p "$(dirname "$target_dir")"
    ln -sfn ../.workspace/skills "$target_dir"
  fi
}

link_skills_for_tools() {
  root="$1"
  tools="$2"
  host="${3:-standalone}"
  case ",$tools," in
    *,claude,*)
      link_skills_dir "$root" "$root/.claude/skills" "../../.workspace/skills" "$host"
      printf '投影 Claude Code：.claude/skills\n'
      ;;
  esac
  case ",$tools," in
    *,cursor,*)
      link_skills_dir "$root" "$root/.cursor/skills" "../../.workspace/skills" "$host"
      printf '投影 Cursor：.cursor/skills\n'
      ;;
  esac
  if [ "$host" = "qabirc" ]; then
    link_skills_dir "$root" "$root/.agents/skills" "../../.workspace/skills" "$host"
    printf '投影 Qabirc / Agent Skills：.agents/skills/fu-*\n'
  fi
}

render_navigation() {
  root="$1"
  managed="$2"
  tools="$3"
  host="${4:-standalone}"
  NAV_FILE="$(nav_file_for_host "$host")"
  render_to "$managed/AGENTS.md" "$root/$NAV_FILE"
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

ensure_gitignore_block() {
  root="$1"
  host="${2:-standalone}"
  gi="$root/.gitignore"
  start_mark="# >>> fu-ai4se-infra managed ignore rules >>>"
  end_mark="# <<< fu-ai4se-infra managed ignore rules <<<"
  tmp="$(mktemp)"

  if [ -f "$gi" ]; then
    awk -v s="$start_mark" -v e="$end_mark" '
      $0 == s { skip = 1; next }
      $0 == e { skip = 0; next }
      !skip { print }
    ' "$gi" > "$tmp"
  fi

  if [ -s "$tmp" ]; then
    printf '\n' >> "$tmp"
  fi

  if [ "$host" = "qabirc" ]; then
    cat >> "$tmp" <<EOF
${start_mark}
.workspace/
.cursor/
/CLAUDE.md
/AGENTS.local.md
features/**/worktrees/
${end_mark}
EOF
  else
    cat >> "$tmp" <<EOF
${start_mark}
.workspace/
.claude/
.cursor/
/AGENTS.md
/CLAUDE.md
*.local.md
.DS_Store
features/**/worktrees/
${end_mark}
EOF
  fi

  mv "$tmp" "$gi"
  printf '更新 .gitignore 托管忽略块（%s）\n' "$host"
}
