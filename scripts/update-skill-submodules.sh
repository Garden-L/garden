#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"
cd "$repo_root"

if [[ ! -f .gitmodules ]]; then
  echo "No submodules configured."
  exit 0
fi

updated=0
found=0
while IFS= read -r submodule_path; do
  [[ "$submodule_path" == skills/* ]] || continue
  [[ "$submodule_path" != skills/orchestrator-garden-beam && "$submodule_path" != skills/orchestrator-garden-beam/* ]] || continue
  found=$((found + 1))
  submodule_dir="$repo_root/$submodule_path"

  if [[ ! -e "$submodule_dir/.git" ]]; then
    git submodule sync -- "$submodule_path"
    git submodule update --init --recursive -- "$submodule_path"
  fi

  if [[ "$(git -C "$submodule_dir" rev-parse --show-toplevel)" != "$submodule_dir" ]]; then
    echo "Submodule is not initialized at $submodule_path" >&2
    exit 1
  fi

  if [[ -n "$(git -C "$submodule_dir" status --porcelain)" ]]; then
    echo "Submodule has local changes: $submodule_path" >&2
    exit 1
  fi

  before="$(git -C "$submodule_dir" rev-parse HEAD)"
  default_ref="$(git -C "$submodule_dir" ls-remote --symref origin HEAD | awk '$1 == "ref:" {print $2; exit}')"
  if [[ -z "$default_ref" ]]; then
    echo "Could not determine default branch: $submodule_path" >&2
    exit 1
  fi
  git -C "$submodule_dir" fetch origin "$default_ref"
  after="$(git -C "$submodule_dir" rev-parse FETCH_HEAD)"

  if [[ "$before" == "$after" ]]; then
    echo "Already up to date: $submodule_path ($before)"
    continue
  fi

  git -C "$submodule_dir" checkout --detach "$after"
  git add -- "$submodule_path"
  echo "Updated $submodule_path: $before -> $after"
  updated=$((updated + 1))
done < <(git config -f .gitmodules --get-regexp '^submodule\..*\.path$' | cut -d' ' -f2-)

echo "Checked $found skill submodule(s); updated $updated."
if (( updated > 0 )); then
  echo "Review the staged changes, then commit them in the parent repository."
fi
