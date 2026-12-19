#!/usr/bin/env bash
set -euo pipefail

package_dir="$(cd "$(dirname "$0")/.." && pwd -P)"
repo_dir="$(cd "$package_dir/../.." && pwd -P)"

if [[ -d "$package_dir/skills" ]]; then
  echo "오류: orchestrator-garden-beam 안에 skills/ 디렉터리를 두지 않는다 (서브모듈 스킬만 참조)" >&2
  exit 1
fi

required_files=(
  "$package_dir/SKILL.md"
  "$package_dir/worker.md"
  "$package_dir/agents/openai.yaml"
  "$package_dir/playbooks/bug-fix.md"
  "$package_dir/playbooks/feature.md"
  "$package_dir/playbooks/investigation.md"
  "$package_dir/playbooks/refactoring.md"
  "$package_dir/playbooks/specification-artifacts.md"
)

for file in "${required_files[@]}"; do
  test -f "$file" || { echo "누락: ${file#$repo_dir/}" >&2; exit 1; }
done

for file in "$package_dir/SKILL.md" "$package_dir"/playbooks/*.md; do
  test -f "$file" || continue
  sed -n '1,10p' "$file" | grep -Eq '^(name:|# )' || {
    echo "읽을 수 있는 제목 없음: ${file#$repo_dir/}" >&2
    exit 1
  }
done

# Verify every ../<submodule>/.../SKILL.md reference in SKILL.md and playbooks/*.md exists
broken=0
for doc in "$package_dir/SKILL.md" "$package_dir"/playbooks/*.md; do
  doc_dir="$(cd "$(dirname "$doc")" && pwd -P)"
  while IFS= read -r rel_path; do
    [[ -n "$rel_path" ]] || continue
    [[ "$rel_path" == *"<"* ]] && continue
    target="$doc_dir/$rel_path"
    if [[ ! -f "$target" ]]; then
      echo "깨진 서브모듈 스킬 경로 (${doc#$repo_dir/}): $rel_path" >&2
      broken=$((broken + 1))
    fi
  done < <(grep -Eo '(\.\./)+[a-zA-Z0-9._/-]+/SKILL\.md' "$doc" | sort -u || true)
done

if (( broken > 0 )); then
  exit 1
fi

# Verify SKILL.md ## Playbooks entries match playbooks/*.md 1:1 without duplicates
listed_playbooks="$(sed -n '/^## Playbooks$/,$p' "$package_dir/SKILL.md" | grep -Eo 'playbooks/[a-zA-Z0-9._-]+\.md' | sed 's|^playbooks/||' | sort)"
actual_playbooks="$(find "$package_dir/playbooks" -maxdepth 1 -type f -name '*.md' -exec basename {} \; | sort)"

if [[ -n "$(printf '%s\n' "$listed_playbooks" | uniq -d)" ]]; then
  echo "오류: SKILL.md ## Playbooks에 중복된 플레이북이 있습니다" >&2
  exit 1
fi

if [[ "$listed_playbooks" != "$actual_playbooks" ]]; then
  echo "오류: SKILL.md ## Playbooks 목록과 playbooks/*.md 파일이 일치하지 않습니다" >&2
  diff -u <(printf '%s\n' "$listed_playbooks") <(printf '%s\n' "$actual_playbooks") >&2 || true
  exit 1
fi

echo "orchestrator-garden-beam 패키지 구조 및 서브모듈 스킬 경로 검증: 정상"
