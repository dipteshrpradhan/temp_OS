# Build Guide: Arena OS Image Construction

> **Safety Notice**: This build guide describes two distinct build phases with different
> privilege requirements. Read carefully before running any command.

---

## 1. Overview & Build Philosophy

Arena OS uses the **bootable container (`bootc`)** paradigm. The OS is defined as a
layered OCI container image, making image authoring reproducible and portable across
developer machines.

```text
[Upstream Fedora Atomic Base Image]
               │
               ▼ (Containerfile / Layering)
[Arena Base: Kernel Tweaks + Gamescope + PipeWire + Mesa/NVIDIA Drivers]
               │
               ▼ (podman build — UNPRIVILEGED, safe on any Linux host or CI runner)
[Standard OCI Container Image (arena-os:latest)]
               │
               ├──> [Automated QEMU VM Testing]           ← unprivileged (snapshot mode)
               │
               └──> [Pushed to OCI Container Registry]
                              │
                              ▼ (bootc-image-builder — REQUIRES --privileged)
                    [Bootable qcow2 / ISO artifact]
```

---

## 2. Privilege Requirements — Accurately Stated

> [!IMPORTANT]
> **Phase 1: Container Image Build (`podman build`)** — **UNPRIVILEGED**  
> Runs as a normal user via rootless Podman. No root required on the host.
> This is the daily development workflow safe for any Linux workstation or CI runner.

> [!WARNING]
> **Phase 2: Disk Image Conversion (`bootc-image-builder`)** — **REQUIRES `--privileged`**  
> Converting the OCI container image to a bootable `.qcow2` or `.iso` requires
> `--privileged` mode in order to set up loop devices and partition tables inside the
> conversion container. This is **not** the same as root access on the host bare metal, but it
> does require elevated container capabilities.  
> **Do not run this step on a shared developer workstation without understanding the
> implications. Use a dedicated CI runner or an isolated Linux VM for this step.**

---

## 3. Developer Environment Prerequisites

### For Container Image Builds (Phase 1 — Unprivileged)
- Linux workstation or WSL2 with:
  - `podman` 4.9+ (rootless mode)
  - Python 3.10+ (for documentation validation)
- **No root access required**

### For Disk Image Conversion (Phase 2 — Privileged)
- Dedicated Linux environment (bare-metal CI runner, or a Linux VM) where:
  - `podman` is configured to run with `--privileged`
  - Sufficient disk space for qcow2 output (`./build/` directory, ~4 GB)
- **Not safe to run on shared developer workstations**

---

## 4. Phase 1: Safe Container Build Workflow

```bash
# Step 1: Clone and validate the repository
git clone https://github.com/arena-os/arena-os.git
cd arena-os
python scripts/validate_docs.py

# Step 2: Build the base Arena OS container image (rootless)
podman build \
  -t localhost/arena-os:latest-base \
  -f src/images/Containerfile.base .

# Step 3: Inspect generated image layers and verify size
podman image inspect localhost/arena-os:latest-base
```

---

## 5. Phase 2: Disk Image Conversion (Privileged — CI/CD Only)

When a bootable test disk is needed for VM smoke testing (Tier 3):

```bash
# Run ONLY on a dedicated Linux CI runner or isolated Linux VM
# NOT on shared developer workstations

mkdir -p build

podman run \
  --rm \
  --privileged \
  -v ./build:/output \
  -v /var/lib/containers/storage:/var/lib/containers/storage \
  quay.io/centos-bootc/bootc-image-builder:latest \
  --type qcow2 \
  localhost/arena-os:latest-base
```

The resulting `build/qcow2/disk.qcow2` is used by `tests/integration/vm-boot-test.sh`.

---

## 6. Reproducibility Requirements

Before publishing any M1 Beta or Stable image:
1. Replace the floating `:41` tag in `src/images/Containerfile.base` with a pinned
   SHA-256 digest.
2. Record the resolved digest in `project-state/CURRENT_STATE.md` under
   "Base Image Pins".
3. Verify the image builds bit-for-bit identically on two separate machines before
   promotion to Beta.

---

## 7. Prohibited Operations

Contributors and automated agents MUST NOT:
- Run `dd`, `mkfs`, `parted`, or raw-disk writing commands on any physical host block device.
- Mount the host EFI partition (`/boot/efi`) during development builds.
- Bypass the validation step (`python scripts/validate_docs.py`) before submitting a PR.
- Promote a floating-tag image to Beta or Stable channels.
