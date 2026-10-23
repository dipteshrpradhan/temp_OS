# THELKA OS — Graphics Evidence Reporting Specification

**Owner:** Person B — Gaming Graphics & Compatibility Lead  
**Collaborators:** Person C — Testing & Monitoring  
**Status:** Draft — Pending team review  
**Related task:** TASK-018  
**Platform:** Fedora 44 (proposed baseline)

## 1. Scope & Functional Boundaries

Define a consistent way to record, store, and share graphics compatibility and performance test results.

Reports must support:
- Game launch and stability testing.
- OpenGL and Vulkan validation.
- NVIDIA driver diagnostics.
- Gamescope and Proton compatibility investigations.
- Frame-time and performance analysis.
- Reproducible failure reports and regression comparisons.

This specification defines evidence requirements only. It does not implement a logging service, monitoring agent, or automated reporting system.

## 2. Architecture & Decision References

Evidence collection should follow the separation of responsibilities:
- **Person A:** base image, kernel, and driver integration evidence.
- **Person B:** graphics API, rendering, game compatibility, and performance evidence.
- **Person C:** test automation, system monitoring, collection consistency, and report coordination.

Evidence should distinguish measured results, direct observations, hypotheses, and confirmed root causes.

Do not treat a planned feature or untested architecture as implemented functionality.

## 3. Prerequisites & Dependencies

Before collecting a report:
- Identify the OS image/build, kernel, GPU, and driver.
- Record game version and graphics settings.
- Record the graphics API and compatibility path when verified.
- Use a consistent test procedure.
- Preserve raw data and relevant logs.
- Sanitize sensitive information before sharing.

Raw benchmark data should be stored outside Git by default. Small, sanitized summaries may be committed to an approved reports directory once the project agrees on its location.

## 4. Declared Files in Scope

- `docs/testing/graphics-evidence-reporting.md`
- `plans/task-breakdowns/TASK-018-graphics-evidence-reporting.md`
- `PROJECT-STATUS.md` — relevant task-status entry only, if required.

No source code, automation scripts, package definitions, or system configuration changes are authorized by this task.

## 5. Acceptance Criteria

A report must:
- Have a unique identifier and a clear title.
- Identify the tested environment and game.
- Describe the procedure and expected result.
- State the observed result and classification.
- Include relevant logs or measurements.
- Explain limitations and unresolved uncertainty.
- Avoid exposing credentials, tokens, or unnecessary personal information.
- Provide enough detail for another team member to reproduce the test.

A report must never claim a test passed if it was not executed.

## 6. Test & Verification Plan

### A. Required test record

Each test run should record:

| Field | Requirement |
|---|---|
| Report/test ID | Unique identifier |
| Date and tester | Record when and by whom |
| OS image/build | Exact build or clearly marked unknown |
| Kernel and GPU | Versions/model where available |
| Driver | Name and version where available |
| Game | Name, version, and source |
| Graphics API | Verified API or unknown |
| Compatibility layer | Version if applicable |
| Test configuration | Resolution, settings, scene, duration |
| Result | Pass, Fail, Blocked, or Inconclusive |
| Evidence | Log paths, measurements, and reproduction steps |

### B. Evidence types

- **System evidence:** boot, kernel, device, and driver messages.
- **Graphics evidence:** OpenGL renderer information, Vulkan device enumeration, and API errors.
- **Game evidence:** launch output, crashes, rendering defects, and reproduction steps.
- **Performance evidence:** frame-time samples, FPS, and available CPU/GPU/memory telemetry.
- **Compatibility evidence:** Proton, DXVK, VKD3D-Proton, or Gamescope versions and relevant logs.

Record unavailable fields as unavailable rather than guessing.

### C. Result classifications

- **Pass:** acceptance criteria met with supporting evidence.
- **Fail:** a reproducible requirement was not met.
- **Blocked:** the test could not proceed because of a missing dependency or environment limitation.
- **Inconclusive:** evidence is insufficient or results are inconsistent.

### D. Performance reporting

When benchmark data exists:
- Preserve raw frame-time measurements.
- Report average FPS and useful frame-time percentiles where sample size supports them.
- Identify the number of runs and variation.
- Keep configuration consistent across comparisons.
- Record the tool and version used to collect the data.

Do not report a performance regression solely from one noisy run.

### E. Failure handoff

A graphics failure report should include:
1. Short summary.
2. Environment and component versions.
3. Expected and observed behavior.
4. Reproduction steps.
5. Relevant sanitized logs.
6. Initial diagnosis and confidence.
7. Responsible owner and next action.

## 7. Risks & Rollback Plan

- **Sensitive information in logs:** sanitize before committing or sharing.
- **Missing raw data:** mark the conclusion as limited or inconclusive.
- **Inconsistent test conditions:** repeat under controlled conditions.
- **Unverified root cause:** label it as a hypothesis.
- **Excessive repository growth:** retain large raw datasets outside Git and commit only approved summaries.

If evidence collection affects system stability, stop the test and follow the approved recovery procedure.

## 8. Completion & Handoff Report

Task completion should provide:
- A documented report format.
- Required environment and test metadata.
- Evidence storage and sanitization rules.
- Result classifications.
- Performance reporting requirements.
- Clear handoff responsibilities between Persons A, B, and C.
- Outstanding decisions and dependencies.

**Current status:** Reporting specification drafted. No native THELKA OS test results have been collected or verified by this document.
