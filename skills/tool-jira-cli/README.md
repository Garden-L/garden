# Jira CLI (`tool-jira-cli`)

여러 Jira 서버(Atlassian Cloud 및 사내 Server/Data Center)의 설정(`.yml`)과 토큰(`.env`)을 분리해 실행하는 래퍼다.

## 설치

```bash
brew install ankitpokhrel/jira-cli/jira-cli
```

## 인스턴스 등록 및 확인

설정 탐색 순서: `$JIRA_CONFIG_DIR` → `skills/tool-jira-cli/.jira/` → `${XDG_CONFIG_HOME:-$HOME/.config}/.jira/`

```bash
# 사내 Server / Data Center (PAT / bearer)
./scripts/jira-run.sh --add rnd --server https://jira.company.com --auth-type bearer --project PROJ

# 읽기 전용 인스턴스 (쓰기 명령 무조건 차단: JIRA_READ_ONLY=true)
./scripts/jira-run.sh --add prod-ro --server https://jira.company.com --auth-type bearer --project PROJ --read-only

# Atlassian Cloud (API Token / basic)
./scripts/jira-run.sh --add cloud --server https://company.atlassian.net --auth-type basic --project PROJ

# 등록된 인스턴스 확인
./scripts/jira-run.sh --list
```

## 실행

```bash
./scripts/jira-run.sh rnd me
./scripts/jira-run.sh rnd issue list --plain
./scripts/jira-run.sh rnd issue create -p TEST -tTask -s"작업 제목" --no-input
```
