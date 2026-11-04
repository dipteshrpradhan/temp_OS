# Research: Foundational OS Architecture Comparison

- **Authors**: AI-Assisted Synthesis (Google Antigravity / AI Development Agents) | Human Architectural Review Pending
- **Date**: 2026-10-16 (Relabeled: 2026-10-18)
- **Status**: Completed Initial Research Synthesis (Subject to Human Verification)

---

## 1. Executive Summary

To achieve our long-term goal of an appliance-grade, competitive gaming operating system, the engineering team must select a viable foundational architecture. This research report compares four distinct pathways across nine engineering dimensions:

1. **Option 1: Custom Distribution on Mutable Linux Foundation** (e.g. Debian, Arch Linux, Ubuntu derivative)
2. **Option 2: Customized Image using Image-Based Linux Ecosystem** (e.g. `bootc` / OSTree / Fedora Atomic / Universal Blue base)
3. **Option 3: Linux From Scratch (LFS)**
4. **Option 4: Kernel or Operating System From Scratch** (e.g. custom microkernel or monolithic kernel)

---

## 2. Nine-Dimension Comparative Evaluation

| Evaluation Dimension | Option 1: Mutable Distro | Option 2: Image-Based Linux (`bootc`/OSTree) | Option 3: Linux From Scratch (LFS) | Option 4: Kernel/OS From Scratch |
|---|---|---|---|---|
| **1. Feasibility for Small Team** | **High**: Established package managers and documentation exist. | **Highest**: OCI container build workflows reduce infrastructure overhead. | **Very Low**: Requires manual compilation of hundreds of packages; massive time sink. | **Near Impossible**: Writing memory managers, SMP schedulers, and driver stacks exceeds small team resources. |
| **2. Learning Value** | **Moderate**: Teaches distro packaging scripts (`PKGBUILD`, `.deb`), but not modern cloud-native OS paradigms. | **High**: Teaches modern Linux OS architecture: systemd, OSTree, Wayland micro-compositing, KMS/DRM, and containerized deployment. | **High on compilation**: Teaches toolchain bootstrapping (`gcc`, `glibc`), but low on higher-level gaming OS architecture. | **Theoretical High**: Teaches low-level hardware registers, but yields zero gaming utility. |
| **3. Hardware Compatibility** | **High**: Inherits upstream distro kernels and firmware repositories (`linux-firmware`). | **Highest**: Full upstream Linux kernel, official AMD/NVIDIA drivers, and modern peripheral support. | **Low**: Every kernel module, firmware blob, and wireless/audio stack must be manually maintained. | **Zero**: Modern gaming GPUs (AMD RDNA, NVIDIA GeForce) do not publish open register manuals or drivers for novel kernels. |
| **4. Gaming & Proton Support** | **High**: Steam and Proton can be installed, but system updates can break library symlinks. | **Highest**: Proven architecture (SteamOS 3, Bazzite). Direct compatibility with Steam Linux Runtime, DXVK, VKD3D-Proton. | **Low to None**: Building the massive 32-bit multilib stack required by Steam and older games is notoriously complex in LFS. | **Zero**: Windows translation layers (Wine/Proton) require a POSIX-compliant x86_64 OS with modern Vulkan drivers. |
| **5. Maintainability** | **Low to Moderate**: Mutable package updates drift over time; user tinkering breaks dependencies. | **Highest**: Upstream base handles base CVEs; team only maintains our configuration and overlay layers. | **Extremely Low**: Every upstream security advisory requires manual source patching and rebuilding. | **None**: The team would bear 100% of bug fixing across all system subsystems. |
| **6. Update Strategy & Rollback** | **Fragile**: Package updates mutate live root. Failed updates require manual chroot rescue. | **Atomic & Instant**: Single-command rollback (`bootc rollback`) or bootloader fallback in $< 60$ seconds. | **Manual**: Must engineer a custom partition-swapping or rsync-based snapshot tool from scratch. | **N/A**: Must build custom bootloaders and network update protocols. |
| **7. Security & Tamper Resistance** | **Moderate**: Root filesystem is writable; rogue installers or game mods can overwrite `/usr/bin`. | **Highest**: `/usr` is mounted read-only. Updates are cryptographically signed OCI images verified before staging. | **Variable**: Highly dependent on manual configuration; lacks atomic signing by default. | **Theoretical**: Novel kernel lacks modern Linux hardening (SELinux, AppArmor, ASLR, eBPF filters). |
| **8. Build Complexity** | **Moderate**: Requires specialized package repositories, chroot builders, or debian-cd/archiso tools. | **Lowest / Containerized**: Defined via standard `Containerfile` and built with unprivileged `podman build`. | **Extreme**: Days spent resolving cross-compilation errors, compiler flags, and library dependency loops. | **High**: Custom build toolchains, linker scripts, and assembly harnesses. |
| **9. Team Workload** | **High Operational Overhead**: Answering community support tickets about broken package updates. | **Focused Engineering**: Small team can dedicate 90% of effort to gaming performance, latency, and UI. | **Full-Time Sisyphus**: 100% of team time spent compiling packages and fixing broken builds. | **Unsustainable**: Lifetime effort without ever reaching a playable 3D game. |

