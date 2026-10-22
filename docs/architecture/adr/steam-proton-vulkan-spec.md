# Steam, Proton & Vulkan Integration Specification

**Project:** THELKA OS  
**Owner:** Person B — Gaming Graphics & Compatibility Lead  
**Status:** Draft — Pending Technical Review  
**Milestone:** M2 — Runtime Integration Planning  
**Last updated:** 2026-10-22

## 1. Purpose

Define the proposed integration boundaries for running Steam games on THELKA OS through Steam for Linux, Proton, Vulkan, and supported GPU drivers.

This document establishes technical requirements and future test procedures. It does not claim that any game, GPU, or driver configuration has been validated on THELKA OS.

## 2. Architecture Overview

### 2.1 Direct3D 9/10/11 games

Typical translation path:

Game → Proton/Wine → DXVK → Vulkan loader → GPU-specific Vulkan driver → GPU

DXVK translates supported Direct3D APIs into Vulkan commands. It depends on a functioning Vulkan implementation and compatible runtime libraries.

### 2.2 Direct3D 12 games

Typical translation path:

Game → Proton/Wine → VKD3D-Proton → Vulkan loader → GPU-specific Vulkan driver → GPU

VKD3D-Proton translates Direct3D 12 functionality to Vulkan. Compatibility depends on the game, Proton/VKD3D-Proton versions, Vulkan capabilities, and driver support.

### 2.3 Native Vulkan games

Typical path:

Game → Vulkan loader → GPU-specific Vulkan driver → GPU

Proton may still provide Windows compatibility components when the game is a Windows build.

**Important:** These are conceptual paths. The precise components used depend on the game, its build, and its launch configuration.

## 3. Steam Integration Requirements

The future platform implementation must determine:

- How Steam is installed, updated, and launched.
- Whether Steam is packaged natively, provided through a supported runtime, or delivered through another approved method.
- How the gaming session receives display, audio, input, network, and controller access.
- How Steam and game processes run as the intended unprivileged gaming user.
- How runtime logs and crash reports are collected without exposing credentials or personal data.
- How Steam updates and compatibility-tool updates are handled and recovered from.

No installation method is selected by this specification. That choice depends on the approved platform and package-management architecture.

## 4. Proton and Compatibility Components

### 4.1 Proton

Proton provides compatibility components for running many Windows games on Linux. The selected version may affect launch behavior, rendering correctness, performance, and game-specific workarounds.

The implementation must provide a documented way to identify the Proton version used for a test and change versions for troubleshooting.

### 4.2 DXVK

DXVK translates supported Direct3D 9, 10, and 11 operations to Vulkan.

Troubleshooting should capture:

- DXVK version and relevant configuration.
- Vulkan initialization errors.
- Game logs and available DXVK diagnostic output.
- Rendering defects, crashes, and reproducible steps.
- Shader-compilation or frame-time symptoms where observable.

### 4.3 VKD3D-Proton

VKD3D-Proton translates Direct3D 12 operations to Vulkan.

Troubleshooting should capture:

- VKD3D-Proton and Proton versions.
- Vulkan device and capability information.
- Relevant diagnostic logs.
- Device-loss, initialization, rendering, and crash symptoms.
- Reproduction steps and game-specific settings.

Do not assume that a Direct3D 12 game will work merely because Vulkan is available.

## 5. Vulkan and GPU Driver Requirements

### 5.1 Common requirements

The platform design must establish:

- A compatible Vulkan loader.
- A supported GPU-specific Vulkan driver.
- Required 64-bit and, where applicable, 32-bit graphics userspace components.
- Correct device enumeration and access for the gaming session.
- A method to record the driver, loader, and relevant library versions.
- A way to distinguish loader failures from driver failures and game-level failures.

The exact package names and versions must be selected for the approved platform and supported hardware.

### 5.2 NVIDIA-specific requirements

For NVIDIA configurations, the platform design must address:

- Supported proprietary driver branches and their compatibility requirements.
- Matching kernel modules and userspace driver components.
- Kernel-module loading and Secure Boot signing requirements where applicable.
- Vulkan device enumeration and 32-bit userspace support.
- Integration with the approved display/session stack and Gamescope.
- Driver update, recovery, and diagnostic procedures.

The choice between NVIDIA kernel-module variants and the driver packaging strategy remains subject to platform research and team decisions.

No minimum driver version is declared by this specification. A minimum must be justified against the chosen kernel, GPU generation, Vulkan features, and display/session requirements.

### 5.3 AMD and other supported GPUs

The design must avoid assuming that NVIDIA-specific requirements apply to all GPUs. Each supported GPU family needs its own documented driver, Vulkan, and session requirements.

AMD support should document the selected kernel driver and Vulkan userspace implementation. Other GPU families must not be declared supported without equivalent evidence.

## 6. Steam Runtime and Host Graphics Boundary

The implementation design must document which dependencies are supplied by Steam's runtime environment and which are provided by the host operating system.

