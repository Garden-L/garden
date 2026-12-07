# Garden Beam

`garden-beam`은 [기능 개발 플레이북](skills/garden-beam/playbooks/feature.md)과 [리팩토링 플레이북](skills/garden-beam/playbooks/refactoring.md)을 제공한다. 기능 개발 플레이북은 pstack의 Feature 흐름을 바탕으로 로컬 서브모듈 스킬과 필요 시 외부 스킬을 선택해 사용한다.

## 최초 사용 설정

새로 클론했거나 서브모듈 디렉터리가 비어 있다면 스킬을 설치하기 전에 참조 스킬을 초기화한다.

```bash
./scripts/init-skill-submodules.sh
```

이 스크립트는 `.gitmodules`에 기록된 리비전을 재귀적으로 초기화한다. 이미 체크아웃된 서브모듈을 원격 최신 커밋으로 올리지는 않는다.

## 참조 스킬 업데이트

```bash
./scripts/update-skill-submodules.sh
```

스크립트는 `skills/` 아래의 서브모듈을 각 원격 저장소의 기본 브랜치로 갱신하고 변경된 포인터를 스테이징합니다. `garden-beam`은 제외합니다. 변경을 확인한 뒤 상위 저장소에서 커밋하세요.
