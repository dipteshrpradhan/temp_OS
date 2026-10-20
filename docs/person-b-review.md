# Engineering Review & Subsystem Assessment — Person B

- **Role**: Gaming Graphics & Compatibility Engineer (Engineer B)
- **Author**: Person B
- **Date**: 2026-10-20
- **Target Subsystem**: Graphics Drivers, Display Pipeline, Translation Layers, and Compatibility Testing
- **Target Hardware / Environment**: NVIDIA GeForce RTX 4060 | Windows 11 with Fedora Linux 44 under WSL 2

---

## 1. Project Status

### Project Scope & Architectural Vision
Arena OS is conceived as an appliance-grade, immutable, low-latency operating system foundation engineered specifically for competitive and esports PC gaming ([`README.md`](../README.md), [`docs/vision/product-vision.md`](vision/product-vision.md)). Its goal is to eliminate background latency spikes ("micro-stutter"), fragile package updates, and display server overhead common to general-purpose desktop operating systems.

The core architecture rests upon three pillars:
1. **Deterministic Latency & Frame Pacing**: Direct Wayland micro-compositing via Gamescope, Wayland Explicit Sync (`linux-drm-syncobj-v1`), tearing control (`wp_tearing_control_v1`), and topology-aware CPU scheduling ([`README.md`](../README.md), [`research/graphics-and-display-stack.md`](../research/graphics-and-display-stack.md)).
2. **Atomic Reliability & Instant Rollback**: An immutable `/usr` root built on the `bootc` / OSTree paradigm (Fedora Atomic / Universal Blue base) ensuring atomic updates and single-reboot rollback if regressions occur ([`docs/architecture/adr/0001-initial-platform.md`](architecture/adr/0001-initial-platform.md), [`docs/operations/recovery-guide.md`](operations/recovery-guide.md)).
3. **Reproducibility & Host Safety**: Operating system images defined as layered OCI container images built via unprivileged container tooling (`podman build`) without root host access ([`docs/operations/build-guide.md`](operations/build-guide.md)).

### Current Lifecycle Phase: Milestone 0 (Scaffolding & Architectural Research)
- **Verified Status**: The project is strictly in the **research and architectural specification stage** ([`project-state/CURRENT_STATE.md`](../project-state/CURRENT_STATE.md), [`plans/milestones/M0-foundation-scaffold.md`](../plans/milestones/M0-foundation-scaffold.md)). It is not yet in prototype or implementation.
- **Completed Components (Verified Facts)**:
  - 8 foundational tasks (TASK-001 through TASK-008) covering OS comparison, ADR 0001, project governance (`AGENTS.md`, `CONTRIBUTING.md`, `SECURITY.md`), system architecture, specialized research papers, operational guides, team structure, and test framework.
  - Safe local documentation validator ([`scripts/validate_docs.py`](../scripts/validate_docs.py)) verified passing with exit code `0` (57 files checked, 71 internal links verified).
- **Unfinished Components (Verified Facts)**:
  - Pending human sign-off on decisions `DEC-001` through `DEC-005` in [`project-state/DECISIONS_PENDING.md`](../project-state/DECISIONS_PENDING.md) (most critically ADR 0001 platform choice).
  - Source tree (`src/`) contains only a placeholder [`src/README.md`](../src/README.md); directories `src/images/`, `src/session/`, and `src/tuning/` are unpopulated on this branch.
  - Test tree (`tests/`) contains only placeholder READMEs; no automated test runners exist on this branch.
  - Zero compiled images, installation media, kernel binaries, or executable drivers exist.

---

## 2. Team Responsibilities

The project model consolidates 8 engineering disciplines into a 3-person team layout ([`team/roles.md`](../team/roles.md), [`team/ownership.md`](../team/ownership.md)):

