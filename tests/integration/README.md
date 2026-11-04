# Integration Tests & VM Harnesses (`tests/integration/`)

This directory contains automated integration tests and virtual machine smoke test scripts for THELKA OS.

---

## 1. Automated VM Smoke Test (`vm-boot-test.sh`)

`vm-boot-test.sh` is an automated, headless QEMU test harness that boots a generated disk image (`.qcow2`) with UEFI firmware (OVMF) and verifies systemd startup.

### Safety Guarantee:
- **Snapshot Isolation (`-snapshot`)**: Any writes performed by the VM are stored in a temporary volatile overlay and destroyed upon exit. The test disk image is **never modified**.
- **Headless Execution (`-nographic`)**: Runs entirely in the background or in automated headless CI runners.
- **Watchdog Protection**: Automatically terminates the VM after a configurable timeout (default: 120s) if the system hangs or fails to reach `multi-user.target`.

### Usage:
```bash
# Run test against default build image (build/qcow2/disk.qcow2)
./tests/integration/vm-boot-test.sh

# Run test against specific image with custom timeout
TIMEOUT_SECS=90 ./tests/integration/vm-boot-test.sh path/to/custom-disk.qcow2
```

### System Prerequisites:
- `qemu-system-x86_64`
- `edk2-ovmf` (OVMF UEFI firmware package)
- Hardware virtualization (`/dev/kvm`) recommended for performance; falls back to TCG automatically.

---

## 2. Testing Guidelines

Refer to [`docs/testing/test-strategy.md`](../../docs/testing/test-strategy.md) for full Tier 3 gate criteria.
