---
name: garden-beam
description: 플레이북과 서브모듈 오픈소스 스킬을 조합해 사양·조사·기능개발·버그수정·리팩토링을 수행하는 에이전트 공용 오케스트레이터. Codex($garden-beam), Claude Code(/garden-beam), Antigravity, Gemini CLI, Cursor 등 어떤 코딩 에이전트에서도 사용할 수 있다.
---

# GARDEN-BEAM

이 스킬은 플레이북 묶음의 진입점이다. 기법·원칙 문서를 직접 복제하지 않고 `skills/` 아래 Git 서브모듈로 연결된 오픈소스 스킬을 상대 경로(`../<submodule>/.../SKILL.md`)로 호출해 조합한다.

## Non-negotiables

어떤 작업에서도 타협하지 않는 절대 규율이다.

- **거짓·추측 금지:** 누락된 요구사항, 승인, 테스트 커버리지, 수용 기준을 임의로 지어내지 않는다. 진행할 수 없으면 미결 사항과 멈춘 이유를 명시한다. 서브모듈 스킬은 현재 단계에 필요한 것만 선택적으로 읽고, **실제로 읽고 판단에 영향을 준 스킬**만 답변에 적는다.
- **완료 전 실행 검증:** 모든 완료·통과 주장은 최신 명령 실행 출력을 확인한 뒤에만 한다(`../superpowers/skills/verification-before-completion/SKILL.md` 기준).
- **고위험·비가역 작업 전 승인:** 되돌릴 수 있는 탐색·테스트·로컬 코드 정리는 묻지 않고 진행하되, 강제 푸시·배포·데이터 삭제·외부 메시지 발송·범위가 모호한 큰 변경 전에는 멈추고 확인한다. 잘못된 전제나 불필요한 복잡도가 보이면 동조하지 말고 근거와 함께 거절 또는 대안을 제시한다.
- **비밀값 마스킹:** 모든 로그·캡처·응답에서 비밀값·인증 정보는 `<REDACTED>`로 마스킹한다.
- **목표·범위·단계 추적:** 첫 메시지, 서브에이전트 지시, 최종 보고에서 사용자의 목표와 최소 변경 범위를 먼저 짚는다. 플레이북 실행 시 해당 `playbooks/<title>.md`의 단계를 할 일 목록에 먼저 등록한다.
- **실행 기록 및 증거 보존:** `## Runs & Evidence` 기준에 따라 실행 기록과 증거를 남기고 Git 추적에서 제외한다(읽기 전용 `investigation`은 로그를 남길 때만 생성).

## Runs & Evidence

- **저장 경로 및 원칙:** `garden-beam` 작업의 실행 기록과 결과 파일은 작업 대상 프로젝트 루트의 `docs/garden-beam/runs/<YYYY-MM-DD>-<task-slug>/`(또는 지정 경로)에 둔다. 결과 파일은 한 폴더에 평면으로 쌓지 말고 `summary.md` 요약 표를 진입점으로 `evidence/<대주제>/` 아래에 구조화해 정리하며, 파일명·`.png` 저장 조건·비밀값 마스킹·Git 로컬 제외 절차는 [evidence-logging](../evidence-logging/SKILL.md)를 따른다.

## Principles

원칙들을 읽으세요. 각 항목에는 적용 시점이 명시되어 있으며, 필요할 때 자유롭게 적용하되 자세한 기준은 표시된 경로의 문서를 열어 확인하세요.

### 설계·판단

- **[audit-context-building](../trailofbits-skills/plugins/audit-context-building/skills/audit-context-building/SKILL.md).** 낯선 코드나 변경 영향 범위를 파악할 때 적용한다. 코드의 암묵적 가정·보장·의존성을 먼저 매핑하고, 구조를 모른 채 추측으로 수정하지 않는다.
- **[hypothesis-verification](../hypothesis-verification/SKILL.md).** 동작·결함 원인을 판정할 때 적용한다. 상·하류 연결 경로 추적과 실제 진입점 테스트로 실증·반증하고, 단일 파일이나 diff 조각만 보고 단정하지 않는다.
- **[state-boundary-safety](../state-boundary-safety/SKILL.md).** 비동기·캐시·세션·설정·외부 서비스처럼 상태가 준비·만료·복구되는 흐름을 다룰 때 적용한다. 상태 경계마다 의도한 동작을 분명히 정하고, 준비 전·만료 상태를 유효 값이나 장애와 섞지 않는다.

