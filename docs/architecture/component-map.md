# Component Map & Boundaries: THELKA OS

This document maps the major subsystems of THELKA OS, detailing inter-process communication (IPC), privilege boundaries, sandboxing models, and data flows.

---

## 1. Subsystem Interaction Map

```mermaid
graph TD
    subgraph UserSpace_Unprivileged [Unprivileged User Space (UID 1000)]
        Steam[Steam Client / THELKA Launcher]
        Games[Games & Emulators via Proton/Wine]
        FlatpakApps[User Apps / Discord / OBS via Flatpak]
        MangoHud[MangoHud Performance Overlay]
    end

    subgraph UserSpace_Session [User Session Infrastructure]
        Gamescope[Gamescope Wayland Micro-Compositor]
        KDE[KDE Plasma Desktop Session]
        PipeWire[PipeWire Audio Daemon]
        WirePlumber[WirePlumber Session Manager]
    end

    subgraph SystemSpace_Privileged [Privileged System Daemons (Root / System Groups)]
        Systemd[systemd PID 1 & Journald]
        Polkit[polkit Authorization Daemon]
        GameModeD[gamemoded Daemon]
        NetworkManager[NetworkManager Daemon]
        BootcDaemon[bootc / rpm-ostree Update Agent]
    end

    subgraph KernelSpace [Linux Kernel Space]
        KMS_DRM[DRM / KMS Display Drivers]
        GPU_Drivers[AMDGPU / NVIDIA Kernel Driver]
        Audio_ALSA[ALSA Sound Subsystem]
        Net_Stack[TCP/IP Networking Stack]
        cgroups_sched[cgroups v2 & EEVDF Scheduler]
    end

    %% Interactions
    Games -->|Vulkan API & Shaders| GPU_Drivers
    Games -->|Wayland Protocol| Gamescope
    Games -->|PulseAudio / PipeWire API| PipeWire
    Games -->|D-Bus Request| GameModeD
    
    MangoHud -->|Vulkan Layer Injection| Games
    Gamescope -->|Direct Scanout / DRM Lease| KMS_DRM
    PipeWire -->|ALSA Lib| Audio_ALSA

    GameModeD -->|polkit / D-Bus| Systemd
    GameModeD -->|cgroups v2 adjustments| cgroups_sched

    BootcDaemon -->|OCI Pull & Image Swap| Systemd
```

---

## 2. Privilege Boundaries & Security Domains

THELKA OS enforces strict privilege isolation:

### Domain 1: Untrusted Game Executables (User UID 1000)
- **Execution Context**: Runs as normal user within isolated namespaces.
- **File Access**: Restricted to `~/.var/app/` (Flatpak), `~/.steam/`, and game library paths. Cannot write to `/usr`, `/etc`, or system binaries.
- **Hardware Access**: Vulkan/OpenGL devices (`/dev/dri/*`) and input event nodes (`/dev/input/*`) via systemd seat management. Direct raw disk (`/dev/sd*`, `/dev/nvme*`) and port I/O access are prohibited.

### Domain 2: Session Compositor (Gamescope)
- **Execution Context**: User session scope with capability `CAP_SYS_NICE` for real-time scheduling priority.
- **Display Control**: Uses Linux DRM master or DRM lease mechanisms to take exclusive control of the display output without running as root.

### Domain 3: System Performance Controller (`gamemoded`)
- **Execution Context**: Unprivileged client library talks to a privileged system daemon via a restricted D-Bus interface (`com.feralinteractive.GameMode`).
- **Privilege Scope**: Allows authorized gaming processes to elevate CPU frequency governors and adjust thread nice levels without granting the game executable root access.

### Domain 4: OS Update Agent (`bootc`)
- **Execution Context**: Privileged systemd timer / daemon.
- **Operation**: Communicates over HTTPS to container registries to pull signed OCI images. Writes only to OSTree storage; staging occurs entirely offline or in secondary boot deployments.

---

## 3. Communication Protocols & Interfaces

| Source | Destination | Protocol / Interface | Purpose |
|---|---|---|---|
| Game Executable | Gamescope | Wayland Core + Protocols (`wp_tearing_control_v1`, `linux-drm-syncobj`) | Frame presentation, buffer management, input events |
| Game Executable | PipeWire | Native PipeWire IPC / PulseAudio socket emulation | Low-latency audio buffer streaming |
| Game Executable | GameMode Daemon | D-Bus (`com.feralinteractive.GameMode`) | Request performance profile during gameplay |
| Session UI | Bootc Update Daemon | D-Bus / polkit authenticated | Check for system updates, trigger background stage |
| Bootc Update Daemon | Container Registry | HTTPS / TLS 1.3 (OCI Distribution Spec) | Pull cryptographic signatures and base image blobs |
