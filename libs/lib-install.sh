# shellcheck shell=bash
#
# EasySur XFCE Theme — build and installation helpers.

if [[ -z "${EASYSUR_XFCE_SOURCE:-}" ]]; then
  # shellcheck source=lib-core.sh
  source "${REPO_DIR}/libs/lib-core.sh"
fi
EASYSUR_XFCE_SOURCE+=" lib-install.sh"

#------------------------------------------------------------------------------
# Dependencies
#------------------------------------------------------------------------------

check_dependencies() {
  if ! has_command sassc; then
    prompt -e "ERROR: 'sassc' is required to build the GTK stylesheets."
    prompt -i "Install it with your package manager, e.g. 'sudo pacman -S sassc',"
    prompt -i "'sudo apt install sassc' or 'sudo dnf install sassc'."
    exit 1
  fi
}

#------------------------------------------------------------------------------
# SCSS option files
#------------------------------------------------------------------------------

reset_sass_temps() {
  cp -f "${THEME_SRC_DIR}/sass/_gtk-base.scss" "${THEME_SRC_DIR}/sass/_gtk-base-temp.scss"
  cp -f "${THEME_SRC_DIR}/sass/_theme-options.scss" "${THEME_SRC_DIR}/sass/_theme-options-temp.scss"
}

configure_gtk_base() {
  local opacity="${1}" theme="${2}" scheme="${3}"

  if [[ "${opacity}" == 'solid' ]]; then
    sed "${SED_OPT[@]}" "s/\$trans: 'true';/\$trans: 'false';/" \
      "${THEME_SRC_DIR}/sass/_gtk-base-temp.scss"
  fi

  if [[ "${theme}" != 'default' ]]; then
    sed "${SED_OPT[@]}" "s/\$theme: 'default';/\$theme: '${theme}';/" \
      "${THEME_SRC_DIR}/sass/_gtk-base-temp.scss"
  fi

  if [[ "${scheme}" == 'nord' ]]; then
    sed "${SED_OPT[@]}" "s/\$scheme: 'standard';/\$scheme: 'nord';/" \
      "${THEME_SRC_DIR}/sass/_gtk-base-temp.scss"
    sed "${SED_OPT[@]}" "s/\$accent_type: 'default';/\$accent_type: 'fixed';/" \
      "${THEME_SRC_DIR}/sass/_gtk-base-temp.scss"
  fi
}

#------------------------------------------------------------------------------
# Theme build
#------------------------------------------------------------------------------

install_gtk_theme() {
  local color="${1}" target="${2}" alt="${3}" theme="${4}" scheme="${5}"

  mkdir -p "${target}/gtk-3.0" "${target}/gtk-4.0"

  sassc -t expanded "${THEME_SRC_DIR}/main/gtk-3.0/gtk-${color}.scss" "${target}/gtk-3.0/gtk.css"
  sassc -t expanded "${THEME_SRC_DIR}/main/gtk-3.0/gtk-Dark.scss"    "${target}/gtk-3.0/gtk-dark.css"
  sassc -t expanded "${THEME_SRC_DIR}/main/gtk-4.0/gtk-${color}.scss" "${target}/gtk-4.0/gtk.css"
  sassc -t expanded "${THEME_SRC_DIR}/main/gtk-4.0/gtk-Dark.scss"    "${target}/gtk-4.0/gtk-dark.css"

  for version in 3.0 4.0; do
    local gtk_dir="${target}/gtk-${version}"
    cp -r "${THEME_SRC_DIR}/assets/gtk/common-assets/assets" "${gtk_dir}/"
    cp -r "${THEME_SRC_DIR}/assets/gtk/common-assets/sidebar-assets/"*.png "${gtk_dir}/assets"
    cp -r "${THEME_SRC_DIR}/assets/gtk/scalable" "${gtk_dir}/assets"
    cp -r "${THEME_SRC_DIR}/assets/gtk/windows-assets/titlebutton$(destify "${alt}")$(destify "${scheme}")" \
      "${gtk_dir}/windows-assets"
    cp -f "${THEME_SRC_DIR}/assets/gtk/thumbnails/thumbnail-${color}$(destify "${theme}")$(destify "${scheme}").png" \
      "${gtk_dir}/thumbnail.png"
  done
}

