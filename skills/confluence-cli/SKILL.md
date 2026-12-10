---
name: confluence-cli
description: 여러 Confluence 홈페이지(Atlassian Cloud 및 사내 Server/Data Center)를 구분해 설정·토큰을 관리하고 confluence CLI로 페이지·스페이스·첨부파일·댓글을 조회·관리할 때 사용한다.
---

# Confluence CLI (`confluence`)

**대상 Confluence 홈페이지(도메인, API 경로, 인증 방식, 토큰)를 먼저 확정하고, 비대화형으로 조회·검증한다.** 여러 Cloud 사이트나 사내 Server/Data Center를 다룰 때 잘못된 서버나 읽기 전용 제약 밖의 쓰기 요청이 들어가지 않게 막는 것이 최우선이다.

상세 명령어, CQL 검색, Markdown/Storage 변환, 페이지 트리 복사 플래그는 [confluence](../pchuri-confluence-cli/plugins/confluence/skills/confluence/SKILL.md)를 따른다.

## 1. 다중 홈페이지 관리 및 설정·토큰 분리

- Confluence 서버(홈페이지)별 설정과 토큰은 아래 순서로 탐색하며 관리한다.
  1. `$CONFLUENCE_CONFIG_DIR`
  2. `<skills-repo>/skills/confluence-cli/.confluence/` (이 스킬 디렉터리의 로컬 설정, `.gitignore`로 커밋 차단)
  3. `${XDG_CONFIG_HOME:-$HOME/.config}/confluence-cli/` (사용자 설정 폴백)
- 각 인스턴스는 `<instance>.env`(`chmod 600`, `CONFLUENCE_DOMAIN`, `CONFLUENCE_API_PATH`, `CONFLUENCE_AUTH_TYPE`, `CONFLUENCE_EMAIL`(basic 시), `CONFLUENCE_API_TOKEN`, 선택적으로 `CONFLUENCE_READ_ONLY`)로 분리해 관리한다.
  - **Atlassian Cloud:** `CONFLUENCE_API_PATH=/wiki/rest/api`, `CONFLUENCE_AUTH_TYPE=basic`
  - **사내 Server / Data Center:** `CONFLUENCE_API_PATH=/rest/api`, `CONFLUENCE_AUTH_TYPE=bearer` (PAT 사용)
- 새 서버·계정을 추가할 때는 `scripts/confluence-run.sh --add <instance-name>`(기본 저장 위치: `skills/confluence-cli/.confluence/`)을 사용한다. 필요하면 `--config-dir <path>`로 별도 위치를 지정한다.
- 먼저 `scripts/install-confluence.sh`로 `confluence` 설치 여부를 확인하고, 미설치이거나 권한 제한으로 설치할 수 없으면 `Reply:`에 `scripts/install-confluence.sh` 실행 방법을 안내한다.
- 작업을 시작할 때는 먼저 `scripts/confluence-run.sh --list`로 등록된 인스턴스, 도메인, API 경로, `.env` 존재 여부를 확인한다.

## 2. 대상 설정 선택 규칙 (애매하면 무조건 질문)

- **어떤 인스턴스(`.env`/도메인)를 써야 할지 조금이라도 애매하거나 헷갈리면 추측하지 말고 [grill-me](../mattpocock-skills/skills/productivity/grill-me/SKILL.md)를 따라 사용자에게 먼저 질문한다.**
  - 등록된 인스턴스가 2개 이상인데 사용자가 대상 서버·인스턴스를 특정하지 않은 경우
  - 페이지 ID/URL이 어느 Confluence 서버 소속인지 불분명한 경우
  - 기존 인스턴스 설정을 덮어쓰거나 토큰을 재등록해야 하는 경우
  - 생성·수정할 페이지의 대상 스페이스(`SPACEKEY`), 부모 페이지 ID, 제목이 불분명한 경우
- 대상 인스턴스가 확정되면 `scripts/confluence-run.sh <instance-name> <confluence-args...>`로 실행해 해당 서버의 `CONFLUENCE_DOMAIN`, `CONFLUENCE_API_PATH`, 인증 정보가 함께 적용되게 한다.

## 3. 비대화형 조회 및 변경 전 승인 게이트

- 에이전트 실행에서는 대화형 프롬프트 대신 `--format markdown`, `--format json`, `--json` 등 비대화형 옵션을 사용한다. (`--token`을 CLI 인자로 직접 넘기지 않고 `.env` 환경변수로 전달한다.)
- 불명확한 플래그는 추측하지 말고 `confluence <command> --help`로 먼저 확인한다.
- 페이지 생성·수정·이동·삭제(`create`, `create-child`, `update`, `move`, `delete --yes`), 트리 복사(`copy-tree` — 먼저 `--dry-run` 권장), 댓글 작성·해결·삭제(`comment`, `comment-resolve`, `comment-delete --yes`), 첨부파일 업로드·삭제(`attachment-upload`, `attachment-delete --yes`), 쓰기용 `api` 호출 전에는 **대상 도메인, 인스턴스명, 스페이스/페이지 ID·제목, 변경 내용**을 제시하고 사용자 승인을 받는다.
- 읽기 전용 용도라면 `.env`에 `CONFLUENCE_READ_ONLY=true`를 두어 쓰기 명령을 원천 차단한다.

## 4. 검증 및 보안·증거 기록

- 변경 실행 후 `scripts/confluence-run.sh <instance-name> info <pageId> --format json` 또는 `read <pageId> --format markdown`으로 실제 반영 결과를 재조회해 확인한다.
- `.env` 파일과 토큰 값은 절대 출력하지 않으며, 로그·증거의 토큰·비밀값은 `<REDACTED>`로 마스킹한다.
- 상위 워크플로우(예: `garden-beam`)가 지정한 실행 기록·증거 경로가 있으면 그곳에 남기고, 단독 실행 시에는 비밀값 마스킹만 유지한다.

---

**Reply:**
- 사용한 Confluence 도메인 및 인스턴스 설정 경로
- 조회 또는 변경한 스페이스·페이지 ID·제목과 요약(변경 전 → 후)
- 검증 재조회 결과 (실행 증거를 남긴 경우 경로 포함)
- (미설치 시) `scripts/install-confluence.sh` 실행 방법 안내
- 실제로 읽고 적용한 서브모듈 스킬 목록