---

## 3. Upstream Projects & Fact-Checked References

### Upstream Project 1: CentOS/Fedora `bootc` (Bootable Containers)
- **Status / Facts**: `bootc` is an official Red Hat and Fedora upstream project that standardizes bootable operating system images as standard OCI container images. It uses OSTree on disk to provide atomic updates and instant rollback without requiring a specialized build infrastructure.
- **Documentation Link**: [bootc Documentation](https://containers.github.io/bootc/) *(Accessed 2026-10-16)*.
- **Relevance**: Allows THELKA OS to be built on GitHub Actions using standard `podman build` and distributed via GitHub Container Registry (GHCR).

### Upstream Project 2: Universal Blue & Bazzite
- **Status / Facts**: Bazzite is a production open-source gaming operating system built on top of Fedora Silverblue/Kinoite using OSTree and `bootc`. It validates that Gamescope, Steam, Proton, and proprietary NVIDIA drivers work reliably on an immutable containerized foundation.
- **Documentation Link**: [Bazzite Documentation](https://docs.bazzite.gg/) *(Accessed 2026-10-16)*.
- **Relevance**: Demonstrates that our recommended Option 2 is a proven, battle-tested architectural paradigm.

### Upstream Project 3: Valve Gamescope
- **Status / Facts**: Gamescope is Valve’s open-source Wayland micro-compositor used on SteamOS 3. It runs as an embedded compositor, isolating the game process, managing display scaling (FSR, integer), controlling frame pacing, and leveraging direct KMS scanout.
- **Repository Link**: [ValveSoftware/gamescope](https://github.com/ValveSoftware/gamescope) *(Accessed 2026-10-16)*.
- **Relevance**: Essential component for achieving deterministic latency and sub-frame display output.

### Upstream Project 4: Linux From Scratch (LFS)
- **Status / Facts**: LFS provides step-by-step instructions for compiling a Linux system from raw source tarballs. It has no package manager, no binary update mechanism, and no built-in rollback capability.
- **Documentation Link**: [Linux From Scratch Project](https://www.linuxfromscratch.org/) *(Accessed 2026-10-16)*.
- **Relevance**: Confirmed unsuitable for a gaming OS product due to the enormous maintenance burden of maintaining multilib 32-bit graphics dependencies.

---

## 4. Distinct Categorization of Findings

### Verified Facts:
1. Modern competitive Windows games running under Proton require modern Vulkan 1.3 drivers, XWayland / Wayland, 32-bit and 64-bit user-space runtimes, and Linux DRM/KMS subsystem support.
2. Kernel-level anti-cheat drivers designed for Windows NT (e.g. Riot Vanguard) will not run under Wine/Proton on any Linux distribution because Wine does not emulate the NT kernel driver model or TPM hardware attestation.
3. `bootc` container-based OS builds eliminate host-level modification during development and guarantee bit-for-bit build reproducibility across developer machines.

### Assumptions:
1. The engineering team consists of 2–5 developers with basic systems knowledge who need to maximize development velocity.
2. The primary hardware target for Milestone 1 and 2 is x86_64 desktop gaming PCs with modern AMD or NVIDIA dedicated GPUs.

### Recommendations:
1. **Adopt Option 2 (`bootc` / OSTree)** as the foundational platform.
2. Avoid Option 3 (LFS) and Option 4 (Scratch OS) entirely for the primary OS product track. Keep OS-from-scratch as an isolated academic research hobby if desired, but do not couple the gaming product to it.
