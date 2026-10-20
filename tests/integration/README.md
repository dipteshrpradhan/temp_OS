# Integration Tests & VM Harnesses (`tests/integration/`)

This directory contains automated integration tests and virtual machine smoke test scripts for THELKA OS.

## Scope:
- **VM Boot Smoke Test**: Automated QEMU runner script that boots a test `qcow2` image with OVMF UEFI firmware, monitors the serial console log for `systemd` reaching `graphical.target`, and executes a graceful shutdown.
- **Rollback Test**: Tests that `bootc rollback` accurately swaps deployment targets inside a VM.

Refer to [`docs/testing/test-strategy.md`](../../docs/testing/test-strategy.md) for execution details.