Particular attention is required for GPU drivers and graphics libraries, where runtime isolation does not remove the need for a compatible host driver stack.

The design must answer:

1. Which graphics components come from the host?
2. Which components come from Steam or Proton's runtime environment?
3. How are 32-bit and 64-bit libraries made available?
4. How are runtime and host-driver mismatches diagnosed?
5. How are component versions captured in test reports?
6. How can a failed update or configuration be recovered safely?

These details remain open until the platform packaging and update model is decided.

## 7. Game Compatibility Test Matrix

The following is the minimum proposed test structure, not a list of completed tests.

| Test category | Test objective | Evidence |
|---|---|---|
| Steam startup | Confirm launcher initialization | Launch result, logs, error details |
| Proton startup | Confirm compatibility environment initialization | Proton version, launch logs |
| Direct3D 11 | Evaluate DXVK path | DXVK logs, rendering result, API errors |
| Direct3D 12 | Evaluate VKD3D-Proton path | VKD3D-Proton logs, Vulkan errors |
| Native Vulkan | Check direct Vulkan execution | Device enumeration, initialization result |
| NVIDIA | Check driver and device visibility | Driver version, module status, Vulkan output |
| 32-bit dependencies | Identify missing libraries | Dependency and loader errors |
| Rendering correctness | Identify visual defects | Screenshots where useful, reproduction steps |
| Performance | Establish repeatable baseline | Average FPS, frame-time distribution, utilization |
| Memory pressure | Identify RAM/VRAM pressure | Memory readings, pressure symptoms, logs |
| Regression | Compare changes with a baseline | Before/after versions and test results |

For each game, record its name and version, hardware, OS/kernel, driver, Proton version, graphics API, resolution, quality settings, and relevant launch options.

Use repeatable test conditions and record results rather than relying on subjective impressions alone.

## 8. Failure Classification

Every investigated issue should receive an initial classification:

1. **Platform/session:** login, display, input, permissions, or session startup.
2. **Driver/Vulkan:** device discovery, loader initialization, driver errors, or missing capabilities.
3. **Proton/Wine:** compatibility environment or Windows API behavior.
4. **Translation layer:** DXVK or VKD3D-Proton initialization or execution.
5. **Game-specific:** application defect, unsupported feature, or game configuration.
6. **Resource/performance:** CPU/GPU bottleneck, RAM/VRAM pressure, shader compilation, or frame-time instability.
7. **Unknown:** insufficient evidence to identify the responsible layer.

This classification is a diagnostic aid, not proof of root cause. Multiple layers may contribute to one failure.

## 9. Performance Measurement Requirements

Person C's test and monitoring workflow should capture, where available:

- Average FPS and frame-time distribution.
- Stutter events and their reproducibility.
- CPU and GPU utilization.
- System RAM and GPU VRAM usage.
- GPU temperature, power, and clock behavior where available.
- Relevant kernel, driver, Vulkan, Proton, and game errors.

Results should include the measurement method, test duration, scene or workload, resolution, graphics settings, and software versions.

A single FPS number is not enough to distinguish a driver problem from shader compilation, CPU limitations, memory pressure, or game-engine behavior.

## 10. Team Interfaces

### Person A — Platform and Hardware

Required inputs:

- Proposed OS foundation and package-management model.
- Supported kernel and GPU-driver integration boundaries.
- Gaming-user, device-access, and session interfaces.
- Update and rollback mechanisms.
- Native hardware test environment.

### Person C — Testing and Monitoring

Required inputs:

- Standard test-result format.
- Log and diagnostic collection approach.
- Performance measurement tools and methodology.
- Reproducibility and regression criteria.
- Failure-reporting and evidence-retention process.

### Person B — Graphics and Compatibility

Responsibilities:

- Maintain the graphics compatibility requirements.
- Define game-specific test cases.
- Interpret driver, Vulkan, Proton, and translation-layer evidence.
- Separate confirmed root causes from hypotheses.
- Report reproducible issues and proposed remedies to the responsible owner.

## 11. Risks and Open Questions

- Which package and update model will THELKA OS use?
- Which GPU families and driver branches are initial support targets?
- How will NVIDIA driver updates and Secure Boot be handled?
- How will 32-bit graphics dependencies be delivered?
- What is the approved Steam runtime strategy?
- Which games form the initial benchmark and compatibility set?
- What are the acceptance thresholds for launch reliability, rendering correctness, and frame-time stability?
- Which anti-cheat and online-game limitations must be documented?
- How will graphics-stack updates be tested and rolled back?

These questions must be resolved through the appropriate architecture decisions and testing. They are not silently settled by this document.

## 12. Approval and Implementation Gate

**Current status:** Draft — Pending Technical Review.

This specification does not authorize runtime implementation by itself. Implementation depends on the approved architecture, required upstream decisions, and the M1 platform prototype acceptance gate.

Native Linux testing is required before claiming support for a specific hardware and driver configuration. WSL-based research can support documentation and preliminary learning but cannot substitute for native graphics and gaming tests.

