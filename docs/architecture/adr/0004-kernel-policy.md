# ADR 0004: Kernel Policy

- **Status**: Proposed (Awaiting sign-off before M1 image publication)
- **Date**: 2026-10-18
- **Authors**: Systems & Performance Engineering Lead
- **Deciders**: Arena OS Engineering Team
- **Supersedes**: Portion of ADR 0001

---

## 1. Context and Problem Statement

The Linux kernel is the most security-sensitive component in the OS. Any deviation from
an upstream-maintained kernel (custom patches, out-of-tree modules beyond GPU drivers,
or a custom fork) creates an ongoing maintenance obligation that could easily overwhelm
a small team.

Simultaneously, competitive gaming places real demands on the kernel:
- Scheduler latency (EEVDF, `PREEMPT_DYNAMIC`, tickless configuration).
- CPU topology awareness (Intel Thread Director, AMD 3D V-Cache CCD binding).
- Real-time audio priority (`SCHED_FIFO` for PipeWire).
- Wayland explicit sync (`linux-drm-syncobj-v1` — merged in Linux 6.8).

We need a kernel policy that delivers these properties without imposing an unsustainable
maintenance burden.

---

## 2. Considered Options

### Option A: Stock Fedora Kernel (Recommended for M1)
- Maintained by the Fedora kernel team; weekly security updates.
- Configured with `PREEMPT_DYNAMIC` (enables full preemption at boot time via
  `preempt=full` kernel parameter without a custom build).
- Ships Wayland explicit sync (`linux-drm-syncobj`) since Fedora 40 / kernel 6.8.
- Intel Thread Director support is in-tree since kernel 5.18.
- AMD `amd_pstate=active` is in-tree since kernel 5.17.
- **No custom kernel maintenance burden.**
- **Limitation**: Does not ship `PREEMPT_RT` (real-time) patch set; PipeWire tuning
  must rely on `SCHED_FIFO` user-space thread priorities rather than RT kernel threads.

### Option B: Fedora Kernel + Staged Parameter Overrides (Via Containerfile)
- Same as Option A, but Arena OS ships opinionated default kernel parameters
  via a `dracut.conf.d` override and a `sysctl.d` preset file.
- Parameters such as `preempt=full`, `mitigations=auto,nosmt=off` (for single-user
  gaming rigs where SMT security tradeoff is acceptable), `amd_pstate=active`,
  `workqueue.power_efficient=0` are configured at image build time.
- **No custom kernel build; only configuration files.**
- **This is the recommended approach for M1 and M2.**

### Option C: Kernel with External Patch Set (e.g. CachyOS / Bore / EEVDF tuning)
- Apply one of the performance-tuned community patch sets.
- Demonstrated measurable latency improvements in some benchmarks (CachyOS claims).
- **Critical Requirement**: Any patch set adoption requires:
  1. A published, reproducible benchmark showing statistically significant improvement.
  2. A maintained backport of every CVE that hits stock kernel.
  3. A dedicated engineer to track upstream kernel changes weekly.
- **Do NOT adopt without meeting all three requirements.**

### Option D: Full Custom Kernel Fork
- Arena OS maintains its own kernel tree.
- Unsustainable for a small team at this stage.
- **Rejected outright** for M1–M4.

---

## 3. Decision

**Recommended: Option B — Stock Fedora Kernel + Containerfile-level parameter presets.**

This approach delivers the most impactful tuning (full preemption, `amd_pstate`, tickless
operation, low-latency scheduler configuration) with zero additional kernel security
maintenance overhead.

> [!IMPORTANT]
> **Open Questions Requiring Human Sign-off**
> 1. Should `mitigations=auto,nosmt=off` be a default (improves throughput on multi-user
>    rigs but trades CPU security for performance)? This is a policy decision, not a
>    purely technical one, and affects shared / LAN-center deployments.
> 2. Is there an appetite for evaluating a CachyOS-style patch set in a parallel
>    research track (separate Git branch), **without** it blocking M1?

---

## 4. Consequences

- **Positive**: Security patches arrive automatically with Fedora updates.
- **Positive**: No custom kernel signing infrastructure required for Secure Boot.
- **Accepted Limitation**: Not a `PREEMPT_RT` kernel; audio latency is bounded by
  user-space scheduling priority, not kernel-level real-time guarantees.
  At 64-sample / 48kHz PipeWire buffers this is acceptable for gaming audio;
  it would not meet pro-audio studio requirements.
- **Future Path**: If Milestone 4 benchmarks show a measurable gap, Option C can be
  revisited with proper evidence, a dedicated engineer, and a formal ADR amendment.
