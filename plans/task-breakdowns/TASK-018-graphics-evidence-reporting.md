# TASK-018: Specify Graphics Compatibility Evidence & Reporting Standard

**Status:** Pending  
**Owner:** Person B — Gaming Graphics & Compatibility Lead  
**Milestone:** M2 — Runtime Integration Planning  
**Created:** 2026-10-22  
**Type:** Evidence and reporting specification

## 1. Scope & Functional Boundaries

### Objective

Define a common evidence format for documenting game compatibility, graphics failures, driver behavior, and performance results on THELKA OS.

Reports must let teammates distinguish verified observations from hypotheses and reproduce findings when possible.

### In scope

- Game compatibility reports.
- Graphics failure and driver diagnostic evidence.
- Benchmark results and regression comparisons.
- Software and hardware environment metadata.
- Evidence quality and confidence labels.
- Ownership, follow-up actions, and unresolved questions.
- Handoff requirements for Persons A and C.

### Out of scope

- Implementing an issue tracker or reporting tool.
- Collecting telemetry automatically.
- Uploading logs to external services.
- Declaring games supported without test evidence.
- Replacing the project's existing issue-management or security policies.

### Deliverable

`docs/testing/graphics-evidence-reporting.md`

This task is documentation-only.

## 2. Architecture & Decision References

- TASK-012 — Gamescope session integration.
- TASK-013 — Steam, Proton, and Vulkan integration.
- TASK-014 — Game compatibility test plan.
- TASK-015 — Benchmark methodology.
- TASK-016 — NVIDIA driver integration.
- TASK-017 — Graphics failure triage.

Use the existing repository's issue and status conventions where available. Do not create a competing workflow without team agreement.

## 3. Prerequisites & Dependencies

- An agreed test environment and hardware configuration.
- A defined benchmark and compatibility procedure.
- Access to relevant logs and measurements.
- Person C's preferred test-result and monitoring format.
- Person A's platform and session metadata requirements.
- An agreed method for assigning incident references and tracking follow-up work.

If an environment or metric is unavailable, report it as unavailable rather than inventing a value.

## 4. Declared Files in Scope

- `plans/task-breakdowns/TASK-018-graphics-evidence-reporting.md`
- `docs/testing/graphics-evidence-reporting.md`
- `PROJECT-STATUS.md` only for a narrow status update if required.

No scripts, runtime code, monitoring implementation, or unrelated documentation changes are authorized.

## 5. Acceptance Criteria

- [ ] Define one standard graphics investigation report.
- [ ] Define a game compatibility result record.
- [ ] Define a benchmark result record.
- [ ] Specify required hardware and software metadata.
- [ ] Distinguish observed facts, hypotheses, and conclusions.
- [ ] Define evidence quality and confidence labels.
- [ ] Define privacy-safe log handling.
- [ ] Specify handoff requirements for Persons A and C.
- [ ] Prevent unsupported compatibility claims.
- [ ] Ensure reports can be compared and reproduced when practical.

## 6. Test & Verification Plan

### 6.1 Evidence categories

Reports may contain:

- **Environment:** hardware, OS, kernel, driver, and runtime versions.
- **Reproduction:** exact steps, settings, and observed behavior.
- **Logs:** relevant kernel, driver, Vulkan, Proton, DXVK, VKD3D-Proton, or game output.
- **Performance:** FPS, frame-time data, utilization, memory pressure, and telemetry where available.
- **Comparison:** baseline results, previous versions, and controlled test changes.
- **Conclusion:** category, confidence, and next action.

Only include evidence relevant to the reported issue. Keep raw evidence available where practical.

### 6.2 Standard incident report

Every investigation should record:

