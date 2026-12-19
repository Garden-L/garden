# 플레이북 작성 원칙

`skills/orchestrator-garden-beam/playbooks/<title>.md` 아래에 `orchestrator-garden-beam` 플레이북을 작성·수정할 때 따르는 기준이다. 최종 점검은 [스킬 작성 원칙 - 최종 검토 체크리스트](skill-authoring-guide.md#5-최종-검토-체크리스트)로 수행한다.

## 1. 배치 기준

- **플레이북:** 여러 서브모듈 스킬과 `orchestrator-garden-beam` 공통 규율(브랜치 격리, 증거 저장, 완료 전 실행 검증, 승인 게이트)을 한 흐름으로 엮는 다단계 작업
- **공용 스킬로 분리:** `orchestrator-garden-beam` 규율 없이 단독으로 재사용할 수 있는 도구나 절차는 `skills/<name>/`에 두고 [공용 스킬 작성 원칙](skill-authoring-guide.md)을 따른다.

## 2. 공통 규율 위임과 표기

1. **중복 금지:** Git·Worktree, TDD 선택, 완료 전 실행 검증, 작업 기록(`docs/works/`), Mermaid 원칙 등 [`skills/orchestrator-garden-beam/SKILL.md`](../skills/orchestrator-garden-beam/SKILL.md)의 공통 규율은 플레이북에 다시 쓰지 않는다.
2. **섹션 참조 통일:** `[SKILL.md](../SKILL.md) <섹션명>` 형태로 적고, 섹션명은 원제(`Non-negotiables`, `Principles`, `Shared Rules`)를 그대로 사용한다.
3. **용어 병기 절제:** 스킬·검색 매칭에 필요한 기술 용어만 영문을 병기하고, 불필요한 영문 병기와 직역투는 피한다.
4. **과다 나열 방지:** 선택적 서브모듈 링크가 길어지면 용도별 한 줄 그룹핑으로 압축해 컨텍스트 부담을 줄인다.

## 3. 구조·전환·등록 제약

1. **번호 체계:** `# <Title>` → 핵심 원칙 1~2줄 → `## 1.`부터 시작하는 번호 체계를 사용한다(`## 0.` 금지).
2. **단계 인계 및 범위 격리:** 조사나 선행 단계에서 다른 플레이북으로 전환할 때는 확보한 관측 근거·영향 파일·연관 테스트를 인계해 중복 탐색을 막고, 도중에 발견한 범위 밖 결함은 섞지 않고 분리 기록한다.
3. **`Reply:` 대칭:** 하단 `---` + `**Reply:**`의 마지막 항목은 `실제로 읽고 적용한 서브모듈 스킬 목록과 그로 인해 달라진 선택`으로 통일한다.
4. **1:1 등록 및 구조 제약:**
   - 플레이북 추가·이름 변경·삭제 시 [`skills/orchestrator-garden-beam/SKILL.md`](../skills/orchestrator-garden-beam/SKILL.md)의 `## Playbooks` 목록을 1:1로 맞춘다.
   - `## Playbooks`는 [`validate-structure.sh`](../skills/orchestrator-garden-beam/scripts/validate-structure.sh) 파싱을 위해 항상 `SKILL.md` 맨 마지막 섹션으로 유지한다.
   - `skills/orchestrator-garden-beam/` 내부에 `skills/` 하위 디렉터리를 만들지 않고, `.gitmodules` 서브모듈 내부 파일도 직접 수정하지 않는다.

## 4. 검증 및 동기화

```bash
bash scripts/validate-all-skills.sh
```

- 플레이북을 추가·이름 변경·삭제했다면 루트 [README.md](../README.md) 목록도 함께 갱신한다.
