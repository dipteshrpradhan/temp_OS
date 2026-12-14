#!/usr/bin/env bash
# ARENA OS - Switch between Dedicated Gaming Shell and KDE Plasma Desktop
# Manages session transitions, KDE Plasma configuration, and wallpaper/theme staging

set -euo pipefail

TARGET_MODE="${1:-toggle}"
CURRENT_USER="${SUDO_USER:-gamer}"
USER_HOME="/var/home/${CURRENT_USER}"

echo "=== ARENA OS Session Switcher ==="
echo "Target Mode: ${TARGET_MODE} | User: ${CURRENT_USER}"

CURRENT_DESKTOP="${XDG_CURRENT_DESKTOP:-ARENA}"

if [ "$TARGET_MODE" = "desktop" ] || [ "$TARGET_MODE" = "toggle" -a "$CURRENT_DESKTOP" = "ARENA" ]; then
    echo "Switching to KDE Plasma Desktop Mode (Crimson & Obsidian Theme)..."

    # 1. Ensure Crimson Wallpaper and Theme are linked for user 'gamer'
    mkdir -p "${USER_HOME}/.local/share/wallpapers/arena"
    mkdir -p "${USER_HOME}/.local/share/color-schemes"
    mkdir -p "${USER_HOME}/Desktop"

    if [ -f /usr/share/arena-ui/desktop/wallpaper/arena-crimson-4k.png ]; then
        cp /usr/share/arena-ui/desktop/wallpaper/arena-crimson-4k.png "${USER_HOME}/.local/share/wallpapers/arena/wallpaper.png" || true
    fi

    if [ -f /usr/share/arena-ui/desktop/theme/ArenaCrimson.colors ]; then
        cp /usr/share/arena-ui/desktop/theme/ArenaCrimson.colors "${USER_HOME}/.local/share/color-schemes/ArenaCrimson.colors" || true
    fi

    # 2. Stage required desktop shortcuts onto the Desktop surface
    for sc in return-to-gaming-mode.desktop arena-terminal.desktop arena-browser.desktop arena-games.desktop; do
        if [ -f "/usr/share/arena-ui/desktop/shortcuts/${sc}" ]; then
            cp "/usr/share/arena-ui/desktop/shortcuts/${sc}" "${USER_HOME}/Desktop/${sc}"
            chmod +x "${USER_HOME}/Desktop/${sc}"
        fi
    done

    chown -R 1000:1000 "${USER_HOME}/Desktop" "${USER_HOME}/.local" || true

    # 3. Stop Gamescope UI Shell service
    if systemctl is-active --quiet arena-ui.service 2>/dev/null; then
        systemctl stop arena-ui.service
    fi

    # 4. Start KDE Plasma Wayland session
    if [ -f /usr/share/wayland-sessions/plasma.desktop ] || command -v startplasma-wayland >/dev/null 2>&1; then
        echo "Launching KDE Plasma Wayland..."
        systemctl start sddm.service || exec dbus-run-session startplasma-wayland
    elif command -v startplasma-x11 >/dev/null 2>&1; then
        echo "Launching KDE Plasma X11..."
        exec startplasma-x11
    else
        echo "Notice: KDE Plasma not detected. Launching generic desktop session..."
        systemctl start gdm.service sddm.service lightdm.service 2>/dev/null || true
    fi

elif [ "$TARGET_MODE" = "gaming" ] || [ "$TARGET_MODE" = "toggle" ]; then
    echo "Switching back to ARENA Dedicated Gaming UI..."
    # Stop display managers if active
    systemctl stop sddm.service gdm.service lightdm.service 2>/dev/null || true
    systemctl restart arena-ui.service
fi
