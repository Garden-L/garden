---
name: analysis-dlt
description: .dlt(AUTOSAR Diagnostic Log and Trace) 파일을 dlt-viewer로 텍스트/CSV로 변환하고, ECU·APID·CTID·타임라인 기준으로 문제 원인을 분석할 때 사용한다.
---

# DLT Log Analysis

**바이너리 `.dlt` 파일이나 수만 줄의 변환 텍스트를 통째로 읽지 않는다. `dlt-viewer`로 변환 → 전체 분포 요약 → 이상 시점 전후 슬라이싱 순서로 좁혀 원인을 찾는다.**

가설 검증 기반의 근본 원인 추적 절차는 [systematic-debugging](../superpowers/skills/systematic-debugging/SKILL.md)을 참고한다.

## 1. `dlt-viewer`로 텍스트/CSV 변환

- 먼저 `scripts/install-dlt-viewer.sh`로 `dlt-viewer`(macOS는 `DLT Viewer.app/Contents/MacOS/DLT Viewer`) 설치 여부를 확인하고, 없으면 안내에 따라 설치(또는 `--build-from-source`)한 뒤 진행한다. (`dlt-convert`가 있으면 텍스트 변환에 대체 활용할 수 있다.)
- 기본 UTF-8 텍스트 변환:
  - `dlt-viewer -s -t -u -c <output.txt> <input.dlt>`
  - CSV 변환: `dlt-viewer -s -t -u --csv -c <output.csv> <input.dlt>`
- **Non-Verbose 디코딩 / 사전 필터링**:
  - 페이로드가 ID/바이너리 형태로만 보이면 디코더 플러그인 설정이 저장된 프로젝트 파일(`.dlp`)을 함께 전달한다: `dlt-viewer -s -t -u -c <output.txt> <input.dlt> <project.dlp>`
  - 필터 파일(`.dlf`)이 있으면 함께 넘겨 불필요한 로그를 처음부터 제외한다.
- 변환된 텍스트 파일은 작업 폴더의 임시/분석 경로에 두고, Git 추적 대상에 포함되지 않게 주의한다.

## 2. 전체 분포 먼저 파악

변환된 텍스트/CSV의 내용을 바로 다 읽지 않고 스크립트(`rg`, `awk`, `python3`)로 뼈대부터 확인한다.

- 전체 줄 수, 시간 범위(`Time` 및 ECU 모노토닉 `Timestamp`)
- 부팅/리셋 경계 (모노토닉 `Timestamp`가 0 근처로 되돌아가는 지점 확인)
- 주요 `ECU ID`, `AppID(APID)`, `ContextID(CTID)` 분포
- `FATAL` / `ERROR` / `WARN` 로그 건수와 최초 발생 위치

## 3. 문제 시점 슬라이싱 및 원인 분석

- 증상 키워드(에러 코드, `timeout`, `reset`, `crash`, `drop`, `fail` 등)나 최초 `ERROR`/`FATAL` 발생 지점을 찾는다.
- 해당 지점 **직전(예: 50~100줄)과 직후(예: 50줄)**를 잘라내 선행 이상 징후(`WARN`, 상태 전이 실패, 리소스 고갈, 통신 단절)부터 실제 장애까지 인과관계를 추적한다.
- 특정 앱(`APID`/`CTID`)만 보지 말고, 같은 시간창의 다른 `APID`·커널/시스템 데몬 로그를 함께 봐서 연쇄 장애인지 근본 원인인지 구분한다.
- 네트워크 패킷(`.pcap`)과 함께 분석해야 할 때는 [analysis-pcap](../analysis-pcap/SKILL.md)을 함께 사용해 DLT 기준 시각과 패킷 타임스탬프를 맞춰 교차 검증한다.

## 4. 보안 및 출력 원칙

- 로그에 VIN, 위치 좌표, 사용자 정보, 인증 토큰·키가 포함되면 보고·증거 파일에서 `<REDACTED>`로 마스킹한다.
- 긴 원본 로그를 본문에 그대로 붙이지 말고, 핵심 인덱스·시각·`ECU/APID/CTID`·요약 근거만 제시한다.

---

**Reply:**
- 분석한 `.dlt` 파일과 변환 방식(`.dlp`/`.dlf` 적용 여부 포함)
- 전체 범위 요약(ECU/APID 분포, 부팅·리셋 여부, 에러 빈도)
- 확인된 이상 시점 타임라인과 핵심 로그 근거(시각·ECU·APID·CTID·메시지)
- 추정되는 근본 원인 및 다음 확인 단계
- (미설치 시) `scripts/install-dlt-viewer.sh` (또는 `--build-from-source`) 실행 방법 안내
