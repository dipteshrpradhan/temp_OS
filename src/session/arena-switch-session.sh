#!/usr/bin/env bash
# ARENA OS - Switch between Dedicated Gaming Shell and Desktop Session
# Target: Desktop Mode switcher triggered from UI Status Bar or CLI

set -euo pipefail

TARGET_MODE="${1:-toggle}"

echo "=== ARENA OS Session Switcher ==="
echo "Requested target mode: ${TARGET_MODE}"

# Check current active session
CURRENT_DESKTOP="${XDG_CURRENT_DESKTOP:-ARENA}"

if [ "$TARGET_MODE" = "desktop" ] || [ "$TARGET_MODE" = "toggle" -a "$CURRENT_DESKTOP" = "ARENA" ]; then
    echo "Switching from ARENA Gaming Shell to Desktop Environment..."
    
    # 1. Stop the dedicated gaming session unit if running under systemd
    if systemctl is-active --quiet arena-ui.service 2>/dev/null; then
        systemctl stop arena-ui.service
    fi

    # 2. Check and start preferred desktop session (KDE Plasma Wayland / GNOME / XFCE)
    if [ -f /usr/share/wayland-sessions/plasma.desktop ] || command -v startplasma-wayland >/dev/null 2>&1; then
        echo "Launching KDE Plasma Wayland Desktop..."
        systemctl start sddm.service || exec dbus-run-session startplasma-wayland
    elif [ -f /usr/share/wayland-sessions/gnome.desktop ] || command -v gnome-session >/dev/null 2>&1; then
        echo "Launching GNOME Desktop..."
        systemctl start gdm.service || exec dbus-run-session gnome-session
    elif command -v startxfce4 >/dev/null 2>&1; then
        echo "Launching XFCE Desktop..."
        exec startxfce4
    else
        echo "Notice: No secondary desktop environment found installed."
        echo "Installing a lightweight desktop (e.g. Plasma Wayland or XFCE) is recommended for desktop mode."
        echo "Returning to terminal / arena session in 3 seconds..."
        sleep 3
        systemctl start arena-ui.service || true
    fi

elif [ "$TARGET_MODE" = "gaming" ] || [ "$TARGET_MODE" = "toggle" ]; then
    echo "Switching back to ARENA Dedicated Gaming UI..."
    # Stop display managers if active
    systemctl stop sddm.service gdm.service lightdm.service 2>/dev/null || true
    systemctl restart arena-ui.service
fi
