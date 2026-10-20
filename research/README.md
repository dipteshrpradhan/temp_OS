# Engineering Research & Technical Investigations

This directory contains deep-dive comparative engineering investigations, feasibility studies, hardware evaluations, and licensing analyses supporting architectural decisions in THELKA OS.

## Documents:
- [`foundational-os-comparison.md`](foundational-os-comparison.md): Exhaustive 4-way comparison of OS foundational architectures (Custom Distro, Image-Based, LFS, Scratch OS) across 9 evaluation dimensions.
- [`anti-cheat-landscape.md`](anti-cheat-landscape.md): Technical analysis of modern competitive anti-cheat engines (Vanguard, EAC, BattlEye, Ricochet), kernel-level limitations, and Proton compatibility boundaries.
- [`graphics-and-display-stack.md`](graphics-and-display-stack.md): Deep dive into AMD and NVIDIA GPU driver architectures, Wayland explicit sync (`linux-drm-syncobj`), Gamescope compositing, and latency reduction.
- [`cpu-gpu-optimization.md`](cpu-gpu-optimization.md): CPU core topology scheduling (Intel Thread Director / AMD 3D V-Cache), power governors, and safe performance tuning controls.
- [`licensing-and-redistribution.md`](licensing-and-redistribution.md): Legal analysis of GPLv2 kernel requirements, NVIDIA proprietary drivers, Valve Steam client redistribution constraints, and third-party software packaging.
