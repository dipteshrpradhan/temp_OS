# Steam, Proton & Vulkan Integration Specification

- **Owner:** Person B — Gaming Graphics & Compatibility Lead  
- **Reviewers:** Person A — Platform Lead; Person C — QA, Monitoring & Release  
- **Status:** Draft — Pending Technical Review  
- **Milestone:** M2 — Runtime Integration Planning  
- **Related Task:** TASK-013  
- **Target Platform Baseline:** Fedora 44 (proposed; pending platform architecture decisions)  
- **Last Updated:** 2026-10-24  

---

## 1. Purpose & Functional Boundaries

### 1.1 Objective

This document defines the architectural specification and integration planning for supporting Windows and Linux games on THELKA OS via Steam for Linux, Proton, Vulkan, and graphics-driver translation layers. Special focus is given to modern NVIDIA graphics architectures alongside open-source Mesa drivers on the proposed Fedora 44 immutable baseline.

This document is a technical design and planning specification. It does not certify that any game, driver, or runtime stack is currently functional on THELKA OS, nor does it authorize runtime implementation.

### 1.2 In Scope

- Execution boundaries and interaction between the Steam client, Proton, Vulkan loader, translation layers, and host GPU drivers.
- Distinct conceptual execution paths for native Vulkan, DirectX 9/10/11 (via DXVK), and DirectX 12 (via VKD3D-Proton).
- Host and containerized graphics userspace dependencies, explicitly covering 64-bit (`x86_64`) and 32-bit (`i686`) library requirements.
- NVIDIA proprietary and `nvidia-open` driver integration requirements, kernel-module parameters, GSP firmware, and Secure Boot considerations.
- High-level interaction between the containerized Steam Linux Runtime (`pressure-vessel`) and host GPU driver providers.
- Preliminary game compatibility test matrix and evidence-backed failure classification schema.
- Cross-subsystem interface contracts with Person A (Platform) and Person C (QA & Release).
- Risk analysis and architectural dependency mappings for pending decisions (DEC-001, DEC-002, DEC-004).

### 1.3 Out of Scope

- Packaging, installing, or deploying Steam, Proton, or graphics drivers into repository images.
- Implementing game-launch wrappers, systemd service units, or container automation.
- Modifying Proton source code, building custom Wine binaries, or applying downstream game patches.
- Bypassing third-party anti-cheat systems, DRM mechanisms, or licensing restrictions.
- Asserting compatibility or performance claims without verifiable native Linux test evidence.

### 1.4 Current Status & Evidence Invariant

All integration workflows and test requirements in this document are initial planning specifications. Statuses across compatibility matrices remain **Not Tested** or **Unverified** until physical hardware test evidence is collected and recorded. Exploratory execution within WSL 2 / WSLg does not satisfy native Linux validation criteria.

---

## 2. Architecture Context & Conceptual Graphics Paths

### 2.1 Subsystem Stack Overview

THELKA OS achieves high-performance gaming through a layered graphics pipeline where Windows game system calls and Direct3D commands are translated in user space to standard Vulkan API calls:

