# Threat Model: THELKA OS

> **Analysis Framework**: STRIDE (Spoofing, Tampering, Repudiation, Information Disclosure, Denial of Service, Elevation of Privilege)  
> **Target Scope**: Base OS, Game Runtimes, Update Delivery, and Session Compositor.

---

## 1. Trust Boundaries & Attack Surfaces

THELKA OS must defend against three primary threat vectors:
1. **Malicious or Vulnerable Game Binaries / Mods**: Downloaded from the internet and executed in user space.
2. **Compromised Update Supply Chain**: Tampered OCI base images or malicious mirror servers.
3. **Local Privilege Escalation**: Attacks attempting to break out of user gaming sessions to gain persistent kernel or root control.

---

## 2. STRIDE Analysis & Mitigations

| Threat Category | Specific Threat | Impact | THELKA OS Mitigation Strategy |
|---|---|---|---|
| **Spoofing** | Rogue update server serving a malicious base OS image. | Complete system takeover upon reboot. | **Cosign / Sigstore & GPG signature verification**: Images pulled via `bootc` must match trusted root keys before staging. |
| **Tampering** | Game installer or mod script modifying system binaries in `/bin`, `/lib`, or `/usr`. | Persistent backdoor or corrupted system state. | **Immutable Read-Only Root (`/usr`)**: Backed by OSTree. Filesystem mounts prevent write operations even by compromised processes. |
| **Repudiation** | Unauthorized system setting alteration (e.g. power limits, fan curves) without audit logs. | Hardware damage or system instability. | **Structured systemd journald logging** and polkit authorization checks for all hardware-tuning D-Bus calls. |
| **Information Disclosure** | Untrusted game reading browser cookies, Discord sessions, or personal files. | Privacy loss and credential theft. | **Flatpak sandboxing & user directory isolation**: Game prefixes are isolated; portals control file access. |
| **Denial of Service** | Rogue background process consuming 100% CPU/GPU resources during a tournament match. | Micro-stutter, frame drops, match loss. | **cgroups v2 resource slicing**: Gaming session is assigned to a high-priority cgroup slice (`app.slice` / `gamescope.slice`) with reserved CPU and I/O shares. |
| **Elevation of Privilege** | Vulnerability in graphics driver or XWayland allows root breakout. | Root persistence across reboots. | **Wayland-native Gamescope**: No legacy SUID Xorg server. Base system runs with SELinux enforcing mode; non-root user execution throughout. |

---

## 3. Secure Boot Chain of Trust: Target Architecture

> [!NOTE]
> **Implementation Status**: This sequence describes the **target production cryptographic chain**.
> In Milestone 1–3 development builds, images rely on the upstream Fedora signed shim/kernel.
> Dedicated Arena OS MOK key generation, module signing pipelines, and attestation are scheduled
> for Milestone 5 qualification.

To ensure system integrity from power-on to user session:

```mermaid
sequenceDiagram
    participant UEFI as UEFI Firmware
    participant Shim as Shim Bootloader (MS-Signed)
    participant Bootloader as systemd-boot / GRUB
    participant Kernel as Linux Kernel + Initramfs
    participant OSTree as bootc / OSTree Read-Only Root

    UEFI->>Shim: Authenticate Shim via Microsoft UEFI CA
    Shim->>Bootloader: Authenticate Bootloader via THELKA OS MOK Key
    Bootloader->>Kernel: Authenticate Kernel & Modules via Machine Owner Key (MOK)
    Kernel->>OSTree: Verify dm-verity / OSTree commit hash
    OSTree->>Kernel: Mount /usr Read-Only
```

---

## 4. Hardware Safety & Telemetry Boundaries

1. **Hardware Overclocking & Voltage Safeguards**:
   - THELKA OS interfaces with hardware power profiles only through validated Linux kernel `hwmon` and vendor-approved sysfs interfaces.
   - Voltage modifications exceeding vendor TDP limits are strictly disallowed in default user profiles.
2. **Zero Ingestion of User Identifiable Data**:
   - Crash reports contain kernel backtraces and GPU hardware IDs only.
   - Telemetry services are disabled at the systemd unit level.
