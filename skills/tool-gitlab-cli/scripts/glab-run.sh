#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
skill_dir="$(cd "$script_dir/.." && pwd -P)"
skills_glab_dir="$skill_dir/.glab"
xdg_glab_dir="${XDG_CONFIG_HOME:-$HOME/.config}/glab-cli"

if ! command -v glab >/dev/null 2>&1 && [[ -x /opt/homebrew/bin/glab ]]; then
  export PATH="/opt/homebrew/bin:$PATH"
fi

usage() {
  cat <<'EOF'
Usage:
  glab-run.sh --list
  glab-run.sh --add <instance-name> [--hostname <host>] [--config-dir <path>] [--force]
  glab-run.sh <instance-name> <glab-args...>

Config Search Order:
  1. $GLAB_CONFIG_DIR
  2. <skills-repo>/skills/tool-gitlab-cli/.glab (default for --add)
  3. ${XDG_CONFIG_HOME:-$HOME/.config}/glab-cli (user config fallback)

Options:
  --list                     등록된 GitLab 인스턴스 목록, 호스트, 토큰(.env) 존재 여부 확인
  --add <instance-name>      새 GitLab 인스턴스 설정(.env) 추가
  --hostname <host>          GitLab 호스트명 또는 URL 지정 (기본: gitlab.com)
  --config-dir <path>        별도 설정 디렉터리에 저장 (--add와 함께 사용)
  --force                    기존 설정 파일(.env) 덮어쓰기 허용 (--add와 함께 사용)
  -h, --help                 도움말 출력

Examples:
  glab-run.sh --add personal --hostname gitlab.com
  glab-run.sh --add corp --hostname gitlab.company.com
  glab-run.sh --list
  glab-run.sh corp auth status
  glab-run.sh corp repo list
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
  if [[ -n "${GLAB_CONFIG_DIR:-}" ]]; then
    printf '%s\n' "$GLAB_CONFIG_DIR"
    return
  fi
  printf '%s\n' "$skills_glab_dir"
  if [[ "$xdg_glab_dir" != "$skills_glab_dir" ]]; then
    printf '%s\n' "$xdg_glab_dir"
  fi
}

list_configs() {
  local found=0 dir file host
  while IFS= read -r dir; do
    [[ -d "$dir" ]] || continue
    for file in "$dir"/*.env; do
      [[ -f "$file" ]] || continue
      found=1
      host="$(grep -E '^GITLAB_HOST=' "$file" 2>/dev/null | head -n 1 | sed 's/^GITLAB_HOST=//' | tr -d "\"'" || true)"
      printf '%s\t%s\tenv:있음\n' "$file" "${host:-gitlab.com}"
    done
    if [[ -f "$dir/config.yml" ]]; then
      found=1
      printf '%s\t(config.yml)\n' "$dir/config.yml"
    fi
  done < <(search_dirs)

  if (( found == 0 )); then
    echo "등록된 GitLab 설정 파일이 없습니다. 확인한 경로:"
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

  local hostname="" config_dir="" force=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --hostname)
        shift
        hostname="${1:-}"
        [[ -n "$hostname" ]] || { echo "오류: --hostname 뒤에 호스트명을 지정하세요." >&2; exit 1; }
        shift
        ;;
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
  elif [[ -n "${GLAB_CONFIG_DIR:-}" ]]; then
    dest_dir="$GLAB_CONFIG_DIR"
  else
    dest_dir="$skills_glab_dir"
  fi

  mkdir -p "$dest_dir"
  chmod 700 "$dest_dir"

  local env_file="$dest_dir/${instance_name}.env"
  if [[ -f "$env_file" && "$force" -ne 1 ]]; then
    echo "오류: 이미 설정 파일이 존재합니다: $env_file (덮어쓰려면 --force 사용)" >&2
    exit 1
  fi

  if [[ -z "$hostname" ]]; then
    if [[ -t 0 ]]; then
      read -rp "GitLab 호스트명 또는 URL을 입력하세요 (예: gitlab.company.com 또는 https://gitlab.company.com, 기본: gitlab.com): " hostname
    fi
    hostname="${hostname:-gitlab.com}"
  fi

  local token="${GITLAB_TOKEN:-}"
  if [[ -z "$token" && -t 0 ]]; then
    read -rsp "GitLab Personal Access Token을 입력하세요 (입력 내용은 표시되지 않음): " token
    echo
  fi

  if [[ -z "$token" ]]; then
    echo "오류: 토큰이 비어 있습니다. GITLAB_TOKEN을 export하거나 대화형 터미널에서 입력하세요." >&2
    exit 1
  fi

  printf 'GITLAB_HOST=%q\nGITLAB_TOKEN=%q\n' "$hostname" "$token" > "$env_file"
  chmod 600 "$env_file"
  echo "GitLab 인스턴스 설정을 생성했습니다: $env_file"

  local self_path="$script_dir/$(basename "${BASH_SOURCE[0]}")"
  echo "실행 예시:"
  echo "  $self_path $instance_name auth status"
  echo "  $self_path $instance_name repo list"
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
  echo "오류: '$instance_name' GitLab 설정 파일을 찾을 수 없습니다." >&2
  echo "glab-run.sh --list 로 등록된 인스턴스를 확인하거나 --add로 추가하세요." >&2
  exit 1
fi

env_file="$resolved_dir/${instance_name}.env"
set -a
# shellcheck disable=SC1090
source "$env_file"
set +a

if ! command -v glab >/dev/null 2>&1; then
  echo "오류: glab 명령을 찾을 수 없습니다. scripts/install-glab.sh로 먼저 설치하세요." >&2
  exit 1
fi

export GLAB_CONFIG_DIR="$resolved_dir"
exec glab "$@"
