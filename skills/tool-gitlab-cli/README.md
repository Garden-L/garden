# GitLab CLI (`tool-gitlab-cli`)

여러 GitLab 호스트(`gitlab.com` 및 사내 Self-Managed)의 설정과 토큰을 `.env`로 분리해 실행하는 래퍼다.

## 설치

```bash
./scripts/install-glab.sh
```

## 인스턴스 등록 및 확인

설정 탐색 순서: `$GLAB_CONFIG_DIR` → `skills/tool-gitlab-cli/.glab/` → `${XDG_CONFIG_HOME:-$HOME/.config}/glab-cli/`

```bash
# gitlab.com
./scripts/glab-run.sh --add personal --hostname gitlab.com

# 사내 Self-Managed
./scripts/glab-run.sh --add corp --hostname gitlab.company.com

# 등록된 인스턴스 확인
./scripts/glab-run.sh --list
```

## 실행

```bash
./scripts/glab-run.sh corp auth status
./scripts/glab-run.sh corp repo list
```
