#!/usr/bin/env bash
set -euo pipefail

case "${1:-}" in
  "") ;;
  -h|--help)
    cat <<'EOT'
Usage:
  install-confluence.sh [-h|--help]

confluence이(가) 없으면 설치한다. 이미 있으면 경로와 버전만 출력한다.
EOT
    exit 0
    ;;
  *) echo "알 수 없는 옵션: $1" >&2; exit 1 ;;
esac

if ! command -v confluence >/dev/null 2>&1 && [[ -x /opt/homebrew/bin/confluence ]]; then
  export PATH="/opt/homebrew/bin:$PATH"
fi

if ! command -v brew >/dev/null 2>&1 && [[ -x /opt/homebrew/bin/brew ]]; then
  export PATH="/opt/homebrew/bin:$PATH"
fi

if command -v confluence >/dev/null 2>&1; then
  echo "confluence 이미 설치됨: $(command -v confluence)"
  confluence --version | head -n 1
  exit 0
fi

os="$(uname -s)"
case "$os" in
  Darwin)
    if command -v brew >/dev/null 2>&1; then
      echo "confluence가 없어 Homebrew로 설치합니다..."
      brew install pchuri/tap/confluence-cli
    elif command -v npm >/dev/null 2>&1; then
      echo "Homebrew가 없어 npm으로 confluence-cli를 설치합니다..."
      npm install -g confluence-cli
    else
      echo "오류: Homebrew 또는 npm이 필요합니다. https://brew.sh 에서 먼저 설치하세요." >&2
      exit 1
    fi
    ;;
  Linux)
    if command -v npm >/dev/null 2>&1; then
      echo "confluence가 없어 npm으로 설치합니다..."
      npm install -g confluence-cli
    elif command -v brew >/dev/null 2>&1; then
      echo "confluence가 없어 Homebrew로 설치합니다..."
      brew install pchuri/tap/confluence-cli
    else
      echo "오류: npm 또는 Homebrew가 필요합니다." >&2
      exit 1
    fi
    ;;
  *)
    echo "오류: 지원되지 않는 OS입니다: $os" >&2
    exit 1
    ;;
esac

if ! command -v confluence >/dev/null 2>&1 && [[ -x /opt/homebrew/bin/confluence ]]; then
  export PATH="/opt/homebrew/bin:$PATH"
fi

command -v confluence >/dev/null 2>&1 || { echo "오류: 설치 후에도 confluence를 찾을 수 없습니다." >&2; exit 1; }
echo "설치 완료: $(command -v confluence)"
confluence --version | head -n 1
