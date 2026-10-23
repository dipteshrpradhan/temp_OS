# THELKA OS — Graphics Failure Triage Specification

**Owner:** Person B — Gaming Graphics & Compatibility Lead  
**Status:** Draft — Pending team review  
**Related task:** TASK-017  
**Platform:** Fedora 44 (proposed baseline)

## 1. Scope & Functional Boundaries

Define a consistent method for investigating gaming and graphics failures on THELKA OS.

The process must help distinguish failures originating from:
- OS or kernel configuration.
- GPU driver or kernel module.
- OpenGL or Vulkan initialization.
- Gamescope or session integration.
- Proton, DXVK, or VKD3D-Proton.
- The game itself or its configuration.
- Interactions between multiple components.

This specification covers diagnosis and evidence collection, not automatic repair or system modification.

## 2. Architecture & Decision References

The graphics stack contains multiple layers. A failure in a higher layer does not automatically establish that the lower layers are broken.

Use this initial diagnostic order:

1. Confirm the OS build, kernel, GPU, and active driver.
2. Check whether the required graphics API can initialize.
3. Check the session and compositor when relevant.
4. Identify the game's rendering API and compatibility path.
5. Inspect game and translation-layer logs.
6. Attempt a controlled reproduction only after recording the original failure.

Fedora 44 and the final graphics architecture remain subject to project approval.

## 3. Prerequisites & Dependencies

Before triage:
- Record the exact game, version, and reproduction steps.
- Record the OS image/build, kernel, GPU, driver, and session.
- Identify the graphics API where evidence permits.
- Preserve the original error output.
- Confirm the test is authorized and does not require changing the Windows installation.

Coordinate with Person A for OS, kernel, and driver issues, and Person C for reproducibility and test evidence.

## 4. Declared Files in Scope

- `docs/testing/graphics-failure-triage.md`
- `plans/task-breakdowns/TASK-017-graphics-failure-triage.md`
- `PROJECT-STATUS.md` — relevant task-status entry only, if required.

No changes to source code, scripts, packages, or system configuration are authorized by this document.

## 5. Acceptance Criteria

Every reported failure must include:
- A concise symptom and expected behavior.
- Environment and component versions.
- Reproduction steps and frequency.
- Relevant sanitized logs or error messages.
- A provisional failure category with confidence level.
- Tests performed and their outcomes.
- Next diagnostic action or an explicit blocker.

Do not label a failure as a driver defect without evidence that supports that conclusion.

## 6. Test & Verification Plan

### Step A — Classify the symptom

| Symptom | Initial investigation |
|---|---|
| OS fails to boot | Image, kernel, boot logs; involve Person A |
| GPU driver fails to load | Kernel module, driver version, kernel logs |
| Vulkan device unavailable | Loader, driver discovery, device enumeration |
| OpenGL rendering fails | Renderer selection, driver initialization, application logs |
| Gamescope session fails | Session configuration, DRM/input access, compositor logs |
| Game fails to launch | Dependencies, launch output, game-specific logs |
| DirectX game fails through Proton | Proton version, DXVK/VKD3D-Proton path, API errors |
| Visual corruption or flicker | Reproduction scene, API, driver logs, compositor interaction |
| Stuttering or poor FPS | Frame-time data, CPU/GPU utilization, memory pressure, shader compilation |

These are investigation starting points, not definitive diagnoses.

### Step B — Preserve evidence

Collect only relevant information:
- OS build and kernel version.
- GPU and driver identification.
- Game version and graphics settings.
- Exact error text and reproduction steps.
- Relevant system journal and kernel GPU errors.
- Proton logs or translation-layer output when applicable.
- Frame-time and telemetry data for performance problems.

Remove usernames, tokens, private paths, and other sensitive information before sharing logs.

### Step C — Reproduce and isolate

- Reproduce the issue using the same settings and scene.
- Change one variable at a time.
- Compare against a known-good configuration only when one exists.
- Record every change and result.
- Stop if testing risks data loss or system instability.

### Step D — Assign ownership

- **Person A:** boot, base image, kernel, driver packaging, and OS integration.
- **Person B:** graphics APIs, Gamescope graphics behavior, game compatibility, and rendering/performance analysis.
- **Person C:** repeatability, automated collection, monitoring, and test reporting.

Cross-layer failures should be shared rather than prematurely assigned to one person.

## 7. Risks & Rollback Plan

- **Misdiagnosis:** mark the cause as unknown until sufficient evidence exists.
- **Sensitive logs:** sanitize before committing or sharing.
- **Unstable test environment:** stop reproduction and preserve the original logs.
- **Risky workaround:** do not disable security controls, change drivers, or run untrusted commands without approval.
- **No suitable hardware:** mark the test Blocked instead of presenting VM behavior as native GPU evidence.

Restore the approved test image or snapshot if an authorized experiment leaves the environment unstable.

## 8. Completion & Handoff Report

Each triage report must contain:
- Failure ID and concise summary.
- Environment and component versions.
- Reproduction steps and observed frequency.
- Evidence and relevant logs.
- Provisional category and confidence.
- Tests attempted and results.
- Responsible owner and next action.
- Resolution, workaround, or unresolved blocker.

**Current status:** Triage procedure drafted. No graphics failures have been validated on THELKA OS by this document.