```mermaid
graph TD
    subgraph PersonA [Person A: Core Platform Lead]
        A1[Linux Platform & Image-Build]
        A2[Systems & Performance]
        A_Out[Outputs: Base Containerfile, OSTree, sysctl, GameMode, PipeWire]
    end

    subgraph PersonB [Person B: Gaming & Experience Lead]
        B1[Gaming Compatibility & Graphics]
        B2[User-Interface & Applications]
        B_Out[Outputs: Gamescope Session, Driver Staging Specs, Proton/DXVK Validation, Compatibility Logs]
    end

    subgraph PersonC [Person C: Quality & Operations Lead]
        C1[QA & Hardware Testing]
        C2[Security & Release]
        C3[Product & Documentation]
        C_Out[Outputs: CI Workflows, QEMU Smoke Tests, MangoHud Analyzers, Cosign Signing, Release Process]
    end

    A_Out -->|Base Image with Drivers & Low-Latency Kernel| PersonB
    B_Out -->|Session Units & Driver Specs| PersonA
    B_Out -->|Compatibility Matrix & Benchmarks| PersonC
    C_Out -->|Automated VM Gates & Signed Releases| PersonA
    C_Out -->|Telemetry Harnesses & QA Sign-Off| PersonB
```

### Roles Breakdown & Interconnections

1. **Person A (Core Platform Lead)**:
   - *Disciplines*: Linux Platform & Image-Build Engineer + Systems & Performance Engineer.
   - *Deliverables*: Base OS definition (`Containerfile.base`, `bootc`, OSTree, Dracut, systemd), low-latency kernel tuning, CPU topology scheduling (Intel P/E cores, AMD 3D V-Cache), PipeWire pro-audio quantum tuning, and GameMode integration.
   - *Subsystem Scope*: Codeowner of `src/images/` and `src/tuning/`.
   - *Team Connection*: Person A builds the foundational container image that packages the kernel, Mesa, and NVIDIA drivers specified by Person B, while tuning system latency for Person B's gaming session.

2. **Person B (Gaming & Experience Lead)**:
   - *Disciplines*: Gaming Compatibility & Graphics Engineer + User-Interface & Application Engineer.
   - *Deliverables*: GPU driver integration specs (Mesa RADV, NVIDIA Open, Intel Xe), Wayland display protocols, Gamescope micro-compositor optimization, Steam/Proton/Wine compatibility, anti-cheat runtime integration, session launcher scripts, KDE Plasma integration, and Flatpak application bundling.
   - *Subsystem Scope*: Codeowner of `src/session/`.
   - *Team Connection*: Person B configures the display server and gaming runtime that sits on top of Person A's base OS, while feeding test results, driver quirks, and telemetry back to Person A and Person C.

3. **Person C (Quality & Operations Lead)**:
   - *Disciplines*: QA, Automation & Hardware Testing Engineer + Security & Release Engineer + Product & Documentation Coordinator.
   - *Deliverables*: Automated CI workflows, headless QEMU/KVM VM smoke tests, physical hardware test benches, MangoHud telemetry analyzers, Secure Boot key management (Shim/MOK), Cosign image signing, SBOM/CVE triage, release process, and documentation hygiene.
   - *Subsystem Scope*: Codeowner of `tests/`, `docs/testing/`, `docs/operations/`, `scripts/`, and `.github/`.
   - *Team Connection*: Person C gates all changes submitted by Person A and Person B through automated testing, validates hardware test benches, and cryptographically signs images for release.

---

## 3. Person B's Role: Gaming Graphics & Compatibility Engineer

As Person B, planned responsibilities and boundaries within the project include:

### 1. NVIDIA GPU Driver Integration & Validation
- Specifying the exact driver packaging and module configuration for modern NVIDIA hardware (e.g., driver 560+ for Wayland Explicit Sync).
- Differentiating between open kernel modules (`nvidia-open`) and proprietary modules across GPU architectures (Turing, Ampere, Ada Lovelace / RTX 40-series).
- Validating GPU System Processor (GSP) firmware staging and required kernel parameters (`nvidia-drm.modeset=1`, `nvidia-drm.fbdev=1`).

### 2. Vulkan Graphics API & Wayland Display Protocol
- Validating the Vulkan 1.3 loader, extension support, and hardware device enumeration.
- Ensuring Wayland Explicit Sync (`linux-drm-syncobj-v1`) is operational across drivers and compositors to prevent presentation micro-stutter and frame flickering.
- Tuning Valve's Gamescope micro-compositor for direct KMS scanout, embedded spatial scaling (FSR 1.0/integer), and tearing protocol support (`wp_tearing_control_v1`).

### 3. Steam & Proton Runtime Environment
- Managing Proton compatibility tools (Valve Proton, Proton Experimental, GE-Proton).
- Ensuring anti-cheat runtime bridges (Easy Anti-Cheat `easyanticheat_x64.so` and BattlEye) function across the Wine boundary for opt-in competitive titles.
- Establishing user-space sandboxing boundaries so Steam libraries remain isolated from immutable root files.

