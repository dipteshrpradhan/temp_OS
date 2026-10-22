# TASK-017: Specify Graphics Failure Triage & Root-Cause Diagnosis

**Status:** Pending  
**Owner:** Person B — Gaming Graphics & Compatibility Lead  
**Milestone:** M2 — Runtime Integration Planning  
**Created:** 2026-10-22  
**Type:** Diagnostic workflow specification

## 1. Scope & Functional Boundaries

### Objective

Define a consistent process for investigating game launch failures, rendering defects, crashes, and performance problems on THELKA OS.

The goal is to distinguish platform, driver, Vulkan, Proton, translation-layer, game-specific, and resource-related failures using reproducible evidence.

### In scope

- Graphics failure classification.
- Evidence collection and reproduction.
- NVIDIA and Vulkan diagnostics.
- Proton, DXVK, and VKD3D-Proton investigation.
- Performance and memory-pressure diagnosis.
- Escalation and ownership rules.
- A shared failure-report format for Person C.

### Out of scope

- Automatically fixing failures.
- Changing drivers or kernel parameters.
- Modifying game files or bypassing anti-cheat protections.
- Implementing diagnostic scripts.
- Declaring a root cause based on a single symptom without supporting evidence.

### Deliverable

`docs/testing/graphics-failure-triage.md`

This task is documentation-only.

## 2. Architecture & Decision References

- TASK-012 — Gamescope session integration.
- TASK-013 — Steam, Proton, and Vulkan integration.
- TASK-014 — Game compatibility test plan.
- TASK-015 — Benchmark methodology.
- TASK-016 — NVIDIA driver integration requirements.

The workflow must respect the approved platform architecture once the pending decisions are resolved.

## 3. Prerequisites & Dependencies

- A reproducible test environment.
- A known GPU, driver, kernel, and gaming-session configuration.
- Access to relevant system, driver, and game logs.
- A documented game launch and benchmark procedure.
- Person C's failure-reporting and monitoring workflow.
- Person A's platform and session ownership boundaries.

If evidence is missing, classify the problem as **Unknown** rather than guessing.

## 4. Declared Files in Scope

- `plans/task-breakdowns/TASK-017-graphics-failure-triage.md`
- `docs/testing/graphics-failure-triage.md`
- `PROJECT-STATUS.md` only for a narrow tracking update if required.

No runtime code, scripts, or system configuration changes are authorized.

## 5. Acceptance Criteria

- [ ] Define a step-by-step graphics failure investigation process.
- [ ] Distinguish the major failure categories.
- [ ] Specify minimum evidence for each incident.
- [ ] Include NVIDIA and Vulkan diagnostic branches.
- [ ] Include DXVK and VKD3D-Proton diagnostic branches.
- [ ] Include CPU/GPU and memory-pressure investigation.
- [ ] Define confidence levels and escalation ownership.
- [ ] Include a reusable failure-report template.
- [ ] Avoid destructive troubleshooting as a first response.
- [ ] Make clear that symptoms alone do not establish root cause.

## 6. Test & Verification Plan

### 6.1 Initial triage procedure

1. **Describe the symptom.** Record whether the game fails to launch, crashes, renders incorrectly, freezes, or performs poorly.
2. **Reproduce it.** Record the exact steps, scene, duration, and frequency.
3. **Capture the environment.** Record game, kernel, driver, Proton, GPU, and graphics settings.
4. **Check the platform/session.** Confirm the gaming session and required device access are functioning.
5. **Check GPU and Vulkan availability.** Determine whether the expected GPU and Vulkan implementation are visible.
6. **Inspect the relevant compatibility path.** Check Proton, DXVK, or VKD3D-Proton when applicable.
7. **Check resource and performance evidence.** Review frame times, CPU/GPU utilization, RAM/VRAM pressure, and thermal/power data where available.
8. **Compare against a baseline.** Use a known-good configuration or a controlled comparison if one exists.
9. **Assign a provisional category.** State the evidence and remaining uncertainty.
10. **Escalate to the responsible owner.** Provide the reproduction steps, evidence, and next proposed test.

### 6.2 Failure categories

