# ADR 0001: Initial Platform Architecture Decision

- **Status**: Proposed (Awaiting human architectural sign-off)
- **Date**: 2026-10-16
- **Authors**: Senior Systems Architect & Engineering Planning Lead
- **Deciders**: THELKA OS Engineering Team

---

## 1. Context and Problem Statement

The THELKA OS engineering team seeks to build an appliance-grade, high-performance operating system for competitive and esports gaming. The team possesses solid computer science fundamentals, but limited practical experience in production operating system distribution engineering.

Building a production-ready OS requires solving:
- Kernel driver enablement (AMD, Intel, NVIDIA).
- Display stack micro-compositing (Gamescope, Wayland, explicit sync).
- Gaming runtime translation (Steam, Proton, Wine, Vulkan).
- Reliable, non-destructive updates and instant rollback.
- Build system reproducibility for humans and AI agents.

We must select an initial platform foundation that maximizes learning and gaming performance while minimizing fatal maintenance traps and unmanageable operational overhead.

---

## 2. Decision Drivers

1. **Hardware Compatibility**: Broad, immediate out-of-the-box support for modern x86_64 gaming hardware (AMDGPU, NVIDIA proprietary drivers, Intel ARC/Xe, high-polling gaming peripherals).
2. **Gaming Compatibility**: Seamless compatibility with Steam, Proton, Vulkan, and anti-cheat runtime bridges.
3. **Atomic Updates & Instant Rollback**: An update failure must never leave a gaming rig unbootable right before a match.
4. **Build Complexity & Developer Safety**: Must be buildable via standard containerized pipelines without requiring root privileges on developer workstations.
5. **Team Workload & Maintainability**: A small engineering team cannot maintain security backports for 10,000 upstream packages.
6. **Reversibility & Learning Value**: The foundation must teach the team modern Linux OS engineering (systemd, ostree, Wayland, DRM/KMS, namespaces) without bogging them down in cross-compilation toolchain debugging.

---

## 3. Considered Options

### Option A: Custom Distribution on Mutable Foundation (e.g., Debian, Arch, Ubuntu derivative)
- Package-by-package customization using traditional package managers (`apt`, `pacman`).
- Modifying standard desktop installs with gaming scripts.

### Option B: Customized Image using Image-Based Linux Ecosystem (`bootc` / OSTree, Fedora Atomic base)
- An immutable, atomic OS where `/usr` is mounted read-only.
- The operating system is built, versioned, and delivered as an OCI container image.
- Updates are atomic A/B image swaps with automatic fallback.

### Option C: Linux From Scratch (LFS)
- Manually compiling the Linux kernel, GNU C library (glibc), init system, and graphics stack from source tarballs.

### Option D: Develop a Kernel / OS from Scratch
- Writing a custom microkernel or monolithic kernel in Rust, C, or Zig, accompanied by custom bootloaders and graphics drivers.

---

## 4. Evaluation Matrix

| Criterion (Weight) | Option A: Mutable Distro (Arch/Debian) | Option B: Image-Based (`bootc`/OSTree) | Option C: Linux From Scratch (LFS) | Option D: OS From Scratch |
|---|---|---|---|---|
| **Feasibility for Small Team** (High) | Moderate (High risk of package drift) | **High (Container-native workflow)** | Very Low (Extremely labor intensive) | Impossible for commercial gaming goal |
| **Hardware Compatibility** (High) | High (Standard driver packages) | **High (Upstream hardware support)** | Low (Manual module compilation) | Zero (No modern GPU drivers exist) |
| **Gaming & Proton Support** (High) | High (Requires manual tweaks) | **Highest (Standard for SteamOS/Bazzite)** | Low (32-bit multilib Hell) | Zero (Proton/Wine cannot run) |
| **Atomic Updates & Rollback** (High) | Low (Package-level breakage common) | **Highest (Native A/B atomic images)** | None (Custom script needed) | N/A |
| **Security & Immutability** (Med) | Moderate (Vulnerable to `/usr` tampering) | **Highest (Read-only root, signed OCI)** | Moderate (Manual hardening) | Theoretical high, practical zero |
| **Build Reproducibility** (Med) | Moderate (Repo mirrors drift over time) | **Highest (Bit-for-bit container layers)** | Low (Host-dependent toolchains) | High (Small codebase) |
| **Team Learning Value** (Med) | Moderate (Packaging scripts) | **High (Modern cloud-native OS patterns)** | High on compilation, Low on OS architecture | High theoretical, Zero practical |
| **Maintenance Workload** (High) | High (Weekly package breakages) | **Low to Moderate (Upstream base manages core CVEs)** | Unsustainable (Full-time manual patching) | Unsustainable |

*See [`research/foundational-os-comparison.md`](../../../research/foundational-os-comparison.md) for the exhaustive comparative study.*

---

## 5. Decision Outcome

**Recommended Decision: Option B — Image-Based Linux Ecosystem (`bootc` / OSTree).**

### Rationale:
1. **Appliance Model for Gaming**: Gamers treat their operating system like a gaming console. They expect rock-solid stability. If an update causes a regression, `bootc rollback` or selecting the previous bootloader entry immediately restores a known-good state in under 60 seconds.
2. **Containerized Build Workflow**: Developers and AI agents can build, test, and validate THELKA OS images using ordinary `podman build` commands inside CI pipelines. No root access or physical disk partitioning is required during daily development.
3. **Proven Architecture**: This architecture mirrors the battle-tested design of Valve's SteamOS 3 and Universal Blue's Bazzite, validating that Gamescope, Steam, Proton, and modern GPU drivers work harmoniously within an immutable containerized base.
4. **Focus on Differentiating Value**: Rather than wasting thousands of hours debugging glibc dependencies, our team can focus directly on what matters to gamers: input latency reduction, Gamescope compositing, audio tuning, and user experience.

---

## 6. Positive and Negative Consequences

### Positive:
- Instant atomic rollback protects against failed updates.
- Tamper-proof system root protects against malicious game mods.
- Fast, reproducible image builds on GitHub Actions or local containers.
- Broad hardware support out of the box.

### Negative / Trade-Offs:
- Traditional package installation (`dnf install` or `apt install`) cannot modify `/usr` at runtime without package layering.
- Third-party applications must be distributed via Flatpak, AppImage, or rootless containers.
- Team must learn OSTree concepts and container boot mechanics (`bootc`).

---

## 7. Open Questions for Human Stakeholders
1. Confirm acceptance of Fedora Atomic / Universal Blue as the upstream base image vs an Arch-based OSTree variant.
2. Confirm priority of desktop x86_64 gaming systems over handhelds for the Phase 1 milestone.
