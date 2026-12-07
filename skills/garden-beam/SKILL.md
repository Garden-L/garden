---
name: garden-beam
description: 플레이북과 서브모듈 오픈소스 스킬을 조합해 사양·조사·기능개발·버그수정·리팩토링을 수행하는 에이전트 공용 오케스트레이터. Codex($garden-beam), Claude Code(/garden-beam), Antigravity, Gemini CLI, Cursor 등 어떤 코딩 에이전트에서도 사용할 수 있다.
---

# GARDEN-BEAM

이 스킬은 플레이북 묶음의 진입점이다. 기법·원칙 문서를 직접 복제하지 않고 `skills/` 아래 Git 서브모듈로 연결된 오픈소스 스킬을 상대 경로(`../<submodule>/.../SKILL.md`)로 호출해 조합한다.

서브에이전트 프롬프트에는 이 파일이 있는 디렉터리의 절대 경로를 전달해 서브모듈 상대 경로를 해석할 수 있게 한다.

## Non-negotiables

- 첫 메시지에서 사용자의 목표와 그 목표를 달성하는 최소 변경 범위를 먼저 짚고 시작한다. 서브에이전트 지시와 최종 보고도 목표에서 시작한다.
- 서브에이전트를 지원하는 환경에서 하위 에이전트를 시작할 때는 지시의 첫 줄에 `Read <path>/worker.md before anything else.`를 둔다(`worker.md`가 있는 `garden-beam` 폴더의 절대 경로). 단일 에이전트 환경이면 메인 스레드에서 단계별로 직접 수행한다.
- 플레이북을 실행할 때는 해당 `playbooks/<title>.md`의 단계를 할 일 목록에 먼저 등록한다.
- 서브모듈 스킬은 현재 단계에 필요한 것만 선택적으로 읽는다. 답변에는 **실제로 읽고 판단에 영향을 준 서브모듈 스킬**과 그로 인해 달라진 선택만 적는다. 읽지 않은 스킬을 적용했다고 주장하지 않는다.
- 모든 완료·통과 주장은 최신 명령 실행 출력을 확인한 뒤에만 한다(`../superpowers/skills/verification-before-completion/SKILL.md` 기준).
- 실행 기록과 증거는 **작업 대상 프로젝트 루트**의 `docs/garden-beam/runs/<YYYY-MM-DD>-<task-slug>/`(또는 프로젝트 지정 경로)에 남긴다. Git 프로젝트라면 실행 전 `git rev-parse --git-path info/exclude`로 찾은 로컬 제외 파일에 해당 경로를 추가하고 `git check-ignore -v`로 확인한다(이미 추적 중인 파일은 별도 해제 필요). 읽기 전용 `investigation`은 실행 로그를 남길 때만 `runs/`를 생성한다.
- 테스트·빌드를 실행할 때마다 `evidence/<nn>-<slug>.txt`에 **실행 명령어, 작업 디렉터리, 종료 코드, 표준 출력·표준 오류 전체**를 저장하고, 명령어와 결과가 한 화면에 보이는 캡처(`evidence/<nn>-<slug>.png`)도 함께 남긴다(CLI·헤드리스 등 화면 캡처가 불가능한 환경이면 텍스트 증거만 저장하고 `summary.md`에 사유를 적는다). 실패와 재실행은 각각 별도 파일로 보존하고, 단계별 요약과 증거 경로는 `summary.md`에 연결한다. 모든 로그·캡처의 비밀값은 `<REDACTED>`로 마스킹한다.
- 커밋을 만들 때는 대상 프로젝트의 `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.commitlintrc*`에 적힌 커밋 컨벤션을 먼저 따르고, 없으면 최근 `git log -n 10 --oneline` 스타일에 맞춘다.
- 누락된 요구사항, 승인, 테스트 커버리지, 수용 기준을 임의로 지어내지 않는다. 진행할 수 없으면 미결 사항과 멈춘 이유를 명시한다.
- **Build the Lever:** 작업 대상 프로젝트에서 반복되거나 다른 작업에서도 재사용할 검증·빌드·마이그레이션·자동화 작업은 매번 수작업 명령으로 때우지 말고, 태스크별 `runs/`가 아니라 프로젝트 공용 경로(`scripts/` 또는 `docs/garden-beam/scripts/`)에 한 번만 저장해 재사용한다.
- **Encode Lessons in Structure:** 작업 대상 프로젝트에서 같은 지시나 실수를 두 번 이상 반복하게 되면 문서에 텍스트를 늘리지 말고, 그 프로젝트의 린트 규칙·타입 제약·CI 체크·스크립트로 고정한다.

## Submodules

`garden-beam`이 호출하는 외부 스킬은 모두 `../` 기준 아래 Git 서브모듈에 있다.

