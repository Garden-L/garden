---
name: gitlab-cli
description: 여러 GitLab 홈페이지(gitlab.com 및 사내 Self-Managed)를 구분해 설정·토큰을 관리하고 glab으로 이슈·MR·파이프라인·저장소를 조회·관리할 때 사용한다.
---

# GitLab CLI (`glab`)

**대상 GitLab 홈페이지(호스트와 토큰)를 먼저 확정하고, 비대화형으로 조회·검증한다.** 여러 사내 GitLab 서버나 계정을 다룰 때 잘못된 서버나 프로젝트로 MR·이슈·파이프라인 요청이 들어가지 않게 막는 것이 최우선이다.

일반적인 `glab` 명령과 플래그는 공식 내장 스킬 [glab](../glab-cli/internal/commands/skills/bundled/assets/glab/SKILL.md)(스택 diff 작업은 [glab-stack](../glab-cli/internal/commands/skills/bundled/assets/glab-stack/SKILL.md))을 따른다.

## 1. 다중 홈페이지 관리 및 설정·토큰 분리

- GitLab 서버(홈페이지)별 설정과 토큰은 아래 순서로 탐색하며 관리한다.
  1. `$GLAB_CONFIG_DIR`
  2. `<skills-repo>/skills/gitlab-cli/.glab/` (이 스킬 디렉터리의 로컬 설정, `.gitignore`로 커밋 차단)
  3. `${XDG_CONFIG_HOME:-$HOME/.config}/glab-cli/` (사용자 설정 폴백)
- 각 인스턴스는 `<instance>.env`(`chmod 600`, `GITLAB_HOST` + `GITLAB_TOKEN`)로 분리해 관리한다.
- 새 서버를 추가할 때는 `scripts/glab-run.sh --add <instance-name>`(기본 저장 위치: `skills/gitlab-cli/.glab/`)을 사용한다. 필요하면 `--config-dir <path>`로 별도 위치를 지정한다.
- 먼저 `scripts/install-glab.sh`로 `glab` 설치 여부를 확인하고, 미설치이거나 권한 제한으로 설치할 수 없으면 `Reply:`에 `scripts/install-glab.sh` 실행 방법을 안내한다.
- 작업을 시작할 때는 먼저 `scripts/glab-run.sh --list`로 등록된 인스턴스, 호스트 URL, `.env` 존재 여부를 확인한다.

## 2. 대상 설정 선택 규칙 (애매하면 무조건 질문)

- **어떤 인스턴스(`.env`/호스트)를 써야 할지 조금이라도 애매하거나 헷갈리면 추측하지 말고 [grilling](../mattpocock-skills/skills/productivity/grilling/SKILL.md)을 따라 사용자에게 먼저 질문한다.**
  - 등록된 인스턴스가 2개 이상인데 사용자가 대상 호스트·인스턴스를 특정하지 않은 경우
  - 현재 Git 저장소의 `origin`과 다른 GitLab 서버를 대상으로 작업해야 하는 경우
  - 기존 인스턴스 설정을 덮어쓰거나 토큰을 재등록해야 하는 경우
  - 생성·수정할 이슈·MR의 대상 프로젝트(`group/project`)나 타겟 브랜치가 불명확한 경우
- 대상 인스턴스가 확정되면 `scripts/glab-run.sh <instance-name> <glab-args...>`로 실행해 해당 서버의 `GLAB_CONFIG_DIR`, `GITLAB_HOST`, `GITLAB_TOKEN`이 함께 적용되게 한다. (직접 `glab`를 호출할 때는 `GITLAB_HOST=<host>` 또는 `-R <host>/<group>/<project>`를 명시한다.)

## 3. 비대화형 조회 및 변경 전 승인 게이트

- 에이전트 실행에서는 대화형 프롬프트 대신 `--output json`, `-F json`, `--yes` 등 비대화형 옵션을 사용한다.
- 불명확한 플래그는 추측하지 말고 `glab <command> --help`로 먼저 확인한다.
- MR 생성·승인·머지·닫기(`mr create/approve/merge/close`), 이슈 생성·수정·닫기(`issue create/update/close`), 코멘트(`note`), 파이프라인 실행·재시도·취소(`ci run/retry/cancel`), 릴리스 생성·삭제 등 외부 상태를 바꾸는 작업 전에는 **대상 호스트, 인스턴스명, 프로젝트(`group/project`), 변경 내용**을 제시하고 사용자 승인을 받는다.

## 4. 검증 및 보안·증거 기록

- 변경 실행 후 `scripts/glab-run.sh <instance-name> mr view <NUM> --output json` 또는 `issue view` 등으로 실제 반영 결과를 재조회해 확인한다.
- `.env` 파일과 토큰 값은 절대 출력하지 않으며, 로그·증거의 토큰·비밀값은 `<REDACTED>`로 마스킹한다.
- 실행 명령어·결과·캡처는 `docs/garden-beam/runs/<YYYY-MM-DD>-<task-slug>/evidence/`에 남기고 `summary.md`에 연결한다.

---

**Reply:**
- 사용한 GitLab 호스트 및 인스턴스 설정 경로
- 조회 또는 변경한 프로젝트·이슈·MR 번호와 요약(변경 전 → 후)
- 검증 재조회 결과 및 저장된 `evidence/` 경로
- (미설치 시) `scripts/install-glab.sh` 실행 방법 안내
- 실제로 읽고 적용한 서브모듈 스킬 목록
