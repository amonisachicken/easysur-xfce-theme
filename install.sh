#!/usr/bin/env bash

# EasySur XFCE Theme installer.
#
# WARNING: keep this script working-directory independent: always reference
# files through ${REPO_DIR}.

set -Eeo pipefail

REPO_DIR="$(dirname "$(readlink -m "${0}")")"
readonly REPO_DIR

# shellcheck source=libs/lib-core.sh
source "${REPO_DIR}/libs/lib-core.sh"
# shellcheck source=libs/lib-install.sh
source "${REPO_DIR}/libs/lib-install.sh"

usage() {
  helpify_title
  helpify "-d, --dest"     "DIR"                                                  "  Set destination theme directory"          "Default is '${dest}'"
  helpify "-n, --name"     "NAME"                                                 "  Set theme name"                           "Default is '${THEME_NAME}'"
  helpify "-c, --color"    "[$(IFS='|'; echo "${COMMAND_COLOR_VARIANTS[*]}")]"     "  Set color variant"                        "Repeatable. Default is all"
  helpify "-o, --opacity"  "[$(IFS='|'; echo "${OPACITY_VARIANTS[*]}")]"           "  Set opacity variant"                      "Repeatable. Default is 'normal'"
  helpify "-a, --alt"      "[$(IFS='|'; echo "${ALT_VARIANTS[*]}")]"               "  Set window control button variant"        "Repeatable. Default is 'normal'"
  helpify "-t, --theme"    "[$(IFS='|'; echo "${THEME_VARIANTS[*]}")]"             "  Set accent color"                         "Repeatable. Default is 'default'"
  helpify "-s, --scheme"   "[$(IFS='|'; echo "${SCHEME_VARIANTS[*]}")]"            "  Set color scheme"                         "Repeatable. Default is 'standard'"
  helpify "-l, --libadwaita" ""                                                    "  Install the GTK 4 theme for libadwaita"   "Installs into ~/.config/gtk-4.0"
  helpify "--apply"        ""                                                      "  Apply the installed theme to this XFCE session" ""
  helpify "--no-terminal"  ""                                                      "  Do not install xfce4-terminal color schemes" ""
  helpify "-u, --uninstall" ""                                                     "  Remove the installed EasySur themes"       ""
  helpify "-h, --help"     ""                                                      "  Show this help"                            ""
}

#------------------------------------------------------------------------------
# Parse arguments
#------------------------------------------------------------------------------

color_seen='false'; opacity_seen='false'; alt_seen='false'
theme_seen='false'; scheme_seen='false'

while [[ $# -gt 0 ]]; do
  case "${1}" in
    -d|--dest)
      require_value "${1}" "${2:-}" && dest="${2}" && shift 2 || shift ;;
    -n|--name)
      require_value "${1}" "${2:-}" && name="${2}" && shift 2 || shift ;;
    -c|--color)
      require_value "${1}" "${2:-}" || { shift; continue; }
      require_choice "${1}" "${2}" "${COMMAND_COLOR_VARIANTS[@]}" || { shift 2; continue; }
      [[ "${color_seen}" == 'true' ]] || { colors=(); color_seen='true'; }
      colors+=("${2^}"); shift 2 ;;
    -o|--opacity)
      require_value "${1}" "${2:-}" || { shift; continue; }
      require_choice "${1}" "${2}" "${OPACITY_VARIANTS[@]}" || { shift 2; continue; }
      [[ "${opacity_seen}" == 'true' ]] || { opacities=(); opacity_seen='true'; }
      opacities+=("${2}"); shift 2 ;;
    -a|--alt)
      require_value "${1}" "${2:-}" || { shift; continue; }
      require_choice "${1}" "${2}" "${ALT_VARIANTS[@]}" || { shift 2; continue; }
      [[ "${alt_seen}" == 'true' ]] || { alts=(); alt_seen='true'; }
      alts+=("${2}"); shift 2 ;;
    -t|--theme)
      require_value "${1}" "${2:-}" || { shift; continue; }
      require_choice "${1}" "${2}" "${THEME_VARIANTS[@]}" || { shift 2; continue; }
      [[ "${theme_seen}" == 'true' ]] || { themes=(); theme_seen='true'; }
      themes+=("${2}"); shift 2 ;;
    -s|--scheme)
      require_value "${1}" "${2:-}" || { shift; continue; }
      require_choice "${1}" "${2}" "${SCHEME_VARIANTS[@]}" || { shift 2; continue; }
      [[ "${scheme_seen}" == 'true' ]] || { schemes=(); scheme_seen='true'; }
      schemes+=("${2}"); shift 2 ;;
    -l|--libadwaita)
      libadwaita='true'; shift ;;
    --apply)
      apply_theme='true'; shift ;;
    --no-terminal)
      install_terminal='false'; shift ;;
    -u|--uninstall)
      uninstall='true'; shift ;;
    -h|--help)
      need_help='true'; shift ;;
    *)
      prompt -e "ERROR: unrecognized option '${1}'."
      has_any_error='true'; shift ;;
  esac
