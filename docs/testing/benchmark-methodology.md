# THELKA OS — Gaming Benchmark Methodology

**Owner:** Person B — Gaming Graphics & Compatibility Lead  
**Status:** Draft — Pending team review  
**Related task:** TASK-015  
**Milestone:** M2 testing preparation

## 1. Scope & Functional Boundaries

Define repeatable measurements for gaming performance, frame pacing, GPU utilization, and graphics-related failures.

In scope:
- FPS and frame-time measurements.
- GPU and CPU utilization, memory usage, and temperature where available.
- Repeatable test scenes and consistent settings.
- Performance comparisons between THELKA OS builds.
- Evidence collection for performance regressions.

Out of scope:
- Claims of performance improvement without measurements.
- Click-to-photon latency testing.
- Automated performance tuning or hardware overclocking.
- Native GPU performance claims based solely on a normal VM.

## 2. Architecture & Decision References

- Fedora 44 remains the proposed OS baseline, pending final approval.
- Benchmarking depends on a bootable image and a functioning graphics stack.
- Native Linux games are preferred for initial testing.
- OpenGL and Vulkan tests must be identified separately.
- MangoHud may be used for overlays and logging, subject to verifying the installed version and supported CSV fields.

## 3. Prerequisites & Dependencies

Before benchmarking:
- Record the OS image/build, kernel, GPU, and driver version.
- Select a known game version and repeatable scene.
- Fix the resolution, refresh rate, graphics settings, and test duration.
- Ensure background workloads are minimized and recorded.
- Confirm the measurement tool works before collecting results.

Do not modify drivers, power limits, or overclock settings during a comparison.

## 4. Declared Files in Scope

- `docs/testing/benchmark-methodology.md`
- `plans/task-breakdowns/TASK-015-benchmark-methodology.md`
- `PROJECT-STATUS.md` — relevant task-status entry only, if required.

No runtime scripts, source code, package definitions, or system configuration changes are authorized by this task.

## 5. Acceptance Criteria

Each benchmark report must:
- Identify the tested game, build, environment, and graphics API where verified.
- Record resolution, refresh rate, settings, scene, and test duration.
- Preserve raw frame-time data when available.
- Report average FPS and frame-time statistics, including P99 when the data supports it.
- Record the number of runs and variation between runs.
- Separate measured facts from estimates and visual observations.
- Mark unavailable or unreliable metrics explicitly.

A single run is exploratory evidence, not a reliable performance baseline.

## 6. Test & Verification Plan

### A. Initial baseline

1. Choose a lightweight game with a repeatable scene.
2. Confirm the game launches and renders correctly.
3. Record the environment and test settings.
4. Run the same scene for a fixed duration.
5. Capture frame-time data and available CPU/GPU telemetry.
6. Repeat the test under the same conditions.

### B. Metrics

| Metric | Purpose |
|---|---|
| Average FPS | Overall rendering throughput |
| P99 frame time | Identifies slower frames and stutter |
| P99.9 frame time | Highlights severe frame-time spikes when enough samples exist |
| CPU utilization | Helps identify CPU-side limits |
| GPU utilization | Helps identify GPU-side limits |
| RAM and VRAM usage | Identifies memory pressure |
| Temperature and clocks | Helps identify thermal or frequency changes |

Frame time is measured in milliseconds. Lower frame times generally indicate smoother delivery. FPS averages alone can conceal stuttering.

### C. Repetition and reporting

- Start with three exploratory runs to estimate variability.
- Use at least five comparable runs for a provisional baseline, subject to team approval.
- Retain every run; report the median and range.
- Investigate inconsistent runs before comparing builds.
- Do not enforce a fixed regression threshold until measurement noise is understood.

### D. Comparison rules

Compare builds only when the hardware, game version, scene, settings, and measurement method are sufficiently consistent.

A performance regression should be reported with the raw evidence, run-to-run variation, and any relevant driver or system errors.

## 7. Risks & Rollback Plan

- **Background activity:** repeat the test under controlled conditions.
- **Insufficient samples:** mark percentile metrics as uncertain.
- **Telemetry overhead:** document the monitoring tool and keep it consistent.
- **Thermal or clock variation:** record available telemetry and investigate before attributing the change to software.
- **VM limitations:** do not treat virtualized results as native GPU benchmarks.

Stop testing if the system becomes unstable. Preserve logs and return to the approved test image or snapshot.

## 8. Completion & Handoff Report

Include:
- Environment and hardware details.
- Game and graphics configuration.
- Test scene and duration.
- Number of runs and measurement tool.
- Average FPS and available frame-time statistics.
- CPU/GPU, RAM/VRAM, temperature, and clock data where available.
- Raw-data location and sanitized logs.
- Limitations, variability, and recommended follow-up.

**Current status:** Methodology drafted. No THELKA OS performance baseline has been measured. Benchmark execution requires a bootable image, working graphics drivers, and an approved test environment.
