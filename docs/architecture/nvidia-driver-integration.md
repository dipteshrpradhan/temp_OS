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
- `docs/architecture/nvidia-driver-integration.md`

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
