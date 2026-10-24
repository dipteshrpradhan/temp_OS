# THELKA OS — NVIDIA Driver Integration Specification

**Owner:** Person B — Gaming Graphics & Compatibility Lead  
**Status:** Draft — Pending platform decisions and team review  
**Related task:** TASK-016  
**Platform:** Fedora 44 (proposed baseline)  
**Milestones:** M1 platform integration; M2 gaming validation

## 1. Scope & Functional Boundaries

This specification defines NVIDIA graphics requirements and validation interfaces for THELKA OS.

In scope:
- NVIDIA GPU and driver compatibility requirements.
- Kernel-module and userspace driver relationships.
- OpenGL and Vulkan functionality.
- Gamescope and gaming compatibility dependencies.
- Driver diagnostics, failure classification, and recovery requirements.

Out of scope:
- Implementing or installing drivers.
- Selecting unapproved package repositories.
- Modifying Secure Boot settings.
- Changing the Windows NVIDIA driver.
- Claiming hardware support without test evidence.

Person A owns base-image and driver integration decisions. Person B defines graphics requirements and evaluates gaming compatibility. Person C supports test automation and evidence collection.

## 2. Architecture & Decision References

Fedora 44 is the proposed platform baseline. The final image architecture and NVIDIA packaging approach remain pending approval.

The implementation must account for these components:

1. **Kernel and NVIDIA kernel module:** The module must be compatible with the running kernel and the selected driver release.
2. **Userspace NVIDIA driver:** Its components must match the installed driver stack.
3. **OpenGL:** The system must expose a functional OpenGL implementation backed by the intended GPU.
4. **Vulkan:** Vulkan applications require a working loader, the correct NVIDIA Vulkan driver, and successful physical-device enumeration.
5. **Gaming components:** Gamescope, Proton, DXVK, and VKD3D-Proton have their own version and compatibility requirements; NVIDIA driver availability alone does not prove that these components work.
6. **System updates:** The selected image and driver update process must preserve compatibility and provide a recovery path.

The NVIDIA packaging method, kernel-module variant, repository, and Secure Boot strategy must be approved by the platform owner. This document does not select them in advance.

### 2.1 32-Bit and 64-Bit Graphics Userspace Requirements

- **Distinction Between Kernel and Userspace Layers:**
  - The NVIDIA kernel module (`nvidia.ko`, `nvidia-modeset.ko`, `nvidia-uvm.ko`, `nvidia-drm.ko`) operates strictly within 64-bit kernel space, managing physical GPU memory, execution queues, and DRM/KMS display planes.
  - The userspace graphics layer consists of dynamic shared libraries (`libnvidia-vulkan.so`, `libGLX_nvidia.so`, `libEGL_nvidia.so`) and the Vulkan loader (`libvulkan.so.1`) that translate application API calls into commands for the kernel module.
- **Why Both 64-bit and 32-bit Libraries Are Required:**
  - Modern games and applications are predominantly 64-bit (`x86_64`) and require 64-bit userspace drivers.
  - However, numerous Steam titles, Direct3D 9 games, legacy DirectX 11 indie titles, Steam client bootstrap components, and game launchers are 32-bit (`i686`) executables running via Proton or Wine.
  - A 32-bit executable cannot link against 64-bit driver libraries. If the matching 32-bit userspace graphics libraries (`xorg-x11-drv-nvidia-libs.i686`, `vulkan-loader.i686`) are absent, 32-bit games will fail immediately at launch with missing driver or device-initialization errors, even while 64-bit applications render without issue.
- **Packaging and Base-Image Considerations:**
  - On an immutable OSTree or `bootc` containerized OS image (per DEC-001 / DEC-002), 32-bit compatibility libraries cannot be installed on the fly by users.
  - Multi-architecture userspace dependencies must be evaluated during image composition in Person A's base recipe (`Containerfile.base`).
  - Stating these requirements does not assert that 32-bit driver installation or multi-architecture compatibility has been tested or verified on THELKA OS.

## 3. Prerequisites & Dependencies

Before implementation:
- Confirm target GPU models and whether native Linux test hardware is available.
- Approve the image architecture and kernel-update policy.
- Select and document the NVIDIA driver distribution and maintenance method.
- Define Secure Boot requirements and any module-signing process.
- Establish image rollback and recovery procedures.
- Confirm the graphics/session interfaces needed by Gamescope.
- Coordinate test procedures and reporting fields with Person C.

