# TASK-013: Pin Fedora 44 Bootc Base Image Digest

```yaml
Task-ID: TASK-013
Title: Pin SHA‑256 digest for Fedora 44 bootc base image
Assigned-Agent: Google Antigravity
Scope: src/images/Containerfile.base – replace floating tag `:44` with pinned `@sha256:<digest>`
Prerequisites:
  - TASK-012 (Containerfile updated to use Fedora 44)
  - Access to a Linux CI runner with podman/docker installed
Files-In-Scope:
  - src/images/Containerfile.base
Acceptance-Criteria:
  - The Containerfile contains a line `FROM quay.io/fedora/fedora-bootc@sha256:<digest>` where `<digest>` matches the official manifest digest for tag `44`.
  - CI workflow `.github/workflows/build-container-test.yml` builds the image without errors.
  - Validation script `scripts/validate_docs.py` still passes.
Verification-Plan:
  1. Run on CI (Linux) the command:
     ```
     podman manifest inspect quay.io/fedora/fedora-bootc:44 \
       | python3 -c "import sys,json; print(json.load(sys.stdin)['manifests'][0]['digest'])"
     ```
     Capture the output as `sha256:<digest>`.
  2. Replace the `FROM quay.io/fedora/fedora-bootc:44` line in `Containerfile.base` with the pinned form using the captured digest.
  3. Commit the change with message "Pin Fedora 44 bootc base image digest (TASK-013)".
  4. Trigger the CI build; ensure it succeeds and the resulting image size is within budget.
Rollback-Plan:
  - If the digest fetch fails or CI build breaks, revert the Containerfile to the floating tag `:44` and record the failure in `project-state/CURRENT_STATE.md`.
```

**Notes**
- The digest is immutable for the given tag, providing reproducibility.
- No destructive host commands are used; all steps run in the CI environment.
- Update `project-state/CURRENT_STATE.md` after successful completion to reflect the pinned state.
