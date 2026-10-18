# Milestone 1: Minimal Container Base Image & Headless VM Prototype

- **Status**: In Progress (Active)
- **Target Date**: 2026-11-30
- **Milestone Owner**: Linux Platform & Image-Build Engineer
- **Prerequisites**: Approval of ADR 0001 (Accepted)

---

## 1. Objective

Produce the first bootable Arena OS OCI container image using rootless container tooling, convert it non-destructively into a virtual machine disk image (`qcow2`) via dedicated CI, and verify a clean headless boot inside QEMU/KVM with atomic rollback support.

---

## 2. In-Scope Deliverables

- [x] `src/images/Containerfile.base`: Minimal Fedora Atomic / `bootc` container recipe.
- [x] Automated headless VM runner script in `tests/integration/vm-boot-test.sh`.
- [ ] Automated CI workflow in `.github/workflows/build-container-test.yml` building and linting the image.
- [ ] Verified systemd boot log showing clean transition to `multi-user.target`.
- [ ] End-to-end atomic rollback test in VM using `bootc rollback`.

---

## 3. Explicit Dependencies & Environmental Prerequisites

1. **Local Container Engine**: Rootless `podman` 4.9+ or `docker` 25.0+ for unprivileged container authoring.
2. **Dedicated Conversion Environment**: `bootc-image-builder` requires `--privileged` container execution to configure loop devices and disk partition tables. Must be run on an isolated Linux runner or dedicated VM, not shared developer workstations.
3. **VM Virtualization Stack**: Headless QEMU (`qemu-system-x86_64`) with OVMF UEFI firmware (`edk2-ovmf`).
4. **Base Digest Pinning**: Resolving and pinning the exact SHA-256 digest of `quay.io/fedora/fedora-bootc:41` prior to Beta release.

---

## 4. Explicit Non-Goals for Milestone 1

- No physical disk partitioning or bare-metal host installations.
- No production graphics compositing (Gamescope deferred to Milestone 2).
- No proprietary NVIDIA driver builds (Mesa open drivers only for VM testing).
