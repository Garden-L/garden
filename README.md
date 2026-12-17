# Skills & Garden Beam

AI 코딩 에이전트(Codex, Claude Code, Antigravity, Gemini CLI, Cursor 등)에서 공용으로 사용하는 독립 스킬과 [`garden-beam`](skills/garden-beam/SKILL.md) 플레이북, 그리고 외부 오픈소스 스킬 서브모듈을 함께 관리하는 저장소다.

## Garden Beam 플레이북

공통 규율과 실행 흐름은 [`skills/garden-beam/SKILL.md`](skills/garden-beam/SKILL.md)가 담당하며, 작업 성격에 따라 아래 플레이북을 선택한다.

- [`specification-artifacts`](skills/garden-beam/playbooks/specification-artifacts.md) — 요구사항에서 SRS와 STS를 추적성 있게 작성·점검할 때
- [`investigation`](skills/garden-beam/playbooks/investigation.md) — 코드 수정 없이 원인·동작·구조·영향 범위를 조사할 때
- [`feature`](skills/garden-beam/playbooks/feature.md) — 신규 기능을 설계부터 구현·검증까지 진행할 때
- [`bug-fix`](skills/garden-beam/playbooks/bug-fix.md) — 결함 재현, 근본 원인 규명, 최소 수정 및 검증을 진행할 때
- [`refactoring`](skills/garden-beam/playbooks/refactoring.md) — 동작은 유지하면서 구조·가독성·모듈 경계를 개선할 때

## 공용 스킬 (`skills/`)

- **개발·진단·자동화:** [`project-agents-setup`](skills/project-agents-setup/SKILL.md), [`extract-automation`](skills/extract-automation/SKILL.md), [`explain-code`](skills/explain-code/SKILL.md), [`logging`](skills/logging/SKILL.md), [`work-records`](skills/work-records/SKILL.md), [`hypothesis-verification`](skills/hypothesis-verification/SKILL.md), [`principle-state-boundary-safety`](skills/principle-state-boundary-safety/SKILL.md), [`benchmark`](skills/benchmark/SKILL.md), [`ci-debug`](skills/ci-debug/SKILL.md), [`pr-review`](skills/pr-review/SKILL.md), [`analysis-dlt`](skills/analysis-dlt/SKILL.md), [`analysis-pcap`](skills/analysis-pcap/SKILL.md)
- **협업·CLI 래퍼:** [`github-cli`](skills/github-cli/SKILL.md), [`gitlab-cli`](skills/gitlab-cli/SKILL.md), [`jira-cli`](skills/jira-cli/SKILL.md), [`confluence-cli`](skills/confluence-cli/SKILL.md)

## 설치 및 관리

### 1. 서브모듈 초기화 (최초 클론 시)

```bash
./scripts/init-skill-submodules.sh
```

`.gitmodules`에 기록된 리비전 기준으로 외부 참조 스킬을 재귀적으로 초기화한다.

### 2. 에이전트에 스킬 연결

```bash
./scripts/install-skills.sh --all
# 개별 지정: --codex, --claude, --antigravity, --gemini, --cursor, --project <dir>
```

`skills/*`를 선택한 에이전트 스킬 디렉터리에 심볼릭 링크로 연결해 상대 경로(`../<submodule>/.../SKILL.md`)가 그대로 동작하게 한다.

### 3. 서브모듈 업데이트

```bash
./scripts/update-skill-submodules.sh
```

`garden-beam`을 제외한 `skills/` 아래 서브모듈을 각 원격 기본 브랜치로 갱신하고 스테이징한다.

### 4. 구조 및 경로 검증

```bash
bash scripts/validate-all-skills.sh
```

`garden-beam` 구조, 플레이북 1:1 등록, 모든 `SKILL.md`의 상대 경로, 스크립트 실행 권한(`+x`)을 검사한다.

## 작성 원칙 및 검토 문서

- [공용 스킬 작성 원칙](docs/skill-authoring-guide.md)
- [원칙형 스킬 작성 원칙](docs/principle-skill-guide.md)
- [`description` 작성 원칙](docs/description-guide.md)
- [플레이북 작성 원칙](docs/playbook-authoring-guide.md)
- [스킬·플레이북 검토 사항](docs/review-checklist.md)
