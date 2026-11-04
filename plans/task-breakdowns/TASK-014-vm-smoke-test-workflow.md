# TASK-014: Author Tier 3 Headless VM Smoke Test CI Workflow

- **Status**: Completed (Verified Passing on GitHub Actions)
- **Assigned To**: Google Antigravity
- **Milestone**: M1
- **Created Date**: 2026-10-24
- **Target Completion Date**: 2026-10-26

---

## 1. Scope & Functional Boundaries

### In Scope:
- Author GitHub Actions workflow file `.github/workflows/vm-smoke-test.yml` to automate Tier 3 virtual machine smoke tests on ephemeral Ubuntu runners.
- Build the bootable QCOW2 disk image using `quay.io/centos-bootc/bootc-image-builder:latest` with elevated container privileges inside the runner.
- Execute the isolated headless QEMU boot test via `tests/integration/vm-boot-test.sh`.
- Upload serial console logs as verifiable execution evidence artifacts.
- Trigger workflow on manual dispatch and on release/milestone tags.

### Out of Scope:
- Modifying host firmware, host UEFI, physical partitions, or running privileged code outside the CI container environment.
- Modifying `tests/integration/vm-boot-test.sh` logic (the runner script is already verified in TASK-011).
- Direct bare-metal installation or deployment.

---

## 2. Architecture & Decision References

- Architecture Docs: [`docs/architecture/system-overview.md`](../../docs/architecture/system-overview.md)
- Testing Strategy: [`docs/testing/test-strategy.md`](../../docs/testing/test-strategy.md) (Tier 3: Automated QEMU/KVM Virtual Machine Smoke Tests)
- Build Guide: [`docs/operations/build-guide.md`](../../docs/operations/build-guide.md) (Phase 2: Disk Image Conversion)
- Relevant ADRs:
  - [`docs/architecture/adr/0001-initial-platform.md`](../../docs/architecture/adr/0001-initial-platform.md)
  - [`docs/architecture/adr/0002-update-mechanism.md`](../../docs/architecture/adr/0002-update-mechanism.md)
  - [`docs/architecture/adr/0003-upstream-base-image.md`](../../docs/architecture/adr/0003-upstream-base-image.md)
  - [`docs/architecture/adr/0004-kernel-policy.md`](../../docs/architecture/adr/0004-kernel-policy.md)
- Component Boundary: [`team/ownership.md`](../../team/ownership.md) (QA, Automation & Hardware Testing Engineer / Linux Platform & Image-Build Engineer)

---

## 3. Prerequisites & Dependencies

- [x] Dependency Task: TASK-010 (Minimal Safe Base Containerfile)
- [x] Dependency Task: TASK-011 (VM Smoke-Test Runner Script)
- [x] Dependency Task: TASK-012 (CI Container Build & Lint Workflow)
- [x] Dependency Task: TASK-013 (Pin Fedora 44 Bootc Base Image Digest)
- [x] Required Approvals: ADR 0001–0004 signed off in `project-state/DECISIONS_PENDING.md`

---

## 4. Declared Files in Scope

Only the following files may be created or modified:
- `plans/task-breakdowns/TASK-014-vm-smoke-test-workflow.md`
- `.github/workflows/vm-smoke-test.yml`
- `project-state/CURRENT_STATE.md`

---

## 5. Acceptance Criteria

1. `.github/workflows/vm-smoke-test.yml` defines an automated end-to-end pipeline on `ubuntu-latest`.
2. Workflow safely converts `src/images/Containerfile.base` into `build/qcow2/disk.qcow2` using `bootc-image-builder`.
3. Workflow installs QEMU and OVMF UEFI firmware, then invokes `tests/integration/vm-boot-test.sh`.
4. Workflow preserves serial logs (`tmp/test-artifacts/vm-serial.log`) as a GitHub Actions downloadable artifact.
5. Repository validation (`python scripts/validate_docs.py`) and unit tests pass with zero errors.

---

## 6. Verification Plan

```bash
# 1. Validate documentation and link integrity
python scripts/validate_docs.py

# 2. Run unit test suite
python -m unittest discover -s tests/unit

# 3. Check syntax and schema of the workflow YAML
python -c "import yaml; yaml.safe_load(open('.github/workflows/vm-smoke-test.yml'))"
```

---

## 7. Rollback Plan

If the workflow fails or introduces regressions:
1. Revert `.github/workflows/vm-smoke-test.yml`.
2. Update `project-state/CURRENT_STATE.md` to note the blocker and restoration steps.
