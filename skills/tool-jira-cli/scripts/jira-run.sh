#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
skill_dir="$(cd "$script_dir/.." && pwd -P)"
skills_jira_dir="$skill_dir/.jira"
xdg_jira_dir="${XDG_CONFIG_HOME:-$HOME/.config}/.jira"

if ! command -v jira >/dev/null 2>&1 && [[ -x /opt/homebrew/bin/jira ]]; then
  export PATH="/opt/homebrew/bin:$PATH"
fi

usage() {
  cat <<'EOF'
Usage:
  jira-run.sh --list
  jira-run.sh --add <instance-name> [--server <url>] [--auth-type <basic|bearer>] [--project <key>] [--board <name>] [--read-only] [--template] [--config-dir <path>] [--force]
  jira-run.sh <instance-name> <jira-args...>

Config Search Order:
  1. $JIRA_CONFIG_DIR
  2. <skills-repo>/skills/tool-jira-cli/.jira (default for --add)
  3. ${XDG_CONFIG_HOME:-$HOME/.config}/.jira (user config fallback)

Options:
  --list                     등록된 Jira 설정 파일 목록, 서버 URL, .env 존재 여부 확인
  --add <instance-name>      새 Jira 인스턴스 설정(.yml)과 토큰(.env) 추가
  --server <url>             Jira 서버 URL 또는 호스트명 (예: https://jira.company.com)
  --auth-type <basic|bearer> 인증 방식 지정 (Cloud/ID+PW: basic, 사내 PAT: bearer)
  --project <key>            기본 Jira 프로젝트 키 (jira init 프로젝트 목록을 건너뜀)
  --board <name>             기본 보드 이름
  --read-only                읽기 전용 모드 활성화 (JIRA_READ_ONLY=true)
  --template                 jira init 대신 빈 템플릿 YAML 파일 생성 (--add와 함께 사용)
  --config-dir <path>        별도 설정 디렉터리에 저장 (--add와 함께 사용)
  --force                    기존 설정 파일(.yml, .env) 덮어쓰기 허용 (--add와 함께 사용)
  -h, --help                 도움말 출력

Examples:
  jira-run.sh --add rnd --server https://jira.company.com --auth-type bearer --project PROJ
  jira-run.sh --add prod-ro --server https://jira.company.com --auth-type bearer --project PROJ --read-only
  jira-run.sh --add cloud --server https://company.atlassian.net --auth-type basic --project PROJ
  jira-run.sh --list
  jira-run.sh rnd me
  jira-run.sh rnd issue list --plain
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
  if [[ -n "${JIRA_CONFIG_DIR:-}" ]]; then
    printf '%s\n' "$JIRA_CONFIG_DIR"
    return
  fi
  printf '%s\n' "$skills_jira_dir"
  if [[ "$xdg_jira_dir" != "$skills_jira_dir" ]]; then
    printf '%s\n' "$xdg_jira_dir"
  fi
}

list_configs() {
  local found=0 dir file server env_file has_env
  while IFS= read -r dir; do
    [[ -d "$dir" ]] || continue
    for file in "$dir"/*.yml "$dir"/.config.yml; do
      [[ -f "$file" ]] || continue
      found=1
      server="$(grep -E '^server:' "$file" 2>/dev/null | head -n 1 | sed 's/^server:[[:space:]]*//' || true)"
      env_file="${file%.yml}.env"
      has_env="env:없음"
      [[ -f "$env_file" ]] && has_env="env:있음"
      printf '%s\t%s\t%s\n' "$file" "${server:-<server 미설정>}" "$has_env"
    done
  done < <(search_dirs)

  if (( found == 0 )); then
    echo "등록된 Jira 설정 파일이 없습니다. 확인한 경로:"
    search_dirs | sed 's/^/  - /'
  fi
}

resolve_instance_dir() {
  local name="$1" dir
  while IFS= read -r dir; do
    if [[ -f "$dir/${name}.yml" ]]; then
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

  local server_url="" auth_type="" project_key="" board_name="" read_only="false" use_template=0 force=0 config_dir=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --server)
        shift
        server_url="${1:-}"
        [[ -n "$server_url" ]] || { echo "오류: --server 뒤에 URL을 지정하세요." >&2; exit 1; }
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
      --project)
        shift
        project_key="${1:-}"
        [[ -n "$project_key" ]] || { echo "오류: --project 뒤에 프로젝트 키를 지정하세요." >&2; exit 1; }
        shift
        ;;
      --board)
        shift
        board_name="${1:-}"
        [[ -n "$board_name" ]] || { echo "오류: --board 뒤에 보드 이름을 지정하세요." >&2; exit 1; }
        shift
        ;;
      --read-only) read_only="true"; shift ;;
      --template) use_template=1; shift ;;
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
  elif [[ -n "${JIRA_CONFIG_DIR:-}" ]]; then
    dest_dir="$JIRA_CONFIG_DIR"
  else
    dest_dir="$skills_jira_dir"
  fi

  mkdir -p "$dest_dir"
  chmod 700 "$dest_dir"

  local target_file="$dest_dir/${instance_name}.yml"
  local env_file="$dest_dir/${instance_name}.env"

  if [[ ( -f "$target_file" || -f "$env_file" ) && "$force" -ne 1 ]]; then
    echo "오류: 이미 설정 파일이 존재합니다 ($target_file 또는 $env_file). 덮어쓰려면 --force를 사용하세요." >&2
    exit 1
  fi

  if [[ -z "$auth_type" ]]; then
    if [[ -t 0 ]]; then
      read -rp "인증 방식을 선택하세요 [1: basic (Cloud/ID+PW), 2: bearer (사내 PAT)] (기본 1): " auth_choice
      case "${auth_choice:-1}" in
        2|bearer) auth_type="bearer" ;;
        *) auth_type="basic" ;;
      esac
    else
      auth_type="basic"
    fi
  fi

  local token="${JIRA_API_TOKEN:-}"
  if [[ -z "$token" && -t 0 ]]; then
    read -rsp "Jira API 토큰(또는 PAT/비밀번호)을 입력하세요 (입력 내용은 표시되지 않음): " token
    echo
  fi

  if [[ -z "$token" && "$use_template" -ne 1 ]]; then
    echo "오류: 토큰이 비어 있습니다. JIRA_API_TOKEN을 export하거나 대화형 터미널에서 입력하세요." >&2
    exit 1
  fi

  if [[ -n "$token" || "$read_only" == "true" ]]; then
    {
      if [[ -n "$token" ]]; then
        printf 'JIRA_API_TOKEN=%q\nJIRA_AUTH_TYPE=%q\n' "$token" "$auth_type"
      fi
      if [[ "$read_only" == "true" ]]; then
        printf 'JIRA_READ_ONLY=true\n'
      fi
    } > "$env_file"
    chmod 600 "$env_file"
    echo "인스턴스 환경 파일을 생성했습니다: $env_file"
  fi

  if (( use_template == 1 )); then
    cat > "$target_file" <<'EOF'
