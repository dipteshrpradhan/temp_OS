# Source Tree (`src/`): Planned Architecture

This directory is the designated staging area for system configuration recipes, Containerfile layer definitions, session startup scripts, and low-latency tuning rules in THELKA OS.

> [!NOTE]
> During **Milestone 0**, no privileged system services or build outputs are compiled here. This structure defines the planned organization for **Milestone 1 and 2**.

---

## Planned Directory Organization:

```text
src/
├── images/           # Containerfile recipes for base OS images (AMD, NVIDIA, Intel variants)
├── session/          # Gamescope Wayland session units, autostart configurations, and session switchers
├── tuning/           # Low-latency sysctl presets, udev rules, and GameMode configurations
├── overlays/         # Read-only /usr overlay files and customized system default configurations
└── branding/         # THELKA OS logos, Plymouth boot splash screens, and wallpaper assets
```

### Module Responsibilities:
- `images/`: Defines the rootless OCI image layers combining the upstream Fedora Atomic base with gaming packages.
- `session/`: Contains systemd user units that launch Gamescope with direct KMS scanout upon user login.
- `tuning/`: Contains kernel sysctl configurations (`vm.swappiness`, `kernel.sched_latency_ns`) and PipeWire quantum configurations.