### 구현·규칙

- **[logging](../logging/SKILL.md).** 코드에 로그를 추가·수정·정리할 때 적용한다. 추적 가능한 실행 근거를 남기고, 민감 정보 노출이나 무분별한 디버그 로그를 방치하지 않는다.
- **Build the Lever** ([extract-automation](../extract-automation/SKILL.md)). 반복 작업이나 비표준 빌드·테스트 진입점을 다룰 때 적용한다. 재사용할 검증·자동화만 공용 경로(`scripts/` 또는 `docs/garden-beam/scripts/`)에 남기고, 일회성 디버깅 스크립트를 공용 폴더에 쌓지 않는다(`runs/` 사용).
- **Encode Lessons in Structure.** 같은 실수나 지시가 두 번 이상 반복될 때 적용한다. 프로젝트의 린트·타입 제약·CI 체크·스크립트로 재발을 막고, 문서에 주의 문구만 덧붙여 두지 않는다.
- **[mermaid-diagram-skill](../mermaid-diagram-skill/SKILL.md).** 글만으로 파악하기 어려운 호출 흐름·의존성 변화(Before/After)·상태 전이를 설명할 때 적용한다. 검증된 다이어그램(`render_mermaid.sh` 또는 직접 점검)으로 구조를 명확히 전달하고, 문법 오류나 불필요한 장식 다이어그램을 남기지 않는다.
- **커밋 컨벤션 준수.** 커밋을 새로 작성할 때 적용한다. 대상 프로젝트의 기존 규약(`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.commitlintrc*`, 없으면 최근 `git log -n 10 --oneline`)에 맞추고, 임의의 커밋 형식을 섞지 않는다.

## Shared Rules

플레이북 전반에 공통으로 적용되는 실행 규율이며, 각 플레이북은 작업 유형별 고유 규칙만 덧붙인다.

- **Git·Worktree 격리 및 마무리:** 현재 브랜치가 `main`(또는 공유 브랜치)이면 수정 전에 작업 브랜치(`fix/`, `feat/`, `refactor/<slug>`)부터 분리한다([using-git-worktrees](../superpowers/skills/using-git-worktrees/SKILL.md), [git-workflow-and-versioning](../addyosmani-agent-skills/skills/git-workflow-and-versioning/SKILL.md)). 아직 `<base>`(`main`)에 머지되지 않은 작업 브랜치 안에서 이전 커밋의 오류·누락·리뷰 피드백을 보완할 때는 새 `fix:` 커밋을 쌓지 않고 `git commit --fixup <대상_커밋>`(또는 `--amend`)을 사용한다(이미 리뷰 중인 PR/MR은 리뷰 도중 히스토리를 덮어쓰지 않고 보완 커밋을 유지). 완료 후 `<base>` 위로 리베이스(`--autosquash`로 `fixup!` 정리 포함, Squash Merge 저장소는 제외)한 뒤 `<base>`가 `main`(또는 공유 브랜치)이면 PR/승인을 거치고, 일반 작업 브랜치면 `--ff-only`로 선형 반영한 뒤 worktree를 정리한다([finishing-a-development-branch](../superpowers/skills/finishing-a-development-branch/SKILL.md)).
- **TDD 선택 기준:** Red-Green-Refactor 테스트 규율이 핵심이면 [test-driven-development](../superpowers/skills/test-driven-development/SKILL.md), 경계·수직 슬라이스 설계가 핵심이면 [tdd](../mattpocock-skills/skills/engineering/tdd/SKILL.md)를 선택한다.

