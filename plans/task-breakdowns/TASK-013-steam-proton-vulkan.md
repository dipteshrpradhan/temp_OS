# TASK-013: Specify Steam, Proton & Vulkan Integration

**Status:** Pending  
**Owner:** Person B — Gaming Graphics & Compatibility Lead  
**Milestone:** M2 — Runtime Integration Planning  
**Created:** 2026-10-22  
**Target date:** 2026-12-04  
**Type:** Architecture specification and integration planning

## 1. Scope & Functional Boundaries

### Objective

Define how THELKA OS will support Steam games through Steam for Linux, Proton, Vulkan, and graphics-driver integration, with particular attention to NVIDIA hardware.

### In scope

- Steam installation and launch requirements.
- Proton compatibility and version-selection strategy.
- DXVK for Direct3D 9/10/11 translation to Vulkan.
- VKD3D-Proton for Direct3D 12 translation to Vulkan.
- Vulkan loader, GPU-driver, and 32-bit/64-bit graphics-library dependencies.
- NVIDIA proprietary-driver compatibility requirements and constraints.
- Game launch failures, rendering defects, stuttering, and graphics-related diagnostics.
- Interfaces with Person A's platform foundation and Person C's testing and monitoring work.

### Out of scope

- Building or packaging the OS image.
- Implementing Steam installation scripts or runtime services.
- Writing NVIDIA driver installation automation.
- Implementing game-specific patches or modifying Proton.
- Claiming that games work without test evidence.
- Finalizing the supported-game list or hardware support policy.

### Deliverable

A technical specification at `docs/architecture/steam-proton-vulkan-spec.md`.

This task produces documentation only. No runtime implementation is authorized by this task.

## 2. Architecture & Decision References

### Conceptual graphics path

**DirectX 11 game:**

Game → Proton/Wine → DXVK → Vulkan loader → NVIDIA or Mesa Vulkan driver → GPU

**DirectX 12 game:**

Game → Proton/Wine → VKD3D-Proton → Vulkan loader → NVIDIA or Mesa Vulkan driver → GPU

**Native Vulkan game:**

Game → Proton/Wine when required → Vulkan loader → Vulkan driver → GPU

These are conceptual paths; individual games may use different APIs or components.

### Relevant decisions

- **DEC-001:** Platform foundation — pending.
- **DEC-002:** Upstream ecosystem — pending.
- **DEC-004:** Secondary desktop/session choice — pending.
- **TASK-012:** Gamescope Wayland session integration specification.

This task must not treat pending decisions as approved architecture.

### Design principles

- Prefer established upstream components over custom graphics infrastructure.
- Separate platform failures from driver, translation-layer, and game failures.
- Keep gaming sessions non-root wherever feasible.
- Record component versions and configuration alongside test results.
- Avoid promising universal compatibility across GPUs or games.

## 3. Prerequisites & Dependencies

- TASK-012 Gamescope session specification.
- Person A's proposed platform foundation and hardware/driver integration boundaries.
- An agreed method for providing NVIDIA drivers and Vulkan userspace components.
- A defined test environment, including supported GPU and CPU configurations.
- Person C's proposed test-result format and monitoring interfaces.
- Clarification of the project's package/update model after relevant architecture decisions.

Native Linux hardware testing is required before claiming production readiness. WSL results alone cannot establish native Linux NVIDIA-driver, display-session, or gaming performance compatibility.

## 4. Declared Files in Scope

### Permitted files

- `plans/task-breakdowns/TASK-013-steam-proton-vulkan.md` — this task card.
- `docs/architecture/steam-proton-vulkan-spec.md` — proposed specification.
- `PROJECT-STATUS.md` — narrow status update if required by repository conventions.

### Explicitly excluded

- `src/`
- `scripts/`
- `tests/`
- OS image definitions and package manifests.
- Driver installation, Steam installation, and game-launch automation.

Do not modify implementation files or unrelated documentation under this task.

## 5. Acceptance Criteria

