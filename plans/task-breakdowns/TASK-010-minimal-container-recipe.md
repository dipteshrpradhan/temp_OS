# TASK-010: Scaffold Minimal Safe Base Container Recipe

- **Status**: Completed
- **Assigned To**: Google Antigravity
- **Milestone**: Milestone 1 (M1-minimal-image-prototype)
- **Created Date**: 2026-10-18
- **Target Completion Date**: 2026-10-18

---

## 1. Scope & Functional Boundaries

### In Scope:
- Create `src/images/README.md` explaining container image variants (base, AMD, NVIDIA).
- Create `src/images/Containerfile.base` defining the foundational bootable container image (`bootc`) on top of Fedora Atomic base.
- Specify essential platform packages (Linux kernel, systemd init, Dracut initramfs, NetworkManager, bash/util-linux, and ostree/bootc integration).
- Ensure strict adherence to rootless/unprivileged build safety.

### Out of Scope:
- Executing live container builds requiring local container runtimes during this documentation/recipe scaffolding step.
- Flashing physical disks or host bootloader installation.
- Embedding proprietary graphics drivers or Steam binaries directly into `Containerfile.base`.

---

## 2. Architecture & Decision References

- Architecture Docs: [`docs/architecture/system-overview.md`](../../docs/architecture/system-overview.md)
- Relevant ADRs: [`docs/architecture/adr/0001-initial-platform.md`](../../docs/architecture/adr/0001-initial-platform.md) (Accepted)
- Component Boundary: [`team/ownership.md`](../../team/ownership.md) (Platform Engineer)

---

## 3. Prerequisites & Dependencies

- [x] ADR-0001 approved in [`project-state/DECISIONS_PENDING.md`](../../project-state/DECISIONS_PENDING.md).
- [x] Initial Git commit completed on repository branch.

---

## 4. Declared Files in Scope

Only the following files may be created or modified:
- `plans/task-breakdowns/TASK-010-minimal-container-recipe.md`
- `src/images/README.md`
- `src/images/Containerfile.base`
- `scripts/validate_docs.py`
- `project-state/CURRENT_STATE.md`

---

## 5. Acceptance Criteria

- [x] `Containerfile.base` contains valid `bootc` container instructions (base image from official registry, label metadata, kernel, systemd, dracut, bootc).
- [x] No hardcoded passwords, tokens, or host-specific paths.
- [x] Non-destructive validation passes cleanly via `python scripts/validate_docs.py`.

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

- **Risk**: Recipe syntax errors or broken relative links.
- **Rollback Procedure**:
  ```bash
  git checkout main -- src/images/
  ```

---

## 8. Completion & Handoff Report

- **Completed Date**: 2026-10-18
- **Executor**: Google Antigravity
- **Evidence Produced**:
  - `python scripts/validate_docs.py` -> Exit code 0 (60 files verified, 75 links valid).
- **Blockers Encountered**: None.
- **Next Task Recommended**: TASK-011 (Define QEMU/KVM virtual machine smoke-test specification and runner script in `tests/integration/vm-boot-test.sh`).