install_gtk2_theme() {
  local color="${1}" target="${2}" theme="${3}" scheme="${4}"
  local scheme_suffix="$(destify "${scheme}")"
  local suffix="$(destify "${theme}")${scheme_suffix}"

  mkdir -p "${target}/gtk-2.0"
  cp -f "${THEME_SRC_DIR}/main/gtk-2.0/gtkrc-${color}${suffix}" "${target}/gtk-2.0/gtkrc"
  cp -f "${THEME_SRC_DIR}/main/gtk-2.0/menubar-toolbar-${color}.rc" "${target}/gtk-2.0/menubar-toolbar.rc"
  cp -r "${THEME_SRC_DIR}/main/gtk-2.0/common/"*.rc "${target}/gtk-2.0/"
  cp -r "${THEME_SRC_DIR}/assets/gtk-2.0/assets-common-${color}${scheme_suffix}" "${target}/gtk-2.0/assets"
  cp -r "${THEME_SRC_DIR}/assets/gtk-2.0/assets-${color}${suffix}/"*.png "${target}/gtk-2.0/assets"
}

install_xfwm4_theme() {
  local color="${1}" scheme="${2}" target="${3}"
  local suffix="$(destify "${scheme}")"

  mkdir -p "${target}/xfwm4"
  cp -f "${THEME_SRC_DIR}/assets/xfwm4/assets-${color}${suffix}/"*.png "${target}/xfwm4/"
  cp -f "${THEME_SRC_DIR}/main/xfwm4/themerc-${color}${suffix}" "${target}/xfwm4/themerc"

  # HiDPI artwork lives in sibling theme directories, matching the layout
  # used by xfwm4 and by WhiteSur.
  local scale_dir
  for scale_dir in hdpi xhdpi; do
    mkdir -p "${target}-${scale_dir}/xfwm4"
    cp -f "${THEME_SRC_DIR}/assets/xfwm4/assets-${color}${suffix}-${scale_dir}/"*.png \
      "${target}-${scale_dir}/xfwm4/"
    cp -f "${THEME_SRC_DIR}/main/xfwm4/themerc-${color}${suffix}" \
      "${target}-${scale_dir}/xfwm4/themerc"
  done
}

install_index_theme() {
  local target="${1}" theme_name="${2}"
  cat >"${target}/index.theme" <<EOF
[Desktop Entry]
Type=X-GNOME-Metatheme
Name=${theme_name}
Comment=EasySur — a softer, macOS 10.1x-inspired WhiteSur fork for XFCE
Encoding=UTF-8

[X-GNOME-Metatheme]
GtkTheme=${theme_name}
MetacityTheme=${theme_name}
ButtonLayout=close,minimize,maximize:menu
EOF
}

install_theme() {
  local color="${1}" opacity="${2}" alt="${3}" theme="${4}" scheme="${5}"
  local theme_name="$(theme_dir_name "${color}" "${opacity}" "${alt}" "${theme}" "${scheme}")"
  local target="${dest}/${theme_name}"

  rm -rf "${target}" "${target}-hdpi" "${target}-xhdpi"
  mkdir -p "${target}"

  install_gtk_theme  "${color}" "${target}" "${alt}" "${theme}" "${scheme}"
  install_gtk2_theme "${color}" "${target}" "${theme}" "${scheme}"
  install_xfwm4_theme "${color}" "${scheme}" "${target}"
  install_index_theme  "${target}" "${theme_name}"

  prompt -s "Installed ${theme_name} in '${target}'"
}

remove_themes() {
  local found=0
  local path
  shopt -s nullglob
  for path in "${dest}/${name}"*; do
    [[ -d "${path}" ]] || continue
    rm -rf "${path}"
    found=1
  done
  shopt -u nullglob

  if [[ "${found}" -eq 1 ]]; then
    prompt -s "Removed '${name}' themes from '${dest}'"
  else
    prompt -w "No '${name}' themes found in '${dest}'"
  fi
}

#------------------------------------------------------------------------------
# XFCE terminal color schemes
#------------------------------------------------------------------------------

install_terminal_schemes() {
  [[ "${install_terminal}" == 'true' ]] || return 0
  local dir="$(terminal_scheme_dir)"
  mkdir -p "${dir}"
  cp -f "${THEME_SRC_DIR}/main/xfce/xfce4-terminal/"*.theme "${dir}/"
  prompt -s "Installed xfce4-terminal color schemes in '${dir}'"
}

remove_terminal_schemes() {
  local dir="$(terminal_scheme_dir)"
  rm -f "${dir}/easysur-light.theme" "${dir}/easysur-dark.theme"
}