- `../refactoring-skills/skills/<name>/SKILL.md` — 코드 스멜 탐지, 의사결정 매트릭스, 리팩토링 기법 7종, GoF/아키텍처 패턴, 언어별 리뷰, SOLID/테스트 패턴
- `../wondelai-skills/<name>/SKILL.md` — 테스트 없는 레거시 코드 안전망(`working-with-legacy-code`), 명명된 리팩토링(`refactoring-patterns`), 기술 부채 상환(`remove-technical-debt`), 클린 코드(`clean-code`)
- `../mattpocock-skills/skills/<category>/<name>/SKILL.md` — 깊은 모듈 설계(`engineering/codebase-design`), 아키텍처 심화 탐색(`engineering/improve-codebase-architecture`), 도메인 모델링(`engineering/domain-modeling`), TDD(`engineering/tdd`), 요구사항·설계 쟁점 점검(`productivity/grill-me`)
- `../addyosmani-agent-skills/skills/<name>/SKILL.md` — 가독성 단순화(`code-simplification`), 점진적 슬라이스 구현(`incremental-implementation`), 제거 및 마이그레이션(`deprecation-and-migration`)
- `../superpowers/skills/<name>/SKILL.md` — 완료 검증 게이트(`verification-before-completion`), TDD 규율(`test-driven-development`), worktree 격리(`using-git-worktrees`), 체계적 디버깅(`systematic-debugging`)
- `../trailofbits-skills/plugins/<plugin>/skills/<name>/SKILL.md` — 속성 기반 테스트(`property-based-testing`), 변경분 보안·회귀 분석(`differential-review`), 낯선 코드 컨텍스트 파악(`audit-context-building`)
- `../document-specialist-skill/SKILL.md` — IEEE 830 SRS, PRD, SDD(arc42), OpenAPI, 문서 감사 및 역공학
- `../agentic-sdlc-kit/skills/<name>/SKILL.md` — ISO/IEC/IEEE 29148 · EARS 요구사항 엔지니어링(`requirements-engineering`), 인수 검증(`acceptance-verification`), 상세 설계(`detailed-design`)

## Autonomy

- 되돌릴 수 있는 탐색·테스트·로컬 코드 정리는 묻지 않고 진행한다.
- 강제 푸시, 배포, 데이터 삭제, 외부 메시지 발송처럼 되돌리기 어려운 작업이나 범위가 모호한 큰 변경 전에는 멈추고 확인한다.
- 잘못된 전제나 불필요한 복잡도가 보이면 동조하지 말고 근거와 함께 거절 또는 대안을 제시한다.

## Subagents

- 리팩토링·탐색·검증을 서브에이전트에 위임할 때는 파일 포인터, 목표, 변경 허용 범위, 유지해야 할 동작 계약을 명시한다.
- 서브에이전트가 만든 변경과 테스트 결과는 메인 스레드에서 직접 diff와 실행 출력으로 확인한다.

## Tools

- **가용 도구와 `skills/` 스크립트를 자유롭게 활용한다:** 현재 에이전트의 내장 도구(파일·검색·쉘·MCP·브라우저 등)와 `skills/` 아래 다른 스킬이 제공하는 스크립트·도구(`../<skill>/scripts/` 등)를 작업에 맞게 자유롭게 선택해 조합한다.
- **실제 표면을 여는 도구는 아끼지 않는다:** 브라우저·CLI·API·diff 도구처럼 동작을 직접 확인할 수 있는 수단이 있으면 머리로 추측하지 말고 먼저 실행해 검증 증거를 확보한다.
- **하네스 무관·단순 우선:** 특정 에이전트 전용 도구명에 얽매이지 않고 현재 환경에서 가장 편하고 정확한 도구를 고르며(파일 조작·검색은 전용 도구 우선), 불편하거나 반복되는 작업은 `Build the Lever` 원칙대로 스크립트/도구로 만들어 해결한다.
- **파괴적 명령만 엄격히 막는다:** `rm -rf`, `DROP TABLE`, `git push --force`, 외부 전파·삭제처럼 되돌리기 어려운 호출 전에는 반드시 멈춰서 확인하고, 출력·로그의 비밀값은 `<REDACTED>`로 마스킹한다.

## Writing the reply

- 군더더기 없이 짧고 명확한 문장으로 쓴다.
- 모든 주장에는 실제 실행 결과 또는 관측한 파일 근거를 붙인다. 추측은 추측으로 표시한다.
- 사용자가 직접 확인할 필요 없이 에이전트가 실행해 볼 수 있는 검증은 먼저 실행해 결과를 보고한다.

## Playbooks

작업에 맞는 플레이북을 선택하고 `playbooks/<title>.md`를 연 뒤 단계들을 할 일 목록에 복사해 진행한다. `<title>`은 kebab-case다. 조사를 마친 뒤 수정이 필요하면 해당 플레이북으로 전환하고, 작업 도중 발견한 별도 결함·개선점은 현재 범위와 섞지 않고 분리해 기록한다.

- `specification-artifacts` (`playbooks/specification-artifacts.md`) — 원본 요구사항에서 SRS(요구사항 명세)와 STS(시험 명세)를 추적성 있게 작성·점검할 때
- `investigation` (`playbooks/investigation.md`) — 코드 수정 없이 원인·동작·구조·영향 범위를 조사해 보고할 때
- `feature` (`playbooks/feature.md`) — 새로운 기능·동작을 설계부터 구현·검증까지 진행할 때
- `bug-fix` (`playbooks/bug-fix.md`) — 결함 재현, 근본 원인 규명, 최소 수정 및 검증을 진행할 때
- `refactoring` (`playbooks/refactoring.md`) — 동작은 유지하면서 구조·가독성·모듈 경계를 개선할 때