- Report reference, using the team's agreed tracking convention.
- Date and test environment.
- Game and version, if applicable.
- CPU, GPU, RAM, and VRAM configuration.
- OS/kernel and graphics-driver versions.
- Steam, Proton, and translation-layer versions where relevant.
- Graphics API and selected GPU, if known.
- Expected behavior and actual behavior.
- Reproduction steps and frequency.
- Relevant logs, measurements, or attachments.
- Initial failure category.
- Confidence level and supporting reasoning.
- Tests performed and their outcomes.
- Next recommended action.
- Responsible owner and follow-up status.

### 6.3 Game compatibility record

Each game record must include:

- Game title and exact version.
- Test date and hardware configuration.
- Driver and compatibility-tool versions.
- Graphics API and translation path, where established.
- Launch result.
- Rendering correctness and stability observations.
- Performance results where measured.
- Relevant limitations, including online or anti-cheat restrictions where applicable.
- Result status and evidence reference.

Use these result states:

- **Not Tested**
- **Blocked**
- **Pass**
- **Fail**
- **Inconclusive**

A game that launches successfully but has untested rendering or stability must not receive an unrestricted overall Pass.

### 6.4 Benchmark record

Record:

- Workload or scene.
- Resolution, quality settings, frame cap, and launch options.
- Warm-up and measurement procedure.
- Measurement tool and version.
- Run duration and number of runs.
- Average FPS and supported frame-time statistics.
- CPU/GPU utilization and memory readings where available.
- Temperature, clocks, and power data where available.
- Individual run results and variability.
- Baseline and comparison conditions.
- Any limitations affecting interpretation.

### 6.5 Evidence quality

- **E0 — Missing:** no usable supporting evidence.
- **E1 — Observational:** symptom reported or observed, with limited supporting data.
- **E2 — Reproducible:** clear steps and relevant logs or measurements exist.
- **E3 — Comparative:** controlled comparison or repeatable baseline supports the finding.
- **E4 — Isolated:** a controlled test strongly isolates the cause or effect.

These are proposed internal evidence levels, not external certification standards.

### 6.6 Conclusion discipline

Each report must separate:

1. **Observed:** what actually happened.
2. **Interpretation:** what the evidence suggests.
3. **Confidence:** how strongly the interpretation is supported.
4. **Unknowns:** what has not been established.
5. **Next action:** the most useful follow-up test or owner.

Do not treat correlation, a single log line, or a single benchmark run as proof of root cause.

### 6.7 Privacy and safe handling

- Remove credentials, tokens, and unrelated personal data from shared logs.
- Collect only information relevant to the investigation.
- Preserve original evidence securely where needed.
- Follow repository security and data-handling policies.
- Do not upload logs to external services without authorization.

### 6.8 Handoff requirements

**Person A receives:** platform, kernel, session, device-access, and hardware integration evidence.

**Person C receives:** reproducible test steps, structured results, measurement definitions, and telemetry requirements.

**Person B retains responsibility for:** graphics interpretation, compatibility-layer evidence, driver/API hypotheses, and game-specific follow-up.

Escalation does not establish root cause; the receiving owner should review the evidence and confirm the next step.

## 7. Risks & Rollback Plan

### Risks

- Inconsistent reports make results incomparable.
- Excessive logs obscure relevant evidence.
- Sensitive information may be exposed.
- Confidence levels may be mistaken for formal certification.
- Duplicate reports can fragment investigation history.

### Mitigations

- Use a common report template.
- Include only relevant logs and measurements.
- Preserve links to existing tracking records.
- Clearly label the proposed confidence and evidence scales.
- Keep observed facts separate from interpretations.

### Rollback

This task creates documentation only. Revise or revert task-specific changes if the format conflicts with the team's established workflow. Do not delete existing issue records or unrelated project work.

## 8. Completion & Handoff Report

Person B will deliver:

- A standard incident-report format.
- A game compatibility record.
- A benchmark evidence format.
- Evidence quality and confidence definitions.
- Safe log-handling guidance.
- Handoff requirements for Persons A and C.

Completion means the reporting standard is documented and ready for review. It does not mean the reporting workflow or automated telemetry has been implemented.
