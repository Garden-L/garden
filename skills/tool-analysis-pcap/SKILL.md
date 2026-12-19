---
name: tool-analysis-pcap
description: .pcap/.pcapng 패킷 캡처 파일을 tshark·capinfos로 빠르고 정밀하게 분석해 연결 장애, 지연, 재전송, 프로토콜 오류를 진단할 때 사용한다.
---

# PCAP Analysis

**대용량 패킷 파일을 통째로 읽지 않는다. 전체 요약 → 필터 축소 → 필요한 필드·스트림만 정밀 추출하는 순서로 좁힌다.**

일반 `tshark` 캡처, BPF·디스플레이 필터 문법, 필드 추출 명령은 [analysis-tshark](../secops-agent-kit/skills/offsec/analysis-tshark/SKILL.md)를, 가설 검증 기반의 근본 원인 추적 절차는 [systematic-debugging](../superpowers/skills/systematic-debugging/SKILL.md)을 참고한다.

## 1. 사전 확인

- `tshark`(필요 시 `/opt/homebrew/bin/tshark`)와 `capinfos` 설치 여부를 먼저 확인한다. 미설치 시 `scripts/install-tshark.sh`로 설치하거나 `Reply:`에 안내한다(상세 설치는 [README.md](README.md) 참고).
- 캡처 파일 경로, 증상(연결 실패, 타임아웃, 지연, 재전송, 프로토콜 오류), 발생 시각 범위가 불명확하면 추측하지 말고 먼저 확인한다.

## 2. 전체 개요 파악 (요약 통계)

개별 패킷을 읽기 전에 전체 트래픽 분포부터 확인한다.

- 파일 메타데이터·시간 범위: `capinfos <file>.pcapng` (없으면 `tshark -r <file> -q -z io,stat,0`)
- 프로토콜 계층 분포: `tshark -r <file> -q -z io,phs`
- 통신 주체(Endpoint / Conversation) 상위 목록: `tshark -r <file> -q -z conv,ip` 또는 `conv,tcp`, `conv,udp`

## 3. 디스플레이 필터로 정밀 축소

증상과 관련된 호스트·포트·프로토콜·시간창만 남긴다.

- 이상 징후 탐지: `tcp.analysis.flags` (재전송·중복 ACK·ZeroWindow·RST), `dns`, `tls.alert_message`
- 시간창 제한: `frame.time_relative >= <start> && frame.time_relative <= <end>` 또는 `frame.time >= "<YYYY-MM-DD HH:MM:SS>"`
- 출력량이 많을 때는 `-c <N>`으로 상한을 두거나 `-T fields -e frame.number -e frame.time -e ip.src -e ip.dst -e _ws.col.Info`로 필요한 열만 추출한다.

## 4. 스트림 추적 및 상세 확인

- 대화 흐름 추적: `tshark -r <file> -q -z follow,tcp,ascii,<stream_id>` (바이너리 프로토콜이면 `hex` 사용)
- 특정 패킷의 전체 디섹션이 필요할 때만 프레임 번호로 좁혀 `-Y "frame.number == <N>" -V`로 확인한다.

## 5. 보안 및 출력 원칙

- 캡처 안에 평문 자격 증명, 세션 쿠키, 토큰, 개인정보가 있으면 보고·증거 파일에서 `<REDACTED>`로 마스킹한다.
- 긴 패킷 덤프를 채팅 본문에 붙여 넣지 말고, 요약 통계·필터 결과·핵심 프레임 번호만 근거로 제시한다.

---

**Reply:**
- 분석한 캡처 파일, 시간 범위, 전체 프로토콜/통신 요약
- 적용한 `tshark` 필터와 확인된 이상 징후(프레임 번호·타임스탬프·근거)
- 추정되는 원인 및 다음 확인 단계
- (미설치 시) `scripts/install-tshark.sh` 실행 방법 안내
