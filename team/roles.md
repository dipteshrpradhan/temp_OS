# Engineering Roles & Responsibility Matrix: THELKA OS

Building an appliance-grade gaming operating system requires clear division of technical responsibilities. This document defines the primary engineering disciplines, learning prerequisites, task dependencies, and role consolidation rules for small teams.

> [!IMPORTANT]
> **Human Accountability Rule**: AI agents (Antigravity, Claude, GPT) serve as technical assistants, code generators, and research synthesizers. They **cannot** be held legally or organizationally accountable for release stability, licensing compliance, or security integrity. Every subsystem must have a designated human owner.

---

## 1. Primary Engineering Disciplines

### 1. Project & Product Lead
- **Responsibilities**: Defines product vision, feature priorities, release scheduling, and stakeholder alignment. Arbitrates architectural trade-offs.
- **Key Deliverables**: Product vision documents, roadmap milestones, feature acceptance sign-off.
- **Prerequisites**: Systems architecture fundamentals, project management, competitive gaming domain familiarity.

### 2. Linux Platform & Image-Build Engineer
- **Responsibilities**: Maintains the base OS definition (`Containerfile`, `bootc`, OSTree configuration), package selection, initramfs creation (Dracut), and systemd service orchestration.
- **Key Deliverables**: Base image definitions, bootloader configuration, update pipelines.
- **Prerequisites**: Linux filesystem hierarchy, systemd unit design, OCI container layering, OSTree storage model.

### 3. Systems & Performance Engineer
- **Responsibilities**: Optimizes latency, CPU topology scheduling (Intel Thread Director / AMD 3D V-Cache), kernel parameters, memory management (zram, swappiness), and audio buffer latencies.
- **Key Deliverables**: Low-latency kernel parameter presets, PipeWire pro-audio tuning, GameMode integration scripts, micro-stutter benchmarks.
- **Prerequisites**: Linux kernel internals, EEVDF/SCHED_FIFO process scheduling, cgroups v2, CPU frequency governors, latency profiling tools (ftrace, perf).

### 4. Gaming Compatibility & Graphics Engineer
- **Responsibilities**: Graphics driver integration (Mesa RADV, NVIDIA Open Kernel modules, Intel Xe), Wayland display protocol compliance, Gamescope micro-compositor optimization, Proton/Wine compatibility, and anti-cheat runtime integration.
- **Key Deliverables**: Gamescope session configuration, Wayland explicit sync setup, Proton prefix management tools, graphics driver staging.
- **Prerequisites**: Vulkan API architecture, DRM/KMS subsystem, Wayland protocol specifications, Wine/Proton translation mechanics.

### 5. User-Interface & Application Engineer
- **Responsibilities**: Builds and maintains the user session, session-switching utilities (`steamos-session-select` style), desktop integration (KDE Plasma), and user-facing configuration utilities.
- **Key Deliverables**: Session launcher scripts, settings daemon, Flatpak application bundling, gamepad-navigable UI.
- **Prerequisites**: Wayland client development, Qt/QML or GTK, Flatpak packaging, D-Bus service implementation.

### 6. QA, Automation & Hardware Testing Engineer
- **Responsibilities**: Designs and maintains automated CI test suites, headless QEMU/KVM VM smoke tests, physical hardware test benches, and automated frame-time benchmark harnesses.
- **Key Deliverables**: GitHub Actions CI workflows, QEMU boot test harnesses, hardware qualification matrix logs, MangoHud telemetry analyzers.
- **Prerequisites**: CI/CD automation, QEMU/KVM virtualization, Python automation scripting, statistical frame-time analysis.

### 7. Security & Release Engineer
- **Responsibilities**: Secure Boot key management (Shim/MOK), cryptographic signing of OCI container images (Cosign), vulnerability scanning (SBOM / CVE triage), release branch management, and rollback policy enforcement.
- **Key Deliverables**: Image signing automation, Secure Boot enrollment documentation, CVE triage reports, release candidate qualification.
- **Prerequisites**: Public Key Infrastructure (PKI), UEFI Secure Boot mechanics, Sigstore/Cosign, Linux namespace security and SELinux.

### 8. Documentation & Research Coordinator
- **Responsibilities**: Maintains repository documentation hygiene, ensures ADRs are kept up to date, coordinates deep-dive research spikes, and maintains the team learning curriculum.
- **Key Deliverables**: Research reports, ADR templates, documentation linting automation, onboarding guides.
- **Prerequisites**: Technical writing, GitHub markdown standards, operating system research synthesis.

---

## 2. Small Team Consolidation Guidelines

When operating with a small human engineering team (e.g. 2 to 4 engineers), roles may be consolidated according to natural technical affinities:

```text
Consolidation Map (3-Person Team Example):

┌───────────────────────────────────────┐
│ Engineer A: Core Platform Lead        │
│ - Linux Platform & Image-Build        │
│ - Systems & Performance               │
└───────────────────────────────────────┘
                   │
┌───────────────────────────────────────┐
│ Engineer B: Gaming & Experience Lead  │
│ - Gaming Compatibility & Graphics     │
│ - User-Interface & Applications       │
└───────────────────────────────────────┘
                   │
┌───────────────────────────────────────┐
│ Engineer C: Quality & Operations Lead │
│ - QA & Hardware Testing               │
│ - Security & Release                  │
│ - Product & Documentation             │
└───────────────────────────────────────┘
```

### Critical Separation of Review:
> [!CAUTION]
> **Independent Review Rule**: To prevent critical bugs or regressions from reaching production:
> - The engineer implementing a base image or kernel change **MUST NOT** be the sole reviewer approving its release.
> - **QA & Testing** and **Security & Release** retain independent veto power over any pull request impacting system stability or security boundaries.
