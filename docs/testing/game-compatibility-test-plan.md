# THELKA OS — Game Compatibility Test Plan

**Owner:** Person B — Gaming Graphics & Compatibility Lead  
**Status:** Draft — Pending team review  
**Milestone:** M2 testing preparation  
**Related task:** TASK-014  
**Platform baseline:** Fedora 44 (proposed; pending final architecture decisions)

## 1. Scope & Functional Boundaries

Define a repeatable process for evaluating game launch compatibility, graphics rendering, driver stability, and performance on THELKA OS.

In scope:
- Native Linux games, prioritizing small free games from reputable itch.io developers.
- OpenGL and Vulkan rendering paths where supported and verified.
- Game launch failures, rendering defects, crashes, and graphics-driver errors.
- Optional Windows-game compatibility testing after native Linux tests are established.
- Evidence collection and reproducible test reports.

Out of scope:
- Steam authentication during initial testing.
- Large game downloads, including Red Dead Redemption 2.
- Anti-cheat bypasses, unsupported DRM circumvention, and untrusted launchers.
- Production OS implementation or driver installation changes.
- Claims of hardware compatibility without a corresponding test.

## 2. Architecture & Decision References

- Fedora 44 is the proposed base; final platform decisions remain pending.
- The graphics/session architecture and Steam/Proton/Vulkan specification are design documents, not proof of working implementation.
- Native Linux games are the first test category.
- A game's rendering API must be verified from reliable documentation, configuration, or logs. Do not infer Vulkan from 3D graphics, DLSS, or other features.
- Native hardware performance requires an appropriate physical test environment. A normal VM is not sufficient evidence of native GPU performance.

## 3. Prerequisites & Dependencies

Before testing:
- A bootable THELKA OS image and approved test environment.
- Confirmed GPU and driver identification.
- A reproducible game build and known launch procedure.
- A clean test-user account with no unnecessary privileges.
- Sufficient disk space and a record of the game's download size.
- Permission to access any required logs or performance counters.

Do not repartition disks, alter the Windows installation, or use personal Steam credentials for early tests.

## 4. Declared Files in Scope

- `docs/testing/game-compatibility-test-plan.md`
- `plans/task-breakdowns/TASK-014-game-compatibility-test-plan.md`
- `PROJECT-STATUS.md` — only the relevant task-status entry, if required by project conventions.

No changes to source code, scripts, packages, system configuration, or other task ownership areas are authorized by this document.

## 5. Acceptance Criteria

A test run is complete only when:
- The game name, version, download source, and build type are recorded.
- The test environment, kernel, GPU, and graphics-driver version are recorded when available.
- The expected graphics API and evidence for that API are documented.
- Launch outcome and observed rendering defects are recorded.
- Crashes and relevant errors include supporting logs where available.
- Performance results identify resolution, graphics settings, test scene, and measurement method.
- The result is classified as Pass, Fail, Blocked, or Inconclusive.

A game that launches successfully does not automatically pass performance, stability, or API-specific testing.

## 6. Test & Verification Plan

### Phase A — Lightweight native Linux tests

1. Select a small free game with a native Linux build.
2. Review its developer, download source, package format, and execution requirements.
3. Record the game version and download size.
4. Launch it as an ordinary user.
5. Check input, audio, rendering, resolution changes, and stability.
6. Capture relevant errors and repeat any failure using documented steps.

### Phase B — Graphics API coverage

- **OpenGL:** verify rendering, driver stability, and repeatability.
- **Vulkan:** select a game with confirmed Vulkan support; record Vulkan loader and driver evidence where available.
- **Compatibility layers:** test separately, only after native tests, and record the translation layer and version.

### Phase C — Performance

- Record resolution, refresh rate, graphics settings, scene, and run duration.
- Capture frame-time data when supported; report average FPS alongside frame-time statistics.
- Preserve raw measurements and distinguish measured results from visual impressions.
- Repeat comparable runs before declaring a regression.

### Initial test matrix

| Test | Expected result | Status |
|---|---|---|
| Native Linux game launches | Starts without fatal errors | Not run |
| Basic rendering | No major visual defects | Not run |
| Input and audio | Functional during gameplay | Not run |
| OpenGL test | Verified OpenGL path works | Not run |
| Vulkan test | Verified Vulkan path works | Not run |
| Stability | No reproducible crash during defined run | Not run |
| Performance capture | Reproducible measurements or documented limitation | Not run |

No test is considered passed until evidence is collected on the declared environment.

## 7. Risks & Rollback Plan

- **Untrusted game download:** stop and do not execute it; select another source or game.
- **Unknown installer or script:** do not run as root; review the format and requirements first.
- **Driver crash or system instability:** stop testing, preserve logs, and return to the approved test snapshot or image.
- **Unreproducible performance:** retain all runs and report uncertainty rather than claiming a regression.
- **VM limitations:** mark native GPU or performance results Blocked when the required hardware path is unavailable.

Never modify the Windows installation or personal game library as a recovery method.

## 8. Completion & Handoff Report

For each test, report:
- Game, version, source, and build type.
- OS image/build, kernel, GPU, and driver.
- Graphics API and supporting evidence.
- Test conditions and reproduction steps.
- Result: Pass, Fail, Blocked, or Inconclusive.
- FPS/frame-time data, if collected.
- Relevant sanitized logs and known limitations.
- Recommended next action and unresolved dependencies.

**Current status:** Test methodology drafted. No games have been validated on THELKA OS. Execution depends on a bootable image, a working graphics stack, and an approved test environment.
