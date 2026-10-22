# TASK-015: Define Gaming Benchmark & Performance Diagnosis Methodology

**Status:** Pending  
**Owner:** Person B — Gaming Graphics & Compatibility Lead  
**Milestone:** M2 — Runtime Integration Planning  
**Created:** 2026-10-22  
**Type:** Benchmark specification and diagnostic methodology

## 1. Scope & Functional Boundaries

### Objective

Define a repeatable methodology for measuring game performance and identifying potential CPU, GPU, memory, driver, shader-compilation, and frame-pacing problems on THELKA OS.

### In scope

- FPS and frame-time measurements.
- Stutter detection and repeatability.
- CPU/GPU utilization and bottleneck investigation.
- System RAM and GPU VRAM monitoring.
- GPU temperature, clock, and power measurements where available.
- Separating performance observations from confirmed root causes.
- Defining benchmark metadata and reporting requirements for Person C.

### Out of scope

- Implementing monitoring tools or automated benchmark scripts.
- Tuning kernel parameters or GPU settings.
- Claiming performance improvements without controlled comparisons.
- Establishing universal FPS targets for every game.
- Comparing results from uncontrolled hardware or software configurations.

### Deliverable

`docs/testing/benchmark-methodology.md`

This task is documentation-only.

## 2. Architecture & Decision References

- TASK-012 — Gamescope Wayland session integration.
- TASK-013 — Steam, Proton, and Vulkan integration.
- TASK-014 — Game compatibility and benchmark test plan.
- `docs/architecture/gamescope-session-spec.md`
- `docs/architecture/steam-proton-vulkan-spec.md`
- `docs/testing/game-compatibility-test-plan.md`

Platform and tooling choices remain subject to the project's approved architecture.

## 3. Prerequisites & Dependencies

- A reproducible native Linux gaming environment.
- A defined hardware configuration.
- Working graphics-driver and monitoring interfaces.
- A repeatable in-game scene, benchmark, or workload.
- Person C's proposed telemetry and reporting workflow.
- A way to record software versions and test settings.

If these prerequisites are unavailable, methodology development may continue, but performance results must remain Not Tested or Blocked.

## 4. Declared Files in Scope

- `plans/task-breakdowns/TASK-015-benchmark-methodology.md`
- `docs/testing/benchmark-methodology.md`
- `PROJECT-STATUS.md` only for a narrow tracking update if required.

No runtime implementation, scripts, or tuning configuration changes are authorized.

## 5. Acceptance Criteria

- [ ] Define FPS and frame-time measurement requirements.
- [ ] Explain how to identify repeatable stuttering.
- [ ] Define CPU/GPU bottleneck investigation rules.
- [ ] Define RAM/VRAM pressure indicators.
- [ ] Record temperature, clock, and power data where available.
- [ ] Define controlled baseline comparisons.
- [ ] Specify required benchmark metadata.
- [ ] Document diagnostic limitations and confidence levels.
- [ ] Define the telemetry handoff to Person C.
- [ ] Avoid treating correlation as proof of root cause.

## 6. Test & Verification Plan

### 6.1 Frame-rate and frame-time measurements

Record:

- Average FPS.
- Median frame time.
- 95th- and 99th-percentile frame times where the measurement tool supports them.
- Frame-time graph or raw time series when available.
- Measurement duration and workload.

FPS describes throughput; frame time describes how long individual frames take to render. Stable frame pacing matters even when average FPS appears high.

Useful approximation:

- 60 FPS corresponds to about 16.7 ms per frame.
- 120 FPS corresponds to about 8.3 ms per frame.
- 30 FPS corresponds to about 33.3 ms per frame.

These are timing references, not mandatory THELKA OS performance targets.

### 6.2 Stutter investigation

When stuttering occurs:

1. Record the time and location of the event.
2. Check whether the frame-time trace contains a corresponding spike.
3. Compare repeated runs under the same settings.
4. Review CPU/GPU activity, memory pressure, and relevant logs.
5. Check for shader compilation, asset streaming, background activity, or thermal/power changes.
6. Classify the result as a hypothesis until additional evidence supports a cause.

