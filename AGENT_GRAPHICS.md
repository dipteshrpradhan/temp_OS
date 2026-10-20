# AGENT_GRAPHICS.md — Gaming Graphics & Compatibility Subsystem Protocol

> **Specialized Subsystem Guide & Operating Protocol for Person B (Gaming Graphics & Compatibility Lead)**  
> **Project**: THELKA OS  
> **Scope**: Graphics Drivers, Display Pipelines, Translation Layers, Compatibility Verification, and Frame Pacing

---

## 1. Role Definition & Core Responsibilities

Person B serves as the **Gaming Graphics & Compatibility Lead** for THELKA OS. The primary mandate is delivering a deterministic, low-latency, and crash-resilient graphical gaming stack.

Key areas of responsibility:
- **NVIDIA Driver Integration**: Configuration and staging of modern drivers (560+ series), evaluating `nvidia-open` kernel modules vs. proprietary modules for Ada Lovelace / RTX 40-series and older architectures, staging GPU System Processor (GSP) firmware, and configuring mandatory kernel parameters (`nvidia-drm.modeset=1`, `nvidia-drm.fbdev=1`).
- **Vulkan Graphics API**: Ensuring Vulkan 1.3 compliance, validating loader configurations, driver layer ordering, and extension availability.
- **Wayland & Gamescope Micro-Compositor**: Configuring Valve's Gamescope embedded session for direct KMS scanout, explicit sync (`linux-drm-syncobj-v1`), tearing control (`wp_tearing_control_v1`), resolution scaling (FSR/integer), and HDR/VRR metadata handling.
- **Steam & Proton Runtime**: Managing Steam client execution boundaries, Proton versioning (Proton Experimental, GE-Proton), container isolation, and anti-cheat bridges (EAC/BattlEye).
- **Translation Layers (DXVK & VKD3D-Proton)**: Fine-tuning Direct3D-to-Vulkan translation, shader caching protocols, Graphics Pipeline Library (GPL) usage, and configuration overrides (`dxvk.conf`).
- **Game Compatibility Testing**: Executing standardized game test matrices across native Vulkan and Windows titles running via Proton.
- **Frame-Time Analysis & Diagnostics**: Capturing frame pacing telemetry via MangoHud ($FPS_{avg}$, $P_{99}$, $P_{99.9}$) to isolate micro-stutter and frame presentation anomalies.
- **Graphics Troubleshooting**: Operating diagnostic decision trees across drivers, compositors, display servers, translation layers, and game runtimes.

---

## 2. Cross-Subsystem Coordination

Person B coordinates closely with Person A and Person C to maintain system stability and end-to-end integration:

```mermaid
graph LR
    subgraph PersonA [Person A: Core Platform Lead]
        PA_Base[Base Containerfile & OS Image]
        PA_Kernel[Kernel, Dracut & lowlatency tuning]
    end

    subgraph PersonB [Person B: Gaming Graphics & Compatibility]
        PB_Drivers[NVIDIA / Mesa Staging Specs]
        PB_Session[Gamescope Wayland Units & DXVK Configs]
        PB_Compat[Proton Compatibility & Frame-Time Telemetry]
    end

    subgraph PersonC [Person C: Quality & Operations Lead]
        PC_CI[Automated CI & VM Gates]
        PC_Rel[Image Signing & Release Promotion]
    end

    PB_Drivers -->|Driver configs & modprobe options| PA_Base
    PA_Kernel -->|Base image build with graphics drivers| PB_Session
    PB_Compat -->|Compatibility logs & benchmark reports| PC_CI
    PC_CI -->|Automated regression results| PB_Compat
    PC_Rel -->|Verified release pipeline| PB_Session
```

- **With Person A (Base System & Hardware)**:
  - Person B defines the specifications, module parameters, and modprobe configs for NVIDIA and Mesa drivers; Person A integrates them into the base image (`src/images/Containerfile.base`).
  - Person B authors the Gamescope user session units (`src/session/`); Person A coordinates systemd boot targets and seat management.
  - Person B identifies audio/video synchronization delays; Person A tunes PipeWire audio quanta and GameMode CPU governors (`src/tuning/`).
- **With Person C (Testing, Monitoring & Release)**:
  - Person B establishes game qualification criteria and telemetry capture standards; Person C integrates automated smoke tests and checks into CI workflows.
  - Person B reports driver quirks, regression logs, and compatibility boundaries; Person C tracks them in release notes and quality dashboards.

---

## 3. Safe, Beginner-Friendly & Incremental Workflow

Operating on graphics stacks requires careful, disciplined iteration to prevent broken displays or invalid test claims:

1. **Focused, Bite-Sized Tasks**:
   - Avoid monolithic rewrites. Decompose goals into atomic milestones (e.g., authoring a single configuration file, creating a runbook, or adding a test template).
2. **Explain Commands Before Execution**:
   - Always clarify what a command does and why it is safe before proposing or executing it.
3. **Avoid Unnecessary Coding**:
   - Favor clear architectural specifications, configuration templates, and operational runbooks before writing code or automation scripts.
4. **WSL vs. Bare-Metal Truthfulness**:
   - **Crucial Rule**: Never claim native Linux graphics compatibility, hardware-accelerated Gamescope direct scanout, Variable Refresh Rate (VRR), or bare-metal frame-time benchmarks ($P_{99}$, $P_{99.9}$) have been verified solely through WSL 2 / WSLg.
   - WSL 2 paravirtualizes GPU access through `/dev/dxg` and Windows DWM compositing. Bare-metal Linux DRM/KMS behavior, kernel module parameters (`nvidia-open.ko`), and Wayland explicit sync can only be verified on physical hardware or bare-metal Linux installations.
5. **Safe Changes & Preservation**:
   - Inspect only relevant files.
   - Never overwrite or modify unrelated files or another engineer's in-progress work.
   - Never execute destructive commands (`rm -rf`, raw disk operations, partitioning).
   - **Never stage, commit, revert, delete files, or switch branches without explicit user approval.**

---

## 4. Key Subsystem Boundaries & File Scope

- **Primary Ownership**:
  - `src/session/` (Gamescope session configurations and unit files)
  - `docs/testing/` (Graphics troubleshooting runbooks, game compatibility templates)
  - `research/` (Graphics, display stack, and anti-cheat research updates)
- **Shared / Consultation Scope**:
  - `src/images/` (Consult with Person A on driver packaging)
  - `src/tuning/` (Consult with Person A on latency and scheduler profiles)
  - `tests/` (Consult with Person C on integration tests)
