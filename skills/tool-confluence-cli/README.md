# Confluence CLI (`tool-confluence-cli`)

여러 Confluence 인스턴스(Atlassian Cloud 및 사내 Server/Data Center)의 설정과 토큰을 `.env`로 분리해 실행하는 래퍼다.

## 설치

```bash
./scripts/install-confluence.sh
```

## 인스턴스 등록 및 확인

설정 탐색 순서: `$CONFLUENCE_CONFIG_DIR` → `skills/tool-confluence-cli/.confluence/` → `${XDG_CONFIG_HOME:-$HOME/.config}/confluence-cli/`

```bash
# 사내 Server / Data Center (PAT / bearer)
./scripts/confluence-run.sh --add corp --domain wiki.company.com --api-path /rest/api --auth-type bearer

# Atlassian Cloud (API Token / basic)
./scripts/confluence-run.sh --add cloud --domain company.atlassian.net --api-path /wiki/rest/api --auth-type basic --email user@company.com

# 등록된 인스턴스 확인
./scripts/confluence-run.sh --list
```

## 실행 및 읽기 전용 모드

```bash
./scripts/confluence-run.sh corp spaces
./scripts/confluence-run.sh corp read 123456789 --format markdown
```

읽기 전용으로 제한하려면 `--add` 시 `--read-only`를 붙이거나 해당 `<instance>.env`에 `CONFLUENCE_READ_ONLY=true`를 추가한다.
