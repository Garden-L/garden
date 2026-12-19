#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
skill_dir="$(cd "$script_dir/.." && pwd -P)"
skills_gh_dir="$skill_dir/.gh"
xdg_gh_dir="${XDG_CONFIG_HOME:-$HOME/.config}/gh"

if ! command -v gh >/dev/null 2>&1 && [[ -x /opt/homebrew/bin/gh ]]; then
  export PATH="/opt/homebrew/bin:$PATH"
fi

usage() {
  cat <<'EOF'
Usage:
  gh-run.sh --list
  gh-run.sh --add <instance-name> [--hostname <host>] [--config-dir <path>] [--force]
  gh-run.sh <instance-name> <gh-args...>

Config Search Order:
  1. $GH_CONFIG_DIR
  2. <skills-repo>/skills/tool-github-cli/.gh (default for --add)
  3. ${XDG_CONFIG_HOME:-$HOME/.config}/gh (user config fallback)

Options:
  --list                     등록된 GitHub 인스턴스 목록, 호스트, 토큰(.env) 존재 여부 확인
  --add <instance-name>      새 GitHub 인스턴스 설정(.env) 추가
  --hostname <host>          GitHub 호스트명 지정 (https:// 제외, 예: github.company.com, 기본: github.com)
  --config-dir <path>        별도 설정 디렉터리에 저장 (--add와 함께 사용)
  --force                    기존 설정 파일(.env) 덮어쓰기 허용 (--add와 함께 사용)
  -h, --help                 도움말 출력

Examples:
  gh-run.sh --add personal --hostname github.com
  gh-run.sh --add corp --hostname github.company.com
  gh-run.sh --list
  gh-run.sh corp auth status
  gh-run.sh corp repo list --limit 10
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
  if [[ -n "${GH_CONFIG_DIR:-}" ]]; then
    printf '%s\n' "$GH_CONFIG_DIR"
    return
  fi
  printf '%s\n' "$skills_gh_dir"
  if [[ "$xdg_gh_dir" != "$skills_gh_dir" ]]; then
    printf '%s\n' "$xdg_gh_dir"
  fi
}

list_configs() {
  local found=0 dir file host
  while IFS= read -r dir; do
    [[ -d "$dir" ]] || continue
    for file in "$dir"/*.env; do
      [[ -f "$file" ]] || continue
      found=1
      host="$(grep -E '^GH_HOST=' "$file" 2>/dev/null | head -n 1 | sed 's/^GH_HOST=//' | tr -d "\"'" || true)"
      printf '%s\t%s\tenv:있음\n' "$file" "${host:-github.com}"
    done
    if [[ -f "$dir/hosts.yml" ]]; then
      found=1
      printf '%s\t(hosts.yml)\n' "$dir/hosts.yml"
    fi
  done < <(search_dirs)

  if (( found == 0 )); then
    echo "등록된 GitHub 설정 파일이 없습니다. 확인한 경로:"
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
  elif [[ -n "${GH_CONFIG_DIR:-}" ]]; then
    dest_dir="$GH_CONFIG_DIR"
  else
    dest_dir="$skills_gh_dir"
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
      read -rp "GitHub 호스트명을 입력하세요 (https:// 없이 도메인만 입력, 예: github.company.com, 기본: github.com): " hostname
    fi
    hostname="${hostname:-github.com}"
  fi
  hostname="${hostname#https://}"
  hostname="${hostname#http://}"
  hostname="${hostname%%/*}"

  local token="${GH_TOKEN:-${GH_ENTERPRISE_TOKEN:-}}"
  if [[ -z "$token" && -t 0 ]]; then
    read -rsp "GitHub Personal Access Token을 입력하세요 (입력 내용은 표시되지 않음): " token
    echo
  fi

  if [[ -z "$token" ]]; then
    echo "오류: 토큰이 비어 있습니다. GH_TOKEN을 export하거나 대화형 터미널에서 입력하세요." >&2
    exit 1
  fi

  if [[ "$hostname" == "github.com" ]]; then
    printf 'GH_HOST=%q\nGH_TOKEN=%q\n' "$hostname" "$token" > "$env_file"
  else
    printf 'GH_HOST=%q\nGH_TOKEN=%q\nGH_ENTERPRISE_TOKEN=%q\n' "$hostname" "$token" "$token" > "$env_file"
  fi
  chmod 600 "$env_file"
  echo "GitHub 인스턴스 설정을 생성했습니다: $env_file"

  local self_path="$script_dir/$(basename "${BASH_SOURCE[0]}")"
  echo "실행 예시:"
  echo "  $self_path $instance_name auth status"
  echo "  $self_path $instance_name repo list --limit 10"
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
  echo "오류: '$instance_name' GitHub 설정 파일을 찾을 수 없습니다." >&2
  echo "gh-run.sh --list 로 등록된 인스턴스를 확인하거나 --add로 추가하세요." >&2
  exit 1
fi

env_file="$resolved_dir/${instance_name}.env"
set -a
# shellcheck disable=SC1090
source "$env_file"
set +a

if ! command -v gh >/dev/null 2>&1; then
  echo "오류: gh 명령을 찾을 수 없습니다. scripts/install-gh.sh로 먼저 설치하세요." >&2
  exit 1
fi

export GH_CONFIG_DIR="$resolved_dir"
exec gh "$@"