```text
┌────────────────────────────────────────────────────────────────────────┐
│                        Game (Native or Windows)                        │
└───────────────────────────────────┬────────────────────────────────────┘
                                    │
    ┌───────────────────────────────┴───────────────────────────────┐
    │ Windows DirectX Title                                         │ Native Linux Game
    ▼                                                               ▼
┌──────────────────────────────────────┐                ┌───────────────────────┐
│ Proton / Wine Translation Layer      │                │ Native Linux Runtime  │
├──────────────────┬───────────────────┤                └───────────┬───────────┘
│ Direct3D 9/10/11 │ Direct3D 12       │                            │
│ (DXVK)           │ (VKD3D-Proton)    │                            │
└─────────┬────────┴─────────┬─────────┘                            │
          │                  │                                      │
          ▼                  ▼                                      │
┌──────────────────────────────────────────────────────────────────┐│
│ Vulkan API Standard Calls (Vulkan 1.3+)                          ││
└─────────────────────────────────┬────────────────────────────────┘│
                                  │                                 │
                                  ▼                                 ▼
┌───────────────────────────────────────────────────────────────────────┐
│ Vulkan Loader (libvulkan.so.1 / ICD Discovery)                        │
└───────────────────────────────────┬───────────────────────────────────┘
                                    │
                                    ▼
┌───────────────────────────────────────────────────────────────────────┐
│ GPU Vulkan Userspace Driver (NVIDIA libnvidia-vulkan / Mesa RADV)     │
└───────────────────────────────────┬───────────────────────────────────┘
                                    │
                                    ▼
┌───────────────────────────────────────────────────────────────────────┐
│ Kernel Graphics Subsystem (DRM/KMS, nvidia-drm / amdgpu, GSP/Firmware)│
└───────────────────────────────────┬───────────────────────────────────┘
                                    │
                                    ▼
┌───────────────────────────────────────────────────────────────────────┐
│ Physical Display & Hardware Plane (Direct KMS Scanout / Gamescope)    │
└───────────────────────────────────────────────────────────────────────┘
```

### 2.2 Conceptual Execution Paths

1. **DirectX 9, 10, and 11 Path (DXVK):**
   - **Flow:** Windows Game → Proton (Wine D3D DLL replacements) → **DXVK** → Vulkan Loader (`libvulkan.so.1`) → Vendor Vulkan Driver → GPU Kernel Module → GPU Hardware.
   - **Characteristics:** DXVK translates Direct3D state transitions, draw calls, and shaders into Vulkan commands and SPIR-V shaders. Utilizes the Vulkan Graphics Pipeline Library (`VK_EXT_graphics_pipeline_library`) where available to minimize runtime compilation stutter.
2. **DirectX 12 Path (VKD3D-Proton):**
   - **Flow:** Windows Game → Proton (Wine `d3d12.dll`) → **VKD3D-Proton** → Vulkan Loader → Vendor Vulkan Driver → GPU Kernel Module → GPU Hardware.
   - **Characteristics:** Directly maps Direct3D 12 root signatures, descriptor heaps, and command queues to Vulkan descriptors and pipelines. Demands strict Vulkan 1.3 compliance, descriptor indexing, and timeline semaphores.
3. **Native Linux Vulkan Path:**
   - **Flow:** Native Linux Executable → Vulkan Loader → Vendor Vulkan Driver → GPU Kernel Module → GPU Hardware.
   - **Characteristics:** Cleanest path with zero API translation overhead. Runs directly against Linux glibc and graphics libraries.
4. **Native Linux OpenGL Path:**
   - **Flow:** Native Linux Executable → `libGLX` / `libEGL` → Mesa or NVIDIA proprietary OpenGL driver → Kernel DRM/KMS → GPU.
   - **Characteristics:** Utilized by older native Linux titles and indie games; requires functional host OpenGL ICDs and matching 32-bit/64-bit loaders.

---

## 3. Steam Runtime & Host Graphics Driver Boundary

### 3.1 Steam Linux Runtime (`pressure-vessel`) Architecture

Valve's Steam client executes games inside an isolated container environment termed the **Steam Linux Runtime** (managed by `pressure-vessel`):
- **Container Isolation:** The game runs in a private mount namespace with isolated system libraries (e.g., `scout`, `soldier`, or `sniper` runtimes). This shields the game from variations in the host distribution's base userspace.
- **Host Graphics Passthrough:** Games cannot use graphics drivers containerized inside the runtime image because GPU hardware drivers must match the running kernel module exactly. `pressure-vessel` performs runtime discovery on the host and bind-mounts host graphics libraries, Vulkan ICDs, EGL providers, and DRI device nodes into the game's container namespace.

### 3.2 Discovery & Bind-Mount Requirements

For the Steam Linux Runtime to pass host graphics into games correctly on THELKA OS:
1. **Device Nodes:** Read/write access must be available to `/dev/dri/card*`, `/dev/dri/renderD*`, and (for NVIDIA) `/dev/nvidia0`, `/dev/nvidiactl`, and `/dev/nvidia-modeset` without requiring root privileges.
2. **ICD Json Manifests:** Standard Vulkan ICD manifests must be present in predictable host locations:
   - `/usr/share/vulkan/icd.d/`
   - `/etc/vulkan/icd.d/`
