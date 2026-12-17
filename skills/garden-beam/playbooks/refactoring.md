# Refactoring

**기존 동작 계약을 지켜라. 구조는 바뀐다. 동작은 바뀌지 않는다.** 동작을 추가하는 기능 개발이나 동작을 고치는 버그 수정과 다르다.

이 플레이북은 국소 정리부터 중규모(focused-to-medium) 구조 개선을 다룬다. 여러 영역에 걸친(cross-cutting) 대규모 구조 변경은 먼저 [investigation](./investigation.md)이나 [specification-artifacts](./specification-artifacts.md)로 범위·영향·검증 기준을 잡은 뒤 착수한다.

정리 과정에서 빠진 기능이나 실제 버그를 발견하면 분리해서 기록하고, 먼저 고정된 계약 위에서 구조 변경만 완료한다. 반대로 계약·데이터 흐름 자체를 바꿔야만 구조가 살아나는 **재설계(redesign)**라면 억지 봉합하지 말고 재설계로 선언한 뒤 [feature](./feature.md) 플레이북으로 전환한다.

## 1. 중단 기준 먼저 확인

작업을 시작하기 전에 [refactoring-decision-matrix](../../refactoring-skills/skills/refactoring-decision-matrix/SKILL.md)의 *When NOT to Refactor* 기준을 확인한다. 곧 삭제될 코드, 안전망 구축이 불가능한 상태, 개선보다 복잡도만 키우는 변경이라면 멈추고 보고한다.

## 2. 동작 계약 고정 (안전망 구축)

구조를 한 줄이라도 바꾸기 전에 영향 받는 하위 시스템의 동작을 추적하고 현재 동작을 고정한다.

- 기존 테스트가 없거나 변경 지점이 보호되지 않으면 [working-with-legacy-code](../../wondelai-skills/working-with-legacy-code/SKILL.md)를 읽어 Seam과 최소 침습 의존성 분리 지점을 찾고, Characterization Test(또는 스냅샷·동치성 하네스)를 먼저 작성한다.
- 테스트 품질·테스트 더블 선택이 필요하면 [testing-patterns](../../refactoring-skills/skills/testing-patterns/SKILL.md)를 참고한다.
- 타입 체크와 린트는 동작 고정 기준이 아니다. 실제 실행 가능한 동작 고정 테스트(특성화 테스트)로 안전망을 세운다.

## 3. 스멜·결함 구조 진단

대상 코드의 문제를 이름으로 특정한다.

- [detect-code-smells](../../refactoring-skills/skills/detect-code-smells/SKILL.md)로 23개 코드 스멜을 점검한다.
- 필요 시 해당 영역만 추가로 읽는다:
  - 구조적 안티패턴: [anti-patterns-catalog](../../refactoring-skills/skills/anti-patterns-catalog/SKILL.md)
  - 성능 안티패턴: [performance-anti-patterns](../../refactoring-skills/skills/performance-anti-patterns/SKILL.md)
  - 보안 관점: [security-patterns-code-review](../../refactoring-skills/skills/security-patterns-code-review/SKILL.md)
  - 언어별 관용구·함정: `../../refactoring-skills/skills/<lang>-review-patterns/SKILL.md` (`typescript`, `python`, `go`, `rust`, `java`, `cpp` 중 해당 언어만)
- 이미 잘 동작하고 지역적이며 읽기 쉬운 코드는 억지로 손대지 않는다.

**변경 수준 판별 (진단 직후 게이트):**
- **국소 수정:** 스멜(긴 함수·중복·중첩·단일 모듈 내 위→아래 읽기 흐름 꼬임)이 단일 모듈·함수 내부에 갇혀 있고 모듈 경계·데이터 모델은 정상이다 → 현재 경계 안에서 `## 5`~`## 6`으로 정리한다.
- **구조 재편 (계약 유지, 경계·소유권 변경):** 변경 전파(Shotgun Surgery)·Feature Envy·얕은 모듈·새는 추상화·Mock 다중 의존(테스트 격리 불가)·흐름 하나를 읽으려 여러 파일·래퍼를 점프해야 하는 파편화(Locality 부족)가 보이거나 국소 정리 후에도 모듈 간 결합도가 그대로다 → 최소 수정으로 타협하지 말고 **`## 4`에서 목표 구조를 아키텍처 수준으로 먼저 정의한 뒤**, `## 6`에서 동작 보존 슬라이스로 단계적 이동한다.
- **재설계 전환 (계약·데이터 흐름 변경 필요):** 잘못된 반환 타입·에러 규약·동기/비동기 모델·전제 가정(단일 건 vs 다건 등) 때문에 기존 계약을 유지한 채로는 구조가 살아나지 않는다 → 즉시 멈추고 재설계로 선언한 뒤 [investigation](./investigation.md)/[specification-artifacts](./specification-artifacts.md) 또는 [feature](./feature.md) 플레이북으로 넘긴다.

