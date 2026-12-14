#!/usr/bin/env bash
# ARENA OS - Launch UI Shell
# Can be run under Gamescope or standalone Wayland / X11 session.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-wayland;xcb}"
export QML_IMPORT_PATH="${SCRIPT_DIR}:${SCRIPT_DIR}/components"

echo "=== Launching ARENA OS UI Shell ==="
echo "QML Root: ${SCRIPT_DIR}/Main.qml"

if command -v qml6 >/dev/null 2>&1; then
    exec qml6 "${SCRIPT_DIR}/Main.qml"
elif command -v qmlscene >/dev/null 2>&1; then
    exec qmlscene "${SCRIPT_DIR}/Main.qml"
else
    echo "ERROR: Neither 'qml6' nor 'qmlscene' found in PATH." >&2
    echo "Please ensure qt6-qtdeclarative is installed." >&2
    exit 1
fi
