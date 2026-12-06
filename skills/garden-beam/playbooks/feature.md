# Feature

**설계를 책임져라. 계획하고, 검토하고, 증명하라.** 신규 동작을 추가하는 작업으로, 구조만 바꾸는 `refactoring`이나 결함을 고치는 `bug-fix`와 다르다.

## 1. 요구사항·범위 명세

요구사항이 모호하거나 여러 독립 기능이 함께 들어온 경우 구현 전에 범위와 수용 기준을 확정한다.

- 요구사항 탐색·접근 방식 비교가 필요하면 [brainstorming](../../superpowers/skills/brainstorming/SKILL.md) 또는 [spec-driven-development](../../addyosmani-agent-skills/skills/spec-driven-development/SKILL.md)를 읽는다.
- 설계 판단이 엇갈리거나 엣지 케이스를 끝까지 좁혀야 할 때는 [grill-me](../../mattpocock-skills/skills/productivity/grill-me/SKILL.md)를 사용한다.

## 2. 영향 범위 추적 및 구조 설계

코드를 쓰기 전에 영향 받는 하위 시스템, 기존 패턴, 데이터 형태를 먼저 잡는다.

- 모듈 경계·인터페이스·도메인 모델 설계는 [codebase-design](../../mattpocock-skills/skills/engineering/codebase-design/SKILL.md)와 [domain-modeling](../../mattpocock-skills/skills/engineering/domain-modeling/SKILL.md)을 따른다.
- 필요 시 해당 영역만 선택적으로 읽는다:
  - 아키텍처 패턴: [architectural-patterns](../../refactoring-skills/skills/architectural-patterns/SKILL.md)
  - 타입 모델링: [type-system-patterns](../../refactoring-skills/skills/type-system-patterns/SKILL.md)
  - API·인터페이스 설계: [api-and-interface-design](../../addyosmani-agent-skills/skills/api-and-interface-design/SKILL.md)
  - 낯선 코드의 가정·보장 파악: [audit-context-building](../../trailofbits-skills/plugins/audit-context-building/skills/audit-context-building/SKILL.md)

## 3. 작업 분할 및 실행 계획

구현을 검증 가능한 작은 단위로 쪼개고 병렬·직렬 경계를 먼저 적는다.

- 계획 작성과 작업 분해는 [writing-plans](../../superpowers/skills/writing-plans/SKILL.md)와 [planning-and-task-breakdown](../../addyosmani-agent-skills/skills/planning-and-task-breakdown/SKILL.md)을 따른다.
- 할 일 목록에 아래 4가지 체크포인트를 남긴다(해당 없는 항목은 `n/a: <사유>`로 유지):
  - **선행 게이트:** 분할 전에 먼저 끝나야 하는 작업
  - **독립 작업 스트림:** 파일·모듈이 겹치지 않아 병렬 가능한 단위 vs 직렬 단위
  - **공유 가변 상태:** 대상을 먼저 쪼개고, 진짜 불변식 때문에만 직렬화
  - **최소 안전 분할:** 단일 소유자가 가장 안전하면 그 이유
- 독립 스트림을 병렬 에이전트로 실행할 때는 [dispatching-parallel-agents](../../superpowers/skills/dispatching-parallel-agents/SKILL.md)를 따른다.

## 4. 브랜치·워크트리 격리

현재 브랜치가 `main`(또는 기본·공유 브랜치)이라면 수정 전에 먼저 `feat/<slug>` 브랜치를 분리한다.

- 워크트리 감지·생성·셋업은 [using-git-worktrees](../../superpowers/skills/using-git-worktrees/SKILL.md)를, 브랜치 보호·커밋 규율은 [git-workflow-and-versioning](../../addyosmani-agent-skills/skills/git-workflow-and-versioning/SKILL.md)을 따른다.

## 5. 테스트 우선 점진적 구현

한 번에 전체를 작성하지 않고 얇은 수직 슬라이스 단위로 구현한다.

- 테스트 우선 루프는 [test-driven-development](../../superpowers/skills/test-driven-development/SKILL.md) 또는 [tdd](../../mattpocock-skills/skills/engineering/tdd/SKILL.md)를, 슬라이스 단위 구현·테스트·커밋 리듬은 [incremental-implementation](../../addyosmani-agent-skills/skills/incremental-implementation/SKILL.md)을 따른다.
- 구현 도중 불필요한 복잡도나 깊은 중첩이 생기면 [code-simplification](../../addyosmani-agent-skills/skills/code-simplification/SKILL.md)으로 정리한다.

## 6. 실제 표면 검증

기능이 실제로 동작하는 표면(테스트 스위트, 빌드, API/CLI/UI 등)에서 직접 검증한다.

- [verification-before-completion](../../superpowers/skills/verification-before-completion/SKILL.md) 게이트를 따라 최신 명령 실행 출력과 종료 코드를 직접 확인하고, 실행 로그·캡처를 `evidence/`에 저장한 뒤에만 완료를 주장한다.
- 파서·직렬화·정규화·불변식처럼 입력 도메인 전체 검증이 유리하면 [property-based-testing](../../trailofbits-skills/plugins/property-based-testing/skills/property-based-testing/SKILL.md)을 함께 사용한다.
- 불충분한 표면("컴파일됨", 모의 데이터만 통과 등)은 통과로 취급하지 않는다.

## 7. 리뷰 및 품질 점검

- [requesting-code-review](../../superpowers/skills/requesting-code-review/SKILL.md)와 [code-review-and-quality](../../addyosmani-agent-skills/skills/code-review-and-quality/SKILL.md) 기준으로 수용 기준 충족, 경계 조건, 테스트 품질을 점검한다.
- 보안 민감 변경(인증·입력 검증·권한 등)이나 영향 범위가 큰 변경이면 [security-patterns-code-review](../../refactoring-skills/skills/security-patterns-code-review/SKILL.md) 또는 [differential-review](../../trailofbits-skills/plugins/differential-review/skills/differential-review/SKILL.md)도 확인한다.

## 8. 커밋·리베이스 및 브랜치 마무리

- [git-workflow-and-versioning](../../addyosmani-agent-skills/skills/git-workflow-and-versioning/SKILL.md)과 [finishing-a-development-branch](../../superpowers/skills/finishing-a-development-branch/SKILL.md)를 따른다.
- 검증 가능한 단위별 원자적 커밋으로 정리하고 대상 브랜치(`<base>`) 위로 리베이스한다.
- `<base>`가 `main`(또는 공유 브랜치)이면 직접 반영·푸시하지 않고 PR을 열거나 승인을 기다리며, 일반 작업 브랜치면 `--ff-only`로 선형 반영한 뒤 worktree를 정리한다.

---

**Reply:**
- 구현한 기능과 변경된 파일/구조
- 설계 선택과 대안 비교 (필요 시 표)
- 작업 분할 체크포인트 요약 및 미결 결정
- 실제 실행한 검증 표면과 저장된 실행 증거(`evidence/`) 파일 경로
- 실제로 읽고 적용한 서브모듈 스킬 목록과 그로 인해 달라진 선택
