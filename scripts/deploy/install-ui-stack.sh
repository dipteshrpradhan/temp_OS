#!/usr/bin/env bash
# ARENA OS - Deploy UI, Telemetry, and Session Stack to a Running VM
# Run this inside the running ARENA OS VM (as root or via sudo)
# to install the UI shell, session service, and autostart configuration.

set -euo pipefail

echo "=========================================="
echo "  Deploying ARENA OS UI & Session Stack   "
echo "=========================================="

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# 1. Install Qt 6 and Gamescope runtime packages if missing
echo "[1/4] Checking required packages..."
MISSING_PKGS=()
for pkg in qt6-qtbase-gui qt6-qtdeclarative gamescope; do
    if ! rpm -q "$pkg" >/dev/null 2>&1; then
        MISSING_PKGS+=("$pkg")
    fi
done

if [ ${#MISSING_PKGS[@]} -gt 0 ]; then
    echo "Installing missing runtime packages: ${MISSING_PKGS[*]}..."
    dnf install -y --setopt=install_weak_deps=False "${MISSING_PKGS[@]}"
else
    echo "All runtime packages already present."
fi

# 2. Deploy UI shell files
echo "[2/4] Installing UI shell into /usr/share/arena-ui..."
mkdir -p /usr/share/arena-ui
cp -r "${REPO_ROOT}/src/ui/"* /usr/share/arena-ui/
chmod +x /usr/share/arena-ui/run-ui.sh

# 3. Deploy session launcher, desktop switcher, and systemd service
echo "[3/4] Installing session launcher and desktop switcher..."
cp "${REPO_ROOT}/src/session/arena-session.sh" /usr/bin/arena-session
chmod +x /usr/bin/arena-session

cp "${REPO_ROOT}/src/session/arena-switch-session.sh" /usr/bin/arena-switch-session
chmod +x /usr/bin/arena-switch-session

mkdir -p /usr/share/applications /var/home/gamer/Desktop
cp "${REPO_ROOT}/src/session/return-to-gaming-mode.desktop" /usr/share/applications/return-to-gaming-mode.desktop
cp "${REPO_ROOT}/src/session/return-to-gaming-mode.desktop" /var/home/gamer/Desktop/return-to-gaming-mode.desktop
chown 1000:1000 /var/home/gamer/Desktop/return-to-gaming-mode.desktop || true

cp "${REPO_ROOT}/src/session/arena-ui.service" /etc/systemd/system/arena-ui.service
mkdir -p /etc/systemd/system/getty@tty1.service.d
cp "${REPO_ROOT}/src/session/autologin.conf" /etc/systemd/system/getty@tty1.service.d/autologin.conf

# 4. Enable services
echo "[4/4] Enabling graphical target and arena-ui service..."
systemctl daemon-reload
systemctl set-default graphical.target
systemctl enable arena-ui.service

echo "=========================================="
echo "  SUCCESS: UI & Session Stack Deployed!   "
echo "  Start it now with: systemctl start arena-ui"
echo "  Or reboot the VM to boot directly to UI!"
echo "=========================================="
