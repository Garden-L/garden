# Feature

**설계를 책임져라. 계획하고, 검토하고, 증명하라.** 신규 동작을 추가하는 작업으로, 구조만 바꾸는 `refactoring`이나 결함을 고치는 `bug-fix`와 다르다.

여러 영역에 걸친(cross-cutting) 대규모 기능이나 요구사항·영향 범위가 불분명한 작업은 먼저 [investigation](./investigation.md)이나 [specification-artifacts](./specification-artifacts.md)로 범위·수용 기준을 잡은 뒤 착수한다.

## 1. 요구사항·범위 명세

요구사항이 모호하거나 여러 독립 기능이 함께 들어온 경우 구현 전에 범위와 수용 기준을 확정한다.

- 요구사항 탐색·접근 방식 비교가 필요하면 [brainstorming](../../superpowers/skills/brainstorming/SKILL.md) 또는 [spec-driven-development](../../addyosmani-agent-skills/skills/spec-driven-development/SKILL.md)를 읽는다.
- 설계 판단이 엇갈리거나 엣지 케이스를 끝까지 좁혀야 할 때는 [grilling](../../mattpocock-skills/skills/productivity/grilling/SKILL.md)를 사용한다.

## 2. 영향 범위 추적 및 구조 설계

코드를 쓰기 전에 영향 받는 하위 시스템, 기존 패턴, 데이터 형태를 먼저 잡는다.

- 모듈 경계·인터페이스·도메인 모델 설계는 [codebase-design](../../mattpocock-skills/skills/engineering/codebase-design/SKILL.md)와 [domain-modeling](../../mattpocock-skills/skills/engineering/domain-modeling/SKILL.md)을 따른다. (여러 컴포넌트 호출·분기·상태 전이가 얽히면 [SKILL.md](../SKILL.md) `Principles`의 Mermaid 원칙에 따라 **기존 흐름 대비 목표 처리 흐름(Before/After)**을 도식화하고, 기존 코드의 가드·동작에 대한 설계 가정은 [verification-hypothesis](../../verification-hypothesis/SKILL.md)으로 확인한다.)
- 필요 시 해당 영역만 선택적으로 읽는다(낯선 코드 탐색은 [SKILL.md](../SKILL.md) `Principles` 참고):
  - 아키텍처 패턴: [architectural-patterns](../../refactoring-skills/skills/architectural-patterns/SKILL.md)
  - 타입 모델링: [type-system-patterns](../../refactoring-skills/skills/type-system-patterns/SKILL.md)
  - API·인터페이스 설계: [api-and-interface-design](../../addyosmani-agent-skills/skills/api-and-interface-design/SKILL.md)

## 3. 작업 분할 및 실행 계획

구현을 검증 가능한 작은 단위로 쪼개고 병렬·직렬 경계를 먼저 적는다.

- 계획 작성과 작업 분해는 [writing-plans](../../superpowers/skills/writing-plans/SKILL.md)와 [planning-and-task-breakdown](../../addyosmani-agent-skills/skills/planning-and-task-breakdown/SKILL.md)을 따른다.
- 병렬 분할이나 여러 모듈 조율이 필요한 작업일 때만 할 일 목록에 아래 4가지 체크포인트를 남기고, 단일 흐름의 작은 기능은 생략한다(해당 없는 항목은 `n/a: <사유>`로 유지):
  - **선행 게이트:** 분할 전에 먼저 끝나야 하는 작업
  - **독립 작업 스트림:** 파일·모듈이 겹치지 않아 병렬 가능한 단위 vs 직렬 단위
  - **공유 가변 상태:** 대상을 먼저 쪼개고, 진짜 불변식 때문에만 직렬화
  - **최소 안전 분할:** 단일 소유자가 가장 안전하면 그 이유
- 독립 스트림을 병렬 에이전트로 실행할 때는 [dispatching-parallel-agents](../../superpowers/skills/dispatching-parallel-agents/SKILL.md)를 따른다.