### 4. DXVK & VKD3D-Proton Translation Layers
- Monitoring Direct3D 9/10/11 translation to Vulkan via DXVK and Direct3D 12 translation via VKD3D-Proton.
- Managing translation layer environment variables (`DXVK_HUD`, `DXVK_ASYNC`, `VKD3D_DEBUG`).
- Formulating shader pre-caching and Graphics Pipeline Library (GPL) strategies to eliminate in-game shader compilation hitches.

### 5. Game Compatibility & Performance Diagnostics
- Designing and executing game compatibility test runs for competitive esports titles.
- Capturing frame-rate and frame-time telemetry via MangoHud, focusing on $FPS_{avg}$, $P_{99}$, and $P_{99.9}$ metrics.
- Performing structured diagnostic triage to determine whether a fault originates in the OS base, GPU driver, Vulkan loader, translation layer, or game engine.

---

## 4. Existing Documentation & Relevant File Paths

The following repository files contain existing work relevant to Person B's subsystem:

| Repository Path | Document Title | Contents & Relevance to Person B | Current Status |
|---|---|---|---|
| [`research/graphics-and-display-stack.md`](../research/graphics-and-display-stack.md) | Research: Graphics Driver & Display Compositor Stack | Authored by Gaming Compatibility & Graphics Lead. Details AMD (`amdgpu`+RADV) vs NVIDIA (`nvidia-open` 555+/560+), GBM vs EGLStreams, Gamescope direct scanout, and Wayland Explicit Sync (`linux-drm-syncobj-v1`). | Complete as architectural research; lacks practical execution commands or packaging recipes. |
| [`research/anti-cheat-landscape.md`](../research/anti-cheat-landscape.md) | Research: Anti-Cheat Landscape & Compatibility Realities | Authored by Gaming Compatibility & Graphics Lead. Analyzes Ring 0 Windows anti-cheat vs Proton bridges (EAC/BattlEye) vs Native/User-space (VAC/Warden). Catalogs initial 10-game compatibility matrix (CS2, Dota 2, Overwatch 2, etc.). | Complete as research; lacks operational test procedures or automated test scripts. |
| [`research/cpu-gpu-optimization.md`](../research/cpu-gpu-optimization.md) | Research: CPU & GPU Scheduling, Topology & Optimization | Details Intel hybrid scheduling, AMD 3D V-Cache CCD pinning, GameMode governors, and hardware telemetry interfaces (`nvidia-smi`, NVML, `hwmon`, `sysfs`). | Complete as research; tuning configs in `src/tuning/` not yet written. |
| [`docs/architecture/component-map.md`](architecture/component-map.md) | Component Map & Boundaries: Arena OS | Visualizes subsystem interactions between Steam, Proton/Wine, MangoHud, Gamescope, Wayland protocols, and DRM/KMS GPU drivers. | Complete architecture specification; no runtime implementation yet. |
| [`docs/architecture/system-overview.md`](architecture/system-overview.md) | System Architecture Overview: Arena OS | Outlines the complete software stack from hardware and kernel drivers up to Gamescope session and Steam Big Picture UI. | Complete architecture specification. |
| [`docs/architecture/adr/0001-initial-platform.md`](architecture/adr/0001-initial-platform.md) | ADR 0001: Initial Platform Architecture Decision | Recommends Fedora Atomic / `bootc` base. References SteamOS 3 and Universal Blue (Bazzite) as validation that Gamescope, Steam, Proton, and NVIDIA drivers work well in containerized immutable OS images. | Complete proposal; pending human review (`DEC-001`). |
| [`docs/learning/os-fundamentals.md`](learning/os-fundamentals.md) | OS Engineering Fundamentals & Learning Roadmap | Staged learning curriculum. Stage 3 covers DRM/KMS, GBM, Gamescope, Explicit Sync, and Tearing. Stage 4 covers Wine, Proton, DXVK, VKD3D-Proton, and shader pre-caching. Includes nested Gamescope exercise. | Complete educational reference. |
| [`docs/testing/hardware-matrix.md`](testing/hardware-matrix.md) | Hardware Qualification Matrix: Arena OS | Defines Tier 1 qualification standards (Vulkan 1.3 pass, VRR, low-latency audio, 60-min stability loop). Catalogs BENCH-01 through BENCH-04. Includes test log template. | Incomplete skeleton; all 4 benches are marked "Planned". RTX 4060 omitted. Zero test logs. |
| [`docs/testing/test-strategy.md`](testing/test-strategy.md) | Test Strategy & Quality Assurance Framework | Defines 5-tier testing pyramid: Tier 4 (Hardware Qualification) and Tier 5 (Competitive Performance & Frame Pacing via MangoHud $P_{99}$/$P_{99.9}$). | Complete strategy; automated test runners for Tiers 2–5 not yet implemented. |
| [`docs/vision/success-metrics.md`](vision/success-metrics.md) | Success Metrics: Arena OS | Establishes quantifiable KPIs: $P_{99} \le 1.15\times$, $P_{99.9} \le 2.0\times$ frame time, $0\text{ms}$ compositor delay, 100% compatibility for top 50 esports titles without Ring 0 anti-cheat. | Complete metric definitions; no benchmark data collected yet. |
| [`src/README.md`](../src/README.md) | Source Tree Planned Architecture | Defines planned layout: `src/images/`, `src/session/` (Gamescope units), `src/tuning/`. | Placeholder only; no source code exists. |
| [`tests/README.md`](../tests/README.md) | Automated Test Suites | References planned unit and integration test directories. | Placeholder only; no test scripts exist. |