3. **Library Dynamic Linker Paths:** The host must expose both 64-bit (`/usr/lib64`) and 32-bit (`/usr/lib`) driver libraries with valid ldconfig caches so `pressure-vessel` can locate and encapsulate them.

---

## 4. 64-Bit & 32-Bit Graphics Userspace Dependencies

### 4.1 The 32-Bit (x86) Compatibility Requirement

While modern AAA games are predominantly 64-bit (`x86_64`), a significant catalog of Steam titles, legacy game launchers, and middleware remain 32-bit (`i686`):
- Steam's core client bootstrap and legacy update mechanisms contain 32-bit binaries.
- Direct3D 9 titles and older DirectX 11 indie games compiled as 32-bit executables require matching 32-bit translation libraries and 32-bit Vulkan driver endpoints.
- If 32-bit Vulkan or OpenGL drivers are missing, 32-bit games will fail to initialize graphics, crashing immediately upon launch with missing driver or device-loss errors.

### 4.2 Required Userspace Component Inventory

| Component Layer | 64-bit Package (`x86_64`) | 32-bit Compatibility Package (`i686`) | Architectural Purpose |
|---|---|---|---|
| **Vulkan Loader** | `vulkan-loader.x86_64` | `vulkan-loader.i686` | Exposes `libvulkan.so.1`; routes application calls to driver ICDs |
| **NVIDIA Vulkan Driver** | `xorg-x11-drv-nvidia-libs.x86_64` | `xorg-x11-drv-nvidia-libs.i686` | Provides `libnvidia-vulkan.so`; hardware rendering implementation |
| **NVIDIA OpenGL / GLX** | `xorg-x11-drv-nvidia-libs.x86_64` | `xorg-x11-drv-nvidia-libs.i686` | Exposes `libGLX_nvidia.so` and `libEGL_nvidia.so` |
| **Mesa Vulkan (AMD/Intel)**| `mesa-vulkan-drivers.x86_64` | `mesa-vulkan-drivers.i686` | Provides RADV (`libvulkan_radeon.so`) and ANV (`libvulkan_intel.so`) |
| **Generic Buffer Mgmt** | `libgbm.x86_64` | `libgbm.i686` | Buffer allocation and KMS scanout interchange |
| **X11 / Wayland Bridge** | `libX11.x86_64`, `libwayland-client.x86_64` | `libX11.i686`, `libwayland-client.i686` | Window system communication for Proton XWayland / Wayland surfaces |

*Packaging Constraint (DEC-001 / DEC-002):* On an immutable OSTree or `bootc` container image, multi-architecture library layering (`i686` alongside `x86_64`) must be structured during image build time in Person A's base Containerfile recipe. Adding 32-bit packages at runtime on an immutable root is not supported.

---

## 5. NVIDIA-Specific Dependencies & Integration Constraints

### 5.1 Kernel Module Architecture (`nvidia-open` vs. Proprietary)

For modern NVIDIA architectures on THELKA OS (Turing, Ampere, Ada Lovelace / RTX 40-series, and Blackwell / RTX 50-series):
1. **`nvidia-open` Kernel Modules:** The open-source kernel module flavor (dual MIT/GPL) is preferred for modern platforms. It transitions core GPU management to the on-chip **GPU System Processor (GSP)** firmware engine.
2. **GSP Firmware Requirement:** The image must stage compatible NVIDIA GSP firmware under `/usr/lib/firmware/nvidia/<driver-version>/`. Missing or mismatched GSP firmware will cause kernel module initialization failures during boot.
3. **Legacy Hardware Boundary:** Pre-Turing GPUs (Pascal / GTX 10-series and older) cannot use `nvidia-open` or GSP firmware and require legacy proprietary kernel modules (`nvidia.ko`). This boundary must be accounted for in Person A's hardware support tier.