#------------------------------------------------------------------------------
# libadwaita (GTK 4)
#------------------------------------------------------------------------------

install_libadwaita() {
  local color="${1}" theme="${2}" scheme="${3}"
  local target="${MY_HOME}/.config/gtk-4.0"

  if [[ "${EUID}" -eq 0 ]]; then
    prompt -e "Do not run '--libadwaita' with sudo: it installs into the current user's ~/.config/gtk-4.0."
    return 1
  fi

  reset_sass_temps
  configure_gtk_base 'normal' "${theme}" "${scheme}"

  mkdir -p "${target}"
  rm -rf "${target}/"{gtk.css,gtk-dark.css,gtk-Light.css,gtk-Dark.css,assets,windows-assets}

  sassc -t expanded "${THEME_SRC_DIR}/main/gtk-4.0/gtk-Light.scss" "${target}/gtk-Light.css"
  sassc -t expanded "${THEME_SRC_DIR}/main/gtk-4.0/gtk-Dark.scss"  "${target}/gtk-Dark.css"
  ln -sf "${target}/gtk-${color}.css" "${target}/gtk.css"
  ln -sf "${target}/gtk-Dark.css"    "${target}/gtk-dark.css"

  cp -r "${THEME_SRC_DIR}/assets/gtk/common-assets/assets" "${target}/"
  cp -r "${THEME_SRC_DIR}/assets/gtk/common-assets/sidebar-assets/"*.png "${target}/assets"
  cp -r "${THEME_SRC_DIR}/assets/gtk/scalable" "${target}/assets"
  cp -r "${THEME_SRC_DIR}/assets/gtk/windows-assets/titlebutton$(destify "${scheme}")" \
    "${target}/windows-assets"

  prompt -s "Installed EasySur ${color} GTK 4 into '${target}' for libadwaita apps"
}

#------------------------------------------------------------------------------
# Applying the theme to the running XFCE session
#------------------------------------------------------------------------------

apply_to_session() {
  local theme_name="${1}"

  if ! has_command xfconf-query; then
    prompt -w "xfconf-query not found; skipping --apply."
    return 0
  fi

  if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then
    prompt -w "No DISPLAY/WAYLAND_DISPLAY; skipping --apply."
    return 0
  fi

  xfconf-query -c xsettings -p /Net/ThemeName -s "${theme_name}" 2>/dev/null || true
  xfconf-query -c xfwm4 -p /general/theme -s "${theme_name}" 2>/dev/null || true
  prompt -s "Applied '${theme_name}' to the current XFCE session"
  prompt -i "If the window frame did not change, run: xfwm4 --replace &"
}

apply_terminal_scheme() {
  local color="${1}"
  local fg bg cursor bold palette activity

  case "${color}" in
    Light)
      fg='#3d3d3d'; bg='#fbfbfb'; cursor='#3d3d3d'; bold='#1f1f1f'
      palette='#3d3d3d;#c0392b;#2e8b57;#b8860b;#3465a4;#8e44ad;#2aa198;#d0d0d0;#7a7a7a;#e74c3c;#27ae60;#d4a017;#4a90d9;#9b59b6;#48c9b0;#f5f5f5'
      activity='#f25056'
      ;;
    Dark)
      fg='#f5f5f5'; bg='#1e1e1e'; cursor='#f5f5f5'; bold='#ffffff'
      palette='#3d3d3d;#e9524a;#7ec36b;#e8c15a;#5b9bd5;#c678dd;#56b6c2;#d0d0d0;#7a7a7a;#ff6b5e;#98d982;#f0d264;#7fb3e8;#d99aef;#7fd4dd;#ffffff'
      activity='#e9524a'
      ;;
    *) return 1 ;;
  esac

  if ! has_command xfconf-query; then
    return 0
  fi

  local args=(-c xfce4-terminal)
  xfconf-query "${args[@]}" -p /color-foreground -n -t string -s "${fg}"
  xfconf-query "${args[@]}" -p /color-background -n -t string -s "${bg}"
  xfconf-query "${args[@]}" -p /color-cursor     -n -t string -s "${cursor}"
  xfconf-query "${args[@]}" -p /color-bold       -n -t string -s "${bold}"
  xfconf-query "${args[@]}" -p /color-palette    -n -t string -s "${palette}"
  xfconf-query "${args[@]}" -p /tab-activity-color -n -t string -s "${activity}"
  prompt -s "Applied the EasySur ${color} xfce4-terminal palette"
}
