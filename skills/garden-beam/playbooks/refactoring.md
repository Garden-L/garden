# Refactoring

**기존 동작 계약을 지켜라. 구조는 바뀐다. 동작은 바뀌지 않는다.** 동작을 추가하는 기능 개발이나 동작을 고치는 버그 수정과 다르다.

정리 과정에서 빠진 기능이나 실제 버그를 발견하면 분리해서 기록하고, 먼저 고정된 계약 위에서 구조 변경만 완료한다.

## 0. 중단 기준 먼저 확인

작업을 시작하기 전에 [refactoring-decision-matrix](../../refactoring-skills/skills/refactoring-decision-matrix/SKILL.md)의 *When NOT to Refactor* 기준을 확인한다. 곧 삭제될 코드, 안전망 구축이 불가능한 상태, 개선보다 복잡도만 키우는 변경이라면 멈추고 보고한다.

## 1. 동작 계약 고정 (안전망 구축)

구조를 한 줄이라도 바꾸기 전에 영향 받는 하위 시스템의 동작을 추적하고 현재 동작을 고정한다.

- 기존 테스트가 없거나 변경 지점이 보호되지 않으면 [working-with-legacy-code](../../wondelai-skills/working-with-legacy-code/SKILL.md)를 읽어 Seam과 최소 침습 의존성 분리 지점을 찾고, Characterization Test(또는 스냅샷·동치성 하네스)를 먼저 작성한다.
- 낯설고 복잡한 코드의 암묵적 가정·보장을 먼저 매핑해야 하면 [audit-context-building](../../trailofbits-skills/plugins/audit-context-building/skills/audit-context-building/SKILL.md)을 참고한다.
- 테스트 품질·테스트 더블 선택이 필요하면 [testing-patterns](../../refactoring-skills/skills/testing-patterns/SKILL.md)를 참고한다.
- 타입 체크와 린트는 동작 고정 기준이 아니다. 실제 실행 가능한 동작 고정 테스트(특성화 테스트)로 안전망을 세운다.

## 2. 스멜·결함 구조 진단

대상 코드의 문제를 이름으로 특정한다.

- [detect-code-smells](../../refactoring-skills/skills/detect-code-smells/SKILL.md)로 23개 코드 스멜을 점검한다.
- 필요 시 해당 영역만 추가로 읽는다:
  - 구조적 안티패턴: [anti-patterns-catalog](../../refactoring-skills/skills/anti-patterns-catalog/SKILL.md)
  - 성능 안티패턴: [performance-anti-patterns](../../refactoring-skills/skills/performance-anti-patterns/SKILL.md)
  - 보안 관점: [security-patterns-code-review](../../refactoring-skills/skills/security-patterns-code-review/SKILL.md)
  - 언어별 관용구·함정: `../../refactoring-skills/skills/<lang>-review-patterns/SKILL.md` (`typescript`, `python`, `go`, `rust`, `java`, `cpp` 중 해당 언어만)
- 이미 잘 동작하고 지역적이며 읽기 쉬운 코드는 억지로 손대지 않는다.

## 3. 목표 구조 정의

스멜을 어떻게 없앨지 목표 형태(모듈 경계, 타입, 호출 흐름)를 먼저 정한다.

- 모듈이 얕거나 경계가 새는 구조라면 [improve-codebase-architecture](../../mattpocock-skills/skills/engineering/improve-codebase-architecture/SKILL.md)와 [codebase-design](../../mattpocock-skills/skills/engineering/codebase-design/SKILL.md)를 읽어 Deletion Test, Deep Module, Seam, Locality 관점으로 목표 형태를 잡는다.
- 도메인 상태·규칙이 조건문으로 흩어져 있다면 [domain-modeling](../../mattpocock-skills/skills/engineering/domain-modeling/SKILL.md) 또는 [type-system-patterns](../../refactoring-skills/skills/type-system-patterns/SKILL.md)를 참고한다.
- 아키텍처·디자인 패턴·DI 보완이 필요하면 해당 스킬만 선택한다:
  - [architectural-patterns](../../refactoring-skills/skills/architectural-patterns/SKILL.md)
  - [design-patterns-creational-structural](../../refactoring-skills/skills/design-patterns-creational-structural/SKILL.md)
  - [design-patterns-behavioral](../../refactoring-skills/skills/design-patterns-behavioral/SKILL.md)
  - [dependency-injection-module-patterns](../../refactoring-skills/skills/dependency-injection-module-patterns/SKILL.md)

## 4. 더하기 전에 빼기

새 구조나 추상화를 넣기 전에 불필요한 무게부터 제거한다.

- 죽은 코드, 도달 불가능한 분기, 단일 호출 래퍼, 중복 검증, 고아 참조를 먼저 삭제한다.
- 구식 API·중복 구현을 정리할 때는 [deprecation-and-migration](../../addyosmani-agent-skills/skills/deprecation-and-migration/SKILL.md)의 제거·마이그레이션 원칙을 따른다.
- 목표 구조에 도달하는 **가장 작은 변경**만 남긴다. 추측성 일반화는 되돌린다.

## 5. 작은 동작 보존 단계로 이동

[refactoring-decision-matrix](../../refactoring-skills/skills/refactoring-decision-matrix/SKILL.md)와 [refactoring-patterns](../../wondelai-skills/refactoring-patterns/SKILL.md)를 기준으로 한 번에 한 가지 변환만 적용하고, 매 단계마다 동작 고정 테스트를 통과 상태로 유지한다. 테스트가 실패하면 디버깅으로 끌지 말고 직전 통과 상태로 되돌린 뒤 더 작은 단계로 나눈다.