- [ ] Document the Steam, Proton, Vulkan, and graphics-driver relationships.
- [ ] Distinguish DXVK, VKD3D-Proton, and native Vulkan execution paths.
- [ ] Identify required 64-bit and 32-bit graphics userspace components, where applicable.
- [ ] Document NVIDIA-specific dependencies and unresolved packaging, kernel-module, and Secure Boot questions.
- [ ] Explain how Steam runtime components and host graphics drivers interact at a high level.
- [ ] Define a preliminary game compatibility test matrix.
- [ ] Define the evidence needed to classify a graphics or launch failure.
- [ ] Specify the inputs required from Person A and the outputs required by Person C.
- [ ] Identify unresolved decisions and risks without treating proposals as approved.
- [ ] Keep the deliverable documentation-only and make no unsupported compatibility claims.

## 6. Test & Verification Plan

This task defines future testing requirements; it does not execute or certify them.

### Preliminary test matrix

| Test area | Required evidence |
|---|---|
| Steam launch | Launch result, relevant logs, runtime errors |
| Proton startup | Proton version, selected compatibility settings, failure logs |
| Direct3D 9/10/11 | DXVK version, API initialization result, graphics errors |
| Direct3D 12 | VKD3D-Proton version, Vulkan initialization result, graphics errors |
| Native Vulkan | Vulkan device enumeration, selected GPU, initialization result |
| NVIDIA driver | Driver version, module status, Vulkan device visibility |
| 32-bit compatibility | Availability of required 32-bit runtime and graphics libraries |
| Rendering correctness | Visual defects, missing effects, crashes, reproducible steps |
| Performance | Average FPS, frame-time distribution, stutter events, CPU/GPU utilization |
| Memory pressure | System RAM and VRAM usage, pressure indicators, relevant logs |
| Regression | Same test conditions and comparison with a recorded baseline |

### Failure classification

Each issue should initially be classified as one of the following:

1. Platform or session initialization.
2. GPU driver or Vulkan loader.
3. Proton/Wine configuration.
4. DXVK or VKD3D-Proton translation.
5. Game-specific defect or configuration.
6. Resource bottleneck or shader compilation.
7. Unknown — insufficient evidence.

The classification is provisional until supported by reproducible evidence.

### Evidence requirements

Record the game and version, hardware configuration, OS/kernel details, driver version, Proton version, graphics API, reproduction steps, logs, and relevant performance measurements.

Do not classify a failure solely from a low FPS reading or one error message.

## 7. Risks & Rollback Plan

### Risks

- NVIDIA driver and Vulkan userspace versions may be incompatible.
- Missing 32-bit components may prevent some games or launchers from working.
- Steam runtime isolation may complicate diagnosis of host graphics dependencies.
- Proton compatibility may vary by game version and update.
- Anti-cheat restrictions may prevent online play even when graphics work.
- Shader compilation may be mistaken for a persistent performance defect.
- Results from one GPU or game may not generalize to other configurations.

### Mitigations

- Record exact component versions and test configurations.
- Separate reproducible failures from unverified reports.
- Use known-good configurations as comparison baselines.
- Track unresolved compatibility issues instead of promising universal support.
- Keep architecture proposals separate from approved decisions.

### Rollback

This task creates documentation only. If the specification proves incorrect or conflicts with an approved architecture decision, revise or revert the task's own documentation changes. Do not roll back unrelated repository work or alter runtime components under this task.

## 8. Completion & Handoff Report

Upon completion, Person B will provide:

- The Steam, Proton, and Vulkan integration specification.
- A preliminary compatibility and performance test matrix.
- A list of NVIDIA-specific dependencies and unresolved risks.
- A failure-classification and evidence-collection approach.
- Questions and required interfaces for Person A.
- Test and monitoring requirements for Person C.
- A list of decisions requiring team approval.

**Handoff conditions:** The specification is ready for team review when its architecture boundaries, dependencies, test requirements, and unresolved questions are documented. Completion does not mean Steam is implemented, games are verified, or any hardware configuration is certified as supported.
