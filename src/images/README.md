# Container Images (`src/images/`)

This directory houses the OCI `Containerfile` recipes that define the bootable operating system images for Arena OS using the **`bootc`** model.

---

## 1. Image Architecture & Layering

Arena OS images are layered to preserve modularity and avoid monolithic drift:

```text
[quay.io/fedora/fedora-bootc:41] (Upstream base)
                 │
                 ▼
[src/images/Containerfile.base]
(Core kernel, systemd init, dracut, NetworkManager, bootc runtime)
                 │
        ┌────────┴────────┐
        ▼                 ▼
[Containerfile.amd]   [Containerfile.nvidia]
(Mesa RADV, ACO,      (nvidia-open kmod,
 amdgpu firmware)      GSP firmware, NVML)
```

---

## 2. Image Variants

- **`Containerfile.base`**: The minimal bootable OS image. Used for headless QEMU/KVM VM smoke testing, core update verification, and rollback validation. Contains zero proprietary graphics drivers.
- **`Containerfile.amd`** *(Planned Milestone 2)*: Optimized for AMD Radeon GPUs (RDNA 2/3/4) with in-tree `amdgpu` driver, Mesa RADV Vulkan, and ACO shader compiler.
- **`Containerfile.nvidia`** *(Planned Milestone 3)*: Tailored for NVIDIA GeForce GPUs (RTX 30/40/50) with `nvidia-open` kernel modules, GSP firmware, and user-space libraries.

---

## 3. Safe Unprivileged Build Instructions

Images are built locally using rootless Podman without modifying the host system:

```bash
# Build the minimal base bootable container image
podman build -t localhost/arena-os-base:latest -f src/images/Containerfile.base .

# Inspect the resulting image metadata
podman image inspect localhost/arena-os-base:latest
```

---

## 4. Converting to Bootable VM Disk (`qcow2`)

For VM testing, `bootc-image-builder` converts the OCI container image into a non-destructive virtual disk:

```bash
podman run \
  --rm \
  -it \
  --privileged \
  -v ./build:/output \
  -v /var/lib/containers/storage:/var/lib/containers/storage \
  quay.io/centos-bootc/bootc-image-builder:latest \
  --type qcow2 \
  localhost/arena-os-base:latest
```
