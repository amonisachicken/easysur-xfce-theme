# shellcheck shell=bash
#
# EasySur XFCE Theme — shared shell helpers.
#
# This file is sourced by install.sh and tweaks.sh.  Keep it free of side
# effects beyond defining variables and functions.

set -Eeo pipefail

if [[ -z "${REPO_DIR:-}" ]]; then
  echo "ERROR: REPO_DIR is not set" >&2
  exit 1
fi

if [[ -n "${EASYSUR_XFCE_SOURCE:-}" ]]; then
  echo "ERROR: lib-core.sh is already sourced" >&2
  exit 1
fi
EASYSUR_XFCE_SOURCE="lib-core.sh"

#------------------------------------------------------------------------------
# System
#------------------------------------------------------------------------------

if [[ -n "${SUDO_USER:-}" ]]; then
  MY_USERNAME="${SUDO_USER}"
elif [[ -n "${USER:-}" ]]; then
  MY_USERNAME="${USER}"
else
  MY_USERNAME="$(id -un)"
fi
MY_HOME="$(getent passwd "${MY_USERNAME}" | cut -d: -f6)"
[[ -n "${MY_HOME}" ]] || MY_HOME="${HOME}"

has_command() {
  command -v "$1" &>/dev/null
}

if [[ "$(uname -s)" =~ BSD|Darwin ]]; then
  SED_OPT=(-i '')
else
  SED_OPT=(-i)
fi

#------------------------------------------------------------------------------
# Theme variants
#------------------------------------------------------------------------------

THEME_SRC_DIR="${REPO_DIR}/src"

THEME_NAME="EasySur"

COMMAND_COLOR_VARIANTS=('light' 'dark')
COLOR_VARIANTS=('Light' 'Dark')
OPACITY_VARIANTS=('normal' 'solid')
ALT_VARIANTS=('normal' 'alt')
THEME_VARIANTS=('default' 'blue' 'purple' 'pink' 'red' 'orange' 'yellow' 'green' 'grey')
SCHEME_VARIANTS=('standard' 'nord')

# Defaults
dest="$(
  if [[ "${EUID}" -eq 0 ]]; then
    echo "/usr/share/themes"
  else
    echo "${MY_HOME}/.local/share/themes"
  fi
)"
name="${THEME_NAME}"
colors=("${COLOR_VARIANTS[@]}")
opacities=('normal')
alts=('normal')
themes=('default')
schemes=('standard')

libadwaita='false'
apply_theme='false'
install_terminal='true'
has_any_error='false'
need_help='false'
uninstall='false'

#------------------------------------------------------------------------------
# Destination helpers
#------------------------------------------------------------------------------

data_home() {
  echo "${XDG_DATA_HOME:-${MY_HOME}/.local/share}"
}

terminal_scheme_dir() {
  if [[ "${EUID}" -eq 0 ]]; then
    echo "/usr/share/xfce4/terminal/colorschemes"
  else
    echo "$(data_home)/xfce4/terminal/colorschemes"
  fi
}

# Turn an option value into the suffix used in theme directory names.
destify() {
  case "${1}" in
    normal|default|standard|'') echo "" ;;
    *) echo "-${1}" ;;
  esac
}

theme_dir_name() {
  local color="${1}" opacity="${2}" alt="${3}" theme="${4}" scheme="${5}"
  echo "${name}$(destify "${color}")$(destify "${opacity}")$(destify "${alt}")$(destify "${theme}")$(destify "${scheme}")"
}

#------------------------------------------------------------------------------
# Output
#------------------------------------------------------------------------------

c_default=$'\033[0m'
c_blue=$'\033[1;34m'
c_magenta=$'\033[1;35m'
c_cyan=$'\033[1;36m'
c_green=$'\033[1;32m'
c_red=$'\033[1;31m'
c_yellow=$'\033[1;33m'

prompt() {
  case "${1}" in
    -s) echo -e "  ${c_green}${2}${c_default}" ;;
    -e) echo -e "  ${c_red}${2}${c_default}" ;;
    -w) echo -e "  ${c_yellow}${2}${c_default}" ;;
    -i) echo -e "  ${c_cyan}${2}${c_default}" ;;
    -t) echo -e "  ${c_magenta}${2}${c_default}" ;;
  esac
}

helpify_title() {
  printf "${c_cyan}%s${c_blue}%s ${c_green}%s \n" " Usage: " "$0" "[OPTION]"
}

helpify() {
  printf "  ${c_blue}%s ${c_green}%s\n ${c_magenta}%s. ${c_cyan}%s\n\n${c_default}" "${1}" "${2}" "${3}" "${4}"
}

#------------------------------------------------------------------------------
# Validation
#------------------------------------------------------------------------------

in_list() {
  local needle="${1}"; shift
  local item
  for item in "$@"; do
    [[ "${item}" == "${needle}" ]] && return 0
  done
  return 1
}

require_value() {
  local option="${1}"
  if [[ -z "${2:-}" || "${2}" == -* ]]; then
    prompt -e "ERROR: '${option}' requires a value."
    has_any_error='true'
    return 1
  fi
  return 0
}

require_choice() {
  local option="${1}" value="${2}"; shift 2
  if ! in_list "${value}" "$@"; then
    prompt -e "ERROR: invalid value '${value}' for '${option}' (expected: $*)"
    has_any_error='true'
    return 1
  fi
  return 0
}
