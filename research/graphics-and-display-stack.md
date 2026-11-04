# Research: Graphics Driver & Display Compositor Stack

- **Authors**: AI-Assisted Synthesis (Google Antigravity / AI Development Agents) | Human Graphics Lead Review Pending
- **Date**: 2026-10-16 (Relabeled: 2026-10-18)
- **Status**: Completed Initial Research Synthesis (Subject to Human Verification)

---

## 1. Executive Summary

In competitive PC gaming, visual smoothness and input responsiveness are governed by the graphics driver architecture and display compositor pipeline. This research analyzes the Linux graphics stack, comparing AMD and NVIDIA architectures, and details why Valve's Gamescope micro-compositor with Wayland Explicit Sync is the optimal foundation for THELKA OS.

---

## 2. GPU Driver Architecture: AMD vs NVIDIA on Linux

```text
AMD Open-Source Stack:
┌────────────────────────────────────────────────────────┐
│ Gamescope / Game via Vulkan API                       │
├────────────────────────────────────────────────────────┤
│ Mesa RADV Vulkan Driver + ACO Shader Compiler (User)   │
├────────────────────────────────────────────────────────┤
│ Generic Buffer Management (GBM) / libdrm               │
├────────────────────────────────────────────────────────┤
│ In-Tree amdgpu Kernel Driver (Linux Kernel)           │
├────────────────────────────────────────────────────────┤
│ AMD RDNA 2 / 3 / 4 Hardware Architecture               │
└────────────────────────────────────────────────────────┘

NVIDIA Modern Stack (Driver 555+ / 560+):
┌────────────────────────────────────────────────────────┐
│ Gamescope / Game via Vulkan API                       │
├────────────────────────────────────────────────────────┤
│ NVIDIA Proprietary User-Space Driver & CUDA Libraries   │
├────────────────────────────────────────────────────────┤
│ Generic Buffer Management (GBM)                        │
├────────────────────────────────────────────────────────┤
│ nvidia-open Kernel Modules (Dual MIT/GPL)              │
├────────────────────────────────────────────────────────┤
│ GSP (GPU System Processor) Firmware Engine             │
├────────────────────────────────────────────────────────┤
│ NVIDIA RTX 30 / 40 / 50 Hardware Architecture          │
└────────────────────────────────────────────────────────┘
```

### Detailed Vendor Comparison:

| Architectural Component | AMD Radeon (AMDGPU + RADV) | NVIDIA GeForce (Driver 555+) |
|---|---|---|
| **Kernel Driver** | In-tree `amdgpu` module maintained in mainline Linux. | Out-of-tree `nvidia-open` modules (open source for Turing+ GPUs). |
| **User-Space Vulkan Driver** | Mesa **RADV** with Valve's **ACO** (super-fast shader compile times). | NVIDIA proprietary user-space driver (`libnvidia-vulkan.so`). |
| **Buffer Management** | Standard Generic Buffer Management (GBM). | Standard GBM (proprietary EGLStreams completely deprecated). |
| **Wayland Explicit Sync** | Full native support via `linux-drm-syncobj` in Mesa 24.1+. | Supported starting with driver 555.58+ and 560+. |
| **VRR (FreeSync / G-Sync)** | Supported natively over DisplayPort and HDMI 2.1 via KMS. | Supported over DisplayPort; HDMI 2.1 VRR driver support dependent on spec licensing. |
| **Installation Complexity** | Pre-bundled in kernel and Mesa; zero configuration needed. | Requires kernel module signing for Secure Boot and packaging of GSP firmware. |

---

## 3. The Display Pipeline: Why Gamescope?

### The Problem with Traditional Desktop Window Managers:
1. **X11 Limitations**: X11 lacks native per-window vsync control, cannot handle mixed-refresh multi-monitor setups cleanly, and allows any client to capture global keystrokes (security vulnerability).
2. **Desktop Wayland Compositors (GNOME Mutter / KDE KWin)**: Designed for desktop multitasking with window decorations, notifications, and complex scene graphs. This adds 1–2 frames of compositing latency unless direct scanout engages.

### The Gamescope Micro-Compositor Advantage:
Valve engineered **Gamescope** specifically as a lightweight Wayland micro-compositor:
- **Direct Scanout**: When a game runs fullscreen at native resolution, Gamescope hands the game’s GPU frame buffer directly to the DRM/KMS hardware display plane—completely bypassing compositor buffering ($0\text{ms}$ compositing latency).
- **Embedded Resolution Scaling**: If a competitive player runs at $1280 \times 960$ stretched or downscaled for higher FPS, Gamescope handles the spatial scaling (FSR 1.0 or Integer) on a dedicated hardware plane with zero CPU penalty.
- **Tearing Control Protocol (`wp_tearing_control_v1`)**: Competitive players can deliberately disable VSync and allow screen tearing to achieve the lowest possible input lag on high-refresh displays.

---

## 4. Wayland Explicit Sync (`linux-drm-syncobj`)

Historically, Linux graphics relied on **implicit synchronization**, where the kernel driver automatically inferred when a rendering buffer was ready to be displayed. This caused major issues on modern architectures, particularly with NVIDIA drivers, resulting in flickering, out-of-order frames, and micro-stutter.

In 2024, the Linux graphics ecosystem unified around **Wayland Explicit Sync**:
- **Protocol**: `linux-drm-syncobj-v1`.
- **How It Works**: The application, compositor, and GPU driver share explicit synchronization timeline points. A frame buffer is only presented to the screen when its timeline point signals completion on the GPU timeline, eliminating CPU polling stalls.
- **THELKA OS Implementation**: THELKA OS images will enforce Mesa 24.2+ and NVIDIA 560+ across all builds to guarantee that explicit synchronization is universally active.
