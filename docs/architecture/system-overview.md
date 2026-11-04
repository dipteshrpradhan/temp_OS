# System Overview: THELKA OS

THELKA OS is structured in strict hierarchical layers designed to enforce separation of concerns, ensure determinism, and maintain an immutable boundary between the core operating system and third-party gaming workloads.

---

## 1. Architectural Layers

```text
+-----------------------------------------------------------------------+
|  Layer 6: User Experience & Game Session                             |
|  - Gamescope Session (Steam Deck / THELKA UI)                         |
|  - Secondary Desktop Session (KDE Plasma Wayland)                     |
|  - Sandboxed Launchers & User Tools (Flatpak / Rootless Podman)       |
+-----------------------------------------------------------------------+
                                  |
+-----------------------------------------------------------------------+
|  Layer 5: Gaming Runtime & Graphics Translation                       |
|  - Valve Proton / Wine (DXVK, VKD3D-Proton, FSR, DLSS)                |
|  - Mesa Drivers (RADV Vulkan, Gallium) / NVIDIA Userspace Drivers     |
|  - PipeWire Audio Server (Low-latency Pro-Audio profile)              |
|  - GameMode & Latency Daemons (nice, cgroups, I/O scheduling)         |
+-----------------------------------------------------------------------+
                                  |
+-----------------------------------------------------------------------+
|  Layer 4: Display Server & Micro-Compositor                           |
|  - Gamescope Micro-Compositor (KMS/DRM Direct Scanout)                |
|  - Wayland Display Protocols (linux-drm-syncobj explicit sync)        |
|  - Tearing Control (wp_tearing_control_v1) & VRR Handlers             |
+-----------------------------------------------------------------------+
                                  |
+-----------------------------------------------------------------------+
|  Layer 3: Immutable Containerized Base OS (bootc / OSTree)            |
|  - Read-Only /usr Tree (Cryptographically signed OCI base image)     |
|  - systemd Core Init & Service Supervisors                            |
|  - Dynamic /var and /etc (Three-way merge state management)           |
+-----------------------------------------------------------------------+
                                  |
+-----------------------------------------------------------------------+
|  Layer 2: Kernel & Core Hardware Drivers                              |
|  - Upstream Long-Term Stable (LTS) Linux Kernel                       |
|  - In-tree AMDGPU / Intel Xe drivers & Out-of-tree NVIDIA Open Modules |
|  - CPU Topology & Power Governors (amd_pstate, intel_pstate)          |
+-----------------------------------------------------------------------+
                                  |
+-----------------------------------------------------------------------+
|  Layer 1: Hardware & Boot Firmware Platform                           |
|  - UEFI Motherboard Firmware & Secure Boot Subsystem                  |
|  - CPU: AMD Zen 3/4/5 (X3D) / Intel Core 12th-15th Gen (P/E cores)    |
|  - GPU: AMD RDNA 2/3/4 / NVIDIA RTX 30/40/50 series                   |
|  - Storage: NVMe PCIe Gen3/Gen4/Gen5 with GPT Partitioning            |
+-----------------------------------------------------------------------+
```

---

## 2. Detailed Layer Responsibilities (Target Architecture Specifications)

> [!NOTE]
> The capabilities below define the **target architectural model** for Arena OS. Each layer's functional
> promises (e.g. atomic A/B rollback, Gamescope direct scanout, Secure Boot chain) are validated
> progressively in automated VM smoke tests (Tier 3) and physical benches (Tier 4 & 5).

### Layer 1: Hardware & Boot Firmware
- **UEFI 2.7+**: Boot environment requiring 64-bit UEFI firmware support.
- **Secure Boot**: Enforces validation of the bootloader (`shim` -> `systemd-boot` / `GRUB`) and the authenticated Linux kernel image.

### Layer 2: Kernel & Hardware Drivers
- **Kernel Policy**: Uses upstream Linux LTS kernel with proven backports for modern GPU hardware enablement.
- **Driver Model**:
  - AMD: In-tree kernel `amdgpu` driver with open-source RADV Vulkan user-space driver.
  - Intel: In-tree kernel `i915` / `xe` driver with open ANV Vulkan user-space driver.
  - NVIDIA: Modern open-source kernel GPU driver modules (`nvidia-open`) coupled with proprietary user-space GSP firmware and CUDA/Vulkan libraries.
- **Scheduler & Power Tuning**:
  - CPU frequency scaling set to low-latency governors (`performance` or dynamic `schedutil`).
  - Kernel parameters optimized for tickless operation (`nohz_full` on secondary gaming cores, preemption model `PREEMPT_DYNAMIC` / `PREEMPT_FULL`).

### Layer 3: Immutable Containerized Base OS (`bootc` / OSTree)
- **Read-Only Root**: The entire operating system `/usr` directory is mounted read-only and backed by OSTree deployments.
- **OCI Container Artifact**: The base OS is built, packaged, and distributed as an OCI container image. Updates are applied via `bootc upgrade` as atomic image swaps.
- **A/B Rollback**: The bootloader maintains entries for the current deployment and previous deployment. If an update fails health checks, rollback is instantaneous.

### Layer 4: Display Server & Micro-Compositor (Gamescope)
- **Micro-Compositor Architecture**: Gamescope bypasses traditional multi-window desktop overhead. It acts as an embedded Wayland compositor directly controlling the display via Linux Direct Rendering Manager (DRM) and Kernel Mode Setting (KMS).
- **Direct Scanout & Zero-Copy**: Games submit frames directly to the display scanout hardware whenever resolutions match, eliminating buffer copy latency.
- **Wayland Explicit Sync**: Integrates `linux-drm-syncobj` protocol to synchronize GPU frame completion without CPU stalling or visual tearing artifacts.

### Layer 5: Gaming Runtime & Graphics Translation
- **Valve Proton / Steam Linux Runtime**: Translates Windows DirectX 11/12 APIs to Vulkan via DXVK and VKD3D-Proton with negligible translation overhead.
- **Audio Stack**: PipeWire configured with low-latency Pro-Audio buffer sizes (64 to 128 quantum samples at 48kHz), delivering sub-5ms audio latency for spatial awareness in competitive titles.
- **Process Optimization (GameMode)**: Automatically adjusts thread nice priority, CPU affinity, and GPU power state when a game launches.

### Layer 6: User Experience & Session Management
- **Gaming Mode (Default)**: Boots directly into a gamepad- and keyboard-friendly 10-foot session (Steam Big Picture or custom THELKA launcher).
- **Desktop Mode (Secondary)**: Fast switchable secondary KDE Plasma Wayland session for web browsing, streaming configuration (OBS), or game modding.
- **User Applications**: Desktop utilities and third-party launchers run as sandboxed Flatpaks in user space.
