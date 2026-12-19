# DLT Log Analysis (`tool-analysis-dlt`)

`.dlt`(AUTOSAR Diagnostic Log and Trace) 파일을 `dlt-viewer`로 변환·분석하기 위한 도구 설치 안내다.

## 설치 및 확인

```bash
./scripts/install-dlt-viewer.sh
```

- macOS에서 바이너리 설치가 필요하면 안내되는 App Store / GitHub Releases를 이용하거나 소스 빌드를 실행한다:

```bash
./scripts/install-dlt-viewer.sh --build-from-source
```

- `dlt-viewer` 없이 `dlt-convert`만 설치된 환경이라면 텍스트 변환에 `dlt-convert`를 대체로 사용할 수 있다.