- **기법 스킬은 진단된 스멜에 맞는 것만 선택적으로 읽는다:**
  - 긴 메서드·중복·죽은 코드 → [refactor-composing-methods](../../refactoring-skills/skills/refactor-composing-methods/SKILL.md)
  - 클래스 간 책임 이동 → [refactor-moving-features](../../refactoring-skills/skills/refactor-moving-features/SKILL.md)
  - 원시값·데이터 구조 개선 → [refactor-organizing-data](../../refactoring-skills/skills/refactor-organizing-data/SKILL.md)
  - 복잡한 조건문 단순화 → [refactor-simplifying-conditionals](../../refactoring-skills/skills/refactor-simplifying-conditionals/SKILL.md)
  - 메서드 시그니처·호출 단순화 → [refactor-simplifying-method-calls](../../refactoring-skills/skills/refactor-simplifying-method-calls/SKILL.md)
  - 상속·일반화·템플릿화 → [refactor-generalization](../../refactoring-skills/skills/refactor-generalization/SKILL.md)
  - 함수형 변환 → [refactor-functional-patterns](../../refactoring-skills/skills/refactor-functional-patterns/SKILL.md)
- **가독성·점진적 실행:** [code-simplification](../../addyosmani-agent-skills/skills/code-simplification/SKILL.md)으로 중첩·표현을 단순화하고, [incremental-implementation](../../addyosmani-agent-skills/skills/incremental-implementation/SKILL.md)의 얇은 슬라이스(수정 → 테스트 → 검증) 리듬을 따른다.
- **API/시그니처 변경 시:** 모든 호출자를 같은 웨이브에서 마이그레이션하고 이전 경로를 즉시 삭제한다. 호환용 임시 래퍼나 구·신 병렬 경로를 남기지 않는다. 이름 변경 후에는 문자열·문서·역참조까지 직접 검색해 확인한다.
- **브랜치 분리 및 워크트리 격리:** 현재 브랜치가 `main`(또는 기본·공유 브랜치)이라면 수정 전에 먼저 `refactor/<slug>` 브랜치부터 분리한다. 실제 워크트리 감지·생성·셋업 절차는 [using-git-worktrees](../../superpowers/skills/using-git-worktrees/SKILL.md)를, 브랜치 보호·원자적 커밋 규칙은 [git-workflow-and-versioning](../../addyosmani-agent-skills/skills/git-workflow-and-versioning/SKILL.md)을 따른다. (여러 파일 그룹을 병렬로 나눌 때만 [refactor](../../refactoring-skills/skills/refactor/SKILL.md)의 파일 격리 매트릭스를 함께 적용한다.)

## 6. 실제 아티팩트에서 동작 불변 증명

"컴파일된다" 또는 "문제없어 보인다"는 증거가 아니다.

- [verification-before-completion](../../superpowers/skills/verification-before-completion/SKILL.md) 게이트를 따른다: 검증 명령을 최신 상태에서 전체 실행하고, 종료 코드와 전체 출력을 직접 확인한 뒤 `evidence/`에 로그·캡처를 저장하고 나서야 통과를 주장한다.
- 큰 구조 재편이라면 [property-based-testing](../../trailofbits-skills/plugins/property-based-testing/skills/property-based-testing/SKILL.md)(Oracle `new(x) == reference(x)` / Invariant 검증)이나 기록된 베이스라인 재생, 실제 실행 경로의 스모크 테스트로 동치성을 확인한다.

## 7. 유지 가치 및 품질 확인

- [review-solid-clean-code](../../refactoring-skills/skills/review-solid-clean-code/SKILL.md)와 [clean-code](../../wondelai-skills/clean-code/SKILL.md)를 기준으로 SOLID·단순성·읽는 사람의 인지 부하를 점검한다.
- 보안·회귀 영향 범위가 큰 변경이라면 [differential-review](../../trailofbits-skills/plugins/differential-review/skills/differential-review/SKILL.md)로 diff 위험도를 추가 점검한다.
- 핵심 지표는 **코드를 읽는 사람의 인지 부하가 실제로 줄었는가**다. diff가 인지 부하를 줄이지 못했거나 불필요한 간접 계층만 늘렸다면 되돌린다.

## 8. 커밋·리베이스 및 브랜치 마무리

커밋 분할과 브랜치·워크트리 마무리는 [git-workflow-and-versioning](../../addyosmani-agent-skills/skills/git-workflow-and-versioning/SKILL.md)과 [finishing-a-development-branch](../../superpowers/skills/finishing-a-development-branch/SKILL.md)를 따른다.

- 커밋은 빼기 → 구조 재편 → 후속 정리 순의 원자적 커밋으로 나누어 각 단계가 테스트 통과 상태를 유지하게 한다.
- 반영 전 `refactor/<slug>`를 대상 브랜치(`<base>`) 최신 상태 위로 리베이스하고 최종 테스트를 통과시킨다.
- 대상 브랜치가 `main`(또는 공유 브랜치)이면 직접 반영·푸시하지 않고 PR을 열거나 승인을 기다리며, 일반 작업 브랜치면 `--ff-only`로 선형 반영한 뒤 worktree를 정리한다.

---

**Reply:**
- 변경된 구조와 이전 구조의 차이
- 동작 고정 테스트(기존/추가)와 동치성·불변 검증 실행 결과 및 저장된 `evidence/` 경로
- 코드를 읽는 사람의 인지 부하 변화
- 실제로 읽고 적용한 서브모듈 스킬 목록과 그로 인해 달라진 선택
- 반영된 내용과 되돌린 내용 (신규 동작 추가 없음)
