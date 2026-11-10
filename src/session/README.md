# ARENA OS Session & Compositor Architecture

This directory defines the display server session and compositor startup architecture for **ARENA OS**.

## Architecture Overview
Rather than using a heavy display manager (like GDM, SDDM, or LightDM), ARENA OS boots as an appliance-grade gaming console:

```
systemd (graphical.target)
   │
   └── arena-ui.service (launched under user 'gamer' on TTY1)
          │
          └── /usr/bin/arena-session (arena-session.sh)
                 │
                 └── Gamescope (Micro-compositor: Wayland / DRM / KMS)
                        │
                        └── Qt 6 / QML Shell (arena-ui)
```

## Desktop Mode Switching
Similar to Steam Deck's dual-mode gaming experience:
- Clicking **"Desktop Mode"** in the top Status Bar triggers `/usr/bin/arena-switch-session desktop`.
- This gracefully pauses `arena-ui.service` and launches the secondary desktop session (KDE Plasma Wayland / GNOME / XFCE).
- A desktop launcher (`return-to-gaming-mode.desktop`) is placed on the desktop surface so users can return to the dedicated gaming shell with a single click.

## Files
- `arena-session.sh`: Compositor launcher. Launches the UI inside `gamescope` (with 1080p target resolution and explicit DRM device targeting). Supports `cage` or direct Wayland fallback.
- `arena-ui.service`: Systemd service unit configured to run on TTY1, managed by `systemd`.
- `arena-switch-session.sh`: Session switcher script handling transitions between Gamescope UI and Desktop Mode.
- `return-to-gaming-mode.desktop`: Desktop entry shortcut to return from desktop environment back into ARENA OS Shell.
- `autologin.conf`: Systemd drop-in configuration for `getty@tty1.service` enabling passwordless console autologin into the `gamer` profile if console session is enabled.

## Deployment Target Paths in Image
- `arena-session.sh` → `/usr/bin/arena-session` (chmod `0755`)
- `arena-switch-session.sh` → `/usr/bin/arena-switch-session` (chmod `0755`)
- `return-to-gaming-mode.desktop` → `/usr/share/applications/return-to-gaming-mode.desktop` and `/var/home/gamer/Desktop/`
- `arena-ui.service` → `/etc/systemd/system/arena-ui.service`
- `autologin.conf` → `/etc/systemd/system/getty@tty1.service.d/autologin.conf`