The Windows NVIDIA driver and Windows game installations are outside this task's scope.

## 4. Declared Files in Scope

Primary deliverable:
- `docs/architecture/nvidia-driver-integration-spec.md`

Related task tracking:
- `plans/task-breakdowns/TASK-016-nvidia-driver-integration.md`
- `PROJECT-STATUS.md` — relevant TASK-016 status entry only, if required by project conventions.

This task authorizes documentation only. Do not change source code, image recipes, package definitions, boot configuration, or system settings.

## 5. Acceptance Criteria

The design is ready for review when it:
- Defines the intended GPU support scope and how compatibility will be verified.
- Explains kernel-module and userspace driver compatibility.
- Specifies separate OpenGL and Vulkan validation.
- Documents Secure Boot implications and required approvals.
- Defines diagnostics and failure evidence.
- Establishes driver-update and recovery requirements.
- Identifies responsibilities and dependencies between Persons A, B, and C.
- Clearly labels unresolved architecture decisions and untested assumptions.

Documentation completion is not proof of driver functionality or hardware qualification.

## 6. Test & Verification Plan

Execute only after an approved image and suitable test hardware are available.

### A. Hardware and driver identification
- Record GPU model, kernel version, driver version, and relevant system build information.
- Confirm which driver is active.
- Inspect module-loading errors and relevant kernel logs.

### B. OpenGL validation
- Query the OpenGL implementation and renderer.
- Confirm that the intended GPU is used.
- Run an approved basic rendering test.
- Record rendering failures and relevant application or system logs.

### C. Vulkan validation
- Confirm the Vulkan loader and NVIDIA driver are installed and discoverable.
- Enumerate Vulkan physical devices.
- Confirm the expected GPU and driver are reported.
- Run an approved Vulkan test application and record errors.

### D. Gaming-stack validation
Once the underlying graphics APIs pass:
- Test the approved Gamescope session configuration.
- Test a small native Linux game.
- Test a confirmed Vulkan game separately.
- Test Proton and its translation layers only when those components are available and approved.

A successful API query is not equivalent to successful game rendering or acceptable performance.

### E. Driver Failure-Diagnosis Checklist

When a game or graphics application fails, investigate layers sequentially rather than reinstalling drivers or changing system configuration:

1. **Confirm GPU Hardware Visibility:**
   - *Check:* Verify that the operating system detects the NVIDIA GPU on the PCIe bus.
   - *Indication:* If missing, points to a hardware seating, PCIe link, firmware, or power issue, not a userspace driver defect.
2. **Verify Kernel-Module Load Status:**
   - *Check:* Check whether the active kernel modules (`nvidia`, `nvidia_modeset`, `nvidia_uvm`, `nvidia_drm`) are loaded and match the running kernel version.
   - *Indication:* If unloaded, points to kernel version desynchronization, missing GSP firmware, or UEFI Secure Boot rejecting unsigned modules.
3. **Inspect Kernel Ring Buffer Logs:**
   - *Check:* Review kernel logs for NVIDIA initialization messages, module errors, or modeset failures.
   - *Indication:* Highlights specific initialization blocks, such as GSP firmware loading failures, firmware version mismatch, or ACPI/power state faults.
4. **Verify Vulkan Loader and ICD Manifests:**
   - *Check:* Confirm that the Vulkan loader is installed and that the NVIDIA ICD manifest JSON is present in `/etc/vulkan/icd.d/` or `/usr/share/vulkan/icd.d/`.
   - *Indication:* If the loader cannot locate the ICD manifest, Vulkan applications will fail with `VK_ERROR_INITIALIZATION_FAILED` even if the kernel driver is active.
5. **Query Physical Vulkan Device Enumeration:**
   - *Check:* Confirm that Vulkan device enumeration discovers the physical NVIDIA GPU.
   - *Indication:* If enumeration returns zero devices or an integrated GPU instead of the NVIDIA dGPU, points to ICD registration faults, permission barriers, or GPU selection rules.