| Category | Investigate | Typical next step |
|---|---|---|
| Platform/session | Login, Gamescope startup, display, input, device access | Person A investigates platform/session evidence |
| Kernel/driver | Module loading, initialization, device errors | Person A investigates platform integration; Person B analyzes graphics evidence |
| Vulkan | Loader, device enumeration, driver implementation | Person B investigates Vulkan and driver evidence |
| Proton/Wine | Compatibility environment and launch behavior | Person B compares versions and relevant logs |
| DXVK | Direct3D 9/10/11 translation path | Person B investigates DXVK evidence |
| VKD3D-Proton | Direct3D 12 translation path | Person B investigates VKD3D-Proton evidence |
| Game-specific | One title or version fails under otherwise working conditions | Person B documents reproducible evidence; report upstream when justified |
| Resource/performance | Frame-time spikes, bottlenecks, memory pressure | Person B diagnoses graphics behavior; Person C captures telemetry |
| Unknown | Evidence is incomplete or conflicting | Gather the next most informative measurement |

Ownership is collaborative; categories do not prove that the named layer caused the problem.

### 6.3 Symptom-specific branches

**Game fails to launch**

- Check the platform/session first.
- Check GPU visibility and Vulkan initialization when relevant.
- Capture Proton and game logs.
- Check required runtime libraries, including 32-bit components where applicable.
- Compare with another known-good title if available.

**Game launches but renders incorrectly**

- Record the exact visual defect and reproduction steps.
- Confirm the selected GPU and graphics API.
- Capture relevant translation-layer logs.
- Compare game settings and compatibility-tool versions.
- Avoid attributing the defect to the driver until alternative explanations are investigated.

**Game crashes or freezes**

- Record timing and frequency.
- Capture application and relevant system logs.
- Check for driver resets, device-loss reports, or memory pressure.
- Compare repeated runs and known-good configurations.

**Low FPS or stuttering**

- Record frame-time data, not FPS alone.
- Check CPU/GPU utilization and memory pressure.
- Investigate shader compilation, asset streaming, frame caps, synchronization, and thermal/power limits.
- Repeat the same workload before concluding that a regression exists.

### 6.4 Confidence levels

- **Observed:** the symptom is reproducible or a relevant metric has been recorded.
- **Suspected:** evidence points toward a cause, but alternatives remain.
- **Supported:** multiple observations or a controlled comparison support the diagnosis.
- **Confirmed:** a controlled intervention or strong reproducible evidence isolates the cause.
- **Unknown:** insufficient evidence to classify reliably.

A log message alone may be misleading or incidental; interpret it alongside the observed failure.

### 6.5 Incident report template

Each report should include:

- Incident ID assigned by the team's tracking process.
- Date and environment.
- Game and version.
- CPU, GPU, RAM, and VRAM configuration.
- OS/kernel and graphics-driver versions.
- Steam, Proton, and relevant translation-layer versions.
- Graphics API and selected GPU.
- Symptom and reproduction steps.
- Expected and actual behavior.
- Relevant logs and performance measurements.
- Provisional category and confidence level.
- Tests already performed.
- Next recommended diagnostic step.
- Responsible owner and current status.

Do not include passwords, authentication tokens, or unnecessary personal data in logs or reports.

## 7. Risks & Rollback Plan

### Risks

- Misclassification can send an issue to the wrong owner.
- A symptom may have multiple contributing causes.
- Logs may contain sensitive information.
- Driver or game updates may change the reproduction conditions.
- Uncontrolled troubleshooting can introduce new failures.

### Mitigations

- Separate observations from hypotheses.
- Preserve original evidence.
- Use controlled comparisons.
- Redact sensitive information before sharing logs.
- Avoid destructive changes until evidence supports a targeted intervention.
- Record software versions and reproduction conditions.

### Rollback

This task changes documentation only. Revise or revert task-specific documentation if the workflow proves unreliable. Any future system-level intervention must follow an approved procedure with an explicit recovery path.

## 8. Completion & Handoff Report

Person B will deliver:

- A graphics failure triage workflow.
- A failure-category and ownership matrix.
- Symptom-specific diagnostic branches.
- A standard incident-report template.
- Confidence-level definitions.
- Monitoring and evidence requirements for Person C.
- Platform escalation boundaries for Person A.

Completion means the workflow is documented and ready for review. It does not mean the diagnostic process has been implemented or validated on native THELKA OS hardware.
