#!/usr/bin/env bash
# ARENA OS - Deploy UI, Desktop Mode, and Session Stack to a Running VM
# Run this inside the running ARENA OS VM (as root or via sudo)

set -euo pipefail

echo "======================================================"
echo "  Deploying ARENA OS Full Shell & Desktop Stack       "
echo "======================================================"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# 1. Install Qt 6, Gamescope, and KDE Plasma packages if missing
echo "[1/4] Checking required packages..."
MISSING_PKGS=()
for pkg in qt6-qtbase-gui qt6-qtdeclarative gamescope plasma-workspace-wayland; do
    if ! rpm -q "$pkg" >/dev/null 2>&1; then
        MISSING_PKGS+=("$pkg")
    fi
done

if [ ${#MISSING_PKGS[@]} -gt 0 ]; then
    echo "Installing missing packages: ${MISSING_PKGS[*]}..."
    dnf install -y --setopt=install_weak_deps=False "${MISSING_PKGS[@]}" || true
else
    echo "All core runtime packages already present."
fi

# 2. Deploy UI shell and Desktop theme files
echo "[2/4] Installing UI and Desktop Mode files into /usr/share/arena-ui..."
mkdir -p /usr/share/arena-ui/desktop
cp -r "${REPO_ROOT}/src/ui/"* /usr/share/arena-ui/
cp -r "${REPO_ROOT}/src/desktop/"* /usr/share/arena-ui/desktop/
chmod +x /usr/share/arena-ui/run-ui.sh

# 3. Deploy session launcher, desktop switcher, and shortcuts
echo "[3/4] Installing session launcher and desktop shortcuts..."
cp "${REPO_ROOT}/src/session/arena-session.sh" /usr/bin/arena-session
chmod +x /usr/bin/arena-session

cp "${REPO_ROOT}/src/session/arena-switch-session.sh" /usr/bin/arena-switch-session
chmod +x /usr/bin/arena-switch-session

mkdir -p /usr/share/applications /var/home/gamer/Desktop
cp "${REPO_ROOT}/src/desktop/shortcuts/"*.desktop /usr/share/applications/
cp "${REPO_ROOT}/src/desktop/shortcuts/"*.desktop /var/home/gamer/Desktop/
chmod +x /var/home/gamer/Desktop/*.desktop || true
chown -R 1000:1000 /var/home/gamer/Desktop || true

cp "${REPO_ROOT}/src/session/arena-ui.service" /etc/systemd/system/arena-ui.service
mkdir -p /etc/systemd/system/getty@tty1.service.d
cp "${REPO_ROOT}/src/session/autologin.conf" /etc/systemd/system/getty@tty1.service.d/autologin.conf

# 4. Enable services
echo "[4/4] Enabling graphical target and arena-ui service..."
systemctl daemon-reload
systemctl set-default graphical.target
systemctl enable arena-ui.service

echo "======================================================"
echo "  SUCCESS: UI & Desktop Mode Stack Deployed!          "
echo "  Start it now with: systemctl start arena-ui         "
echo "  Or reboot the VM to boot directly to ARENA OS!      "
echo "======================================================"