## 4. 목표 구조 정의

스멜을 어떻게 없앨지 목표 형태(모듈 경계, 타입, 호출 흐름)를 먼저 정한다.

- 모듈이 얕거나 경계가 새는 구조라면 [improve-codebase-architecture](../../mattpocock-skills/skills/engineering/improve-codebase-architecture/SKILL.md)와 [codebase-design](../../mattpocock-skills/skills/engineering/codebase-design/SKILL.md)를 읽어 Deletion Test, Deep Module, Seam, Locality 관점으로 목표 형태를 잡는다.
- 시스템 전반의 구조 재편·기술 부채 해체가 필요하면 [architecture-optimization](../../wondelai-skills/architecture-optimization/SKILL.md), [system-design](../../wondelai-skills/system-design/SKILL.md), [remove-technical-debt](../../wondelai-skills/remove-technical-debt/SKILL.md) 중 필요한 스킬만 선택적으로 참고한다.
- 도메인 상태·규칙이 조건문으로 흩어져 있다면 [domain-modeling](../../mattpocock-skills/skills/engineering/domain-modeling/SKILL.md) 또는 [type-system-patterns](../../refactoring-skills/skills/type-system-patterns/SKILL.md)를 참고한다.
- 패턴·DI 보완은 해당 영역만 선택적으로 참고한다: 아키텍처([architectural-patterns](../../refactoring-skills/skills/architectural-patterns/SKILL.md)), 생성·구조([design-patterns-creational-structural](../../refactoring-skills/skills/design-patterns-creational-structural/SKILL.md)), 행위([design-patterns-behavioral](../../refactoring-skills/skills/design-patterns-behavioral/SKILL.md)), DI([dependency-injection-module-patterns](../../refactoring-skills/skills/dependency-injection-module-patterns/SKILL.md)).
- **기존 뼈대 고집 금지:** 파일 전체의 흐름·책임 분리가 이미 망가졌다면 기존 코드를 부분 땜질하지 않는다. `## 2`에서 고정한 동작 테스트를 안전망으로 목표 구조대로 새로 작성하고, 교체 후 기존 코드를 삭제하는 계획을 세운다.

## 5. 더하기 전에 빼기

새 구조나 추상화를 넣기 전에 불필요한 무게부터 제거한다.

- 죽은 코드, 도달 불가능한 분기, 단일 호출 래퍼, 중복 검증, 고아 참조를 먼저 삭제한다.
- 구식 API·중복 구현을 정리할 때는 [deprecation-and-migration](../../addyosmani-agent-skills/skills/deprecation-and-migration/SKILL.md)의 제거·마이그레이션 원칙을 따른다.
- `## 4`에서 정한 목표 구조에 도달하는 데 **불필요한 변경**(추측성 일반화 등)은 남기지 않고 되돌린다.

## 6. 작은 동작 보존 단계로 이동

[refactoring-decision-matrix](../../refactoring-skills/skills/refactoring-decision-matrix/SKILL.md)와 [refactoring-patterns](../../wondelai-skills/refactoring-patterns/SKILL.md)를 기준으로 한 번에 한 가지 변환만 적용하고, 매 단계마다 동작 고정 테스트를 통과 상태로 유지한다. 테스트가 실패하면 디버깅으로 끌지 말고 직전 통과 상태로 되돌린 뒤 더 작은 단계로 나눈다.