---

## 5. Current Gaps & Unresolved Technical Questions

### 1. Responsibility Ambiguities (Verified Facts)
- **Driver Packaging vs. Image Ownership**:
  - [`team/roles.md`](../team/roles.md) lists "graphics driver staging" under Person B.
  - [`team/ownership.md`](../team/ownership.md) assigns `src/images/` (where base image Containerfiles reside) exclusively to Person A, while Person B owns `src/session/`.
  - *Recommendation*: Clarify that Person B authors driver specifications, modprobe options, and test validation, while Person A maintains the actual `Containerfile` recipes.
- **Hardware Bench Testing vs. Game Compatibility Testing**:
  - [`docs/testing/hardware-matrix.md`](testing/hardware-matrix.md) lists "Tested By: QA Lead" (Person C) for physical benches BENCH-01 to BENCH-04.
  - Person B is assigned to game compatibility testing and graphics validation, yet has no documented ownership in `docs/testing/`.
  - *Recommendation*: Clarify that Person C owns VM and physical OS boot smoke tests, while Person B owns game-level compatibility, Proton validation, and MangoHud latency benchmarks.

### 2. Missing Documentation & Technical Gaps (Verified Facts)
- **RTX 4060 Hardware Omission**: [`docs/testing/hardware-matrix.md`](testing/hardware-matrix.md) catalogs RTX 4080 Super (BENCH-02) and RTX 3060 (BENCH-03), but completely omits Person B's testing GPU (RTX 4060).
- **DXVK & VKD3D Configuration Void**: No documentation or template exists for DXVK configuration files (`dxvk.conf`), frame-rate limits, async shader options, or VKD3D proton parameters.
- **Zero Real Test Evidence**: All 4 benches in `docs/testing/hardware-matrix.md` are marked "Planned". No physical test logs exist anywhere in the repository.
- **Graphics Troubleshooting Void**: The repository has zero documentation on how to isolate display crashes, driver errors, or Proton stalls.

