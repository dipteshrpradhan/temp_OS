# TASK-011: Define QEMU/KVM VM Smoke-Test Runner Script

- **Status**: Completed
- **Assigned To**: Google Antigravity
- **Milestone**: Milestone 1 (M1-minimal-image-prototype)
- **Created Date**: 2026-10-18
- **Target Completion Date**: 2026-10-18

---

## 1. Scope & Functional Boundaries

### In Scope:
- Author `tests/integration/vm-boot-test.sh`: A portable, headless QEMU test harness.
- Configure OVMF/UEFI boot with serial console logging to an isolated test artifact directory.
- Implement an automated timeout watchdog (default: 120s) to detect boot hangs or kernel panics.
- Inspect serial log output for `systemd` reaching target milestones (e.g. `Reached target multi-user.target` or `Reached target graphical.target`).
- Ensure graceful VM shutdown via QEMU monitor or ACPI power button event.
- Update `tests/integration/README.md` with usage instructions and environment prerequisites.

### Out of Scope:
- Launching long-running daemon VMs during local doc verification.
- Writing to host block devices or modifying host hypervisors.
- Testing proprietary GPU passthrough (focus on standard VirtIO / headless QEMU).

---

## 2. Architecture & Decision References

- Architecture Docs: [`docs/architecture/system-overview.md`](../../docs/architecture/system-overview.md)
- Testing Strategy: [`docs/testing/test-strategy.md`](../../docs/testing/test-strategy.md) (Tier 3 Automated VM Smoke Tests)
- Component Boundary: [`team/ownership.md`](../../team/ownership.md) (QA & Automation Lead)

---

## 3. Prerequisites & Dependencies

- [x] TASK-010 completed (Base container recipe defined).
- [x] ADR 0001 accepted.

---

## 4. Declared Files in Scope

- `plans/task-breakdowns/TASK-011-vm-smoke-test-runner.md`
- `tests/integration/vm-boot-test.sh`
- `tests/integration/README.md`
- `scripts/validate_docs.py`
- `project-state/CURRENT_STATE.md`

---

## 5. Acceptance Criteria

- [x] `tests/integration/vm-boot-test.sh` contains robust parameter handling, safety validation, timeout watchdog, and clear exit codes (0 for pass, 1 for fail/timeout).
- [x] Script contains detailed documentation of required packages (`qemu-system-x86_64`, `ovmf`).
- [x] Safe docs validation passes cleanly via `python scripts/validate_docs.py`.

---

## 6. Test & Verification Plan

```bash
python scripts/validate_docs.py
```

Expected Output:
```text
Exit code: 0
All checks passed.
```

---

## 7. Risks & Rollback Plan

- **Risk**: Shell syntax errors or file reference breakages.
- **Rollback Procedure**:
  ```bash
  git checkout demo -- tests/integration/
  ```

---

## 8. Completion & Handoff Report

- **Completed Date**: 2026-10-18
- **Executor**: Google Antigravity
- **Evidence Produced**:
  - `tests/integration/vm-boot-test.sh` created with non-destructive `-snapshot` isolation and automated watchdog.
  - `python scripts/validate_docs.py` -> Exit code 0 (62 files verified, 75 links valid).
- **Blockers Encountered**: None.
- **Next Task Recommended**: TASK-012 (Define Gamescope Wayland session systemd user unit definitions in `src/session/`).
