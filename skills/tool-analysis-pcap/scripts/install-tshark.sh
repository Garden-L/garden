#!/usr/bin/env bash
set -euo pipefail

case "${1:-}" in
  "") ;;
  -h|--help)
    cat <<'EOT'
Usage:
  install-tshark.sh [-h|--help]

tshark이(가) 없으면 설치한다. 이미 있으면 경로와 버전만 출력한다.
EOT
    exit 0
    ;;
  *) echo "알 수 없는 옵션: $1" >&2; exit 1 ;;
esac

if ! command -v tshark >/dev/null 2>&1 && [[ -x /opt/homebrew/bin/tshark ]]; then
  export PATH="/opt/homebrew/bin:$PATH"
fi

if ! command -v brew >/dev/null 2>&1 && [[ -x /opt/homebrew/bin/brew ]]; then
  export PATH="/opt/homebrew/bin:$PATH"
fi

if command -v tshark >/dev/null 2>&1; then
  echo "tshark 이미 설치됨: $(command -v tshark)"
  tshark --version | head -n 1
  exit 0
fi

os="$(uname -s)"
case "$os" in
  Darwin)
    if ! command -v brew >/dev/null 2>&1; then
      echo "오류: Homebrew가 설치되어 있지 않습니다. https://brew.sh 에서 먼저 설치하세요." >&2
      exit 1
    fi
    echo "tshark가 없어 Homebrew로 wireshark(tshark/capinfos 포함)를 설치합니다..."
    brew install wireshark
    ;;
  Linux)
    if command -v apt-get >/dev/null 2>&1; then
      echo "tshark가 없어 apt-get으로 설치합니다..."
      sudo apt-get update && sudo apt-get install -y tshark
    elif command -v dnf >/dev/null 2>&1; then
      echo "tshark가 없어 dnf로 wireshark-cli를 설치합니다..."
      sudo dnf install -y wireshark-cli
    elif command -v pacman >/dev/null 2>&1; then
      echo "tshark가 없어 pacman으로 wireshark-cli를 설치합니다..."
      sudo pacman -S --noconfirm wireshark-cli
    else
      echo "오류: 지원되는 패키지 매니저(apt-get/dnf/pacman)를 찾을 수 없습니다." >&2
      exit 1
    fi
    ;;
  *)
    echo "오류: 지원되지 않는 OS입니다: $os" >&2
    exit 1
    ;;
esac

if ! command -v tshark >/dev/null 2>&1 && [[ -x /opt/homebrew/bin/tshark ]]; then
  export PATH="/opt/homebrew/bin:$PATH"
fi

command -v tshark >/dev/null 2>&1 || { echo "오류: 설치 후에도 tshark를 찾을 수 없습니다." >&2; exit 1; }
echo "설치 완료: $(command -v tshark)"
tshark --version | head -n 1
