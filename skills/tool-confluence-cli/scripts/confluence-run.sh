#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
skill_dir="$(cd "$script_dir/.." && pwd -P)"
skills_conf_dir="$skill_dir/.confluence"
xdg_conf_dir="${XDG_CONFIG_HOME:-$HOME/.config}/confluence-cli"

if ! command -v confluence >/dev/null 2>&1 && [[ -x /opt/homebrew/bin/confluence ]]; then
  export PATH="/opt/homebrew/bin:$PATH"
fi

usage() {
  cat <<'EOF'
Usage:
  confluence-run.sh --list
  confluence-run.sh --add <instance-name> [--domain <host>] [--api-path <path>] [--auth-type <basic|bearer>] [--email <email>] [--read-only] [--config-dir <path>] [--force]
  confluence-run.sh <instance-name> <confluence-args...>

Config Search Order:
  1. $CONFLUENCE_CONFIG_DIR
  2. <skills-repo>/skills/tool-confluence-cli/.confluence (default for --add)
  3. ${XDG_CONFIG_HOME:-$HOME/.config}/confluence-cli (user config fallback)

Options:
  --list                     등록된 Confluence 인스턴스 목록, 도메인, API 경로, .env 존재 여부 확인
  --add <instance-name>      새 Confluence 인스턴스 설정(.env) 추가
  --domain <host>            Confluence 호스트명 (https:// 제외, 예: company.atlassian.net)
  --api-path <path>          REST API 경로 (Cloud: /wiki/rest/api, Server/DC: /rest/api)
  --auth-type <basic|bearer> 인증 방식 (Cloud: basic, 사내 PAT: bearer)
  --email <email>            이메일 (basic 인증 시 필수)
  --read-only                읽기 전용 모드 활성화 (CONFLUENCE_READ_ONLY=true)
  --config-dir <path>        별도 설정 디렉터리에 저장 (--add와 함께 사용)
  --force                    기존 설정 파일(.env) 덮어쓰기 허용 (--add와 함께 사용)
  -h, --help                 도움말 출력

Examples:
  confluence-run.sh --add corp --domain wiki.company.com --api-path /rest/api --auth-type bearer
  confluence-run.sh --add cloud --domain company.atlassian.net --api-path /wiki/rest/api --auth-type basic --email user@company.com
  confluence-run.sh --list
  confluence-run.sh corp spaces
  confluence-run.sh corp read 123456789 --format markdown
EOF
}

validate_instance_name() {
  local name="$1"
  if [[ ! "$name" =~ ^[a-zA-Z0-9._-]+$ ]]; then
    echo "오류: 인스턴스 이름은 영문·숫자·._- 만 사용할 수 있습니다: $name" >&2
    exit 1
  fi
}

search_dirs() {
  if [[ -n "${CONFLUENCE_CONFIG_DIR:-}" ]]; then
    printf '%s\n' "$CONFLUENCE_CONFIG_DIR"
    return
  fi
  printf '%s\n' "$skills_conf_dir"
  if [[ "$xdg_conf_dir" != "$skills_conf_dir" ]]; then
    printf '%s\n' "$xdg_conf_dir"
  fi
}

list_configs() {
  local found=0 dir file domain api_path auth_type
  while IFS= read -r dir; do
    [[ -d "$dir" ]] || continue
    for file in "$dir"/*.env; do
      [[ -f "$file" ]] || continue
      found=1
      domain="$(grep -E '^CONFLUENCE_DOMAIN=' "$file" 2>/dev/null | head -n 1 | sed 's/^CONFLUENCE_DOMAIN=//' | tr -d "\"'" || true)"
      api_path="$(grep -E '^CONFLUENCE_API_PATH=' "$file" 2>/dev/null | head -n 1 | sed 's/^CONFLUENCE_API_PATH=//' | tr -d "\"'" || true)"
      auth_type="$(grep -E '^CONFLUENCE_AUTH_TYPE=' "$file" 2>/dev/null | head -n 1 | sed 's/^CONFLUENCE_AUTH_TYPE=//' | tr -d "\"'" || true)"
      printf '%s\t%s\t%s\t%s\tenv:있음\n' "$file" "${domain:-<domain 미설정>}" "${api_path:-/wiki/rest/api}" "${auth_type:-basic}"
    done
    if [[ -f "$dir/config.json" ]]; then
      found=1
      printf '%s\t(config.json)\n' "$dir/config.json"
    fi
  done < <(search_dirs)

  if (( found == 0 )); then
    echo "등록된 Confluence 설정 파일이 없습니다. 확인한 경로:"
    search_dirs | sed 's/^/  - /'
  fi
}

resolve_instance_dir() {
  local name="$1" dir
  while IFS= read -r dir; do
    if [[ -f "$dir/${name}.env" ]]; then
      printf '%s\n' "$dir"
      return 0
    fi
  done < <(search_dirs)
  return 1
}

add_config() {
  local instance_name="${1:-}"
  [[ -n "$instance_name" ]] || { echo "오류: --add 뒤에 <instance-name>을 지정하세요." >&2; usage >&2; exit 1; }
  shift
  validate_instance_name "$instance_name"

  local domain="" api_path="" auth_type="" email="" read_only="false" config_dir="" force=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --domain)
        shift
        domain="${1:-}"
        [[ -n "$domain" ]] || { echo "오류: --domain 뒤에 호스트명을 지정하세요." >&2; exit 1; }
        shift
        ;;
      --api-path)
        shift
        api_path="${1:-}"
        [[ -n "$api_path" ]] || { echo "오류: --api-path 뒤에 API 경로를 지정하세요." >&2; exit 1; }
        shift
        ;;
      --auth-type)
        shift
        auth_type="${1:-}"
        [[ "$auth_type" == "basic" || "$auth_type" == "bearer" ]] || {
          echo "오류: --auth-type은 basic 또는 bearer여야 합니다: $auth_type" >&2
          exit 1
        }
        shift
        ;;
      --email)
        shift
        email="${1:-}"
        [[ -n "$email" ]] || { echo "오류: --email 뒤에 이메일을 지정하세요." >&2; exit 1; }
        shift
        ;;
      --read-only) read_only="true"; shift ;;
      --config-dir)
        shift
        config_dir="${1:-}"
        [[ -n "$config_dir" ]] || { echo "오류: --config-dir 뒤에 경로를 지정하세요." >&2; exit 1; }
        shift
        ;;
      --force) force=1; shift ;;
      -h|--help) usage; exit 0 ;;
      *) echo "알 수 없는 옵션: $1" >&2; usage >&2; exit 1 ;;
    esac
  done

  local dest_dir
  if [[ -n "$config_dir" ]]; then
    dest_dir="$config_dir"
  elif [[ -n "${CONFLUENCE_CONFIG_DIR:-}" ]]; then
    dest_dir="$CONFLUENCE_CONFIG_DIR"
  else
    dest_dir="$skills_conf_dir"
  fi

  mkdir -p "$dest_dir"
  chmod 700 "$dest_dir"

  local env_file="$dest_dir/${instance_name}.env"
  if [[ -f "$env_file" && "$force" -ne 1 ]]; then
    echo "오류: 이미 설정 파일이 존재합니다: $env_file (덮어쓰려면 --force 사용)" >&2
    exit 1
  fi

  if [[ -z "$domain" ]]; then
    if [[ -t 0 ]]; then
      read -rp "Confluence 도메인을 입력하세요 (https:// 제외, 예: company.atlassian.net 또는 wiki.company.com): " domain
    fi
  fi
  [[ -n "$domain" ]] || { echo "오류: 도메인이 비어 있습니다. --domain으로 지정하세요." >&2; exit 1; }
  domain="${domain#https://}"
  domain="${domain#http://}"
  domain="${domain%%/*}"

  if [[ -z "$auth_type" ]]; then
    if [[ -t 0 ]]; then
      read -rp "인증 방식을 선택하세요 [1: basic (Cloud), 2: bearer (사내 Server/DC PAT)] (기본 1): " auth_choice
      case "${auth_choice:-1}" in
        2|bearer) auth_type="bearer" ;;
        *) auth_type="basic" ;;
      esac
    else
      if [[ "$domain" == *.atlassian.net ]]; then
        auth_type="basic"
      else
        auth_type="bearer"
      fi
    fi
  fi

  if [[ -z "$api_path" ]]; then
    if [[ "$domain" == *.atlassian.net ]]; then
      api_path="/wiki/rest/api"
    else
      api_path="/rest/api"
    fi
  fi

  if [[ "$auth_type" == "basic" && -z "$email" && -t 0 ]]; then
    read -rp "Atlassian 계정 이메일을 입력하세요: " email
  fi
  if [[ "$auth_type" == "basic" && -z "$email" ]]; then
    echo "오류: basic 인증에는 --email이 필요합니다." >&2
    exit 1
  fi

  local token="${CONFLUENCE_API_TOKEN:-}"
  if [[ -z "$token" && -t 0 ]]; then
    read -rsp "Confluence API 토큰 또는 PAT를 입력하세요 (입력 내용은 표시되지 않음): " token
    echo
  fi
  [[ -n "$token" ]] || { echo "오류: 토큰이 비어 있습니다. CONFLUENCE_API_TOKEN을 export하거나 대화형 터미널에서 입력하세요." >&2; exit 1; }

  {
    printf 'CONFLUENCE_DOMAIN=%q\n' "$domain"
    printf 'CONFLUENCE_API_PATH=%q\n' "$api_path"
    printf 'CONFLUENCE_AUTH_TYPE=%q\n' "$auth_type"
    if [[ -n "$email" ]]; then
      printf 'CONFLUENCE_EMAIL=%q\n' "$email"
    fi
    printf 'CONFLUENCE_API_TOKEN=%q\n' "$token"
    if [[ "$read_only" == "true" ]]; then
      printf 'CONFLUENCE_READ_ONLY=true\n'
    fi
  } > "$env_file"
  chmod 600 "$env_file"
  echo "Confluence 인스턴스 설정을 생성했습니다: $env_file"

  local self_path="$script_dir/$(basename "${BASH_SOURCE[0]}")"
  echo "실행 예시:"
  echo "  $self_path $instance_name spaces"
  echo "  $self_path $instance_name read 123456789 --format markdown"
}

if [[ $# -eq 0 ]]; then
  usage >&2
  exit 1
fi

case "${1:-}" in
  -h|--help)
    usage
    exit 0
    ;;
  --list)
    list_configs
    exit 0
    ;;
  --add)
    shift
    add_config "$@"
    exit 0
    ;;
esac

if [[ $# -lt 2 ]]; then
  usage >&2
  exit 1
fi

instance_name="$1"
shift
validate_instance_name "$instance_name"

if ! resolved_dir="$(resolve_instance_dir "$instance_name")"; then
  echo "오류: '$instance_name' Confluence 설정 파일을 찾을 수 없습니다." >&2
  echo "confluence-run.sh --list 로 등록된 인스턴스를 확인하거나 --add로 추가하세요." >&2
  exit 1
fi

env_file="$resolved_dir/${instance_name}.env"
set -a
# shellcheck disable=SC1090
source "$env_file"
set +a

if ! command -v confluence >/dev/null 2>&1; then
  echo "오류: confluence 명령을 찾을 수 없습니다. scripts/install-confluence.sh로 먼저 설치하세요." >&2
  exit 1
fi

if [[ "${CONFLUENCE_READ_ONLY:-false}" == "true" ]]; then
  subcmd="${1:-}"
  case "$subcmd" in
    create|create-child|update|move|delete|comment|comment-resolve|comment-delete|attachment-upload|attachment-delete)
      echo "오류: CONFLUENCE_READ_ONLY=true 설정으로 인해 쓰기 명령('$subcmd')이 차단되었습니다." >&2
      exit 1
      ;;
    copy-tree)
      if [[ " $* " != *" --dry-run "* ]]; then
        echo "오류: CONFLUENCE_READ_ONLY=true 설정으로 인해 --dry-run 없는 copy-tree가 차단되었습니다." >&2
        exit 1
      fi
      ;;
    api)
      if printf '%s\n' "$@" | grep -Eqi '^(POST|PUT|PATCH|DELETE)$'; then
        echo "오류: CONFLUENCE_READ_ONLY=true 설정으로 인해 쓰기 api 호출이 차단되었습니다." >&2
        exit 1
      fi
      ;;
  esac
fi

export CONFLUENCE_CONFIG_DIR="$resolved_dir"
exec confluence "$@"
