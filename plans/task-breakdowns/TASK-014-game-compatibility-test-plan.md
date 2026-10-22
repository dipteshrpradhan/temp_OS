# TASK-014: Define Game Compatibility & Benchmark Test Plan

**Status:** Pending  
**Owner:** Person B — Gaming Graphics & Compatibility Lead  
**Milestone:** M2 — Runtime Integration Planning  
**Created:** 2026-10-22  
**Type:** Test planning and specification

## 1. Scope & Functional Boundaries

### Objective

Define a repeatable method for selecting games and testing launch reliability, graphics correctness, compatibility, and performance on THELKA OS.

### In scope

- Selecting a small initial set of representative games.
- Recording game, hardware, driver, and compatibility-tool versions.
- Testing native Vulkan, DXVK, and VKD3D-Proton paths where applicable.
- Measuring launch success, crashes, rendering defects, FPS, and frame times.
- Separating platform, driver, translation-layer, and game-specific failures.
- Defining the evidence Person C needs for automated reports.

### Out of scope

- Implementing a test automation framework.
- Installing or modifying the OS runtime.
- Claiming any game is compatible before testing.
- Guaranteeing support for all Steam games.
- Changing game files or bypassing anti-cheat protections.

### Deliverable

`docs/testing/game-compatibility-test-plan.md`

This task is documentation-only.

## 2. Architecture & Decision References

- TASK-012 — Gamescope Wayland session integration.
- TASK-013 — Steam, Proton, and Vulkan integration.
- `docs/architecture/gamescope-session-spec.md`
- `docs/architecture/steam-proton-vulkan-spec.md`

All platform architecture decisions remain subject to their existing approval status.

## 3. Prerequisites & Dependencies

- An approved native Linux test environment.
- A defined hardware configuration and GPU driver.
- A functioning gaming session and graphics stack.
- Steam and the selected Proton version.
- A reproducible test procedure.
- Person C's agreement on evidence collection and result formats.

Until the required environment exists, game selection and procedures can be documented, but compatibility and performance results must remain **Not Tested**.

## 4. Declared Files in Scope

- `plans/task-breakdowns/TASK-014-game-compatibility-test-plan.md`
- `docs/testing/game-compatibility-test-plan.md`
- `PROJECT-STATUS.md` only if a narrow status update is required.

No runtime code, installation scripts, or test automation is authorized.

## 5. Acceptance Criteria

- [ ] Define the initial game-selection strategy.
- [ ] Include representative graphics API paths.
- [ ] Define launch, rendering, stability, and performance checks.
- [ ] Define required hardware and software metadata.
- [ ] Establish a standard test-result record.
- [ ] Define failure classification and evidence requirements.
- [ ] Specify Person C's monitoring and reporting inputs.
- [ ] Mark all unexecuted tests as Not Tested.
- [ ] Avoid unsupported claims of compatibility or performance.

## 6. Test & Verification Plan

### Initial candidate game matrix

These are candidates for evaluation, not confirmed compatibility claims.

| Candidate | Intended test value | API/path to investigate |
|---|---|---|
| Red Dead Redemption 2 | Complex rendering and performance workload | Vulkan path; compare documented alternatives only if appropriate |
| Schedule I | Indie-game launch, rendering, and stutter behavior | Confirm actual API and selected translation path |
| Subnautica | 3D rendering and sustained gameplay workload | Confirm game version and selected API |
| One native Vulkan game | Baseline for Vulkan without Direct3D translation | Confirm native Vulkan support |
| One Direct3D 12 game | Exercise the D3D12 translation path | VKD3D-Proton, if applicable |

**Game-selection rule:** confirm the exact game edition, current compatibility information, API support, and practical test availability before finalizing the list. Replace candidates that cannot be tested in the approved environment.

### Test procedure

1. Record the game version, hardware, OS/kernel, GPU driver, Proton version, resolution, and graphics settings.
2. Start from the documented test configuration.
3. Launch the game and record success or failure.
4. Play or run the same reproducible scene or workload.
5. Record rendering defects, crashes, freezes, and stuttering.
6. Capture FPS and frame-time data over a defined interval.
7. Capture relevant driver, Vulkan, Proton, and game logs.
8. Repeat the test when necessary to determine whether the issue is reproducible.
9. Assign a provisional failure category and attach supporting evidence.

### Standard result record

Every test should contain:

- Game and game version.
- Test date and environment.
- CPU, GPU, RAM, and VRAM configuration.
- OS/kernel and graphics-driver versions.
- Steam and Proton versions.
- Graphics API and translation layer, where applicable.
- Resolution, graphics settings, and launch options.
- Launch outcome and stability observations.
- FPS/frame-time results and measurement method.
- Relevant logs and reproduction steps.
- Result status and confidence level.

### Result statuses

- **Not Tested:** no test has been executed.
- **Pass:** all defined acceptance checks passed.
- **Fail:** a defined acceptance check failed with evidence.
- **Blocked:** the test cannot proceed because of a missing dependency.
- **Inconclusive:** the evidence is insufficient or contradictory.

A successful launch alone is not a complete compatibility pass.

## 7. Risks & Rollback Plan

### Risks

- Game updates can invalidate earlier results.
- Different hardware may produce different outcomes.
- Shader compilation may cause temporary stutters.
- Online anti-cheat systems may restrict gameplay independently of graphics compatibility.
- Uncontrolled test settings can make benchmarks incomparable.
- Missing logs can lead to incorrect root-cause attribution.

### Mitigations

- Record exact versions and test conditions.
- Keep raw measurements and logs where practical.
- Repeat inconsistent tests.
- Separate graphics correctness from performance acceptance.
- Re-run affected tests after relevant driver, Proton, kernel, or game updates.

### Rollback

This task creates documentation only. Revert or revise changes made specifically for this task if the test design proves unsuitable. Do not remove unrelated project work or alter runtime components.

## 8. Completion & Handoff Report

Person B will deliver:

- The documented game-selection rationale.
- A repeatable game-testing procedure.
- A standard result-record format.
- A preliminary benchmark methodology.
- A failure-classification approach.
- Monitoring requirements for Person C.
- Platform and hardware prerequisites for Person A.

Completion means the test plan is ready for review. It does not mean any game has been tested or certified as compatible.