- **진단된 스멜에 맞는 기법만 선택적으로 읽는다:** 메서드·중복([refactor-composing-methods](../../refactoring-skills/skills/refactor-composing-methods/SKILL.md)), 책임 이동([refactor-moving-features](../../refactoring-skills/skills/refactor-moving-features/SKILL.md)), 데이터 구조([refactor-organizing-data](../../refactoring-skills/skills/refactor-organizing-data/SKILL.md)), 조건문([refactor-simplifying-conditionals](../../refactoring-skills/skills/refactor-simplifying-conditionals/SKILL.md)), 시그니처([refactor-simplifying-method-calls](../../refactoring-skills/skills/refactor-simplifying-method-calls/SKILL.md)), 일반화([refactor-generalization](../../refactoring-skills/skills/refactor-generalization/SKILL.md)), 함수형([refactor-functional-patterns](../../refactoring-skills/skills/refactor-functional-patterns/SKILL.md)).
- **가독성·점진적 실행:** [code-simplification](../../addyosmani-agent-skills/skills/code-simplification/SKILL.md) 기준으로 중첩·표현을 평탄화하고 고수준→저수준 하향식(Stepdown) 서술 순서로 맞추며, 시선 점프만 늘리는 과도한 쪼개기를 피한다. 작업은 [incremental-implementation](../../addyosmani-agent-skills/skills/incremental-implementation/SKILL.md)의 얇은 슬라이스 리듬으로 진행한다.
- **API/시그니처 변경 시:** 모든 호출자를 같은 웨이브에서 마이그레이션하고 이전 경로를 즉시 삭제한다. 최종 상태에 호환용 임시 래퍼나 구·신 병렬 경로를 남기지 않는다(전면 교체할 파일은 테스트가 통과하는 한 단위로 통째로 교체해 기존 구조를 정리). 이름 변경 후에는 문자열·문서·역참조까지 직접 검색해 확인한다.
- **브랜치 분리 및 워크트리 격리:** [SKILL.md](../SKILL.md) `Shared Rules`의 Git·Worktree 규율에 따라 수정 전 `refactor/<slug>` 브랜치부터 분리한다. (여러 파일 그룹을 병렬로 나눌 때만 [refactor](../../refactoring-skills/skills/refactor/SKILL.md)의 파일 격리 매트릭스를 함께 적용한다.)

## 7. 실제 아티팩트에서 동작 불변 증명

"컴파일된다" 또는 "문제없어 보인다"는 증거가 아니다. [SKILL.md](../SKILL.md) `Non-negotiables`의 완료 검증 게이트를 따라 실제 동작 불변을 증명한다.

- 큰 구조 재편이라면 [property-based-testing](../../trailofbits-skills/plugins/property-based-testing/skills/property-based-testing/SKILL.md)(Oracle `new(x) == reference(x)` / Invariant 검증)이나 기록된 베이스라인 재생, 실제 실행 경로의 스모크 테스트로 동치성을 확인한다.

## 8. 유지 가치 및 품질 확인

- [review-solid-clean-code](../../refactoring-skills/skills/review-solid-clean-code/SKILL.md)와 [clean-code](../../wondelai-skills/clean-code/SKILL.md)를 기준으로 SOLID·단순성·읽는 사람의 인지 부하를 점검한다.
- 보안·회귀 영향 범위가 큰 변경이라면 [differential-review](../../trailofbits-skills/plugins/differential-review/skills/differential-review/SKILL.md)로 diff 위험도를 추가 점검한다.
- 핵심 지표는 **코드를 읽는 사람의 인지 부하가 실제로 줄었는가**다. `## 3`에서 진단한 핵심 스멜·파편화가 겉모습 정리만 거친 채 남아 있지 않은지 확인하고, 인지 부하를 줄이지 못했거나 불필요한 간접 계층만 늘렸다면 되돌린다.

## 9. 커밋·리베이스 및 브랜치 마무리

- 커밋은 빼기 → 구조 재편 → 후속 정리 순의 원자적 커밋으로 나누어 각 단계가 테스트 통과 상태를 유지하게 한다.
- 각 단계 커밋의 보완(`fixup!`) 정리와 리베이스·PR/`--ff-only`·worktree 마무리는 [SKILL.md](../SKILL.md) `Shared Rules`의 Git·Worktree 마무리 규율을 따른다.

---

**Reply:**
- 변경된 구조와 이전 구조의 차이 (구조 재편 시 필요하면 [SKILL.md](../SKILL.md) `Principles`의 Mermaid 원칙으로 Before/After 비교 포함)
- 동작 고정 테스트(기존/추가)와 동치성·불변 검증 실행 결과
- 코드를 읽는 사람의 인지 부하 변화
- 실제로 읽고 적용한 서브모듈 스킬 목록과 그로 인해 달라진 선택
- 반영된 내용과 되돌린 내용 (신규 동작 추가 없음)