### 5.2 Mandatory Kernel & DRM Parameters

To ensure compatibility with Gamescope, Wayland, and Vulkan frame presentation, the kernel command line must enforce:
- `nvidia-drm.modeset=1`: Enables Direct Rendering Manager kernel mode-setting, required for Wayland compositors and Gamescope display enumeration.
- `nvidia-drm.fbdev=1`: Provides a standard DRM framebuffer emulation interface, preventing black screens during early Plymouth/console handoff.

### 5.3 Secure Boot & Module Signing

- **The Problem:** Modern desktop PCs operating under UEFI Secure Boot will reject out-of-tree kernel modules (`nvidia.ko`, `nvidia-modeset.ko`, `nvidia-uvm.ko`, `nvidia-drm.ko`) unless signed by a trusted cryptographic key.
- **Architecture Strategy:** Person A must determine whether kernel modules are:
  1. Pre-compiled and signed with an official THELKA OS distribution key enrolled in the platform shim/MOK.
  2. Built using containerized akmods/kmods during OS image composition.
- **Rule:** Under no circumstances should disabling Secure Boot in UEFI firmware be prescribed as an ordinary user workaround for driver initialization defects.

### 5.4 Wayland Explicit Synchronization (`linux-drm-syncobj-v1`)

Historical out-of-order frame delivery and flickering on NVIDIA Wayland sessions stemmed from implicit synchronization mismatches. 
- **Requirement:** THELKA OS graphics targets require NVIDIA driver **560+** and Mesa **24.2+**.
- **Mechanism:** Explicit sync protocol (`linux-drm-syncobj-v1`) enables Proton, DXVK, Gamescope, and the NVIDIA driver to coordinate presentation timeline semaphores explicitly, eliminating visual tearing and frame-ordering anomalies.

---

## 6. Preliminary Game Compatibility Test Matrix

The following matrix establishes preliminary verification targets. Every test item is initially **Not Tested** until executed on verified THELKA OS test environments with complete metadata.

| Test ID | Test Area | Target Component / Path | Verification Method | Evidence Required to Pass | Status |
|---|---|---|---|---|---|
| **TST-VULK-01** | Vulkan Device Enumeration | Vulkan Loader & Driver | Query via `vulkaninfo` on 64-bit and 32-bit | Discovers physical GPU, reports Vulkan 1.3+, correct driver version; 0 validation errors | **Not Tested** |
| **TST-STM-01** | Steam Client Initialization | Steam Bootstrap & Runtime | Launch Steam client from clean non-root user session | Client window renders, connects, launches without missing 32-bit library warnings | **Not Tested** |
| **TST-PRT-01** | Proton Prefix Initialization | Proton Runtime Environment | Create clean wineprefix for default Proton release | Wineprefix generated without fatal DLL registration errors; runtime logs clean | **Not Tested** |
| **TST-DXVK-01** | Direct3D 9/10/11 Translation | DXVK (`d3d9`, `d3d11`) | Launch representative D3D11 title under Proton | DXVK HUD displays active API, Vulkan device match, successful frame rendering | **Not Tested** |
| **TST-VKD-01** | Direct3D 12 Translation | VKD3D-Proton (`d3d12`) | Launch representative D3D12 title under Proton | D3D12 device created; pipeline compilation succeeds; continuous frame presentation | **Not Tested** |
| **TST-NVULK-01**| Native Linux Vulkan Game | Native Vulkan Executable | Launch native Linux Vulkan binary (e.g. itch.io title) | Renders natively via host `libvulkan.so.1`; no translation layer in call stack | **Not Tested** |
| **TST-LIB32-01**| 32-bit Graphics Execution | 32-bit DXVK / OpenGL Title | Launch 32-bit executable under Proton | Resolves 32-bit loader and 32-bit NVIDIA/RADV drivers without missing library exits | **Not Tested** |
| **TST-PERF-01** | Frame Pacing & Latency | MangoHud & Performance Stack | Capture 5-minute repeatable game loop | $FPS_{avg}$, $P_{99}$, $P_{99.9}$ frame times captured; no persistent micro-stutter spikes | **Not Tested** |
| **TST-REGR-01** | Regression Stability | OS / Driver Update Delta | Re-test baseline game title across update builds | Consistent rendering, no regressions in launch success or frame-time distribution | **Not Tested** |

