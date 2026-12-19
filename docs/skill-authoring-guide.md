# 스킬 작성 원칙

독립 스킬을 작성·검토하는 최소 기준이다. `skills/<name>/`에 위치해야 한다.

## 1. 스킬 목적

아래 목적 중 주된 목적 하나를 선택한다. 요청이 어디에도 맞지 않으면 기존 목적에 맞출지 새 유형으로 만들지 먼저 사용자에게 묻는다.

- **원칙 (`principle`):** 정답이 고정되지 않고, 맥락에 따라 판단할 방향과 경계를 다룬다.
- **규칙 (`rule`):** 위반 여부를 O/X로 바로 판별할 수 있는 제약·금지 기준을 다룬다.
- **절차 (`workflow`):** 여러 단계를 순서대로 밟아 특정 업무 하나를 끝내는 흐름을 다룬다.
- **검증 (`verification`):** 다른 작업에 재사용되는 부품으로, 실행 근거를 통해 참/거짓·통과/실패를 판정한다.
- **도구 (`tool`):** CLI, 외부 연동, 파일 분석기처럼 인증·옵션·실행을 감싸 안전하게 실행한다.
- **산출물 (`artifact`):** 실행 기록, 명세서, 다이어그램 등 결과물의 구성과 보존 기준을 다룬다.
- **참고 (`reference`):** 행동·절차 없이 패턴, 관용구, 체크리스트 같은 지식을 제공한다.
- **오케스트레이터 (`orchestrator`):** 직접 세부 작업을 수행하기보다 다른 스킬과 플레이북을 선택·조합하는 진입점이다.

공통 기준:
- 기존 스킬·서브모듈 내용을 복제하지 않고 상대 경로로 연결한다.
- 특정 파일 형식·도구 종속 스킬을 제외하면 특정 산업·프로토콜에 치우치지 않는 도메인 중립 표현을 쓴다.

## 2. 이름 및 파일 포맷

- **폴더·스킬명:** `<목적>-<스킬명>` 형태의 소문자 `kebab-case`로 작성하고(`## 1`의 영문 목적명 사용, 예: `principle-state-boundary-safety`), 폴더명과 frontmatter `name`을 일치시킨다.
- **진입 파일:** `skills/<name>/SKILL.md` (파일명 `SKILL.md` 고정).
- **분리 파일:** 사람용 설치·초기 세팅 안내는 `README.md`, 실행 스크립트는 `scripts/*.sh`(`+x`), 긴 예시·세부 참고 자료는 `references/*.md`로 분리한다(짧은 예시는 `SKILL.md`에 그대로 둔다).

## 3. 목적별 작성

선택한 목적에 맞는 가이드를 따라서 작성한다. 

| 목적 | 가이드 | 핵심 초점 |
| --- | --- | --- |
| `principle` | [principle.md](guides/principle.md) | 맥락별 판단 방향과 경계 |
| `rule` | [rule.md](guides/rule.md) | O/X 판별 가능한 제약·금지 |
| `workflow` | [workflow.md](guides/workflow.md) | 단일 업무의 처음~끝 절차 |
| `verification` | [verification.md](guides/verification.md) | 근거 기반 참/거짓·통과/실패 판정 |
| `tool` | [tool.md](guides/tool.md) | CLI·API·분석기 안전 실행 |
| `artifact` | [artifact.md](guides/artifact.md) | 결과물 구성·저장·보존 기준 |
| `reference` | [reference.md](guides/reference.md) | 실행 절차 없는 참고 지식 |
| `orchestrator` | [orchestrator.md](guides/orchestrator.md) | 플레이북·스킬 선택 및 조합 |

## 4. 검증 및 체크리스트

전체 점검 항목은 [검토 체크리스트](review-checklist.md)를 따른다.

```bash
bash scripts/validate-all-skills.sh
```
