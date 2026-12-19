#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
skills_src="$repo_root/skills"

usage() {
  cat <<'EOF'
Usage: ./scripts/install-skills.sh [--codex] [--claude] [--antigravity] [--gemini] [--cursor] [--all] [--project <dir>]

Symlinks skills/orchestrator-garden-beam and its sibling submodule directories into the selected agent's skills directory
so relative paths (../<submodule>/.../SKILL.md) resolve in any coding agent.
EOF
}

if [[ $# -eq 0 ]]; then
  usage
  exit 1
fi

targets=()
project_dir=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --codex) targets+=("$HOME/.codex/skills"); shift ;;
    --claude) targets+=("$HOME/.claude/skills"); shift ;;
    --antigravity) targets+=("$HOME/.gemini/antigravity/skills"); shift ;;
    --gemini) targets+=("$HOME/.gemini/skills"); shift ;;
    --cursor) targets+=("$HOME/.cursor/skills"); shift ;;
    --all)
      targets+=(
        "$HOME/.codex/skills"
        "$HOME/.claude/skills"
        "$HOME/.gemini/antigravity/skills"
        "$HOME/.gemini/skills"
        "$HOME/.cursor/skills"
      )
      shift
      ;;
    --project)
      shift
      project_dir="${1:-}"
      [[ -n "$project_dir" ]] || { echo "Missing directory after --project" >&2; exit 1; }
      targets+=("$project_dir/.agents/skills")
      shift
      ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

conflicts=0
for target_root in "${targets[@]}"; do
  mkdir -p "$target_root"
  for entry in "$skills_src"/*; do
    [[ -d "$entry" ]] || continue
    name="$(basename "$entry")"
    if [[ -e "$target_root/$name" && ! -L "$target_root/$name" ]]; then
      echo "Skipped (not a symlink, left untouched): $target_root/$name" >&2
      conflicts=$((conflicts + 1))
      continue
    fi
    ln -sfn "$entry" "$target_root/$name"
  done
  for link in "$target_root"/*; do
    [[ -L "$link" ]] || continue
    link_target="$(readlink "$link")"
    if [[ "$link_target" == "$skills_src/"* && ! -e "$link" ]]; then
      rm "$link"
      echo "Removed stale symlink: $link"
    fi
  done
  echo "Linked skills/* -> $target_root"
done

if (( conflicts > 0 )); then
  echo "$conflicts skill(s) were not linked. Move the existing files or directories and run again." >&2
  exit 1
fi