---

## 7. Failure Classification & Evidence Collection

When game launches fail, display artifacts appear, or crashes occur, issues must be isolated systematically across the stack.

### 7.1 Diagnostic Failure Categories

```mermaid
graph TD
    Fail[Graphics / Game Failure Occurs] --> Step1{Session & Devices OK?}
    Step1 -->|No| Cat1[1. Platform / Session Failure]
    Step1 -->|Yes| Step2{Vulkan Device Visible?}
    Step2 -->|No| Cat2[2. GPU Driver / Vulkan Loader Failure]
    Step2 -->|Yes| Step3{Proton Prefix / Launch OK?}
    Step3 -->|No| Cat3[3. Proton / Wine Configuration Failure]
    Step3 -->|Yes| Step4{API Translation Error?}
    Step4 -->|Yes: D3D9-11| Cat4A[4A. DXVK Translation Defect]
    Step4 -->|Yes: D3D12| Cat4B[4B. VKD3D-Proton Translation Defect]
    Step4 -->|No| Step5{Resource / Shader Stutter?}
    Step5 -->|Yes| Cat5[5. Resource Bottleneck / Shader Compilation]
    Step5 -->|No| Step6{Single Title Only?}
    Step6 -->|Yes| Cat6[6. Game-Specific Defect / Anti-Cheat Block]
    Step6 -->|No| Cat7[7. Unknown - Inconclusive Evidence]
```

1. **Platform or Session Initialization Failure:** User session fails, seat acquisition denied, or `/dev/dri/*` and `/dev/nvidia*` lack read/write permissions for the non-root user.
2. **GPU Driver or Vulkan Loader Failure:** Kernel module unloaded, missing GSP firmware, Vulkan ICD missing, or device enumeration fails (`VK_ERROR_INITIALIZATION_FAILED`).
3. **Proton / Wine Configuration Failure:** Wine prefix corruption, missing Windows DLL dependencies, or incompatibility with the selected Proton release.
4. **DXVK or VKD3D-Proton Translation Failure:** Direct3D feature level unsupported, shader translation compilation errors, or SPIR-V validation traps.
5. **Game-Specific Defect or Anti-Cheat Restriction:** Game engine defect, unsupported video codec (Media Foundation / WMF), or online anti-cheat barrier (EAC / BattlEye rejecting Linux runtime).
6. **Resource Bottleneck or Shader Compilation:** Severe frame drops attributable to initial shader compilation, VRAM exhaustion, or CPU thread starvation.
7. **Unknown — Insufficient Evidence:** Unreproducible crash or incomplete log capture. Must not be attributed to driver defects without reproducible isolation.

### 7.2 Minimum Required Diagnostic Artifacts

Every filed issue or incident report must contain:
- **Environment Metadata:** OS build identifier, kernel version, GPU model, active driver version, and desktop/Gamescope session mode.
- **Runtime Versions:** Steam version, Proton version (e.g. Proton 9.0-2, Experimental), DXVK / VKD3D-Proton release tags.
- **Log Outputs:**
  - Proton execution log (`PROTON_LOG=1 %command%`).
  - Vulkan loader diagnostic output (`VK_LOADER_DEBUG=all`).
  - Kernel ring buffer graphics excerpts (`dmesg -T | grep -E "nvidia|drm|vulkan|amdgpu"`).
  - Systemd user session journal for the game execution slice.
- **Reproduction Steps:** Step-by-step procedure to reliably trigger the failure.

---

## 8. Platform & Validation Interfaces

### 8.1 Inputs Required from Person A (Core Platform Lead)

