#!/usr/bin/env bash
set -euo pipefail

if ! command -v brew >/dev/null 2>&1 && [[ -x /opt/homebrew/bin/brew ]]; then
  export PATH="/opt/homebrew/bin:$PATH"
fi

usage() {
  cat <<'EOF'
Usage:
  install-dlt-viewer.sh [--build-from-source]

Options:
  --build-from-source  dlt-viewer가 없을 때 COVESA/dlt-viewer 소스를 내려받아 빌드·설치
  -h, --help           도움말 출력
EOF
}

build_from_source=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --build-from-source) build_from_source=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "알 수 없는 옵션: $1" >&2; usage >&2; exit 1 ;;
  esac
done

find_dlt_viewer() {
  if command -v dlt-viewer >/dev/null 2>&1; then
    command -v dlt-viewer
    return 0
  fi
  local candidates=(
    "/Applications/DLT Viewer.app/Contents/MacOS/DLT Viewer"
    "$HOME/Applications/DLT Viewer.app/Contents/MacOS/DLT Viewer"
    "/Applications/DLTViewer.app/Contents/MacOS/DLTViewer"
    "$HOME/Applications/DLTViewer.app/Contents/MacOS/DLTViewer"
  )
  local c
  for c in "${candidates[@]}"; do
    if [[ -x "$c" ]]; then
      printf '%s\n' "$c"
      return 0
    fi
  done
  return 1
}

if bin_path="$(find_dlt_viewer)"; then
  echo "dlt-viewer 이미 설치됨: $bin_path"
  exit 0
fi

if command -v dlt-convert >/dev/null 2>&1; then
  echo "dlt-viewer는 없지만 dlt-convert가 설치되어 있습니다: $(command -v dlt-convert)"
fi

os="$(uname -s)"
case "$os" in
  Darwin)
    if (( build_from_source == 0 )); then
      echo "dlt-viewer가 설치되어 있지 않습니다."
      echo "macOS 설치 방법:"
      echo "  1) Mac App Store에서 'DLT Viewer' 설치: https://apps.apple.com/us/app/dlt-viewer/id6648796931"
      echo "  2) 또는 GitHub Releases 다운로드: https://github.com/COVESA/dlt-viewer/releases"
      echo "  3) 소스에서 바로 빌드·설치하려면: $0 --build-from-source"
      exit 1
    fi

    if ! command -v brew >/dev/null 2>&1; then
      echo "오류: Homebrew가 설치되어 있지 않습니다. https://brew.sh 에서 먼저 설치하세요." >&2
      exit 1
    fi
    echo "Homebrew로 qt@5 및 cmake를 설치하고 COVESA/dlt-viewer를 빌드합니다..."
    brew install qt@5 cmake
    src_dir="${TMPDIR:-/tmp}/dlt-viewer-src"
    rm -rf "$src_dir"
    git clone --depth 1 https://github.com/COVESA/dlt-viewer.git "$src_dir"
    mkdir -p "$src_dir/build"
    qt5_dir="$(brew --prefix qt@5)/lib/cmake/Qt5"
    cmake -S "$src_dir" -B "$src_dir/build" -DQt5_DIR="$qt5_dir"
    cmake --build "$src_dir/build" -j"$(sysctl -n hw.ncpu)"
    mkdir -p "$HOME/Applications"
    if [[ -d "$src_dir/build/bin/DLT Viewer.app" ]]; then
      rm -rf "$HOME/Applications/DLT Viewer.app"
      cp -R "$src_dir/build/bin/DLT Viewer.app" "$HOME/Applications/DLT Viewer.app"
      echo "설치 완료: $HOME/Applications/DLT Viewer.app/Contents/MacOS/DLT Viewer"
    else
      echo "빌드 완료. 산출물 경로를 확인하세요: $src_dir/build"
    fi
    ;;
  Linux)
    if (( build_from_source == 0 )); then
      echo "dlt-viewer가 설치되어 있지 않습니다."
      if command -v apt-get >/dev/null 2>&1; then
        echo "dlt-convert만 필요하면: sudo apt-get update && sudo apt-get install -y dlt-tools"
      fi
      echo "dlt-viewer를 소스에서 빌드·설치하려면: $0 --build-from-source"
      exit 1
    fi
    if command -v apt-get >/dev/null 2>&1; then
      sudo apt-get update && sudo apt-get install -y build-essential cmake git qtbase5-dev libqt5serialport5-dev
    else
      echo "오류: 현재 자동 소스 빌드는 apt-get 기반 Linux와 macOS만 지원합니다." >&2
      exit 1
    fi
    src_dir="${TMPDIR:-/tmp}/dlt-viewer-src"
    rm -rf "$src_dir"
    git clone --depth 1 https://github.com/COVESA/dlt-viewer.git "$src_dir"
    cmake -S "$src_dir" -B "$src_dir/build"
    cmake --build "$src_dir/build" -j"$(nproc)"
    sudo cmake --install "$src_dir/build"
    sudo ldconfig || true
    echo "설치 완료: $(command -v dlt-viewer)"
    ;;
  *)
    echo "오류: 지원되지 않는 OS입니다: $os" >&2
    exit 1
    ;;
esac
