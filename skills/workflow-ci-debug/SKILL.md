---
name: workflow-ci-debug
description: 로컬에서는 통과하지만 GitHub Actions 또는 GitLab CI에서만 실패할 때, tool-github-cli·tool-gitlab-cli로 실패 잡 로그와 환경 차이를 좁혀 추출하고 근본 원인 추적으로 연결할 때 사용한다.
---

# CI Failure Debugging

**수만 줄의 전체 CI 로그를 통째로 읽지 않는다. 실패한 Run/Pipeline 특정 → 실패한 Job/Step 로그만 추출 → 로컬 vs CI 환경 차이 대조 → 근본 원인 이분 탐색 순서로 좁힌다.**

원인 가설 소거 절차는 [systematic-debugging](../superpowers/skills/systematic-debugging/SKILL.md)과 [debugging-and-error-recovery](../addyosmani-agent-skills/skills/debugging-and-error-recovery/SKILL.md)를 따른다.

## 1. 실패한 Run / Pipeline 특정

- 호스트·인스턴스가 여러 개면 먼저 `gh-run.sh --list` / `glab-run.sh --list`로 확인하고 [tool-github-cli](../tool-github-cli/SKILL.md) 또는 [tool-gitlab-cli](../tool-gitlab-cli/SKILL.md)로 대상 서버를 확정한다.
- 아래 우선순위로 실패 실행을 고른다:
  1. 사용자가 전달한 Run / Pipeline / Job URL 또는 ID
  2. 현재 로컬 브랜치나 열려 있는 PR/MR의 최신 실패 실행 (`gh run list --branch <branch> --status failure --limit 5` / `glab ci list`)
  3. 현재 `HEAD` 커밋 SHA에 연결된 실행

## 2. 실패 Job·Step 로그만 정밀 추출

- 성공한 Job/Step은 건너뛰고 **실패 상태(`failure`/`failed`)인 Job**만 확인한다.
  - **GitHub Actions:** `gh run view <run-id> --json jobs`로 실패한 Job/Step을 찾고, `gh run view <run-id> --log-failed`로 실패 로그만 추출한다(필요 시 `--job <job-id>`).
  - **GitLab CI:** 실패한 Job ID만 추려 `glab ci trace <job-id>`를 조회한다.
- 로그에서 연쇄 에러가 아닌 **시간상 가장 먼저 실패한 지점**과 `ERROR`/`FAIL`/`panic`/`exit code` 전후 50~150줄만 잘라 핵심 원인을 읽는다.
- 로그에 토큰·인증 헤더·환경변수 비밀값이 보이면 즉시 `<REDACTED>`로 마스킹한다.

## 3. "로컬 vs CI 차이" 5가지 대조

단순 에러 메시지만 보지 말고 아래 5가지를 함께 확인한다.

1. **실행 명령·플래그 차이:** `.github/workflows/*` 또는 `.gitlab-ci.yml`이 로컬과 다른 인자·타겟·순서로 실행했는지
2. **환경·도구 버전 차이:** OS(`linux` vs `macOS`), 런타임·컴파일러·패키지 버전, 타임존·로케일, CPU 코어·동시성 차이
3. **시크릿·환경변수·캐시:** 필수 환경변수 누락, `***` 마스킹된 잘못된 값, 의존성/빌드 캐시 오염 여부
4. **직전 성공(Green) Run과의 diff:** 마지막 통과 커밋과 실패 커밋 사이 변경분(`git diff <last-green>..<failed-sha>`) 확인
5. **플레이키(Flaky) 여부:** 네트워크 타임아웃·포트 충돌·비동기 타이밍처럼 재실행에 따라 결과가 흔들리는 패턴인지 구분

## 4. 로컬 재현 및 수정 단계 연결

- 추출한 **실제 CI 실행 명령 + 환경 조건**을 바탕으로 로컬(또는 동일 OS 컨테이너)에서 먼저 재현을 시도한다.
- 원인이 CI 설정·캐시·시크릿이면 워크플로우 수정안을 제시하고(원격 재실행·취소는 승인 후 실행), 코드 결함이면 확보한 재현 조건·실패 로그·`last-green` diff를 그대로 `bug-fix` 단계로 넘긴다.

---

**Reply:**
- 대상 CI 플랫폼, Run/Pipeline ID, 실패한 Job·Step
- 첫 실패 지점 요약 및 실제 실행 명령·종료 코드(비밀값 `<REDACTED>` 마스킹)
- 로컬과 CI의 차이점 및 추정 근본 원인(또는 `last-green` 대비 의심 diff)
- 로컬 재현 방법 및 다음 조치 (코드 수정 / CI 설정 수정 / Flaky 확인)
