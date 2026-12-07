# Bug Fix

**과학적으로 접근하라. 모든 변경은 런타임 근거로 추적되어야 한다.** 추측성 방어 코드("혹시 도움이 될까" 식의 패치)는 수정이 아니며 반영하지 않는다. 가설이 반증되면 그 가설로 만든 변경도 함께 되돌린다.

## 1. 직접 재현 및 피드백 루프 구축

- 문제가 발생한 표면에서 **직접 재현**하고, 실패 재현 로그·응답·스크린샷을 실행 폴더(`evidence/`)에 저장한다. 재현할 수 없는 명확한 환경 사유가 있을 때만 사용자에게 요청한다.
- 에러 로그·재현 자료(DLT `.dlt`, 패킷 `.pcap`/`.pcapng`, 이슈·로그 파일 등)가 주어지면 [analysis-dlt](../../analysis-dlt/SKILL.md)·[analysis-pcap](../../analysis-pcap/SKILL.md)이나 `skills/`의 해당 스킬·도구로 먼저 분석해 실패 근거를 확보한다.
- 까다로운 버그나 회귀는 [diagnosing-bugs](../../mattpocock-skills/skills/engineering/diagnosing-bugs/SKILL.md)를 따라 가장 빠르고 결정적인 실패 신호(단위/통합 테스트, CLI, HTTP 재현 스크립트 등)를 먼저 만든다(비밀값·인증 헤더는 `<REDACTED>`로 마스킹한다).

## 2. 근본 원인 규명 (수정 금지)

근본 원인을 확인하기 전에는 수정 코드를 쓰지 않는다.

- [systematic-debugging](../../superpowers/skills/systematic-debugging/SKILL.md)과 [debugging-and-error-recovery](../../addyosmani-agent-skills/skills/debugging-and-error-recovery/SKILL.md)를 따라 가설을 세우고 이분 탐색·계측 로그·`git log`/`git bisect`로 후보를 좁혀 살아남는 **단 하나의 원인 메커니즘**을 런타임 근거로 확정한다.
- 최근 변경에서 유입된 회귀가 의심되면 [differential-review](../../trailofbits-skills/plugins/differential-review/skills/differential-review/SKILL.md)로 변경분 위험 지점을 확인한다.

## 3. 브랜치·워크트리 격리 및 수정 계획

- 현재 브랜치가 `main`(또는 기본·공유 브랜치)이라면 수정 전에 먼저 `fix/<slug>` 브랜치를 분리한다. 워크트리·브랜치 규칙은 [using-git-worktrees](../../superpowers/skills/using-git-worktrees/SKILL.md)와 [git-workflow-and-versioning](../../addyosmani-agent-skills/skills/git-workflow-and-versioning/SKILL.md)을 따른다.
- 수정이 함수·모듈 경계를 넘는다면 [codebase-design](../../mattpocock-skills/skills/engineering/codebase-design/SKILL.md)으로 경계 영향도를 먼저 확인하고, 근거가 정당화하는 **가장 작은 수정**만 계획한다.

## 4. 실패 테스트 우선 및 최소 수정

- 로컬 테스트 경로가 있는 버그라면 [test-driven-development](../../superpowers/skills/test-driven-development/SKILL.md) 또는 [tdd](../../mattpocock-skills/skills/engineering/tdd/SKILL.md)를 따라 **먼저 실패하는 재현 테스트**를 작성하고 실패를 확인한 뒤 최소 수정으로 통과시킨다.
- 단순 증상 덮기(에러 삼키기, 무근거 null 체크)가 아니라 2단계에서 확정한 근본 원인을 제거한다.

## 5. 동일 표면 검증 및 완료 게이트

- [verification-before-completion](../../superpowers/skills/verification-before-completion/SKILL.md) 게이트를 따른다.
- 1단계에서 실패했던 **동일한 재현 표면**에서 수정 후 통과를 확인하고, 통과 캡처(실행 로그·응답·스크린샷 등)를 저장한다. 전체 관련 테스트 스위트도 최신 실행 출력으로 검증한다. 단위 테스트 통과만으로 실제 표면 재현을 대신하지 않는다.

## 6. 커밋·리베이스 및 브랜치 마무리

- [git-workflow-and-versioning](../../addyosmani-agent-skills/skills/git-workflow-and-versioning/SKILL.md)과 [finishing-a-development-branch](../../superpowers/skills/finishing-a-development-branch/SKILL.md)를 따른다.
- 가능하면 **실패 재현 테스트 커밋 → 수정 커밋** 순서로 분리해 각 단계의 검증 가능성을 남긴다.
- 대상 브랜치(`<base>`) 위로 리베이스한 뒤, `<base>`가 `main`(또는 공유 브랜치)이면 PR/승인을 거치고 일반 작업 브랜치면 `--ff-only`로 반영 후 worktree를 정리한다.

---

**Reply:**
- 무엇이 깨졌는지와 확정된 근본 원인
- 적용한 최소 수정 내용과 범위
- 검증 방법 및 저장된 실패 → 통과 재현 캡처·출력 파일 경로
- 실제로 읽고 적용한 서브모듈 스킬 목록과 그로 인해 달라진 선택
