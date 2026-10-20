# Build Guide: THELKA OS Image Construction

> **Safety Notice**: This build workflow operates strictly inside unprivileged container sandboxes. It does **not** alter host partitions, flash devices, or modify the developer's workstation operating system.

---

## 1. Overview & Build Philosophy

THELKA OS embraces the **bootable container (`bootc`)** paradigm. Rather than using legacy disk image creation tools that require root privileges and loopback mounts, THELKA OS is defined as a layered OCI container image.

```text
[Upstream Fedora Atomic Base Image]
               │
               ▼ (Containerfile / Layering)
[THELKA Base: Kernel Tweaks + Gamescope + PipeWire + Mesa/NVIDIA Drivers]
               │
               ▼ (podman build)
[Standard OCI Container Image (thelka-os:latest)]
               │
               ├──> [Automated QEMU VM Testing]
               └──> [Pushed to OCI Container Registry]
```

---

## 2. Developer Environment Prerequisites

Building THELKA OS requires only standard container tools:

- **Linux Workstation / WSL2**:
  - `podman` 4.9+ (or `docker` 25.0+)
  - Python 3.10+ (for documentation and configuration linting)
- **Windows / macOS Host**:
  - Container engine running inside a standard Linux virtual environment (WSL2 or Lima/Colima).

*No root access on the bare-metal host is required.*

---

## 3. Safe Container Build Workflow

During early development (Milestones 0 and 1), image builds are executed using rootless Podman:

### Step 1: Clone and Validate Repository
```bash
git clone https://github.com/thelka-os/thelka-os.git
cd thelka-os
python scripts/validate_docs.py
```

### Step 2: Build the THELKA OS Container Image
```bash
# Build the AMD edition container image safely
podman build \
  -t localhost/thelka-os:latest-amd \
  -f src/images/Containerfile.amd .
```

### Step 3: Inspect the Generated Image Layers
```bash
# Verify image size, installed packages, and layer composition
podman image inspect localhost/thelka-os:latest-amd
```

---

## 4. Converting Container Images to Bootable Media (Future Milestone)

When ready for VM smoke testing in Milestone 1, container images are converted into non-destructive virtual disk images (`qcow2`) using the upstream `bootc-image-builder`:

```bash
# Convert OCI image to QEMU virtual disk (Non-destructive, output written to ./build/)
podman run \
  --rm \
  -it \
  --privileged \
  -v ./build:/output \
  -v /var/lib/containers/storage:/var/lib/containers/storage \
  quay.io/centos-bootc/bootc-image-builder:latest \
  --type qcow2 \
  localhost/thelka-os:latest-amd
```

*The resulting `build/qcow2/disk.qcow2` file is booted inside an isolated QEMU virtual machine for verification.*

---

## 5. Prohibited Build Operations

Contributors and automated agents are strictly forbidden from:
- Running `dd` or `raw` disk writing commands to local disks.
- Mounting physical host EFI partitions (`/boot/efi`).
- Executing scripts that modify the host system's package state or display drivers.
