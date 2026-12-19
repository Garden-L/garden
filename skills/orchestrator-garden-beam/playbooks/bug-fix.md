# Bug Fix

**과학적으로 접근하라. 반영하는 모든 줄은 런타임 근거로 추적되어야 한다.** "혹시 도움이 될까" 식의 방어 코드는 가설이지 수정이 아니므로 반영하지 않는다. 가설이 반증되면 그 가설로 만든 변경도 함께 되돌리고, 근거가 정당화하는 가장 작은 수정만 남긴다.

## 1. 일치하는 표면에서 직접 재현 (사용자 떠넘기기 금지)

- 결함 모듈과 연결된 **기존 테스트 스위트·테스트 실행 명령**을 먼저 찾아 실행한다. 비표준 빌드·테스트 구조 때문에 실행 방법부터 불분명하면 [workflow-extract-automation](../../workflow-extract-automation/SKILL.md)으로 CI·빌드 설정을 먼저 파악해 기본 실행·빌드 스크립트를 확보한 뒤 재현에 들어간다.
- 다른 디버깅 절차에서 사용자에게 재현을 요청하더라도, 먼저 **문제가 발생한 동일한 표면에서 직접 재현**한다. 하드웨어·외부 실환경·폐쇄망·권한 부족 등 도달할 수 없는 구체적 환경 사유가 확인되기 전에는 사용자에게 재현을 미루지 않는다.
- 에러 자료(DLT `.dlt`, 패킷 `.pcap`/`.pcapng`, 이슈·로그 파일 등)가 주어지면 [tool-analysis-dlt](../../tool-analysis-dlt/SKILL.md)·[tool-analysis-pcap](../../tool-analysis-pcap/SKILL.md)이나 `skills/`의 해당 스킬·도구로 먼저 분석해 실패 근거를 확보한다.
- 바로 재현되지 않으면 트리거 합성·조건 축소·반복 횟수 지정·계측 추가로 재현을 시도하되, 정해진 시도 내에서도 끝내 발화하지 않으면 시도한 조건과 환경 제약을 기록해 보고한다.
- 까다로운 버그·회귀는 [diagnosing-bugs](../../mattpocock-skills/skills/engineering/diagnosing-bugs/SKILL.md)를 따라 가장 빠르고 결정적인 실패 신호를 만든다.

## 2. 이분 탐색으로 단일 근본 원인 확정 (수정 금지)

런타임 근거로 단일 원인 메커니즘을 확정하기 전에는 수정 코드를 쓰지 않는다.

- 영향 하위 시스템 추적과 `git log`/`git bisect` 회귀 이력을 바탕으로 후보 가설을 세우고, [systematic-debugging](../../superpowers/skills/systematic-debugging/SKILL.md)·[debugging-and-error-recovery](../../addyosmani-agent-skills/skills/debugging-and-error-recovery/SKILL.md)를 따라 **매 단계 남은 문제 공간을 가장 크게 절반으로 자르는 검증**으로 가설을 소거한다. (여러 단계·분기·비동기 경로를 타는 버그면 [SKILL.md](../SKILL.md) `Principles`의 Mermaid 원칙으로 장애 발생 흐름을 도식화해 원인 지점을 특정한다.)
- **테스트 기반 가설 검증:** 단일 파일만 보고 가능성을 추론하지 않는다. 의심 경로와 상류 가드는 [verification-hypothesis](../../verification-hypothesis/SKILL.md) 절차에 따라 실제 진입점 테스트·계측 실행과 상·하류 역추적으로 실증·반증한 뒤에만 후보로 남긴다.
- 프로그램 상태가 불명확하면 추측하지 말고 임시 계측이나 로그를 추가해 실행 중 상태를 직접 읽는다. 원인을 확정한 뒤 수정 단계에서는 임시 계측 코드를 반드시 제거한다.
- 최근 변경 회귀가 의심되면 [differential-review](../../trailofbits-skills/plugins/differential-review/skills/differential-review/SKILL.md)로 변경분 위험 지점을 확인한다.

