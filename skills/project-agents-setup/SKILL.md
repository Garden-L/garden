---
name: project-agents-setup
description: 프로젝트 루트에 AGENTS.md가 없으면 Git 추적에서 제외한 상태로 빌드·테스트 스크립트 경로, 커밋 규칙, 사용자 추가 규칙·참조물을 파악해 AGENTS.md를 생성하고, 이미 있으면 실제 저장소 상태에 맞게 보완할 때 사용한다.
---

# Project Agents Setup

**매 세션마다 AI가 빌드·테스트 방법이나 커밋 규칙을 다시 찾느라 반복하지 않도록, 참조할 스크립트 경로와 프로젝트 고유 규칙·참조물을 단일 진실 원천(Single Source of Truth)으로 고정한다.**

## 1. 기존 `AGENTS.md` 및 Git 추적 여부 확인

대상 프로젝트 루트에서 `AGENTS.md` 유무와 Git 상태를 먼저 확인한다.

- **모드 A (`AGENTS.md` 없음 → 신규 생성 + Git 비추적):**
  - 팀 공용 `.gitignore`를 건드리지 않고 로컬 전용 exclude 파일(`git rev-parse --git-path info/exclude`)에 `AGENTS.md`를 추가한 뒤, `git check-ignore -v AGENTS.md`로 추적 제외를 확인한다. (Git 저장소가 아니면 생략한다.)
- **모드 B (`AGENTS.md` 있음 → 기존 내용 보존 + 보완):**
  - 이미 팀이 `AGENTS.md`를 Git으로 추적 중이면 `info/exclude`에 넣지 않는다.
  - 기존 규칙과 팀 스타일을 지우거나 덮어쓰지 않고, 실제 저장소와 어긋난 스크립트 경로·구식 명령·빠진 규칙만 보완한다.

## 2. 프로젝트 기본 정보 파악 (근거 기반, 추측 금지)

저장소 파일을 직접 읽고 검증해 사실만 수집한다.

1. **빌드·테스트·린트·실행 스크립트 경로:**
   - **① CI 설정**(`.github/workflows/*`, `.gitlab-ci.yml`, `Jenkinsfile`) **② 태스크·빌드 파일**(`Makefile`, `justfile`, `package.json`, `pyproject.toml`, `Cargo.toml`, `CMakeLists.txt`, `scripts/`) **③ 컨테이너·환경**(`Dockerfile`, `docker-compose*`, `.env.example`, `README`) 순으로 읽는다.
   - 비표준 빌드라 바로 실행이 안 되거나 반복용 스크립트가 없으면 [extract-automation](../extract-automation/SKILL.md)을 따라 원시 명령을 확인하고 재사용 스크립트부터 만든다.
   - `AGENTS.md`에 적을 스크립트·명령은 **최소 1회 직접 실행 또는 `--help`/dry-run으로 유효성을 확인한 것만** 남긴다.
2. **커밋·브랜치 규칙:**
   - `.commitlintrc*`, `.husky/`, PR/이슈 템플릿, `CONTRIBUTING.md`를 먼저 확인하고, 없으면 최근 `git log -n 10 --oneline`으로 실제 커밋 스타일을 파악한다.
3. **프로젝트 고유 규칙 및 제약:**
   - 런타임 버전 고정(`.nvmrc`, `.node-version`, `.python-version`, `rust-toolchain.toml`), 필수 환경변수 키(`.env.example`), 생성물/무시 경로, 수정 시 주의해야 할 영역과 아키텍처 불변식을 정리한다.

## 3. 사용자에게 추가 규칙·참조물 확인

저장소 파일에서 이미 확인된 내용은 다시 묻지 말고, 코드·설정만으로 알 수 없는 사항만 한 번에 짧게 질문해 보충한다.

- **추가 프로젝트 규칙:** 저장소에 적혀 있지 않은 팀·개인 규율(예: 수정 금지 모듈, 필수 사전 확인, 금지 패턴, 배포·브랜치 제약)이 있는지 묻는다.
- **참고할 문서·외부 참조물:** AI가 작업 시 함께 참조해야 할 문서·링크·사내 시스템(예: 아키텍처/스펙 문서 경로, Confluence/위키 페이지, Jira 프로젝트 키, 사용할 특정 스킬)이 있는지 묻는다.
- **모호한 진입점 확정:** 빌드·테스트 스크립트 후보가 여러 개여서 기본 진입점이 불분명할 때 어떤 것을 기본으로 쓸지 확인한다.
- 사용자가 제공한 규칙·참조물은 전체 본문을 옮겨 적지 말고 **핵심 규칙 요약 + 참조 경로/링크 포인터** 형태로만 반영한다.

## 4. `AGENTS.md` 작성 및 보완 원칙 (중복·반복 제거)

[writing-for-agents](../mattpocock-skills/skills/productivity/writing-for-agents/SKILL.md) 원칙에 따라 `AGENTS.md` 자체가 비대해지거나 다른 설정 파일과 중복되지 않게 작성한다(목표 150줄 이내).

- **긴 절차 대신 스크립트 경로·진입점 포인터:** 여러 줄짜리 빌드·테스트 명령을 `AGENTS.md`에 복붙하지 말고, AI가 바로 참조·실행할 **스크립트 경로(`scripts/build.sh`, `scripts/test.sh` 등)나 태스크 타깃(`make test`, `pnpm test`)** 만 적는다.
- **중복 기재 금지:** `.commitlintrc*`나 `package.json` 전체 내용을 옮겨 적지 말고 핵심 규칙 1~2줄과 원본 파일 경로 포인터만 남긴다.
- **포함할 핵심 섹션:**
  - 프로젝트 한 줄 요약 및 핵심 디렉터리
  - 참조할 빌드·테스트·린트 스크립트 경로와 실행 진입점
  - 커밋·브랜치 규칙 (원본 설정 경로 + 핵심 포맷)
  - 참조 문서·외부 링크 포인터 (사용자가 지정한 문서·스펙·위키·Jira 키 등)
  - 비표준 환경 주의점, 수정 금지·주의 영역, 사용자 추가 규칙
- **빼야 할 내용:** 일반론("클린 코드를 작성하라"), 전체 파일 트리 덤프, 비밀값/토큰(필요 시 변수명만 기재).
- **보완 모드(기존 `AGENTS.md` 존재 시):** 중복·장황한 설명은 정리하되, 기존 규칙과 충돌하는 부분은 임의로 삭제하지 말고 이유를 보고한 뒤 최신 정보로 갱신한다.

## 5. 검증

- 신규 생성 시 `git status --short`와 `git check-ignore -v AGENTS.md`로 `AGENTS.md`가 커밋 대상에 노출되지 않음을 확인한다.
- `AGENTS.md`에 적은 스크립트 경로와 내부 참조 문서 경로가 실제 파일로 존재하는지 확인한다.

---

**Reply:**
- 수행 모드 (신규 생성 + Git 비추적 / 기존 `AGENTS.md` 보완)
- `AGENTS.md`에 연결한 빌드·테스트 스크립트 경로, 커밋 규칙, 참조물·추가 규칙 요약
- 사용자에게 확인해 반영한 항목 (또는 확인이 필요한 미결 항목)
- 직접 실행해 확인한 스크립트·명령 종료 코드 및 `git check-ignore` 확인 결과
