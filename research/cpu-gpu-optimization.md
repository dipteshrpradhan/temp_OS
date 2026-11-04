# Research: CPU & GPU Scheduling, Topology & Optimization

- **Authors**: AI-Assisted Synthesis (Google Antigravity / AI Development Agents) | Human Performance Lead Review Pending
- **Date**: 2026-10-16 (Relabeled: 2026-10-18)
- **Status**: Completed Initial Research Synthesis (Subject to Human Verification)

---

## 1. Executive Summary

Competitive gaming demands consistent clock speeds and deterministic thread scheduling. On modern x86_64 architectures, asymmetric core topologies (Intel hybrid P/E-cores and AMD asymmetric 3D V-Cache dual-CCD chips) can cause severe frame-time stutter if game rendering threads are scheduled on suboptimal execution units.

This document details hardware-aware optimization strategies for THELKA OS.

---

## 2. Asymmetric CPU Architectures & Scheduling Strategies

### 1. Intel Hybrid Architecture (12th Gen through 15th Gen / Arrow Lake)
- **Topology**: Combines high-IPC Performance Cores (P-cores) with high-efficiency Efficiency Cores (E-cores).
- **The Competitive Gaming Problem**: If the Linux scheduler migrates the critical game render loop or physics thread onto an E-core, frame times spike dramatically (introducing 50ms+ hitches).
- **THELKA OS Solution**:
  - Integrate **Intel Thread Director** kernel support via mainline drivers.
  - Apply `cgroups v2` CPU set masking via `systemd.slice`:
    ```bash
    # Mask out E-cores for the primary gamescope.slice
    # e.g., on an 8P + 8E processor, isolate cores 0-15 (P-cores + SMT)
    systemctl set-property gamescope.slice AllowedCPUs=0-15
    ```
  - Direct background housekeeping daemons (logging, indexing, updates) exclusively to E-cores (`AllowedCPUs=16-23`).

### 2. AMD Ryzen 3D V-Cache Architecture (7000X3D & 9000X3D Series)
- **Topology**:
  - Single-CCD processors (e.g. Ryzen 7 7800X3D / 9800X3D): All 8 cores have direct, uniform access to the massive 96MB 3D V-Cache. Highly predictable; optimal for esports.
  - Dual-CCD processors (e.g. Ryzen 9 7950X3D / 7900X3D): CCD0 has 3D V-Cache with lower clocks; CCD1 has standard cache with higher clocks.
- **The Competitive Gaming Problem**: Inter-core thread migration across the Infinity Fabric between CCD0 and CCD1 incurs massive latency penalties.
- **THELKA OS Solution**:
  - Utilize modern `amd_pstate=active` frequency scaling driver.
  - Implement automated CCD pinning: When a competitive title is detected, THELKA OS pins the game executable to CCD0 (cores 0–7) to maximize L3 cache residency, parking CCD1 or allocating it to streaming (OBS) and voice chat (Discord).

---

## 3. CPU Frequency Governors & Power States

| Governor | Operational Behavior | Latency Impact | Recommendation for THELKA OS |
|---|---|---|---|
| `schedutil` | Dynamically queries scheduler load (PELT) to ramp CPU frequency. | Fast, but transitions have 1–2ms ramp delay, causing subtle frame hitches. | Default for secondary desktop mode. |
| `performance` | Locks CPU frequency to maximum rated non-throttled clock state. | Lowest possible transition latency; zero governor ramp hitching. | **Mandatory during active Gaming Session** via GameMode. |
| `powersave` | Forces CPU to lowest frequency step. | Severe frame dropping. | Prohibited during gameplay. |

---

## 4. Hardware Telemetry & Safe Performance Controls

### Safe Control Interfaces:
THELKA OS interfaces with hardware strictly through validated Linux kernel `hwmon` and standard `sysfs` nodes:
- **AMD GPU**: `/sys/class/drm/card0/device/power_dpm_force_performance_level` (`manual`, `high`, `auto`).
- **NVIDIA GPU**: `nvidia-smi` and NVML D-Bus interfaces.
- **CPU Energy-Performance Preference (EPP)**: `/sys/devices/system/cpu/cpu*/power/energy_perf_bias` (set to `performance`).

### Hard Safety Constraints:
- **No Overvolting**: THELKA OS will not provide automated overvolting tools that violate manufacturer voltage rails.
- **Thermal Throttling Protection**: Hardware thermal shutdown limits in UEFI remain strictly enforced; thermal management daemons will downclock safely if temperatures exceed 95°C.
