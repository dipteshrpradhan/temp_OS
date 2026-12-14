#!/usr/bin/env bash
# ARENA OS - Launch Gamescope Compositor & UI Shell Session
# Target: DRM / KMS session launched under user 'gamer'

set -euo pipefail

UI_ROOT="/usr/share/arena-ui"
if [ ! -d "$UI_ROOT" ]; then
    # Fallback to local repo path if running during dev/testing
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    UI_ROOT="$(cd "${SCRIPT_DIR}/../ui" && pwd)"
fi

export XDG_SESSION_TYPE=wayland
export QT_QPA_PLATFORM="wayland;xcb"
export QML_IMPORT_PATH="${UI_ROOT}:${UI_ROOT}/components"

echo "=== Starting ARENA OS Compositor Session ==="
echo "UI Root: ${UI_ROOT}"

# Launch via gamescope micro-compositor (1080p target, 60Hz default)
if command -v gamescope >/dev/null 2>&1; then
    exec gamescope \
        -W 1920 -H 1080 -r 60 \
        --prefer-vk-device 0 \
        --fullscreen \
        -- \
        bash "${UI_ROOT}/run-ui.sh"
elif command -v cage >/dev/null 2>&1; then
    # Lightweight kiosk Wayland fallback if gamescope is not yet built
    exec cage -- bash "${UI_ROOT}/run-ui.sh"
else
    # Direct Weston/Wayland or standalone fallback
    echo "Warning: gamescope/cage not found; attempting direct UI execution..." >&2
    exec bash "${UI_ROOT}/run-ui.sh"
fi
