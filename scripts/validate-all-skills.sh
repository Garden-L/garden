#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "$0")/.." && pwd -P)"
skills_dir="$repo_dir/skills"

# 1. orchestrator-garden-beam 패키지 검증 실행
bash "$skills_dir/orchestrator-garden-beam/scripts/validate-structure.sh"

# 2. 독립 스킬(SKILL.md) frontmatter, 상대 경로, 스크립트 실행 권한 검증
errors=0
for skill_dir in "$skills_dir"/*; do
  [[ -d "$skill_dir" ]] || continue
  skill_md="$skill_dir/SKILL.md"
  [[ -f "$skill_md" ]] || continue

  # 서브모듈 디렉터리는 외부 저장소 규약을 따르므로 name-디렉터리 일치 검사 제외
  dir_name="$(basename "$skill_dir")"
  fm_name="$(head -n 10 "$skill_md" | awk -F': *' '/^name:/ {print $2; exit}' | tr -d "\"'\r")"
  if [[ -z "$fm_name" ]]; then
    echo "오류: frontmatter 'name:' 누락 -> ${skill_md#$repo_dir/}" >&2
    errors=$((errors + 1))
  elif [[ ! -e "$skill_dir/.git" && "$fm_name" != "$dir_name" ]]; then
    echo "오류: frontmatter name('$fm_name')과 디렉터리명('$dir_name') 불일치 -> ${skill_md#$repo_dir/}" >&2
    errors=$((errors + 1))
  elif [[ ! -e "$skill_dir/.git" && ! "$dir_name" =~ ^(principle|rule|workflow|verification|tool|artifact|reference|orchestrator)-[a-z0-9-]+$ ]]; then
    echo "오류: 허용되지 않은 목적 접두사 또는 이름 형식('$dir_name') -> ${skill_md#$repo_dir/}" >&2
    errors=$((errors + 1))
  fi
  if ! head -n 10 "$skill_md" | grep -q '^description:'; then
    echo "오류: frontmatter 'description:' 누락 -> ${skill_md#$repo_dir/}" >&2
    errors=$((errors + 1))
  fi

  # ../.../SKILL.md 상대 경로 검증
  while IFS= read -r rel_path; do
    [[ -n "$rel_path" ]] || continue
    [[ "$rel_path" == *"<"* ]] && continue
    target="$skill_dir/$rel_path"
    if [[ ! -f "$target" ]]; then
      echo "오류: 깨진 상대 경로 (${skill_md#$repo_dir/}) -> $rel_path" >&2
      errors=$((errors + 1))
    fi
  done < <(grep -Eo '(\.\./)+[a-zA-Z0-9._/-]+/SKILL\.md' "$skill_md" | sort -u || true)

  # scripts/*.sh 실행 권한 및 문법 검사
  if [[ -d "$skill_dir/scripts" ]]; then
    for sh_file in "$skill_dir/scripts"/*.sh; do
      [[ -f "$sh_file" ]] || continue
      if [[ ! -x "$sh_file" ]]; then
        echo "오류: 실행 권한(+x) 없음 -> ${sh_file#$repo_dir/}" >&2
        errors=$((errors + 1))
      fi
      if ! bash -n "$sh_file"; then
        echo "오류: 쉘 문법 오류 -> ${sh_file#$repo_dir/}" >&2
        errors=$((errors + 1))
      fi
    done
  fi
done

# 3. 루트 scripts/*.sh 실행 권한 및 문법 검사
for sh_file in "$repo_dir/scripts"/*.sh; do
  [[ -f "$sh_file" ]] || continue
  if [[ ! -x "$sh_file" ]]; then
    echo "오류: 실행 권한(+x) 없음 -> ${sh_file#$repo_dir/}" >&2
    errors=$((errors + 1))
  fi
  if ! bash -n "$sh_file"; then
    echo "오류: 쉘 문법 오류 -> ${sh_file#$repo_dir/}" >&2
    errors=$((errors + 1))
  fi
done

if (( errors > 0 )); then
  exit 1
fi

echo "전체 독립 스킬 및 스크립트 검증: 정상"
