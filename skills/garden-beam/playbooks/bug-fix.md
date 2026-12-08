# Bug Fix

**과학적으로 접근하라. 반영하는 모든 줄은 런타임 근거로 추적되어야 한다.** "혹시 도움이 될까" 식의 방어 코드는 가설이지 수정이 아니므로 반영하지 않는다. 가설이 반증되면 그 가설로 만든 변경도 함께 되돌리고, 근거가 정당화하는 가장 작은 수정만 남긴다.

## 1. 일치하는 표면에서 직접 재현 (사용자 떠넘기기 금지)

- 다른 디버깅 절차에서 사용자에게 재현을 요청하라고 하더라도, 먼저 **문제가 발생한 동일한 표면에서 직접 재현**한다. 하드웨어·실차·폐쇄망·권한 부족 등 도달할 수 없는 구체적 환경 사유가 확인되기 전에는 사용자에게 재현을 미루지 않는다.
- 에러 자료(DLT `.dlt`, 패킷 `.pcap`/`.pcapng`, 이슈·로그 파일 등)가 주어지면 [analysis-dlt](../../analysis-dlt/SKILL.md)·[analysis-pcap](../../analysis-pcap/SKILL.md)이나 `skills/`의 해당 스킬·도구로 먼저 분석해 실패 근거를 확보한다.
- 바로 재현되지 않으면 트리거 합성·조건 축소·반복 횟수 지정·계측 추가로 재현을 시도하되, 정해진 시도 내에서도 끝내 발화하지 않으면 시도한 조건과 환경 제약을 기록해 보고한다.
- 까다로운 버그·회귀는 [diagnosing-bugs](../../mattpocock-skills/skills/engineering/diagnosing-bugs/SKILL.md)를 따라 가장 빠르고 결정적인 실패 신호를 만들고, 실패 출력·응답·스크린샷을 `evidence/`에 저장한다(비밀값·인증 헤더는 `<REDACTED>`로 마스킹).

## 2. 이분 탐색으로 단일 근본 원인 확정 (수정 금지)

런타임 근거로 단일 원인 메커니즘을 확정하기 전에는 수정 코드를 쓰지 않는다.

- 영향 하위 시스템 추적과 `git log`/`git bisect` 회귀 이력을 바탕으로 후보 가설을 세우고, [systematic-debugging](../../superpowers/skills/systematic-debugging/SKILL.md)·[debugging-and-error-recovery](../../addyosmani-agent-skills/skills/debugging-and-error-recovery/SKILL.md)를 따라 **매 단계 남은 문제 공간을 가장 크게 절반으로 자르는 검증**으로 가설을 소거한다.
- 프로그램 상태가 불명확하면 추측하지 말고 임시 계측이나 로그를 추가해 실행 중 상태를 직접 읽는다. 원인을 확정한 뒤 수정 단계에서는 임시 계측 코드를 반드시 제거한다(영구 로그가 필요할 때만 [logging](../../logging/SKILL.md) 원칙을 따른다).
- 최근 변경 회귀가 의심되면 [differential-review](../../trailofbits-skills/plugins/differential-review/skills/differential-review/SKILL.md)로 변경분 위험 지점을 확인한다.

## 3. 브랜치 격리 및 최소 수정 계획

- 현재 브랜치가 `main`(또는 기본·공유 브랜치)이라면 수정 전에 `fix/<slug>` 브랜치부터 분리한다([using-git-worktrees](../../superpowers/skills/using-git-worktrees/SKILL.md), [git-workflow-and-versioning](../../addyosmani-agent-skills/skills/git-workflow-and-versioning/SKILL.md)).
- 수정이 함수·모듈 경계를 넘으면 [codebase-design](../../mattpocock-skills/skills/engineering/codebase-design/SKILL.md)으로 경계 영향도를 먼저 잡고, 근거가 요구하는 **가장 작은 수정**만 계획한다.

## 4. 실패 재현 우선 및 근본 원인 제거

- 로컬 테스트 비용이 낮고 명확하면 [test-driven-development](../../superpowers/skills/test-driven-development/SKILL.md) 또는 [tdd](../../mattpocock-skills/skills/engineering/tdd/SKILL.md)를 따라 **실패하는 재현 테스트를 먼저 작성해 실패를 확인**한 뒤 수정한다(통합 의존성이 커서 단위 테스트 작성이 과도하게 무겁거나 불명확하면 1단계의 실제 표면 재현을 기준으로 진행한다).
- 에러 삼키기나 무근거 null 체크로 증상을 덮지 말고, 증상이 드러난 지점이 아니라 2단계에서 확정한 **원인 시작 지점**을 제거한다.

## 5. 동일 표면 검증 (단위 테스트만으로 갈음 금지)

- [verification-before-completion](../../superpowers/skills/verification-before-completion/SKILL.md) 게이트를 따른다.
- 1단계에서 실패했던 **동일한 재현 표면**에서 수정 후 통과를 직접 확인하고 통과 `evidence/`를 저장한다. "판정 불가(inconclusive)"나 다른 표면 통과는 합격이 아니며, 반드시 명시한다. 단위 테스트는 분기 동작을 보여줄 뿐 실제 버그 부재를 증명하지 않는다.
- 관련 기존 테스트 스위트도 최신 상태에서 실행해 회귀가 없음을 확인한다.

## 6. 커밋 순서 분리 및 브랜치 마무리

- [git-workflow-and-versioning](../../addyosmani-agent-skills/skills/git-workflow-and-versioning/SKILL.md)과 [finishing-a-development-branch](../../superpowers/skills/finishing-a-development-branch/SKILL.md)를 따른다.
- 재현 테스트(또는 재현 스크립트)를 작성한 경우 Git 이력에서 **실패 재현 커밋이 수정 커밋보다 먼저** 오도록 분리해 각 단계의 검증 가능성을 남긴다.
- 대상 브랜치(`<base>`) 위로 리베이스한 뒤, `<base>`가 `main`(또는 공유 브랜치)이면 PR/승인을 거치고 일반 작업 브랜치면 `--ff-only`로 반영 후 worktree를 정리한다.

---

**Reply:**
- 무엇이 깨졌는지와 확정된 근본 원인
- 적용한 최소 수정 내용과 범위
- 검증 표면, 기존 테스트 회귀 확인 및 실패 → 통과 재현 출력 근거(`evidence/` 경로 포함)
- 실제로 읽고 적용한 서브모듈 스킬 목록과 그로 인해 달라진 선택