6. **Check Architecture & Userspace Library Consistency:**
   - *Check:* For failing titles, determine whether the binary is 64-bit or 32-bit and confirm that corresponding 64-bit or 32-bit userspace libraries (`libnvidia-vulkan`, `libGLX_nvidia`, `libvulkan`) are present.
   - *Indication:* If 64-bit tests pass but 32-bit games fail, the failure indicates missing 32-bit compatibility packages, not a general driver failure.
7. **Verify Session and Device Access Permissions:**
   - *Check:* Confirm that the unprivileged user session possesses read/write permissions for `/dev/dri/*` and `/dev/nvidia*`.
   - *Indication:* If root can render but the user session cannot, points to seat management or udev device-permission defects owned by Person A.
8. **Inspect Translation-Layer & Application Logs:**
   - *Check:* Examine Steam, Proton, DXVK, and VKD3D-Proton logs for Direct3D translation or shader compilation errors.
   - *Indication:* Distinguishes game-specific bugs, unsupported Direct3D feature levels, or shader compilation faults from host driver crashes.
9. **Controlled Reproduction and Classification:**
   - *Check:* Reproduce the defect under consistent, documented test settings and assign a provisional category (Platform, Kernel/Driver, Vulkan, Translation, Game-Specific, Resource, or Unknown).
   - *Indication:* Prevents premature driver reinstalls and provides actionable evidence for the responsible subsystem owner.

### F. NVIDIA Telemetry & Evidence Requirements for Person C

To support automated test intake, regression analysis, and release gating by Person C, investigations and benchmark reports must provide structured evidence:

- **Required Metadata & Status Fields:**
  - Report ID and timestamp.
  - OS image identifier and Linux kernel version.
  - GPU model identity and PCI device ID.
  - Active NVIDIA driver version and module origin (`nvidia-open` vs. proprietary).
  - Secure Boot state and module-signing status.
  - OpenGL renderer and Vulkan device enumeration outcome.
  - Tested application/game title, version, architecture (32-bit vs. 64-bit), and Proton version if applicable.
  - Primary outcome (Pass, Fail, Blocked, or Inconclusive) and provisional failure category.
  - Sanitized system, kernel, and translation-layer log excerpts relevant to the incident.
- **Optional Performance Telemetry Fields (When Instrumentation Is Supported):**
  - Average frame rate ($FPS_{avg}$) and frame-time distribution ($P_{99}$, $P_{99.9}$).
  - GPU utilization percentage over the test interval.
  - Core and memory clock frequencies.
  - GPU temperature readings and thermal throttling flags.
  - Power consumption (watts) and power-limit throttling indicators.
  - System RAM and GPU VRAM usage and allocation pressure indicators.
- **Privacy & Safety Invariant:**
  - Reports must never collect user credentials, passwords, authentication tokens, network captures, or unrelated personal directories.
  - Telemetry is limited strictly to graphics subsystem diagnostics and game performance metrics.

## 7. Risks & Rollback Plan

- **Kernel-module mismatch:** Stop validation and restore a compatible approved image or driver configuration.
- **Vulkan device missing:** Check loader configuration, driver installation, and module state before testing games.
- **OpenGL uses the wrong renderer:** Capture renderer and environment details; do not claim NVIDIA acceleration until verified.
- **Secure Boot blocks a module:** Follow the approved signing and enrollment process. Do not disable security controls as an ad hoc workaround.
- **Driver update causes regressions:** Preserve logs and use the approved rollback mechanism.
- **No native test hardware:** Mark hardware validation as Blocked; do not substitute VM results for native GPU qualification.

All recovery actions must follow the approved platform procedure. No disk repartitioning or Windows configuration changes are permitted by this specification.

## 8. Completion & Handoff Report

The implementation team must report:
- GPU models tested and driver versions.
- Kernel and image build identifiers.
- Driver packaging and Secure Boot configuration.
- OpenGL and Vulkan test outcomes.
- Gamescope and game-test results, where applicable.
- Relevant sanitized logs and reproducible failures.
- Recovery outcome, known limitations, and outstanding risks.

**Current status:** Specification draft only. NVIDIA driver integration, native hardware validation, OpenGL validation, and Vulkan validation have not been established by this document.

## Open Decisions

The following remain pending until approved by the responsible project owners:
- Final base-image and kernel architecture.
- NVIDIA driver packaging and update strategy.
- Secure Boot and module-signing approach.
- Supported GPU list.
- Native test hardware availability.
- Gamescope session interfaces and acceptance criteria.
