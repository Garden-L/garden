---
name: jira-cli
description: 지라 홈페이지(인스턴스)를 구분해 설정·토큰을 관리하고 jira-cli로 티켓을 조회·생성·전이·관리할 때 사용한다. 여러 개의 지라 인스턴스도 관리할 수 있다.
---

# Jira CLI

**대상 지라 홈페이지(설정 파일과 토큰)를 먼저 확정하고, 명령 문법은 서브모듈 스킬을 참조한다.** 여러 사내 지라 인스턴스를 다룰 때 잘못된 서버나 토큰으로 조회·변경 요청이 들어가지 않게 막는 것이 최우선이다.

일반적인 이슈·에픽·스프린트·댓글·워크로그 명령과 플래그는 [jira-cli](../awesome-copilot-agents/skills/jira-cli/SKILL.md)를 따른다.

## 1. 다중 홈페이지 관리 및 설정·토큰 분리

- `jira` 명령이 없으면 `brew install ankitpokhrel/jira-cli/jira-cli`(또는 공식 릴리즈)로 설치 안내 후 진행한다.
- 작업을 시작할 때는 `scripts/jira-run.sh --list`로 등록된 설정 파일(`.yml`), 서버 URL, `.env` 존재 여부를 먼저 확인한다(새 인스턴스 등록·탐색 경로 상세는 [README.md](README.md) 및 `scripts/jira-run.sh --help` 참고).

## 2. 대상 설정 선택 규칙 (애매하면 무조건 질문)

- **어떤 config 파일을 써야 할지 조금이라도 애매하거나 헷갈리면 추측하지 말고 [grill-me](../mattpocock-skills/skills/productivity/grill-me/SKILL.md)을 따라 사용자에게 먼저 질문한다.**
  - 등록된 설정 파일이 2개 이상인데 사용자가 대상 서버·인스턴스·설정 파일을 특정하지 않은 경우
  - 프로젝트 키(예: `PROJ-123`)가 어느 서버 소속인지 불분명한 경우
  - 기존 설정을 덮어쓰거나 `jira init`으로 재초기화해야 하는 경우
  - 생성·수정할 티켓의 필수 필드나 요구사항이 불명확한 경우
- 대상 인스턴스가 확정되면 `scripts/jira-run.sh <instance-name> <jira-args...>`를 통해 실행해 해당 서버의 `.yml`과 `.env`(토큰·인증 방식)가 함께 적용되게 한다. **`JIRA_READ_ONLY=true` 가드 우회를 막기 위해 `jira` 바이너리를 직접 호출하지 말고 반드시 `scripts/jira-run.sh`를 사용한다.** (`JIRA_READ_ONLY=true`로 차단된 경우 우회를 시도하지 않고 읽기 전용 제약임을 그대로 보고한다.)
- 한 홈페이지에 프로젝트가 여러 개면 홈페이지별 `<instance>.yml`·`.env` 하나를 공유하고, 명령마다 Jira CLI의 `-p <PROJECT_KEY>`로 프로젝트를 선택한다. 예: `scripts/jira-run.sh my_jira issue create -p TEST -tTask -s"작업 제목" --no-input`. `-p`는 설정의 기본 프로젝트를 해당 실행에서 덮어쓰므로 프로젝트마다 인증 설정을 복제할 필요가 없다. 초기 설정 때도 `--add my_jira --project TEST`로 기본 프로젝트 키를 직접 지정할 수 있다.

## 3. 비대화형 조회 및 변경 전 승인 게이트

- 에이전트 실행에서는 TUI 대신 `--plain`, `--raw`, `--csv`, `--no-input` 등 비대화형 옵션을 사용한다.
- 이슈 생성(`create`), 수정(`edit`), 상태 전이(`move`), 담당자 지정(`assign`), 댓글(`comment add`), 워크로그(`worklog add`), 삭제(`delete`) 전에는 **대상 서버 URL, 인스턴스명(`-c` 경로), 이슈 키, 변경 내용**을 제시하고 사용자 승인을 받는다.
- 생성·수정 전에는 선택된 설정 파일의 `issue.types`와 `issue.fields.custom`을 먼저 확인해 없는 필드·타입을 추측하지 않는다.
- 여러 지라 인스턴스를 오가는 작업(서버 A 조회 → 서버 B 티켓 생성 등)에서는 단계마다 어느 인스턴스로 실행하는지 구분해 표시하며, 변경 전 승인 요약에는 프로젝트 키(`-p`)를 포함한다.

## 4. 검증 및 보안·증거 기록

- 변경 실행 후 `scripts/jira-run.sh <instance-name> issue view <KEY> --plain`(또는 `--raw`)로 실제 반영 결과를 재조회해 확인한다.
- `.env` 파일 내용은 절대 출력하지 않으며, `--debug` 플래그도 인증 헤더를 노출하므로 사용하지 않는다. 로그·증거의 토큰·비밀값은 `<REDACTED>`로 마스킹한다.
- 상위 워크플로우가 지정한 실행 기록·증거 경로가 있으면 그곳에 남기고, 단독 실행 시에는 비밀값 마스킹만 유지한다.

---

**Reply:**
- 사용한 지라 서버 URL 및 인스턴스 설정 경로
- 조회 또는 변경한 이슈 키와 요약(변경 전 → 후)
- 검증 재조회 결과 (실행 증거를 남긴 경우 경로 포함)
- (미설치 시) `jira-cli` 설치 방법 안내
- 실제로 읽고 적용한 서브모듈 스킬 목록