## 4. 브랜치·워크트리 격리

[SKILL.md](../SKILL.md) `Shared Rules`의 Git·Worktree 규율에 따라 수정 전에 `feat/<slug>` 브랜치를 분리한다.

## 5. 테스트 우선 점진적 구현

한 번에 전체를 작성하지 않고 얇은 수직 슬라이스 단위로 구현한다.

- 관련 기존 테스트 스위트·실행 명령을 먼저 찾아 현재 통과 상태(베이스라인)를 확인한다. 비표준 빌드·테스트 구조 때문에 진입점이 불분명하면 구현 전에 [workflow-extract-automation](../../workflow-extract-automation/SKILL.md)으로 CI·빌드 설정을 파악해 기본 빌드·테스트 스크립트부터 확보한다.
- 테스트 우선 루프는 [SKILL.md](../SKILL.md) `Shared Rules`의 TDD 선택 기준을, 슬라이스 단위 구현·테스트·커밋 리듬은 [incremental-implementation](../../addyosmani-agent-skills/skills/incremental-implementation/SKILL.md)을 따른다.
- 구현 도중 불필요한 복잡도나 깊은 중첩이 생기면 [code-simplification](../../addyosmani-agent-skills/skills/code-simplification/SKILL.md)으로 정리한다.

## 6. 실제 표면 검증

기능이 실제로 동작하는 표면(테스트 스위트, 빌드, API/CLI/UI 등)에서 직접 검증하고 [SKILL.md](../SKILL.md) `Non-negotiables`의 완료 전 실행 검증과 artifact-work-records 규율을 따른다.

- 파서·직렬화·정규화·불변식처럼 입력 도메인 전체 검증이 유리하면 [property-based-testing](../../trailofbits-skills/plugins/property-based-testing/skills/property-based-testing/SKILL.md)을 함께 사용한다.
- 최종 상태에서 관련 기존 테스트 스위트 전체를 실행해 회귀가 없음을 확인한다. 불충분한 표면("컴파일됨", 과도한 mock·모의 데이터만 통과 등)은 통과로 취급하지 않는다.

## 7. 리뷰 및 품질 점검

- [requesting-code-review](../../superpowers/skills/requesting-code-review/SKILL.md)와 [code-review-and-quality](../../addyosmani-agent-skills/skills/code-review-and-quality/SKILL.md) 기준으로 수용 기준 충족, 경계 조건, 테스트 품질을 점검한다. (선행 SRS나 설계 흐름도가 있다면 구현된 실제 호출·분기 흐름과 일치하는지 대조한다.)
- 보안 민감 변경(인증·입력 검증·권한 등)이나 영향 범위가 큰 변경이면 [security-patterns-code-review](../../refactoring-skills/skills/security-patterns-code-review/SKILL.md) 또는 [differential-review](../../trailofbits-skills/plugins/differential-review/skills/differential-review/SKILL.md)도 확인한다.

## 8. 커밋·리베이스 및 브랜치 마무리

- 검증 가능한 단위별 원자적 커밋으로 나누고, 보완(`fixup!`) 정리와 리베이스·PR/`--ff-only`·worktree 마무리는 [SKILL.md](../SKILL.md) `Shared Rules`의 Git·Worktree 마무리 규율을 따른다.

---

**Reply:**
- 구현한 기능과 변경된 파일/구조 (분기·호출 흐름이 복잡하면 [SKILL.md](../SKILL.md) `Principles`의 Mermaid 원칙으로 **이전 흐름 대비 변경된 처리 흐름(Before/After)** 포함)
- 설계 선택과 대안 비교 (필요 시 표)
- 작업 분할 체크포인트 요약 및 미결 결정
- 실제 실행한 검증 표면과 회귀 확인 결과
- 실제로 읽고 적용한 서브모듈 스킬 목록과 그로 인해 달라진 선택
