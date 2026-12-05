#!/usr/bin/env bash
set -euo pipefail

package_dir="$(cd "$(dirname "$0")/.." && pwd -P)"
repo_dir="$(cd "$package_dir/../.." && pwd -P)"

if [[ -d "$package_dir/skills" ]]; then
  echo "오류: garden-beam 안에 skills/ 디렉터리를 두지 않는다 (서브모듈 스킬만 참조)" >&2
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

echo "garden-beam 패키지 구조 및 서브모듈 스킬 경로 검증: 정상"
