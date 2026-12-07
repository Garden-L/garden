#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$repo_root"

if [[ ! -f .gitmodules ]]; then
  echo "No submodules configured."
  exit 0
fi

git submodule sync --recursive
git submodule update --init --recursive

echo "All configured skill submodules are initialized at the revisions recorded by this repository."
