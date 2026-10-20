# OS Engineering Fundamentals & Learning Roadmap

> **Target Audience**: Developers with software engineering backgrounds building practical expertise in operating system architecture, Linux internals, and low-latency gaming infrastructure.

---

## 1. Foundational Prerequisites

To contribute effectively to THELKA OS, team members should be comfortable with:
- **Core Languages**: Basic C (for kernel interfaces, Wayland protocols, and system libraries) and Bash/Python (for automation and testing). Rust knowledge is an asset for future custom services.
- **Linux Command Line & System Concepts**: Process lifecycles (PID 1, signals, exit codes), POSIX file permissions, environment variables, and filesystem hierarchies (`/usr`, `/etc`, `/var`, `/proc`, `/sys`, `/dev`).
- **Container Technology**: Concepts of container images, OCI layers, namespaces, and cgroups.

---

## 2. Staged Learning Path

```mermaid
graph TD
    S1[Stage 1: The Modern Linux Boot Flow] --> S2[Stage 2: Storage & Immutability]
    S2 --> S3[Stage 3: Graphics & Display Pipeline]
    S3 --> S4[Stage 4: Gaming Runtimes & Translation]
    S4 --> S5[Stage 5: Low-Latency Audio & Scheduling]
    S5 --> S6[Stage 6: System Security & Sandboxing]
```

---

### Stage 1: The Modern Linux Boot Flow
Understand how a machine transitions from cold firmware power-on to an interactive graphical session.

#### Key Concepts:
1. **UEFI Firmware & ESP**: EFI System Partition (FAT32), NVRAM boot entries, UEFI handoff.
2. **Secure Boot Chain**: Microsoft 3rd Party UEFI CA, Shim loader (`shimx64.efi`), Machine Owner Key (MOK), and authenticated bootloaders (`systemd-boot` / `GRUB2`).
3. **Kernel Loading & Initramfs**: Uncompressing the vmlinuz kernel, mounting the temporary in-memory root (`initramfs` via Dracut), probing storage drivers, and mounting the real root filesystem.
4. **systemd Initialization (PID 1)**: Target units (`basic.target`, `sysinit.target`, `multi-user.target`, `graphical.target`), parallel unit dependency resolution, and journal logging.

#### Hands-On Exercise:
- In an unprivileged VM, inspect boot stages using `systemd-analyze blame`, `systemd-analyze critical-chain`, and `journalctl -b`.

---

### Stage 2: Storage, Filesystems, & Immutability
Understand how THELKA OS achieves atomic updates and rollbacks without traditional package drift.

#### Key Concepts:
1. **OSTree ("Git for Operating Systems")**: Content-addressed object store holding operating system commits. Hardlinks link immutable deployment trees to `/usr`.
2. **`bootc` (Bootable Containers)**: Standardizing OS images as OCI containers. Translates container image layers into bootable OSTree commits.
3. **Filesystem Layout**:
   - `/usr`: Read-only system binaries, libraries, and desktop files.
   - `/etc`: Configuration files managed via three-way merge across updates.
   - `/var`: Mutable persistent state (user data, Flatpak apps, logs, caches).

#### Hands-On Exercise:
- Explore an OSTree deployment in an isolated VM using `ostree admin status` and `bootc status`.

---

### Stage 3: The Linux Graphics & Display Pipeline
The core technical differentiator for competitive gaming performance.

#### Key Concepts:
1. **Direct Rendering Manager (DRM) & Kernel Mode Setting (KMS)**: Kernel subsystems exposing display controllers, planes, CRTCs, and connectors via `/dev/dri/cardX`.
2. **Generic Buffer Management (GBM) & DMA-BUF**: Sharing GPU memory buffers between processes without CPU round-trips.
3. **Wayland Micro-Compositors (Gamescope)**:
   - Why traditional X11 window managers introduce tear/stutter or compositing latency.
   - How Gamescope acts as an embedded Wayland compositor with direct scanout to KMS hardware planes.
   - **Wayland Explicit Sync (`linux-drm-syncobj`)**: Enabling GPU timelines so drivers, compositors, and games communicate buffer readiness without CPU stalls.
   - **Tearing Protocol (`wp_tearing_control_v1`)**: Providing competitive gamers with tear-free or intentionally unlocked low-latency frame presentation.

#### Hands-On Exercise:
- Run Gamescope in a nested test window: `gamescope -w 1920 -h 1080 -r 144 -- vkcube` and observe frame pacing.

---

### Stage 4: Gaming Runtimes & Windows Emulation
Understand how modern Windows games run at near-native performance on Linux.

#### Key Concepts:
1. **Wine Architecture**: Clean-room implementation of the Windows Win32/NT user-space API on POSIX.
2. **Proton Enhancements**: Valve’s distribution integrating Wine, DXVK, VKD3D-Proton, and audio patches.
3. **Direct3D to Vulkan Translation**:
   - **DXVK**: Direct3D 9/10/11 translated to Vulkan.
   - **VKD3D-Proton**: Direct3D 12 translated to Vulkan.
4. **Shader Pre-caching**: Why shader compilation causes in-game stutter, and how graphics pipeline libraries (GPL) in modern Mesa Vulkan drivers eliminate shader hitches.

---

### Stage 5: Low-Latency Audio & Real-Time Scheduling
Eliminating audio delay and eliminating background CPU contention.

#### Key Concepts:
1. **PipeWire Low-Latency Audio**: Graph-based audio server replacing PulseAudio and JACK. Setting buffer quanta (e.g. 64 samples at 48kHz = 1.33ms hardware latency).
2. **Linux Process Schedulers (EEVDF)**: Earliest Eligible Virtual Deadline First scheduling, nice levels, and `SCHED_FIFO` / `SCHED_RR` real-time policies.
3. **CPU Core Affinity & Topology**: Binding game render threads to specific cores (e.g. V-Cache CCD on AMD 7800X3D/7950X3D, or P-cores on Intel 13th/14th Gen).
4. **GameMode**: Feral Interactive daemon that temporarily pins CPU governors to `performance` and optimizes process nice levels during active game sessions.

---

### Stage 6: Security, Sandboxing, & Release Signatures
Keeping the gaming appliance hardened against game-mod vulnerabilities.

#### Key Concepts:
1. **Flatpak & Portal Architecture**: Running third-party applications (Discord, OBS) in unprivileged sandbox namespaces with portal-mediated desktop access.
2. **SELinux Policy Basics**: Type enforcement preventing unprivileged processes from accessing system descriptors.
3. **Container Cryptographic Signing (Cosign)**: Verifying image integrity before staging updates via public key infrastructure.
