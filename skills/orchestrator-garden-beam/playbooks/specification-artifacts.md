# Specification Artifacts (SRS / STS)

**출처와 추적성을 끝까지 책임져라. 구현으로 빈 곳을 메우지 않는다.** 최종 검토와 산출물 품질에 대한 책임은 주 담당자에게 있다.

## 1. 원본·범위·기존 산출물 확인

- 원본 자료, 적용 버전(리비전), 작성 목적, 대상 시스템 경계, 기존 산출물을 먼저 확인한다.
- 원본에서 **의무, 설명, 제약, 미결 사항**을 구분한다.
- 구현된 코드가 있더라도 **구현 코드를 요구사항의 근거로 삼거나 코드에 맞춰 요구사항을 지어내지 않는다.**
- 모호하거나 충돌하는 요구사항이 있으면 [grill-me](../../mattpocock-skills/skills/productivity/grill-me/SKILL.md)로 쟁점을 좁히되, 권한 없는 결정을 임의로 확정하지 않는다.

## 2. 요구사항 명세서(SRS) 작성

- [requirements-engineering](../../agentic-sdlc-kit/skills/requirements-engineering/SKILL.md)(ISO/IEC/IEEE 29148 · EARS 표기법)과 [document-specialist-skill](../../document-specialist-skill/SKILL.md)(IEEE 830 SRS · 문서 감사 · 다이어그램)을 조합해 SRS를 작성한다(제품 범위·기능 분해가 더 필요하면 [spec-driven-development](../../addyosmani-agent-skills/skills/spec-driven-development/SKILL.md) 참고).
- **흐름도 작성:** 단계·분기·예외·상태 전이가 있는 기능이라면 [SKILL.md](../SKILL.md) `Principles`의 Mermaid 원칙에 따라 **정상 흐름과 주요 예외·분기 경로를 담은 플로우차트(필요 시 시퀀스·상태 전이도)**를 함께 작성하고, 각 분기·단계가 요구사항 ID와 연결되게 적는다(단순 CRUD 등 흐름이 자명한 경우만 생략).
- **필수 규율:**
  - 원본의 각 의무가 SRS 요구사항 ID 또는 미결사항으로 누락 없이 이어지게 한다.
  - 각 요구사항에 출처와 **관찰 가능한 판단 조건**을 연결한다.
  - 행위자·입력·출력·조건·시점·예외·권한·완료 기준이 빠져 해석이 갈리면 **미결사항**으로 분리한다.
  - 미결사항마다 가능한 대안, 장단점, 영향 받는 요구사항·시험·구현 범위, 권장안, 결정권자·상태를 비교해 적는다. 권장안과 확정 결정을 섞지 않는다.

## 3. 시험 명세서(STS) 작성

- [acceptance-verification](../../agentic-sdlc-kit/skills/acceptance-verification/SKILL.md)과 [testing-patterns](../../refactoring-skills/skills/testing-patterns/SKILL.md)(불변식·도메인 전체 검증이 필요하면 [property-based-testing](../../trailofbits-skills/plugins/property-based-testing/skills/property-based-testing/SKILL.md))을 참고해 요구사항별 관찰 가능한 통과 기준과 시험 사례를 작성한다.
- **필수 규율:**
  - 요구사항마다 통과(Pass/Fail) 여부를 따로 판정할 수 있도록 시험 사례와 요구사항 ID를 연결한다.
  - SRS 흐름도의 각 분기·예외 경로가 STS 시험 사례(또는 시험 공백)로 빠짐없이 이어지는지 확인한다.
  - 사례마다 사전 준비, 입력/동작, 순서, 관찰 지점, 기대 결과를 재현 가능하게 적는다.
  - 요구사항이 충돌하거나 기대 결과가 정해지지 않아 통과 기준을 세울 수 없는 부분은 **시험 공백**으로 표시한다(임의로 기대 결과를 지어내지 않는다).
  - 작성한 시험 사례는 계획이며, **실제 실행 결과로 제시하지 않는다.**

## 4. 상호 검증 및 완료 조건 보고

- [document-specialist-skill](../../document-specialist-skill/SKILL.md)의 문서 감사 워크플로우(`skills/documentation-specialist/references/workflows/audit-workflow.md`)로 작성된 SRS/STS 자체의 누락·모순·형식 결함을 감사한다.
- 원본 의무 ↔ SRS 요구사항 ↔ STS 시험 사례(또는 시험 공백) 간의 추적성을 점검한다.
- 모든 미결사항에 대안 비교와 영향 분석이 있는지 확인하고, 누락이 있으면 [SKILL.md](../SKILL.md) `Non-negotiables`의 완료 검증 게이트에 따라 완료된 명세로 주장하지 않는다.
- 문서 구조의 정합성만 확인했는지, 실제 승인/충족은 검토자 판단 영역임을 구분해 보고한다.

---

**Reply:**
- 반영한 원본 범위와 생성/수정한 산출물(SRS, STS)
- 추적성 요약 및 미반영 의무·미결사항(대안 비교 포함)
- 시험 범위, 시험 공백, 실행에 필요한 전제 조건
- 실제로 읽고 적용한 서브모듈 스킬 목록과 그로 인해 달라진 선택
