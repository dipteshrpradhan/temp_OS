# Research: Licensing, Redistribution & Legal Compliance

- **Authors**: AI-Assisted Synthesis (Google Antigravity / AI Development Agents) | Human Legal & Release Review Pending
- **Date**: 2026-10-16 (Relabeled: 2026-10-18)
- **Status**: Completed Initial Research Synthesis (Subject to Human Verification)

---

## 1. Executive Summary

Building a specialized operating system involves combining thousands of upstream components with differing, and sometimes conflicting, open-source and proprietary licenses. This document establishes legal compliance guidelines to protect the THELKA OS project, its contributors, and end users.

---

## 2. Core Upstream Software Licenses

```text
┌────────────────────────────────────────────────────────┐
│ GNU General Public License v2 (GPL-2.0)                │
│ - Linux Kernel                                         │
│ - e2fsprogs, coreutils, kmod                           │
│ ──> Copyleft: Source code for all modifications must    │
│     be published and made available under GPL-2.0.     │
└────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────┐
│ Permissive Licenses (MIT, BSD-2/3-Clause, Apache-2.0)  │
│ - Wayland core libraries & protocols                   │
│ - Mesa 3D Graphics Library (RADV, ANV)                 │
│ - Gamescope micro-compositor (BSD-2-Clause)            │
│ - PipeWire Audio Server (MIT)                          │
│ ──> Permissive: Redistribution allowed with copyright  │
│     notices and disclaimers preserved.                 │
└────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────┐
│ Proprietary & EULA Software                            │
│ - Valve Steam Client & Steam Linux Runtime             │
│ - NVIDIA Proprietary User-Space Drivers & GSP Firmware │
│ ──> Strict Redistribution Limitations.                 │
└────────────────────────────────────────────────────────┘
```

---

## 3. The Steam Client Redistribution Boundary

> [!WARNING]
> **Legal Restriction**: The Valve Steam client is proprietary software owned by Valve Corporation. Valve's Steam Subscriber Agreement and distribution terms **prohibit third-party operating systems from bundling and distributing Steam client binaries directly within an installation ISO** without an explicit commercial partnership agreement.

### How THELKA OS Complies (The "First-Boot Bootstrap" Pattern):
Following established legal precedents used by projects like Bazzite, Nobara, and ChimeraOS:
1. **Zero Proprietary Steam Binaries in Base Image**: The base THELKA OS OCI container image contains **no** Steam client binaries.
2. **First-Boot Installer Stub**:
   - The desktop/gaming session provides an unprivileged first-boot launcher stub script.
   - When the user first boots the machine, the stub script prompts the user: *"Would you like to install the official Steam client from Valve?"*
   - Upon user consent, the script downloads the official package directly from Valve's distribution servers (`media.steampowered.com`) or installs the official Steam Flatpak from Flathub.
   - This ensures that Valve's software is downloaded directly by the end user under Valve's terms of service.

---

## 4. NVIDIA Proprietary Driver Redistribution

- **Kernel Modules (`nvidia-open`)**: Since driver version 515, NVIDIA publishes the kernel-space modules under a dual **MIT / GPLv2** license. These can be safely compiled and distributed alongside the Linux kernel.
- **User-Space Libraries & GSP Firmware**: User-space libraries (`libcuda.so`, `libnvidia-vulkan.so`) and GSP firmware remain proprietary. NVIDIA’s Software License Agreement allows redistribution of unaltered binary packages (e.g. via RPM Fusion or dedicated mirror repos) provided that:
  1. The software is redistributed in complete, unmodified form.
  2. The NVIDIA EULA text is included.
  3. No reverse engineering or proprietary modifications are made.

---

## 5. Linux Kernel (GPL-2.0) Compliance Obligations

If THELKA OS distributes pre-compiled Linux kernel binaries:
1. **Public Source Repository**: THELKA OS must host a publicly accessible repository containing the exact kernel source code, configuration files (`.config`), and patches applied to produce the binary.
2. **Written Offer / Accompanying Source**: Every release build must link directly to the Git commit hash and source tarball corresponding to the compiled kernel.

---

## 6. Trademarks & Brand Fair Use

- **THELKA OS**: Must not use Valve, Steam, Steam Deck, Microsoft, Windows, AMD, or NVIDIA logos in any way that implies official endorsement or partnership.
- **Fair Use Disclaimers**: All documentation and websites must state:  
  *"Steam and the Steam logo are trademarks and/or registered trademarks of Valve Corporation. All other trademarks are property of their respective owners. THELKA OS is an independent project and is not affiliated with, endorsed by, or sponsored by Valve Corporation."*
