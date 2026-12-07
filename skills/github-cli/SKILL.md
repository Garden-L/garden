---
name: github-cli
description: 여러 GitHub 홈페이지(github.com 및 사내 GHES)를 구분해 설정·토큰을 관리하고 gh로 이슈·PR·Actions·저장소를 조회·관리할 때 사용한다.
---

# GitHub CLI (`gh`)

**대상 GitHub 홈페이지(호스트와 토큰)를 먼저 확정하고, 비대화형으로 조회·검증한다.** 여러 계정이나 사내 GitHub Enterprise Server(GHES)를 다룰 때 잘못된 호스트나 계정으로 PR·이슈·코멘트 요청이 들어가지 않게 막는 것이 최우선이다.

`gh skill`(에이전트 스킬 검색·설치·업데이트·배포) 관련 명령과 플래그는 [gh-skill](../cli/skills/gh-skill/SKILL.md)을 따른다.

## 1. 다중 홈페이지 관리 및 설정·토큰 분리

- GitHub 서버(홈페이지)별 설정과 토큰은 아래 순서로 탐색하며 관리한다.
  1. `$GH_CONFIG_DIR`
  2. `<skills-repo>/skills/github-cli/.gh/` (이 스킬 디렉터리의 로컬 설정, `.gitignore`로 커밋 차단)
  3. `${XDG_CONFIG_HOME:-$HOME/.config}/gh/` (사용자 설정 폴백)
- 각 인스턴스는 `<instance>.env`(`chmod 600`, `GH_HOST` + `GH_TOKEN` 또는 `GH_ENTERPRISE_TOKEN`)로 분리해 관리한다.
- 새 서버·계정을 추가할 때는 `scripts/gh-run.sh --add <instance-name>`(기본 저장 위치: `skills/github-cli/.gh/`)을 사용한다. 필요하면 `--config-dir <path>`로 별도 위치를 지정한다.
- 먼저 `scripts/install-gh.sh`로 `gh` 설치 여부를 확인하고, 미설치이거나 권한 제한으로 설치할 수 없으면 `Reply:`에 `scripts/install-gh.sh` 실행 방법을 안내한다.
- 작업을 시작할 때는 먼저 `scripts/gh-run.sh --list`로 등록된 인스턴스, 호스트 URL, `.env` 존재 여부를 확인한다.

## 2. 대상 설정 선택 규칙 (애매하면 무조건 질문)

- **어떤 인스턴스(`.env`/호스트)를 써야 할지 조금이라도 애매하거나 헷갈리면 추측하지 말고 [grilling](../mattpocock-skills/skills/productivity/grilling/SKILL.md)을 따라 사용자에게 먼저 질문한다.**
  - 등록된 인스턴스가 2개 이상인데 사용자가 대상 호스트·계정·인스턴스를 특정하지 않은 경우
  - 현재 Git 저장소의 `origin`과 다른 GitHub 서버를 대상으로 작업해야 하는 경우
  - 기존 인스턴스 설정을 덮어쓰거나 토큰을 재등록해야 하는 경우
  - 생성·수정할 이슈·PR의 대상 저장소(`owner/repo`)나 브랜치가 불명확한 경우
- 대상 인스턴스가 확정되면 `scripts/gh-run.sh <instance-name> <gh-args...>`로 실행해 해당 서버의 `GH_CONFIG_DIR`, `GH_HOST`, 토큰이 함께 적용되게 한다. (직접 `gh`를 호출할 때는 `GH_HOST=<host>` 또는 `-R <host>/<owner>/<repo>`를 명시한다.)

## 3. 비대화형 조회 및 변경 전 승인 게이트

- 에이전트 실행에서는 대화형 프롬프트 대신 `--json`, `--jq`, `--web` 미사용 등 비대화형 옵션을 사용한다.
- 불명확한 플래그는 추측하지 말고 `gh <command> --help`로 먼저 확인한다.
- PR 생성·머지·리뷰·닫기(`pr create/merge/review/close`), 이슈 생성·수정·닫기(`issue create/edit/close`), 코멘트, 워크플로우 실행·취소(`workflow run`, `run cancel`), 릴리스 생성·삭제 등 외부 상태를 바꾸는 작업 전에는 **대상 호스트, 인스턴스명, 저장소(`owner/repo`), 변경 내용**을 제시하고 사용자 승인을 받는다.

## 4. 검증 및 보안·증거 기록

- 변경 실행 후 `scripts/gh-run.sh <instance-name> pr view <NUM> --json state,url` 또는 `issue view` 등으로 실제 반영 결과를 재조회해 확인한다.
- `.env` 파일과 토큰 값은 절대 출력하지 않으며, 로그·증거의 토큰·비밀값은 `<REDACTED>`로 마스킹한다.
- 실행 명령어·결과·캡처는 `docs/garden-beam/runs/<YYYY-MM-DD>-<task-slug>/evidence/`에 남기고 `summary.md`에 연결한다.

---

**Reply:**
- 사용한 GitHub 호스트 및 인스턴스 설정 경로
- 조회 또는 변경한 저장소·이슈·PR 번호와 요약(변경 전 → 후)
- 검증 재조회 결과 및 저장된 `evidence/` 경로
- (미설치 시) `scripts/install-gh.sh` 실행 방법 안내
- 실제로 읽고 적용한 서브모듈 스킬 목록
