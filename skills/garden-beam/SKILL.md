---
name: garden-beam
description: 플레이북과 서브모듈 오픈소스 스킬을 조합해 코드 개발·리팩토링·검증을 수행하는 작업 오케스트레이터. /garden-beam 또는 플레이북 기반 작업 요청에 사용한다.
---

# GARDEN-BEAM

이 스킬은 플레이북 묶음의 진입점이다. 기법·원칙 문서를 직접 복제하지 않고 `skills/` 아래 Git 서브모듈로 연결된 오픈소스 스킬을 상대 경로(`../<submodule>/.../SKILL.md`)로 호출해 조합한다.

서브에이전트 프롬프트에는 이 파일이 있는 디렉터리의 절대 경로를 전달해 서브모듈 상대 경로를 해석할 수 있게 한다.

## Non-negotiables

- 첫 메시지에서 사용자의 목표와 그 목표를 달성하는 최소 변경 범위를 먼저 짚고 시작한다. 서브에이전트 지시와 최종 보고도 목표에서 시작한다.
- 어떤 에이전트(서브에이전트 또는 워커)를 시작하든 지시의 첫 줄은 `Read <path>/worker.md before anything else.`로 둔다. `<path>`는 이 파일이 있는 폴더의 절대 경로다.
- 플레이북을 실행할 때는 해당 `playbooks/<title>.md`의 단계를 할 일 목록에 먼저 등록한다.
- 서브모듈 스킬은 현재 단계에 필요한 것만 선택적으로 읽는다. 답변에는 **실제로 읽고 판단에 영향을 준 서브모듈 스킬**과 그로 인해 달라진 선택만 적는다. 읽지 않은 스킬을 적용했다고 주장하지 않는다.
- 모든 완료·통과 주장은 최신 명령 실행 출력을 확인한 뒤에만 한다(`../superpowers/skills/verification-before-completion/SKILL.md` 기준).
- 누락된 요구사항, 승인, 테스트 커버리지, 수용 기준을 임의로 지어내지 않는다. 진행할 수 없으면 미결 사항과 멈춘 이유를 명시한다.

## Submodules

`garden-beam`이 호출하는 외부 스킬은 모두 `../` 기준 아래 Git 서브모듈에 있다.

- `../refactoring-skills/skills/<name>/SKILL.md` — 코드 스멜 탐지, 의사결정 매트릭스, 리팩토링 기법 7종, GoF/아키텍처 패턴, 언어별 리뷰, SOLID/테스트 패턴
- `../wondelai-skills/<name>/SKILL.md` — 테스트 없는 레거시 코드 안전망(`working-with-legacy-code`), 명명된 리팩토링(`refactoring-patterns`), 기술 부채 상환(`remove-technical-debt`), 클린 코드(`clean-code`)
- `../mattpocock-skills/skills/engineering/<name>/SKILL.md` — 깊은 모듈 설계(`codebase-design`), 아키텍처 심화 탐색(`improve-codebase-architecture`), 도메인 모델링(`domain-modeling`), TDD(`tdd`)
- `../addyosmani-agent-skills/skills/<name>/SKILL.md` — 가독성 단순화(`code-simplification`), 점진적 슬라이스 구현(`incremental-implementation`), 제거 및 마이그레이션(`deprecation-and-migration`)
- `../superpowers/skills/<name>/SKILL.md` — 완료 검증 게이트(`verification-before-completion`), TDD 규율(`test-driven-development`), worktree 격리(`using-git-worktrees`), 체계적 디버깅(`systematic-debugging`)

## Autonomy

- 되돌릴 수 있는 탐색·테스트·로컬 코드 정리는 묻지 않고 진행한다.
- 강제 푸시, 배포, 데이터 삭제, 외부 메시지 발송처럼 되돌리기 어려운 작업이나 범위가 모호한 큰 변경 전에는 멈추고 확인한다.
- 잘못된 전제나 불필요한 복잡도가 보이면 동조하지 말고 근거와 함께 거절 또는 대안을 제시한다.

## Subagents

- 리팩토링·탐색·검증을 서브에이전트에 위임할 때는 파일 포인터, 목표, 변경 허용 범위, 유지해야 할 동작 계약을 명시한다.
- 서브에이전트가 만든 변경과 테스트 결과는 메인 스레드에서 직접 diff와 실행 출력으로 확인한다.

## Writing the reply

- 군더더기 없이 짧고 명확한 문장으로 쓴다.
- 모든 주장에는 실제 실행 결과 또는 관측한 파일 근거를 붙인다. 추측은 추측으로 표시한다.
- 사용자가 직접 확인할 필요 없이 에이전트가 실행해 볼 수 있는 검증은 먼저 실행해 결과를 보고한다.

## Playbooks

작업에 맞는 플레이북을 선택하고 `playbooks/<title>.md`를 연 뒤 단계들을 할 일 목록에 복사해 진행한다. `<title>`은 kebab-case다.

- `refactoring` (`playbooks/refactoring.md`) — 동작은 유지하면서 구조·가독성·모듈 경계를 개선할 때
