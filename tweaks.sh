#!/usr/bin/env bash

# EasySur XFCE Theme — apply helpers for a running XFCE session.

set -Eeo pipefail

REPO_DIR="$(dirname "$(readlink -m "${0}")")"
readonly REPO_DIR

# shellcheck source=libs/lib-core.sh
source "${REPO_DIR}/libs/lib-core.sh"
# shellcheck source=libs/lib-install.sh
source "${REPO_DIR}/libs/lib-install.sh"

usage() {
  helpify_title
  helpify "-a, --apply"   "[light|dark]" "  Apply EasySur GTK and XFWM4 themes"       "Default is 'light'"
  helpify "-t, --terminal" "[light|dark]" "  Apply the EasySur xfce4-terminal palette" "Default is 'light'"
  helpify "-b, --buttons" ""              "  Put close/minimize/maximize on the left"  "macOS-style traffic lights"
  helpify "-h, --help"    ""              "  Show this help"                           ""
}

apply_theme='false'
apply_terminal='false'
apply_buttons='false'
color='light'

while [[ $# -gt 0 ]]; do
  case "${1}" in
    -a|--apply)
      apply_theme='true'
      if [[ "${2:-}" == 'light' || "${2:-}" == 'dark' ]]; then color="${2}"; shift; fi
      shift ;;
    -t|--terminal)
      apply_terminal='true'
      if [[ "${2:-}" == 'light' || "${2:-}" == 'dark' ]]; then color="${2}"; shift; fi
      shift ;;
    -b|--buttons)
      apply_buttons='true'; shift ;;
    -h|--help)
      echo; usage; echo; exit 0 ;;
    *)
      prompt -e "ERROR: unrecognized option '${1}'."; echo; usage; echo; exit 1 ;;
  esac
done

if [[ "${apply_theme}" == 'false' && "${apply_terminal}" == 'false' && "${apply_buttons}" == 'false' ]]; then
  usage; exit 1
fi

color_title="${color^}"

if [[ "${apply_theme}" == 'true' ]]; then
  apply_to_session "EasySur-${color_title}"
fi

if [[ "${apply_terminal}" == 'true' ]]; then
  apply_terminal_scheme "${color_title}"
fi

if [[ "${apply_buttons}" == 'true' ]]; then
  if has_command xfconf-query; then
    xfconf-query -c xfwm4 -p /general/button_layout -s 'CHM|' 2>/dev/null || true
    prompt -s "Window buttons: close, minimize, maximize on the left (macOS style)"
    prompt -i "If the decoration did not change, run: xfwm4 --replace &"
  else
    prompt -e "xfconf-query not found."
  fi
fi