done

if [[ "${need_help}" == 'true' ]]; then
  echo; usage; echo
  [[ "${has_any_error}" == 'true' ]] && exit 1 || exit 0
fi

if [[ "${has_any_error}" == 'true' ]]; then
  echo; prompt -i "Try '$0 --help' for more information."; echo; exit 1
fi

if [[ ! "${name}" =~ ^[A-Za-z0-9._-]+$ ]]; then
  prompt -e "ERROR: the theme name may only contain letters, digits, '.', '_' and '-'."
  exit 1
fi

#------------------------------------------------------------------------------
# Uninstall
#------------------------------------------------------------------------------

if [[ "${uninstall}" == 'true' ]]; then
  prompt -i "Removing '${name}' themes from '${dest}'..."
  remove_themes
  remove_terminal_schemes
  prompt -s "Done."
  exit 0
fi

#------------------------------------------------------------------------------
# Install
#------------------------------------------------------------------------------

check_dependencies

echo
prompt -t "EasySur XFCE Theme"
prompt -i "GTK 3/4 + GTK 2 + XFWM4"
prompt -i "Color variants   : $(IFS=';'; echo "${colors[*]}")"
prompt -i "Opacity variants : $(IFS=';'; echo "${opacities[*]}")"
prompt -i "Alt variants     : $(IFS=';'; echo "${alts[*]}")"
prompt -i "Accent variants  : $(IFS=';'; echo "${themes[*]}")"
prompt -i "Scheme variants  : $(IFS=';'; echo "${schemes[*]}")"
prompt -i "Destination      : ${dest}"
echo

mkdir -p "${dest}"

for opacity in "${opacities[@]}"; do
  for theme in "${themes[@]}"; do
    for scheme in "${schemes[@]}"; do
      reset_sass_temps
      configure_gtk_base "${opacity}" "${theme}" "${scheme}"
      for color in "${colors[@]}"; do
        for alt in "${alts[@]}"; do
          install_theme "${color}" "${opacity}" "${alt}" "${theme}" "${scheme}"
        done
      done
    done
  done
done

install_terminal_schemes

if [[ "${libadwaita}" == 'true' ]]; then
  install_libadwaita "${colors[0]}" "${themes[0]}" "${schemes[0]}"
fi

if [[ "${apply_theme}" == 'true' ]]; then
  apply_to_session "$(theme_dir_name "${colors[0]}" "${opacities[0]}" "${alts[0]}" "${themes[0]}" "${schemes[0]}")"
fi

# Clean up generated SCSS option files.
rm -f "${THEME_SRC_DIR}/sass/_gtk-base-temp.scss" "${THEME_SRC_DIR}/sass/_theme-options-temp.scss"

echo
prompt -s "Done! Select '$(theme_dir_name "${colors[0]}" "${opacities[0]}" "${alts[0]}" "${themes[0]}" "${schemes[0]}")' in XFCE Settings → Appearance and Window Manager."
echo
