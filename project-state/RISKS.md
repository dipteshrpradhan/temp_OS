# Risk Register & Mitigations: THELKA OS

Operating system development presents significant technical, security, legal, and operational hazards. This document identifies active risks, their severity and likelihood, and actionable mitigation strategies.

---

## 1. Technical & Compatibility Risks

| Risk ID | Description | Severity | Likelihood | Mitigation Strategy |
|---|---|---|---|---|
| **TECH-01** | **Ring 0 Anti-Cheat Incompatibility**: Major competitive titles (Valorant, Call of Duty) mandate Windows kernel drivers that will never execute in Linux/Wine. | High | Certain | Document as an explicit non-goal. Focus on titles with native Linux or Proton EAC/BattlEye support (CS2, Dota 2, Overwatch 2). |
| **TECH-02** | **NVIDIA Driver Staging Fragility**: Updating NVIDIA proprietary drivers on an immutable base can cause black screens if kernel modules fail to build. | High | Medium | Pre-compile and test NVIDIA kernel modules in CI before publishing image layers. Maintain dual A/B rollback deployments. |
| **TECH-03** | **Wayland Explicit Sync Edge Cases**: Older game titles or Wine versions may present tearing or stutter during presentation queue transitions. | Medium | Medium | Validate `linux-drm-syncobj` protocol handshakes across Mesa and NVIDIA drivers; maintain fallback presentation paths. |
| **TECH-04** | **Hybrid CPU Scheduling Inefficiency**: Linux scheduler assigning heavy game threads to Intel Efficiency cores or AMD non-V-Cache CCDs. | Medium | High | Integrate automated topology-aware process pinning via GameMode and custom udev core-affinity helpers. |

---

## 2. Legal & Licensing Risks

| Risk ID | Description | Severity | Likelihood | Mitigation Strategy |
|---|---|---|---|---|
| **LEGAL-01** | **Steam Client Redistribution Violation**: The Valve Steam client is proprietary software and cannot be re-hosted or redistributed inside an OS image without permission. | High | High | Do NOT bake the Steam client binary directly into the base OS image. Provide an unprivileged post-install bootstrap script or Flatpak runtime that downloads Steam directly from Valve servers. |
| **LEGAL-02** | **NVIDIA Proprietary Driver Licensing**: Bundling proprietary NVIDIA user-space libraries must comply with NVIDIA EULA restrictions. | Medium | Medium | Adhere to NVIDIA redistribution guidelines; utilize the open-source kernel modules (`nvidia-open`) where possible. |
| **LEGAL-03** | **GPLv2 Kernel License Compliance**: Distributing modified Linux kernel binaries requires providing corresponding source code. | High | Low | Maintain all kernel configurations, patches, and build scripts publicly in this repository with automated source archive generation in CI. |

---

## 3. Project & Resource Risks

| Risk ID | Description | Severity | Likelihood | Mitigation Strategy |
|---|---|---|---|---|
| **PROJ-01** | **Scope Creep & "From-Scratch" Trap**: Attempting to write custom kernels, custom filesystems, or custom compilers rather than leveraging mature upstream components. | Critical | Medium | Enforce ADR 0001 (`bootc` / OSTree foundation). Reject speculative custom components unless justified by empirical benchmark data. |
| **PROJ-02** | **AI Agent Context Drift & Desynchronization**: Multiple AI coding agents operating across conversations without shared state or verification evidence. | High | Medium | Strictly enforce [`AGENTS.md`](../AGENTS.md) and [`team/handoff-rules.md`](../team/handoff-rules.md). Require agents to update [`CURRENT_STATE.md`](CURRENT_STATE.md) with verifiable evidence. |
| **PROJ-03** | **Hardware Test Bench Shortages**: Lack of physical access to all GPU/display permutations during early development. | Medium | High | Emulate target hardware via QEMU/KVM virtual machines for Tier 1-3 testing; gate Tier 4 releases on community/team test benches. |
