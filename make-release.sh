#!/usr/bin/env bash
# Build a release tarball with pre-built Light and Dark XFCE themes.
set -Eeo pipefail

REPO_DIR="$(dirname "$(readlink -m "${0}")")"
readonly REPO_DIR
VERSION="$(cat "${REPO_DIR}/VERSION")"

OUTPUT_DIR="${REPO_DIR}/release"
THEMES_DIR="${OUTPUT_DIR}/themes"
ARCHIVE="${OUTPUT_DIR}/EasySur-XFCE-v${VERSION}-themes.tar.xz"
TERMINAL_ARCHIVE="${OUTPUT_DIR}/EasySur-XFCE-v${VERSION}-terminal.tar.xz"

rm -rf "${THEMES_DIR}"
mkdir -p "${THEMES_DIR}"

"${REPO_DIR}/install.sh" \
  -d "${THEMES_DIR}" \
  -c light -c dark \
  -s standard \
  --no-terminal

tar -cJf "${ARCHIVE}" -C "${THEMES_DIR}" .
tar -cJf "${TERMINAL_ARCHIVE}" -C "${REPO_DIR}/src/main/xfce/xfce4-terminal" easysur-light.theme easysur-dark.theme

{
  echo "EasySur XFCE Theme v${VERSION}"
  echo
  echo "Built: $(date -u '+%Y-%m-%dT%H:%M:%SZ')"
  echo "Variants: Light, Dark (normal opacity, standard scheme)"
  echo "Includes: GTK 2/3/4 and XFWM4 1x/1.5x/2x"
  echo
  echo "Themes:   $(basename "${ARCHIVE}")"
  echo "Terminal: $(basename "${TERMINAL_ARCHIVE}")"
} > "${OUTPUT_DIR}/release-info.txt"

echo "Created ${ARCHIVE}"
echo "Created ${TERMINAL_ARCHIVE}"
