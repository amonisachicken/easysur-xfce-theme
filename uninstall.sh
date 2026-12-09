#!/usr/bin/env bash
# Remove the installed EasySur XFCE themes.
REPO_DIR="$(dirname "$(readlink -m "${0}")")"
exec "${REPO_DIR}/install.sh" --uninstall "$@"