| Interface Requirement | Technical Definition | Status |
|---|---|---|
| **Base Image Packaging** | Delivery mechanism for 64-bit and 32-bit Vulkan/NVIDIA userspace components in `Containerfile.base` | Requested |
| **Kernel Module Policy** | Selection between `nvidia-open` vs proprietary kernel modules and Secure Boot signing workflow | Requested |
| **Device Permissions** | Platform udev/systemd rules granting non-root user sessions access to `/dev/dri/*` and `/dev/nvidia*` | Requested |
| **Session Supervision** | Systemd user-session slice boundaries and lifecycle supervision for game launchers | Requested |

### 8.2 Outputs Provided to Person C (QA, Monitoring & Release)

| Telemetry / Artifact | Technical Definition | Status |
|---|---|---|
| **Standard Result Records** | Structured JSON/YAML test-record schemas for compatibility and benchmark execution | Provided |
| **Failure Classification Tree**| Decision flow for categorizing CI and manual test regressions across translation layers | Provided |
| **MangoHud Telemetry Specification** | Defined metrics list ($FPS_{avg}$, $P_{99}$, $P_{99.9}$, CPU/GPU utilization, VRAM usage) | Provided |

---

## 9. Architecture Decisions & Provisional Assumptions

The architecture defined in this specification depends directly on foundational project decisions currently pending human review in [`project-state/DECISIONS_PENDING.md`](../../project-state/DECISIONS_PENDING.md):

- **DEC-001 (Platform Base Foundation):** Recommends an immutable `bootc` / OSTree foundation. Packaging of 32-bit graphics libraries and NVIDIA modules depends on whether image layering or container encapsulation is selected.
- **DEC-002 (Upstream Base Ecosystem):** Proposes Fedora Atomic / Universal Blue base. Driver packaging, RPM-Fusion dependency resolution, and kernel updates assume Fedora 44 tooling.
- **DEC-004 (Secondary Desktop Session):** Proposes KDE Plasma Wayland as the secondary desktop session, sharing graphics drivers and translation layer installations with Gamescope.
- **TASK-012 (Gamescope Session Integration):** Gamescope embedded session integration serves as the primary presentation target for Steam Big Picture and game execution.

Until DEC-001 and DEC-002 are formally approved, all packaging recipes, dynamic library paths, and update mechanisms remain **Provisional**.

---

## 10. Risk Register & Rollback Plan

### 10.1 Technical Risk Register

| Risk Event | Likelihood | Impact | Mitigation Strategy |
|---|---|---|---|
| **32-bit userspace missing on immutable base** | High | High | Define strict image build multi-lib packaging rules in `Containerfile.base` before image freeze. |
| **Kernel update breaks out-of-tree NVIDIA module** | High | High | Implement atomic OSTree/bootc rollbacks; pair kernel updates strictly with pre-built signed modules. |
| **Anti-cheat blocks Linux Proton execution** | Medium | High | Maintain explicit compatibility matrix; mark titles with kernel-level anti-cheat as Blocked early. |
| **Shader compilation causes severe micro-stutter** | High | Medium | Enforce Vulkan Graphics Pipeline Library (`GPL`) support and stage background shader pre-caching. |
| **Secure Boot denies unsigned NVIDIA kernel module** | Medium | Critical| Enroll distribution public MOK key during platform installation; enforce signed module builds. |

### 10.2 Rollback Strategy

This document produces architectural specifications only. If any part of this design is invalidated by upstream Fedora changes, platform base decisions, or driver deprecations:
1. Revise or revert this document using targeted version-controlled edits.
2. Do not modify host driver configurations, alter disk partitions, or modify runtime OS files.

---

## 11. Review & Approval

### Required Technical Reviewers

- **Person B (Gaming Graphics & Compatibility Lead):** Specification author; graphics pipeline, Proton, and Vulkan architecture.
- **Person A (Platform Lead):** Platform base integration, kernel-module packaging, device permissions, and image recipes.
- **Person C (QA, Monitoring & Release):** Compatibility testability, telemetry intake formats, and release quality gates.

**Current Outcome:** Draft specification completed and ready for technical review. No runtime software installation or native hardware compatibility has been claimed.
