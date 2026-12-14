# Investigation

**조사만 한다. 코드는 수정하지 않는다.** 사실 확인, 원인 규명, 구조·영향 범위 파악, 선택지 비교가 목적이며, 실제 수정이 필요하면 조사를 마친 뒤 `bug-fix`, `feature`, `refactoring` 중 하나로 넘긴다.

## 1. 조사 범위와 질문 확정

- 사용자가 답을 얻고자 하는 구체적 질문(원인, 동작 흐름, 변경 영향 범위, 위험도)과 대상 모듈·심볼을 먼저 좁힌다.
- 변경 이력이 관련 있으면 `git log` / `git blame`으로 최근 맥락을 먼저 확인한다.

## 2. 읽기 전용 탐색 및 근거 수집

대상 성격에 맞는 서브모듈 스킬만 선택해 읽는다.

- **코드 로직·동작 원리 이해:** [explain-code](../../explain-code/SKILL.md)로 진입점→호출 체인, 예외 경로, 연관 테스트·호출자, 부수효과를 파악한다.
- **낯선 코드·아키텍처·가정 파악:** [audit-context-building](../../trailofbits-skills/plugins/audit-context-building/skills/audit-context-building/SKILL.md)으로 함수·모듈별 가정, 보장, 외부 의존성을 매핑한다.
- **장애·회귀·성능 원인 추적:** [diagnosing-bugs](../../mattpocock-skills/skills/engineering/diagnosing-bugs/SKILL.md)를 따라 재현 신호와 런타임 근거로 가설을 좁힌다(비밀값·인증 정보는 `<REDACTED>`로 마스킹한다).
- **구조적 병목·기술 부채 조사:** [improve-codebase-architecture](../../mattpocock-skills/skills/engineering/improve-codebase-architecture/SKILL.md)와 [detect-code-smells](../../refactoring-skills/skills/detect-code-smells/SKILL.md)로 얕은 모듈·스멜·결합도를 식별한다.

## 3. 사실·추론 구분, 중단 기준 및 다음 단계 인계

- **관측된 사실(파일 경로, 라인, 실행 출력)**과 **추론·가설**을 분명히 구분해 적는다. 확인하지 않은 동작을 사실처럼 적지 않는다.
- **테스트·실행 기반 추론:** 단일 파일만 보고 가능성을 추론하지 않는다. 가설은 [hypothesis-verification](../../hypothesis-verification/SKILL.md)에 따라 추적 파일 무변경 격리 실행과 상·하류 역추적으로 실증된 경로에만 세우고, 확인 불가한 외부 경계만 `미확인`으로 분리한다.
- **탐색 중단 기준:** 질문에 답할 근거(파일·심볼·실행 출력)가 확보되었거나, 남은 미확인 사항이 실제 실행 환경·권한 부족 때문이면 관련 없는 파일까지 넓히지 말고 그 지점에서 멈춰 미확인 범위로 보고한다.
- 여러 모듈을 거치는 호출·데이터 흐름이 복잡하면 [SKILL.md](../SKILL.md) `Principles`의 Mermaid 원칙에 따라 흐름을 함께 도식화한다.
- **다음 플레이북 인계 항목:** 수정(`bug-fix`, `feature`, `refactoring`)으로 넘길 때는 중복 탐색을 막기 위해 **영향 파일·심볼 목록, 연관 테스트 목록, 확인된 재현·검증 명령**을 반드시 함께 남긴다.

---

**Reply:**
- 조사 질문에 대한 결론 요약
- 확인된 사실과 근거 (파일·라인·실행 출력)
- 남아 있는 미확인 사항 또는 가설
- 권장 다음 단계 (`bug-fix` / `refactoring` / `feature` 등) 및 인계 항목(영향 파일·연관 테스트·재현 명령)
- 실제로 읽고 적용한 서브모듈 스킬 목록과 그로 인해 달라진 선택
