# Product Vision: Arena OS

> **A specialized, reproducible, appliance-grade Linux operating system designed for competitive and esports gaming.**

---

## 1. Problem Statement

Competitive PC gaming demands extreme consistency: sub-millisecond input response, smooth 99.9th percentile frame times, and uncompromising system stability. Modern general-purpose operating systems (including standard Windows 11 and bloated desktop Linux distributions) undermine this experience through several structural flaws:

1. **Unpredictable Background Workloads**: Unscheduled telemetry, anti-malware background scans, indexing services, and automatic OS updates execute during active tournament and ranked play sessions, injecting severe frame-time spikes ("micro-stutter").
2. **Fragile System State & Breakage**: Traditional package managers and mutable system directories frequently break when GPU drivers update, leaving gamers troubleshooting broken dependencies rather than competing.
3. **Display Server Inefficiencies**: Standard desktop window managers introduce extra compositing buffers, forced VSync, or inconsistent variable refresh rate (VRR) synchronization, adding latency to mouse and keyboard input.
4. **Thermal and Power Throttling Overhead**: Unoptimized CPU core scheduling fails to assign critical game rendering threads to optimal cores (e.g., AMD 3D V-Cache CCDs or Intel Performance Cores), yielding sub-optimal clock persistence.

---

## 2. Target Audience

Arena OS is engineered specifically for:
- **Esports Competitors & Ranked Players**: Gamers who value frame-pacing consistency, low click-to-photon latency, and zero background interruptions above office productivity features.
- **Sim Racing & High-Refresh Enthusiasts**: Users running high-refresh displays (144Hz–540Hz) and multi-peripheral setups where timing jitter directly damages immersion and muscle memory.
- **Esports Arenas, LAN Centers & Tournaments**: System administrators who require rapid, deterministic system deployment, instant rollback, and locked-down immutable workstations.

---

## 3. Core Value Proposition: Engineering Hypotheses

> [!NOTE]
> **Status**: The following pillars represent **design hypotheses** that Arena OS aims to achieve.
> Each hypothesis must be empirically verified through automated VM and physical test bench measurements
> before being claimed as verified product capabilities.

```mermaid
graph TD
    A[Arena OS Core Value] --> B[Deterministic Latency]
    A --> C[Atomic Reliability]
    A --> D[Appliance Simplicity]
    A --> E[Secure Isolation]

    B --> B1[Gamescope Micro-Compositor]
    B --> B2[Topology-Aware CPU Affinity]
    B --> B3[Wayland Explicit Sync]

    C --> C1[Immutable /usr Root]
    C --> C2[bootc / OSTree Atomic Updates]
    C --> C3[Single-Reboot Rollback]

    D --> D1[Dedicated Gamescope Session]
    D --> D2[Flatpak Game Launchers]
    D --> D3[Console-like Gamepad/KBM UI]

    E --> E1[Rootless User Execution]
    E --> E2[Sandboxed Game Mods]
    E --> E3[Zero Telemetry Collection]
```

---

## 4. Explicit Non-Goals

To maintain engineering discipline and prevent feature creep, Arena OS explicitly defines what it is **not**:

1. **NOT a General-Purpose Desktop or Workstation OS**:
   - Arena OS will not bundle office productivity suites, print servers, enterprise directory services (Active Directory/LDAP), or virtualization hosts out-of-the-box.
2. **NOT a Kernel-Bypassing Anti-Cheat Rootkit**:
   - Arena OS will **not** attempt to reverse-engineer or forge Windows NT kernel driver APIs to bypass Windows-exclusive Ring 0 anti-cheats (e.g. Riot Vanguard, Call of Duty Ricochet, EA Anti-Cheat). Such efforts trigger permanent player account bans and create immense security liabilities.
3. **NOT a Custom Kernel Playground**:
   - We will not maintain custom speculative kernel patches or proprietary out-of-tree schedulers without verifiable empirical benchmarks demonstrating statistically significant latency benefits.
4. **NOT an Ad-Supported or Telemetry-Driven Platform**:
   - Arena OS will never sell user analytics, track gameplay behavior, or inject sponsored third-party software.
