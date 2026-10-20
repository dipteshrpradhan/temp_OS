# Milestone 1: Minimal Container Base Image & Headless VM Prototype

- **Status**: Planned (Next Active Milestone)
- **Target Date**: 2026-11-30
- **Milestone Owner**: Linux Platform & Image-Build Engineer
- **Prerequisites**: Approval of ADR 0001 (`docs/architecture/adr/0001-initial-platform.md`)

---

## 1. Objective

Produce the first bootable THELKA OS OCI container image using rootless container tooling, convert it non-destructively into a virtual machine disk image (`qcow2`), and verify a clean headless boot inside QEMU/KVM with atomic rollback support.

---

## 2. In-Scope Deliverables

- [ ] `src/images/Containerfile.base`: Minimal Fedora Atomic / `bootc` container recipe.
- [ ] Automated headless VM runner script in `scripts/run_vm_test.sh`.
- [ ] Verified systemd boot log showing clean transition to `multi-user.target`.
- [ ] End-to-end atomic rollback test in VM using `bootc rollback`.
- [ ] GitHub Actions CI workflow building the base image without root permissions.

---

## 3. Explicit Non-Goals for Milestone 1

- No physical disk partitioning or bare-metal host installations.
- No production graphics compositing (Gamescope deferred to Milestone 2).
- No proprietary NVIDIA driver builds (Mesa open drivers only for VM testing).