## 3. 브랜치 격리 및 최소 수정 계획

- [SKILL.md](../SKILL.md) `Shared Rules`의 Git·Worktree 규율에 따라 수정 전 `fix/<slug>` 브랜치부터 분리한다.
- 수정이 함수·모듈 경계를 넘으면 [codebase-design](../../mattpocock-skills/skills/engineering/codebase-design/SKILL.md)으로 경계 영향도를 먼저 잡고, 근거가 요구하는 **가장 작은 수정**만 계획한다.

## 4. 실패 재현 테스트 우선 및 근본 원인 제거

- 프로덕션 코드를 고치기 전에 [SKILL.md](../SKILL.md) `Shared Rules`의 TDD 선택 기준([test-driven-development](../../superpowers/skills/test-driven-development/SKILL.md))에 따라 **실패하는 재현 테스트를 먼저 작성해 실패(Red)를 확인한다**.
- 재현 테스트는 실제 결함 경로와 경계 입력을 그대로 통과해야 하며, 버그가 발생하는 핵심 로직을 mock·stub으로 가려 항상 통과하거나 구현만 복제하는 테스트는 작성하지 않는다.
- 하드웨어·외부 실환경·폐쇄망 등 구체적 제약으로 자동 테스트 작성이 불가능할 때만 그 사유를 기록하고 1단계의 실제 표면 재현을 Red 기준으로 삼는다.
- 에러 삼키기나 무근거 null 체크로 증상을 덮지 말고, 증상이 드러난 지점이 아니라 2단계에서 확정한 **원인 시작 지점**을 제거한다.

## 5. 동일 표면 및 테스트 전이 검증 (단위 테스트만으로 갈음 금지)

- [SKILL.md](../SKILL.md) `Non-negotiables`의 완료 전 실행 검증과 artifact-work-records 규율을 따라 아래 세 가지를 모두 확인한다.
  - 4단계에서 실패(Red)했던 **동일한 재현 테스트가 수정 후 통과(Green)**함 (모의 데이터·과도한 mock만 통과하는 결과는 합격으로 취급하지 않음)
  - 1단계에서 실패했던 **동일한 재현 표면**에서 수정 후 통과함 ("판정 불가"나 다른 표면 통과는 합격이 아니며, 반드시 명시)
  - 최종 수정 상태에서 **관련 기존 테스트 스위트 전체**를 실행해 회귀가 없음

## 6. 회귀 테스트 커밋 분리 및 브랜치 마무리

- 원칙적으로 영구 회귀 테스트(또는 공용으로 승격한 재현 스크립트)를 함께 남기며, 자동화 불가 사유가 있는 경우에만 예외로 보고한다. 커밋할 때는 Git 이력에서 **실패 재현 테스트 커밋이 수정 커밋보다 먼저** 오도록 분리해 검증 가능성을 남긴다.
- 테스트 선행 순서를 유지한 채 각 커밋의 보완(`fixup!`) 정리와 리베이스·PR/`--ff-only`·worktree 마무리는 [SKILL.md](../SKILL.md) `Shared Rules`의 Git·Worktree 마무리 규율을 따른다.

---

**Reply:**
- **결함 및 근본 원인:** 무엇이 깨졌는지와 확정된 원인 지점 (분기·호출 경로가 복잡하면 [SKILL.md](../SKILL.md) `Principles`의 Mermaid 원칙으로 **이전 장애 흐름 대비 수정 후 흐름 변화(Before/After)** 포함)
- **수정 및 커밋 구성:** 적용한 최소 수정 파일·범위, 추가한 회귀 테스트(`test:` 선행 커밋 → `fix:` 커밋; 자동화 불가 시 구체적 사유 명시)
- **검증 결과:** 재현 테스트의 `Red → Green` 전이, 동일 표면 재검증, 관련 기존 테스트 스위트 전체 회귀 실행 결과
- 실제로 읽고 적용한 서브모듈 스킬 목록과 그로 인해 달라진 선택
