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

## Files
- `arena-session.sh`: Compositor launcher. Attempts to launch the UI inside `gamescope` (with 1080p target resolution and explicit DRM device targeting). Supports `cage` or direct Wayland fallback.
- `arena-ui.service`: Systemd service unit configured to run on TTY1, managed by `systemd`.
- `autologin.conf`: Systemd drop-in configuration for `getty@tty1.service` enabling passwordless console autologin into the `gamer` profile if console session is enabled.

## Deployment Target Paths in Image
- `arena-session.sh` → `/usr/bin/arena-session` (chmod `0755`)
- `arena-ui.service` → `/etc/systemd/system/arena-ui.service`
- `autologin.conf` → `/etc/systemd/system/getty@tty1.service.d/autologin.conf`
