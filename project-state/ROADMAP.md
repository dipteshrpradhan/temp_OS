# Project Roadmap: THELKA OS

> **Strategic Objective**: Progress methodically from architectural scaffolding to an appliance-grade, tournament-ready gaming operating system without skipping verification steps.

---

## 1. High-Level Timeline

```mermaid
gantt
    title THELKA OS Engineering Roadmap
    dateFormat  YYYY-MM
    section Milestone 0
    Scaffolding & Architecture Research :done, m0, 2026-10, 2026-11
    section Milestone 1
    Minimal Container Image & VM Smoke  :active, m1, 2026-11, 2026-12
    section Milestone 2
    Gamescope Session & Audio Stack    :m2, 2027-01, 2027-02
    section Milestone 3
    Hardware Enablement (AMD/NVIDIA)   :m3, 2027-02, 2027-04
    section Milestone 4
    Low-Latency Tuning & Benchmarks    :m4, 2027-04, 2027-06
    section Milestone 5
    Release Candidate & Alpha ISO      :m5, 2027-06, 2027-08
```

---

## 2. Milestone Breakdown & Completion Criteria

### Milestone 0: Foundation & Scaffolding (CURRENT)
- **Objective**: Establish documentation, ADRs, risk models, agent collaboration contracts, and safe validation tooling.
- **Deliverables**: Complete documentation suite, ADR 0001, team roles, handoff rules, safe Python validator.
- **Completion Criteria**:
  - All 22+ core documents authored and cross-referenced.
  - Python doc validator passes cleanly with exit code 0.
  - Zero host changes executed.

---

### Milestone 1: Minimal Container Image & VM Smoke Test
- **Objective**: Create a bootable OCI container image running safely in a local QEMU/KVM virtual machine.
- **Deliverables**:
  - Containerfile definitions for AMD and Intel platforms.
  - Non-destructive `qcow2` conversion pipeline.
  - Automated headless QEMU boot test script.
- **Completion Criteria**:
  - Clean container image build via rootless Podman.
  - QEMU VM boots to login prompt and `systemctl --failed` returns zero failed units.
  - Rollback mechanism verified in VM environment.

---

### Milestone 2: Dedicated Gamescope Session & Audio Integration
- **Objective**: Establish the graphical gaming session and low-latency audio stack.
- **Deliverables**:
  - Gamescope Wayland session unit definitions with `wp_tearing_control_v1`.
  - Steam Big Picture autostart and session chooser (`steamos-session-select`).
  - PipeWire pro-audio quantum configuration (sub-5ms buffer).
- **Completion Criteria**:
  - VM boots directly into Gamescope interface.
  - Audio playback verified with 0 xruns at 64 samples.
  - Secondary desktop session (KDE Plasma) accessible via clean toggle.

---

### Milestone 3: Hardware Qualification (AMD & NVIDIA)
- **Objective**: Enable physical GPU drivers and peripheral stacks on dedicated test benches.
- **Deliverables**:
  - Mesa RADV graphics stack validation for AMD RDNA 2/3/4.
  - NVIDIA Open Kernel Module packaging and GSP firmware staging for RTX 30/40/50.
  - High-polling (1000Hz–8000Hz) gaming mouse kernel verification.
- **Completion Criteria**:
  - Physical test benches (BENCH-01 and BENCH-02) boot cleanly.
  - Vulkan 1.3 pass and hardware video decode functional on both vendors.
  - Variable Refresh Rate (VRR) operational without tearing or flicker.

---

### Milestone 4: Latency Optimization & Competitive Benchmarking
- **Objective**: Eliminate frame-time micro-stutter and tune scheduler topology.
- **Deliverables**:
  - Intel Thread Director / AMD 3D V-Cache CPU affinity tuning scripts.
  - GameMode integration daemon with cgroups v2 resource priority.
  - Automated 10-minute game replay benchmark harness (MangoHud telemetry).
- **Completion Criteria**:
  - $P_{99.9}$ frame-time variance demonstrates $\ge 15\%$ improvement over stock general-purpose Linux.
  - Idle background CPU utilization $< 0.5\%$; idle RAM $< 800\text{MB}$.

---

### Milestone 5: Tournament-Grade Release Candidate
- **Objective**: Deliver a secure, cryptographically signed, public alpha release.
- **Deliverables**:
  - Cryptographically signed OCI container images via Cosign.
  - Installer media (`bootc-image-builder` ISO output).
  - Public documentation portal and bug reporting portal.
- **Completion Criteria**:
  - 100% pass across active hardware matrix.
  - Zero open Critical/High security CVEs.
  - End-to-end atomic update and instant rollback verified on physical rigs.