Do not assume every frame-time spike is a driver defect.

### 6.3 CPU/GPU bottleneck investigation

Record CPU and GPU utilization over the same workload interval.

Potential CPU limitation indicators:

- One or more game-critical CPU threads are heavily loaded.
- GPU utilization remains below its expected workload level.
- Lowering graphics resolution produces little performance improvement.

Potential GPU limitation indicators:

- GPU utilization remains high during the workload.
- Reducing resolution or GPU-heavy settings improves performance.
- Frame times rise with increased rendering workload.

These are diagnostic clues, not definitive tests. CPU scheduling, frame caps, synchronization, engine behavior, and measurement overhead can complicate interpretation.

### 6.4 RAM and VRAM pressure

Record system memory use and available pressure indicators, along with GPU memory usage where the platform exposes reliable readings.

Investigate:

- Increasing memory use followed by stuttering.
- Swap activity or memory reclaim.
- GPU memory allocation pressure or eviction indicators, if available.
- Sudden frame-time changes associated with memory pressure.

High memory usage alone does not prove a memory bottleneck. Measurements should be correlated with performance symptoms and system evidence.

### 6.5 GPU thermal and power behavior

Where reliable telemetry is available, record:

- GPU temperature.
- GPU clocks.
- Power consumption or power-limit indicators.
- Thermal or power throttling indicators.
- CPU temperature and frequency when relevant.

Compare these values with frame times and utilization. A high temperature by itself does not prove thermal throttling.

### 6.6 Controlled benchmark procedure

1. Select a reproducible scene or built-in benchmark.
2. Record game, OS, kernel, driver, Steam, and Proton versions.
3. Fix resolution, graphics settings, and launch options.
4. Record background activity and power conditions where relevant.
5. Allow the workload to reach a consistent state before measuring.
6. Perform repeated runs using the same procedure.
7. Record individual results and summarize variability.
8. Change one relevant variable at a time when investigating a suspected cause.
9. Compare against a baseline with matching conditions.
10. Preserve the original results so the comparison can be reproduced.

### 6.7 Standard benchmark report

Each report must include:

- Game and version.
- Hardware configuration.
- OS/kernel and driver versions.
- Steam/Proton and relevant graphics-component versions.
- Resolution, graphics settings, and frame cap.
- Workload description and measurement duration.
- Average FPS and supported frame-time statistics.
- CPU/GPU utilization and memory readings where available.
- Temperature, clock, and power readings where available.
- Stutter/crash observations and relevant logs.
- Baseline comparison, if one exists.
- Suspected cause, supporting evidence, and confidence level.

### 6.8 Confidence labels

- **Observed:** symptom or metric was recorded.
- **Suspected:** evidence suggests a cause but does not establish it.
- **Supported:** multiple relevant observations support a diagnosis.
- **Confirmed:** a controlled test or reproducible intervention strongly establishes the cause.

If evidence is insufficient, keep the diagnosis unresolved.

## 7. Risks & Rollback Plan

### Risks

- Different tools may produce incomparable frame-time data.
- Background processes can distort benchmark results.
- Game updates may alter workloads.
- Telemetry may be unavailable or inaccurate on some hardware.
- Monitoring itself can introduce overhead.
- A single run may not represent typical performance.

### Mitigations

- Record measurement tools and versions.
- Repeat tests and retain individual results.
- Keep settings and workload consistent.
- State missing metrics explicitly.
- Avoid universal performance conclusions from one configuration.

### Rollback

This task creates documentation only. Revise or revert task-specific methodology changes if they are unreliable or conflict with approved tooling decisions. Do not alter runtime configuration or unrelated project work.

## 8. Completion & Handoff Report

Person B will deliver:

- A repeatable benchmark procedure.
- Frame-time and stutter analysis requirements.
- CPU/GPU and memory-pressure diagnostic guidance.
- A standard benchmark-report format.
- Confidence labels for suspected root causes.
- Telemetry requirements for Person C.
- Hardware and platform requirements for Person A.

Completion means the methodology is documented and ready for review. It does not establish that THELKA OS has achieved a particular performance level.
