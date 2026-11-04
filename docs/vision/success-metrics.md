# Success Metrics: THELKA OS

All engineering milestones, performance claims, and system configurations in THELKA OS must be validated against measurable, quantitative benchmarks.

---

## 1. Latency & Frame Pacing: Target Hypotheses & Baselines

In competitive gaming, average frame rate ($FPS_{avg}$) is an incomplete metric; frame-time consistency and tail latency govern input accuracy and motion clarity.

> [!NOTE]
> All targets below are **engineering hypotheses**. Every target must be measured against a standardized
> baseline (Stock Fedora 41 Workstation and Windows 11 on identical reference hardware) during Milestone 4.

| Metric | Target Hypothesis | Baseline Reference (Stock Linux / Windows 11) | Measurement Method | Failure Gate |
|---|---|---|---|---|
| **99th Percentile Frame Time ($P_{99}$)** | $\le 1.15 \times$ Target Frame Time ($\le 4.8\text{ms}$ at 240Hz) | Stock Linux: $\sim 1.35\times$; Win 11: $\sim 1.25\times$ | MangoHud / PresentMon frame capture over 10-minute standardized benchmark | $> 1.30 \times$ Target Frame Time |
| **99.9th Percentile Frame Time ($P_{99.9}$)** | $\le 2.0 \times$ Target Frame Time (Zero perceptible hitches) | Stock Linux: $\sim 3.5\times$; Win 11: $\sim 2.8\times$ (background service spikes) | Automated frame delta logging during heavy scene transitions | $> 3.0 \times$ Target Frame Time |
| **Click-to-Photon Input Latency** | $\le 12\text{ms}$ (at 240Hz OLED) | Stock Linux Wayland: $\sim 18\text{ms}$; Win 11 DWM: $\sim 15\text{ms}$ | High-speed camera (1000fps) or LDAT (Latency Display Analysis Tool) hardware probe | $> 20\text{ms}$ |
| **Compositor Overhead** | $0\text{ms}$ additional frame delay | Desktop Wayland/DWM: $1\text{ to }2$ frame buffers ($4.2\text{ms} - 8.3\text{ms}$) | Gamescope direct scanout with Wayland explicit sync (`linux-drm-syncobj`) | $\ge 1$ frame buffer delay |

---

## 2. System Reliability & Operational Metrics

| Metric | Target | Verification Method |
|---|---|---|
| **Atomic Update Success Rate** | $> 99.99\%$ | Automated CI image deployment tests; rollback triggered if post-update health check fails |
| **Recovery Time Objective (RTO)** | $< 60$ seconds | Single reboot fallback to the previous immutable deployment via GRUB/bootloader |
| **Clean Boot-to-Session Time** | $< 12$ seconds (NVMe PCIe Gen4) | `systemd-analyze` timestamp from UEFI handoff to active Gamescope session |
| **Background Memory Footprint** | $< 800\text{MB}$ RAM idle | Cold boot measurement with zero active user games |
| **Idle CPU Utilization** | $< 0.5\%$ across all cores | 5-minute sampling without active user input |

---

## 3. Gaming Compatibility Metrics

| Metric | Target (Phase 1 / Phase 2) | Verification Method |
|---|---|---|
| **Top 50 Steam Esports Titles (Proton / Native)** | $100\%$ compatibility for titles without Ring 0 Windows anti-cheat | Automated launch and smoke test suite on physical hardware |
| **Anti-Cheat Opt-in Titles** | $100\%$ verification of EAC and BattlEye Proton runtimes (e.g., CS2, Dota 2, Overwatch 2) | Automated account login and match connect harness |
| **Variable Refresh Rate (VRR / G-Sync / FreeSync)** | Instant engagement without screen tearing or stutter | Protocol verification of `wp_tearing_control_v1` and KMS VRR properties |
| **Controller / Peripheral Input** | Plug-and-play for standard Xbox, PlayStation, and high-polling (1000Hz–8000Hz) gaming mice | `evtest` polling frequency measurement and input latency verification |

---

## 4. Benchmark Execution Standards

To prevent unverified optimizations or misleading performance claims:
1. Every benchmark must specify the exact hardware configuration, kernel version, driver release, and game build.
2. Every test must be repeated across a minimum of **5 consecutive runs**, discarding the highest and lowest outliers.
3. Results must report: Mean, Standard Deviation, $P_{99}$, and $P_{99.9}$.
4. No change will be merged if it improves average FPS while degrading $P_{99.9}$ frame times.
