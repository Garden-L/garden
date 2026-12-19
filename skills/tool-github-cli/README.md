# GitHub CLI (`tool-github-cli`)

여러 GitHub 호스트(`github.com` 및 사내 GitHub Enterprise Server)의 설정과 토큰을 `.env`로 분리해 실행하는 래퍼다.

## 설치

```bash
./scripts/install-gh.sh
```

## 인스턴스 등록 및 확인

설정 탐색 순서: `$GH_CONFIG_DIR` → `skills/tool-github-cli/.gh/` → `${XDG_CONFIG_HOME:-$HOME/.config}/gh/`

```bash
# github.com
./scripts/gh-run.sh --add personal --hostname github.com

# 사내 GHES
./scripts/gh-run.sh --add corp --hostname github.company.com

# 등록된 인스턴스 확인
./scripts/gh-run.sh --list
```

## 실행

```bash
./scripts/gh-run.sh corp auth status
./scripts/gh-run.sh corp repo list --limit 10
```