installation: Local
server: https://jira.example.com
login: your-id-or-email
project:
  key: PROJ
  type: classic
EOF
    chmod 600 "$target_file"
    echo "템플릿 설정 파일을 생성했습니다: $target_file"
  else
    if ! command -v jira >/dev/null 2>&1; then
      echo "오류: jira 명령을 찾을 수 없습니다. 'brew install ankitpokhrel/jira-cli/jira-cli'로 먼저 설치하거나 --template 옵션을 사용하세요." >&2
      exit 1
    fi
    if [[ -z "$server_url" && -t 0 ]]; then
      read -rp "Jira 서버 URL을 입력하세요 (예: https://jira.company.com): " server_url
    fi
    [[ -n "$server_url" ]] || { echo "오류: Jira 서버 URL이 비어 있습니다. --server로 지정하세요." >&2; exit 1; }
    [[ "$server_url" == http://* || "$server_url" == https://* ]] || server_url="https://${server_url}"
    server_url="${server_url%/}"
    init_args=(init --server "$server_url")
    [[ -n "$project_key" ]] && init_args+=(--project "$project_key")
    [[ -n "$auth_type" ]] && init_args+=(--auth-type "$auth_type")
    [[ -n "$board_name" ]] && init_args+=(--board "$board_name")
    JIRA_CONFIG_FILE="$target_file" JIRA_API_TOKEN="$token" JIRA_AUTH_TYPE="$auth_type" jira "${init_args[@]}"
    [[ -f "$target_file" ]] && chmod 600 "$target_file"
    echo "Jira 설정 파일을 생성했습니다: $target_file"
  fi

  local self_path="$script_dir/$(basename "${BASH_SOURCE[0]}")"
  echo "실행 예시:"
  echo "  $self_path $instance_name me"
  echo "  $self_path $instance_name issue list --plain"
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
  echo "오류: '$instance_name' Jira 설정 파일을 찾을 수 없습니다." >&2
  echo "jira-run.sh --list 로 등록된 인스턴스를 확인하거나 --add로 추가하세요." >&2
  exit 1
fi

config_file="$resolved_dir/${instance_name}.yml"
env_file="$resolved_dir/${instance_name}.env"
outer_read_only="${JIRA_READ_ONLY:-}"

if [[ -f "$env_file" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "$env_file"
  set +a
fi

is_read_only_allowed() {
  local -a pos=()
  local skip_next=0 has_help=0 arg
  for arg in "$@"; do
    if (( skip_next == 1 )); then
      skip_next=0
      continue
    fi
    case "$arg" in
      -h|--help|--version|-v)
        has_help=1
        ;;
      -c|--config|-p|--project|-b|--board)
        skip_next=1
        ;;
      -*)
        ;;
      *)
        pos+=("$arg")
        ;;
    esac
  done

  local cmd1="${pos[0]:-}" cmd2="${pos[1]:-}"
  if [[ -z "$cmd1" ]]; then
    (( has_help == 1 ))
    return
  fi
  case "$cmd1" in
    help|version|me|open|serverinfo)
      return 0
      ;;
    board|project|release)
      [[ -z "$cmd2" || "$cmd2" == "list" || "$cmd2" == "ls" || "$cmd2" == "help" ]] && return 0
      (( has_help == 1 )) && [[ -z "$cmd2" ]] && return 0
      return 1
      ;;
    issue)
      [[ "$cmd2" == "list" || "$cmd2" == "ls" || "$cmd2" == "view" || "$cmd2" == "help" ]] && return 0
      (( has_help == 1 )) && [[ -z "$cmd2" ]] && return 0
      return 1
      ;;
    epic|sprint)
      [[ "$cmd2" == "list" || "$cmd2" == "ls" || "$cmd2" == "help" ]] && return 0
      (( has_help == 1 )) && [[ -z "$cmd2" ]] && return 0
      return 1
      ;;
    *)
      return 1
      ;;
  esac
}

if [[ "$outer_read_only" == "true" || "${JIRA_READ_ONLY:-false}" == "true" ]]; then
  if ! is_read_only_allowed "$@"; then
    echo "오류: JIRA_READ_ONLY=true 설정으로 인해 읽기 전용 외 명령('$*')이 차단되었습니다." >&2
    exit 1
  fi
fi

if ! command -v jira >/dev/null 2>&1; then
  echo "오류: jira 명령을 찾을 수 없습니다. 'brew install ankitpokhrel/jira-cli/jira-cli'로 먼저 설치하세요." >&2
  exit 1
fi

export JIRA_CONFIG_FILE="$config_file"
exec jira "$@"
