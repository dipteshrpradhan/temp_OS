# TASK-012: Author CI Container Build & Lint Workflow

- **Status**: Completed
- **Assigned To**: Google Antigravity
- **Milestone**: M1
- **Created Date**: 2026-10-23
- **Target Completion Date**: 2026-10-23

---

## 1. Scope & Functional Boundaries

### In Scope:
- Create GitHub Actions workflow file `.github/workflows/build-container-test.yml` for automated linting and unprivileged OCI container building.
- Validate `src/images/Containerfile.base` with Hadolint to enforce Dockerfile best practices.
- Execute unprivileged container build (`docker build` / `podman build`) on Ubuntu runner to verify build reproducibility and dependency resolution.
- Enforce uncompressed/compressed image size validation budgets.
- Strictly non-destructive execution (runs inside standard ephemeral GitHub Actions runners without host privilege or disk modifications).

### Out of Scope:
- Disk image conversion via `bootc-image-builder` (requires `--privileged` and is reserved for dedicated Tier 3 VM smoke test runners).
- Pushing images to public container registries (no registry credentials or external publication).
- Modifying local host partitions or kernel.

---

## 2. Architecture & Decision References

- Architecture Docs: [`docs/architecture/system-overview.md`](../../docs/architecture/system-overview.md)
- Relevant ADRs:
  - [`docs/architecture/adr/0001-initial-platform.md`](../../docs/architecture/adr/0001-initial-platform.md)
  - [`docs/architecture/adr/0002-update-mechanism.md`](../../docs/architecture/adr/0002-update-mechanism.md)
  - [`docs/architecture/adr/0003-upstream-base-image.md`](../../docs/architecture/adr/0003-upstream-base-image.md)
  - [`docs/architecture/adr/0004-kernel-policy.md`](../../docs/architecture/adr/0004-kernel-policy.md)
- Testing Strategy: [`docs/testing/test-strategy.md`](../../docs/testing/test-strategy.md) (Tier 2: Image Build & Layer Verification)
- Component Boundary: [`team/ownership.md`](../../team/ownership.md) (Linux Platform & Image-Build Engineer)

---

## 3. Prerequisites & Dependencies

- [x] Dependency Task: TASK-010 (Minimal Safe Base Containerfile)
- [x] Dependency Task: TASK-011 (VM Smoke-Test Runner Script)
- [x] Required Approvals: ADR 0001–0004 signed off in `project-state/DECISIONS_PENDING.md` (DEC-001, DEC-002, DEC-003, DEC-004)

---

## 4. Declared Files in Scope

Only the following files may be created or modified:
- `plans/task-breakdowns/TASK-012-ci-container-build-workflow.md`
- `.github/workflows/build-container-test.yml`
- `scripts/validate_docs.py`
- `project-state/CURRENT_STATE.md`

---

## 5. Acceptance Criteria

- [x] Criterion 1: `.github/workflows/build-container-test.yml` exists, is valid YAML, and triggers on PRs and pushes touching `src/images/**`.
- [x] Criterion 2: Workflow contains Hadolint lint step and an unprivileged OCI container build step.
- [x] Criterion 3: Workflow verifies image size against the Tier 2 budget ($< 3.5\text{GB}$).
- [x] Criterion 4: All repository documentation and link checks pass via `python scripts/validate_docs.py` (exit code 0).
- [x] Criterion 5: All unit tests pass via `python -m unittest discover -s tests/unit` (exit code 0).

---

## 6. Test & Verification Plan

```bash
# Unit test verification:
python -m unittest discover -s tests/unit

# Repository scaffolding and relative link validation:
python scripts/validate_docs.py
```

Expected Output:
```text
Ran 11 tests in <0.1s -> OK
VALIDATION SUCCESS: Repository scaffolding and link integrity verified! (exit code 0)
```

---

## 7. Risks & Rollback Plan

- **Risk**: CI workflow failure due to upstream Fedora repository connectivity or syntax issue in YAML.
- **Mitigation**: Standard action schemas (`actions/checkout@v4`, `hadolint/hadolint-action@v3.1.0`), unprivileged standard container builder.
- **Rollback Procedure**:
  ```bash
  git restore .github/workflows/build-container-test.yml plans/task-breakdowns/TASK-012-ci-container-build-workflow.md
  ```

---

## 8. Completion & Handoff Report

- **Completed Date**: 2026-10-23
- **Executor**: Google Antigravity
- **Evidence Produced**:
  - `python -m unittest discover -s tests/unit`: 11 passed (exit code 0).
  - `python scripts/validate_docs.py`: 68 files verified, 92 links valid, 0 secrets (exit code 0).
- **Blockers Encountered**: None.
- **Next Task Recommended**: TASK-013 (Resolve and pin the upstream Fedora base image SHA-256 digest in `src/images/Containerfile.base`).
