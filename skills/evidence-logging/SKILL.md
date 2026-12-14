---
name: evidence-logging
description: 빌드·테스트·버그 재현·벤치마크·로그 분석 등 작업 중 실행 증거와 일회성 디버깅 산출물을 남길 때 사용한다. 대주제별 디렉터리 구조, 상태 기반 파일명, 검증 범위·공백 기록, 비밀값 마스킹, Git 추적 제외 규칙을 적용한다.
---

# Evidence Logging

실행 증거는 사람이 `summary.md`만 열어도 검증 결과와 미검증 공백을 바로 파악할 수 있게 정리하고, 원본 로그는 검증 표면(대주제)별로 분리해 남긴다. 완료 선언·검증 수준의 엄밀한 판정은 [verification-before-completion](../superpowers/skills/verification-before-completion/SKILL.md)과 [evidence-model](../trailofbits-skills/plugins/post-patch-validation/skills/post-patch-validation/references/evidence-model.md)을 참고한다.

## 1. 저장 경로 확정 및 Git 추적 제외

- **경로 결정:** 호출 측(오케스트레이터·플레이북·사용자)이 지정한 경로를 우선 사용하고, 지정이 없으면 대상 프로젝트의 `docs/runs/<YYYY-MM-DD>-<task-slug>/`(`kebab-case`)를 기본 경로로 사용한다. (단순 읽기 전용 질의는 별도 기록이 필요할 때만 생성한다.)
- **Git 로컬 제외:** Git 저장소라면 파일을 쓰기 전에 `git rev-parse --git-path info/exclude`로 찾은 파일에 실행 기록 루트(`runs/` 등)를 등록하고 `git check-ignore -v <경로>`로 추적 제외를 확인한다. 이미 추적 중인 경로라면 별도로 추적을 해제한 뒤 사용한다.

## 2. 대주제별 `evidence/` 디렉터리 구성

`summary.md`를 진입점으로 두고, `evidence/` 아래는 검증 표면이나 성격(대주제)별 폴더로 나눈다. 아래 폴더는 **대표 예시**일 뿐이며, 작업 성격에 맞는 대주제(예: `benchmark/`, `security/`, `api/`, `dlt/`, `pcap/`, `migration/` 등 소문자 `kebab-case`)를 자유롭게 추가할 수 있다. 단, **실제로 실행·수집한 대주제 폴더만 생성**하며 빈 폴더는 미리 만들지 않는다.

```text
<runs-root>/<YYYY-MM-DD>-<task-slug>/
├── summary.md
└── evidence/           # 예시 (작업에 맞게 자유롭게 대주제 추가 가능)
    ├── build/          # 빌드, 타입체크, 린트, 번들링
    ├── unit/           # 단위 테스트
    ├── integration/    # 통합·API·DB 테스트
    ├── e2e/            # E2E·브라우저·UI 검증
    └── artifacts/      # 일회성 재현 스크립트, DLT/PCAP 요약 등 보조 산출물
```

- **일회성 스크립트 격리:** 특정 이슈 1건 확인용 재현·디버깅 스크립트는 프로젝트 공용 폴더(`scripts/` 등)에 두지 않고 `evidence/artifacts/`에 둔다.

## 3. 파일명·내용·마스킹 규율

- **파일명 규칙:** `<nn>-<state>-<slug>.<ext>` 형식을 따른다 (`01`, `02` 순번).
  - 수정 전후 또는 Red → Green 비교가 필요한 검증은 상태(`fail`/`pass` 또는 `before`/`after`)를 명시한다. (예: `01-fail-auth.txt`, `02-pass-auth.txt`)
  - 단일 확인(린트·최종 빌드 등)은 상태를 생략할 수 있다. (예: `01-typecheck.txt`)
- **텍스트 로그(`.txt`) 필수 항목:** 실행 명령어, 작업 디렉터리, 실행 환경(`local`/`CI`), 종료 코드, stdout/stderr 전체를 함께 기록한다. 실패와 재실행은 덮어쓰지 않고 별도 파일로 남긴다.
- **스크린샷(`.png`) 제한:** UI·브라우저·그래프처럼 **시각 확인이 필요한 경우**(`e2e/` 등)에만 저장한다. CLI·단위·통합 테스트 출력은 `.txt`만 남긴다.
- **비밀값 마스킹:** 모든 로그·캡처·산출물에서 토큰, 비밀번호, API 키, 인증 헤더, 개인키는 저장 전에 `<REDACTED>`로 마스킹한다.

## 4. `summary.md` 작성

- `summary.md` 상단에 아래 열을 갖춘 요약 표를 두어 원본 파일을 열지 않고도 결과를 파악할 수 있게 한다.
  - **대주제 · 검증 수준(`source`/`build`/`runtime`) · 실행 명령어 · 결과(`Passed`/`Failed`/`Not run` · 종료 코드 · 재실행 횟수) · 증거 파일 링크**
- **미검증 공백(`Not run` / Gap) 명시:** 환경 제약, 권한 부족, 시간 제한 등으로 실행하지 못한 항목이나 캡처 불가 사유는 숨기지 말고 `summary.md`에 공백으로 남긴다.
- **사실과 해석 구분:** `summary.md`에는 관측된 실행 출력과 종료 코드에 근거한 사실만 요약하고, 원인 추정이나 후속 가설은 별도 항목으로 구분한다.

---

**Reply:**
- 생성한 실행 기록 루트 경로 및 `summary.md` 위치
- 대주제별 검증 요약(검증 수준, 실행 명령어, 상태·재실행 횟수, 주요 `evidence/` 파일 경로)
- 미검증 공백(`Not run`), 마스킹 처리, 환경 제약으로 생략된 항목