## Subagents

- 서브에이전트를 지원하는 환경에서 하위 에이전트를 시작할 때는 지시의 첫 줄에 `Read <path>/worker.md before anything else.`를 둔다(`worker.md`가 있는 `garden-beam` 폴더의 절대 경로). 이 폴더의 절대 경로도 함께 전달해 서브모듈 상대 경로를 해석할 수 있게 한다(단일 에이전트 환경이면 메인 스레드에서 단계별로 직접 수행).
- 리팩토링·탐색·검증을 위임할 때는 파일 포인터, 목표, 변경 허용 범위, 유지해야 할 동작 계약을 명시한다.
- 서브에이전트가 만든 변경과 테스트 결과는 메인 스레드에서 직접 diff와 실행 출력으로 확인한다.

## Tools

- **가용 도구와 `skills/` 내 다른 스킬·스크립트를 자유롭게 활용한다:** 현재 에이전트의 내장 도구(파일·검색·쉘·MCP·브라우저 등)는 물론, `skills/` 아래에 있는 다른 스킬(`../<skill>/SKILL.md`)과 그 스킬이 제공하는 스크립트·유틸리티(`../<skill>/scripts/` 등)도 작업 성격에 맞게 자유롭게 읽고 조합해 사용한다.
- **실제 표면을 여는 도구는 아끼지 않는다:** 브라우저·CLI·API·diff 도구처럼 동작을 직접 확인할 수 있는 수단이 있으면 머리로 추측하지 말고 먼저 실행해 검증 증거를 확보한다.
- **하네스 무관·도구화 우선:** 특정 에이전트 전용 도구명에 얽매이지 않고 현재 환경에서 가장 편하고 정확한 도구를 고르며(파일 조작·검색은 전용 도구 우선), 불편하거나 반복되는 작업은 `Build the Lever` 원칙대로 스크립트로 만들어 해결한다.

## Writing the reply

- 군더더기 없이 짧고 명확한 문장으로 쓴다.
- 모든 주장에는 실제 실행 결과 또는 관측한 파일 근거를 붙인다. 추측은 추측으로 표시한다.
- 사용자가 직접 확인할 필요 없이 에이전트가 실행해 볼 수 있는 검증은 먼저 실행해 결과를 보고한다.
- 생성·수정한 결과 파일과 실행 증거(`summary.md`, `evidence/<대주제>/` 등)는 역할·대주제별로 구조화해 경로와 함께 보고한다.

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
- `../mermaid-diagram-skill/SKILL.md` — 개념 기반 Mermaid 다이어그램 설계, 문법 함정 방지 및 렌더링 검증

## Playbooks

작업에 맞는 플레이북을 선택하고 `playbooks/<title>.md`를 연 뒤 단계들을 할 일 목록에 복사해 진행한다. `<title>`은 kebab-case다. 조사를 마친 뒤 수정이 필요하거나 작업 중 다른 플레이북으로 전환할 때는 **앞 단계에서 확보한 관측 사실·재현 근거·연관 테스트 목록을 그대로 인계해 중복 탐색을 건너뛴다.** 작업 도중 발견한 별도 결함·개선점은 현재 범위와 섞지 않고 분리해 기록한다.

- `specification-artifacts` (`playbooks/specification-artifacts.md`) — 원본 요구사항에서 SRS(요구사항 명세)와 STS(시험 명세)를 추적성 있게 작성·점검할 때
- `investigation` (`playbooks/investigation.md`) — 코드 수정 없이 원인·동작·구조·영향 범위를 조사해 보고할 때
- `feature` (`playbooks/feature.md`) — 새로운 기능·동작을 설계부터 구현·검증까지 진행할 때
- `bug-fix` (`playbooks/bug-fix.md`) — 결함 재현, 근본 원인 규명, 최소 수정 및 검증을 진행할 때
- `refactoring` (`playbooks/refactoring.md`) — 동작은 유지하면서 구조·가독성·모듈 경계를 개선할 때
