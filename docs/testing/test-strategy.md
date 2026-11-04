# Test Strategy & Quality Assurance Framework: THELKA OS

THELKA OS employs a multi-tiered test pyramid to guarantee system stability, prevent regression in frame pacing, and ensure that no untested changes reach physical machines.

---

## 1. Multi-Tier Test Pyramid

```text
                        / \
                       /   \
                      / Tier\  Physical Hardware & Latency Benchmarks
                     /   5   \ (MangoHud, LDAT, 1000fps camera, P99/P99.9)
                    /---------\
                   /   Tier    \ Hardware Qualification Matrix
                  /     4       \ (AMD/NVIDIA GPUs, VRR, Sleep/Wake, Audio)
                 /---------------\
                /     Tier 3      \ Automated QEMU/KVM Virtual Machine Smoke Tests
               /                   \ (UEFI boot, systemd target reached, network)
              /---------------------\
             /        Tier 2         \ Container Image Build & Layer Verification
            /                         \ (podman build, rpm-ostree check, size gate)
           /---------------------------\
          /           Tier 1            \ Local Safe Unit & Linting Automation
         /                               \ (validate_docs.py, shellcheck, markdown)
        +---------------------------------+
```

---

## 2. Test Tiers in Detail

### Tier 1: Local Safe Unit & Lint Tests
- **Execution Scope**: Runs locally on developer workstations or in standard GitHub Actions runners.
- **Privilege Level**: Unprivileged; safe for any human developer or AI agent.
- **Components**:
  - `python scripts/validate_docs.py`: Validates file scaffolding, links, and credential exclusion.
  - Shell script linting (`shellcheck`) for all automation scripts.
  - Containerfile linting (`hadolint`) for image build recipes.
- **Pass Gate**: 100% pass rate; zero warnings.

### Tier 2: Image Build & Layer Verification
- **Execution Scope**: Automated GitHub Actions workflow using rootless container builders.
- **Objective**:
  - Build the OCI base image via `podman build`.
  - Validate package dependency tree resolution without package conflicts.
  - Enforce image size budget (Base image must remain $< 3.5\text{GB}$ compressed).
- **Pass Gate**: Image builds successfully without warnings and passes Cosign signature verification.

### Tier 3: Automated QEMU/KVM Virtual Machine Smoke Tests
- **Execution Scope**: Headless Linux VM runners (`tests/integration/vm-boot-test.sh`).
- **Objective**:
  - Boot the generated image using QEMU with UEFI firmware (OVMF).
  - **Milestone 1 Gate**: Verify systemd transition to `multi-user.target` within timeout, clean networking (`NetworkManager`), and zero systemd service failures (`systemctl --failed` returns empty).
  - **Milestone 2+ Gate**: Verify systemd transition to `graphical.target`, with active `pipewire` and `gamescope-session` services.
  - Execute automated shutdown and verify zero filesystem corruption on remount.
- **Pass Gate**: Clean boot with exit code 0 and zero systemd service failures.

### Tier 4: Hardware Qualification Benchmarks
- **Execution Scope**: Dedicated physical test benches containing target hardware (AMD Zen / Intel CPU; AMD RDNA / NVIDIA GeForce GPU).
- **Objective**:
  - Validate hardware video acceleration (VA-API / NVDEC).
  - Test Variable Refresh Rate (VRR / FreeSync / G-Sync) engaging across DisplayPort and HDMI 2.1.
  - Verify low-latency audio stream via PipeWire without underrun ("xruns").
  - Test system suspend and resume (`s2idle` / S3) without GPU driver hang.
- **Pass Gate**: All entries in [`hardware-matrix.md`](hardware-matrix.md) validated.

### Tier 5: Competitive Performance & Frame Pacing Gate
- **Execution Scope**: Controlled physical test hardware.
- **Objective**:
  - Run standardized 10-minute game replay benchmarks in competitive titles (e.g. Counter-Strike 2, Apex Legends, Overwatch 2).
  - Capture frame-time telemetry via MangoHud.
  - Calculate:
    - Frame-rate mean and standard deviation.
    - 99th percentile ($P_{99}$) and 99.9th percentile ($P_{99.9}$) frame times.
- **Rejection Gate**: Any pull request that increases $P_{99}$ frame time by $> 5\%$ or introduces new micro-stutter spikes is automatically rejected.
