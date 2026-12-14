# ARENA OS Desktop Mode Architecture (KDE Plasma Wayland)

This directory defines the **Desktop Mode** environment for **ARENA OS**, providing a full productivity workstation alongside the dedicated gaming shell.

## 1. Visual Identity & Theme
- **Theme Name**: `ArenaCrimson`
- **Color Scheme**: Deep Obsidian Black (`#06080C`) paired with Cyber Crimson Red (`#DC2626` & `#EF4444`) selection highlights and borders.
- **Wallpaper**: `wallpaper/arena-crimson-4k.png` (3840x2160 native render with perspective cyber grid and monolithic ARENA OS hex core).

## 2. Pre-Installed Desktop Shortcuts (`src/desktop/shortcuts/`)
Placed automatically on `/var/home/gamer/Desktop/`:
1. `return-to-gaming-mode.desktop`: One-click instant return back to the ARENA OS gaming shell.
2. `arena-terminal.desktop`: Dedicated terminal launcher (`konsole` / `ptyxis`).
3. `arena-browser.desktop`: Web browser shortcut (`firefox` / `chromium`).
4. `arena-games.desktop`: Itch.io and DRM-free game library manager.

## 3. Smooth Session Transition
When switching from Gaming Shell to Desktop Mode:
1. `SessionTransitionOverlay.qml` triggers a black screen fade.
2. Shows an animated pulsing crimson logo with the signed-in username (`Signed in as: GAMER`).
3. Executes `/usr/bin/arena-switch-session desktop` to stop Gamescope and launch KDE Plasma Wayland.