### 3. Git & Branch Inconsistencies (Verified Facts)
- **Branch Naming Deviation**: The current working branch is named `graphics-manager`. [`CONTRIBUTING.md:L21-23`](../CONTRIBUTING.md#L21-L23) mandates `feature/<task-id>-<description>` or `research/<topic>`.
- **Divergent Remote Branch (`origin/demo`)**: Remote branch `origin/demo` contains commit `681c2f3` with 29 modified/added files (including ADR 0002–0004, `TASK-010`, `TASK-011`, `src/images/Containerfile.base`, and VM test scripts) that do not exist on `main` or `graphics-manager`. A team-level synchronization is needed to avoid conflicting work.

---

## 6. Recommended Next Tasks for Person B

The following three tasks are prioritized based on Person B's technical profile (learning Linux gaming internals, intermediate NVIDIA knowledge, favoring diagnostic reasoning over excessive coding):

### Task 1 (Priority 1): Author the Graphics, Vulkan, and Proton Troubleshooting Runbook
- **Objective**: Create a step-by-step diagnostic triage guide for identifying whether a graphical hitch, black screen, crash, or stutter originates from the OS/display server, NVIDIA driver, Vulkan API layer, DXVK/VKD3D translation layer, or the game itself.
- **Target File**: `docs/testing/graphics-troubleshooting.md` (to be referenced from [`docs/testing/test-strategy.md`](testing/test-strategy.md) and [`docs/testing/README.md`](testing/README.md)).
- **Expected Deliverable**: A practical diagnostic manual providing:
  1. API and driver sanity commands (`nvidia-smi`, `vulkaninfo --summary`, `vkcube`).
  2. Proton and translation debug environment variables (`PROTON_LOG=1`, `DXVK_HUD=fps,frametimes,devinfo`, `VKD3D_DEBUG=warn`).
  3. Gamescope session log collection (`journalctl --user -u gamescope`) to isolate Wayland explicit sync hangs or direct scanout failures.
  4. A structured decision tree to diagnose root causes across the graphics stack.

### Task 2 (Priority 2): Define the Game Compatibility & Proton Verification Protocol
- **Objective**: Expand beyond the high-level 10-game matrix in `research/anti-cheat-landscape.md` to establish a standardized game compatibility testing procedure and logging template.
- **Target File**: `docs/testing/game-compatibility-matrix.md` (to be linked from [`docs/testing/hardware-matrix.md`](testing/hardware-matrix.md)).
- **Expected Deliverable**: An operational game testing protocol and log template:
  1. Standardized Proton version staging (Proton Experimental vs. GE-Proton).
  2. Shader cache warming rules to distinguish initial shader compilation hitching from runtime engine stutter.
  3. Standardized MangoHud capture procedures ($FPS_{avg}$, $P_{99}$, $P_{99.9}$).
  4. Test verification cards for initial benchmark targets (e.g., Counter-Strike 2 native Vulkan vs. Overwatch 2 via Proton).

### Task 3 (Priority 3): Author the NVIDIA Driver Integration & GSP Firmware Technical Specification
- **Objective**: Document the exact packaging and configuration requirements for modern NVIDIA drivers on an immutable Fedora Atomic / `bootc` base (specifically for Ada Lovelace / RTX 40-series hardware like Person B's RTX 4060).
- **Target File**: `research/nvidia-driver-architecture.md` (extending [`research/graphics-and-display-stack.md`](../research/graphics-and-display-stack.md)).
- **Expected Deliverable**: A technical specification document detailing:
  1. `nvidia-open` kernel modules vs. proprietary blob selection for Ada Lovelace / RTX 40-series hardware.
  2. GSP (GPU System Processor) firmware staging requirements.
  3. Mandatory kernel arguments (`nvidia-drm.modeset=1`, `nvidia-drm.fbdev=1`).
  4. Driver 560+ requirements for Wayland Explicit Sync (`linux-drm-syncobj-v1`) to prevent Gamescope flickering.

---

## 7. Environment Limitations: Windows & Fedora under WSL 2 vs. Native Linux

Person B operates on a Windows 11 host with Fedora Linux 44 under WSL 2, utilizing an NVIDIA GeForce RTX 4060 GPU. Understanding the boundary between virtualized and bare-metal testing is essential:

```text
Bare-Metal Linux Gaming Stack:
[Game] -> [Proton/DXVK] -> [Vulkan Loader] -> [Gamescope Micro-Compositor]
                                                      │ (Direct Scanout / DRM Lease)
                                                      ▼
                                             [/dev/dri/card0 (DRM/KMS)]
                                                      │
                                             [nvidia-open.ko + GSP Firmware]
                                                      │
                                             [Physical RTX 4060 Hardware]

WSL 2 Paravirtualized Environment:
[Game / vkcube] -> [Vulkan Loader] -> [d3d12.so / libdxcore.so]
                                                      │
                                             [/dev/dxg (Hyper-V Paravirtual Bus)]
                                                      │
                                             [Windows Host NVIDIA Driver]
                                                      │
                                             [Windows DWM / Compositor]
                                                      │
                                             [Physical RTX 4060 Hardware]
```

### What CAN Be Researched and Tested in Windows / WSL 2
1. **Documentation & Validation Tooling**: Authoring markdown specifications, maintaining link integrity, and running repository validation scripts (`python scripts/validate_docs.py`).
2. **Container Image Construction**: Authoring and building unprivileged OCI container images via Podman or Docker inside WSL 2.
3. **Basic User-Space Vulkan Verification**: Running basic Vulkan user-space tests (e.g. `vkcube`, `vulkaninfo`) mediated by WSLg to verify API calling syntax.
4. **Shell & Python Automation**: Authoring and linting test harness scripts, parser tools, and systemd service unit files.

### What CANNOT Be Tested in WSL 2 (Requires Native Linux Hardware)
1. **Native Linux Kernel Modules (`nvidia-open.ko`)**: WSL 2 does **not** load native Linux kernel display drivers. Hardware access is paravirtualized via Hyper-V (`/dev/dxg`) communicating with the Windows host driver. Modprobe parameters, kernel module signing (MOK), and GSP firmware loading cannot be validated in WSL 2.
2. **DRM / KMS Direct Scanout**: WSLg presents windows through a remote desktop protocol (RDP) bridge to the Windows Desktop Window Manager (DWM). Native Linux Direct Rendering Manager (`/dev/dri/card0`) direct scanout and DRM leasing to Gamescope cannot operate.
3. **Variable Refresh Rate (VRR / G-Sync)**: VRR protocols and tearing control (`wp_tearing_control_v1`) cannot be tested across the WSLg display proxy.
4. **Frame Pacing & Latency Telemetry**: Frame-time benchmarks ($P_{99}$, $P_{99.9}$) taken under WSL 2 reflect Windows host scheduling, Hyper-V virtualization overhead, and DWM compositing latency. They are invalid for evaluating bare-metal Arena OS gaming latency.
5. **Low-Latency PipeWire Audio**: Real-time PipeWire audio quanta (e.g. 64 samples at 48kHz / 1.33ms buffer) cannot be reliably tested over WSL 2's PulseAudio/RDP bridge.

---

## 8. Sources and Evidence

Every finding in this review is grounded in verified repository files:

| Finding | Repository File & Location | Nature of Evidence |
|---|---|---|
| Project is in Milestone 0 (Scaffolding / Research) | [`README.md:L8,L23-28`](../README.md#L8); [`project-state/CURRENT_STATE.md:L3-15`](../project-state/CURRENT_STATE.md#L3-L15); [`plans/milestones/M0-foundation-scaffold.md:L1-36`](../plans/milestones/M0-foundation-scaffold.md#L1-L36) | Verified Fact |
| Proposed OS base is `bootc` / OSTree (Fedora Atomic) | [`docs/architecture/adr/0001-initial-platform.md:L72-82`](architecture/adr/0001-initial-platform.md#L72-L82); [`README.md:L44-52`](../README.md#L44-L52) | Verified Fact |
| Person B is Gaming Compatibility & Graphics Lead | [`team/roles.md:L27-31,L68-71`](../team/roles.md#L27-L31); [`team/ownership.md:L18`](../team/ownership.md#L18); [`.github/CODEOWNERS:L23`](../.github/CODEOWNERS#L23) | Verified Fact |
| Person B authored graphics and anti-cheat research | [`research/graphics-and-display-stack.md:L3`](../research/graphics-and-display-stack.md#L3); [`research/anti-cheat-landscape.md:L3`](../research/anti-cheat-landscape.md#L3) | Verified Fact |
| Source tree `src/` contains no code or recipes | [`src/README.md:L5-7`](../src/README.md#L5-L7); filesystem listing of `src/` | Verified Fact |
| Test tree `tests/` contains no automated runners | Filesystem listing of `tests/integration/` and `tests/unit/` | Verified Fact |
| Safe doc validator script passes cleanly | Console execution of `scripts/validate_docs.py` (exit code `0`) | Execution Evidence |
| Hardware test matrix has zero recorded test runs | [`docs/testing/hardware-matrix.md:L23-29`](testing/hardware-matrix.md#L23-L29) | Verified Fact |
| RTX 4060 omitted from hardware matrix | [`docs/testing/hardware-matrix.md:L23-29`](testing/hardware-matrix.md#L23-L29) | Verified Fact |
| Branch `origin/demo` contains divergent unmerged work | Git log `681c2f3` vs `graphics-manager` | Verified Fact |
| WSL 2 paravirtualization constraints on graphics | Comparison of WSL 2 `/dev/dxg` architecture with native Linux DRM/KMS | Architectural Deduction |
