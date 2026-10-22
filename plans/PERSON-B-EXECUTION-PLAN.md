# Person B — Graphics & Compatibility Execution Plan

**Project:** THELKA OS  
**Owner:** Person B — Gaming Graphics & Compatibility Lead  
**Status:** Draft — Pending Team Coordination  
**Last updated:** 2026-10-22

## 1. Goal

Prepare the graphics and game-compatibility workstream so it can integrate with the approved THELKA OS platform foundation without premature implementation.

The goal is to move from research and specifications to repeatable, evidence-based native Linux testing.

## 2. Current Workstream

| Task | Focus | Deliverable |
|---|---|---|
| TASK-012 | Gamescope session integration | Session specification |
| TASK-013 | Steam, Proton, Vulkan | Integration specification |
| TASK-014 | Game compatibility | Game test plan |
| TASK-015 | Performance measurement | Benchmark methodology |
| TASK-016 | NVIDIA drivers | Driver integration requirements |
| TASK-017 | Graphics troubleshooting | Failure triage workflow |
| TASK-018 | Evidence and reporting | Reporting standard |

These tasks define planned work. Saving their documents does not mean the work has been reviewed, approved, implemented, or tested.

## 3. Execution Order

### Phase A — Coordinate dependencies

1. Ask Person A for the proposed platform, kernel, driver, login, session, and device-access interfaces.
2. Ask Person C what hardware and test-reporting workflow will be available.
3. Identify which architecture decisions must be approved before implementation.

### Phase B — Prepare the test environment

1. Identify the native Linux machine and supported GPU configuration.
2. Confirm the selected OS foundation and driver strategy.
3. Establish a repeatable gaming-session startup procedure.
4. Decide how test logs and benchmark results will be stored.

**Important:** WSL can support research and documentation, but it is not a substitute for native Linux gaming validation on the target GPU.

### Phase C — Run initial graphics checks

Once the native environment is ready:

1. Confirm the GPU and driver are recognized.
2. Confirm Vulkan can enumerate the intended GPU.
3. Launch the gaming session.
4. Confirm Steam starts.
5. Launch one selected game.
6. Record the environment, outcome, and relevant logs.
7. Repeat the test after any change that could affect the result.

Do not begin broad performance tuning until basic initialization and launch behavior are understood.

### Phase D — Establish compatibility baselines

1. Select a small set of representative games.
2. Record the exact versions and graphics paths.
3. Measure FPS and frame times under controlled conditions.
4. Capture crashes, rendering defects, and stuttering.
5. Share structured results with Person C.
6. Send platform or session failures to Person A with supporting evidence.

## 4. Responsibilities

**Person B**
- Graphics architecture and compatibility requirements.
- NVIDIA/Vulkan investigation.
- Proton, DXVK, and VKD3D-Proton diagnostics.
- Game test selection and interpretation.
- Benchmark methodology and evidence quality.

**Person A**
- Platform foundation and hardware integration.
- Kernel, login, session, and device-access interfaces.
- Platform-level recovery and update boundaries.

**Person C**
- Test automation and monitoring.
- Structured test reports and regression tracking.
- Repeatability and release-test requirements.

Shared issues should be assigned collaboratively when their cause crosses multiple layers.

## 5. Immediate Next Actions

- [ ] Confirm TASK-012 through TASK-018 are saved in their intended locations.
- [ ] Obtain Person A's platform and session interface requirements.
- [ ] Obtain Person C's proposed test and telemetry requirements.
- [ ] Identify the intended native Linux test hardware.
- [ ] Keep all unexecuted compatibility tests marked Not Tested.
- [ ] Avoid runtime changes until the required platform dependencies are ready.

## 6. Completion Criteria

Person B is ready to begin native integration testing when the platform boundary, target hardware, graphics-driver strategy, gaming-session interface, and test-evidence workflow are sufficiently defined.

This plan is a coordination aid, not authorization to bypass pending architecture decisions or begin unapproved runtime implementation.
