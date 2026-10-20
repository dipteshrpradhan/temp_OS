# Hardware Qualification Matrix: THELKA OS

This document tracks verified physical hardware configurations, compatibility statuses, and known quirks across THELKA OS test benches.

---

## 1. Hardware Qualification Standards

A physical platform achieves **Tier 1 Verified** status only when all mandatory criteria pass:
- **Boot**: Clean UEFI Secure Boot handoff to Gamescope session in $< 15$ seconds.
- **Display**: Output detected on DisplayPort 1.4/2.1 and HDMI 2.1 at maximum rated refresh rate.
- **VRR**: Variable Refresh Rate (FreeSync / G-Sync Compatible) functional without tearing or flickering.
- **Graphics Acceleration**: Vulkan API 1.3 pass, hardware video decode functional.
- **Audio**: PipeWire stereo and multichannel playback without xruns at 64/128 quantum samples.
- **Input**: 1000Hz+ mouse reporting without dropped reports; standard controllers functional.
- **Power**: Suspend and resume without GPU kernel panic.
- **Gaming Stability**: 60-minute continuous loop in demanding 3D title without crash.

---

## 2. Active Test Bench Matrix

| Platform ID | CPU | GPU & Driver | Memory | Motherboard / Display | Status | Tested By | Date | Notes |
|---|---|---|---|---|---|---|---|---|
| **BENCH-01** | AMD Ryzen 7 7800X3D | AMD Radeon RX 7900 XTX (Mesa RADV) | 32GB DDR5-6000 CL30 | ASUS B650 / ASUS 360Hz OLED DP | Planned (M1) | QA Lead | 2026-10-16 | Primary AMD reference bench |
| **BENCH-02** | Intel Core i7-14700K | NVIDIA GeForce RTX 4080 Super (NVIDIA Open) | 32GB DDR5-6400 CL32 | MSI Z790 / LG 240Hz OLED DP | Planned (M1) | QA Lead | 2026-10-16 | Primary NVIDIA reference bench |
| **BENCH-03** | AMD Ryzen 5 5600X | NVIDIA GeForce RTX 3060 (NVIDIA 560+) | 16GB DDR4-3600 | Gigabyte B550 / ViewSonic 144Hz | Planned (M2) | QA Lead | 2026-10-16 | Mainstream budget configuration |
| **BENCH-04** | Intel Core i5-12400F | AMD Radeon RX 6700 XT (Mesa RADV) | 16GB DDR4-3200 | ASRock B660 / Dell 165Hz IPS | Planned (M2) | QA Lead | 2026-10-16 | Mainstream mixed configuration |

---

## 3. Hardware Test Execution Template

When logging a new hardware qualification test, append the following record:

```markdown
### Test Run: [BENCH-ID] - [YYYY-MM-DD]
- **Image Build**: `thelka-os:v0.1.0-alpha.COMMIT_HASH`
- **Kernel Version**: `6.x.x-generic`
- **Graphics Driver**: `Mesa 24.x` or `NVIDIA 56x.xx`
- **Display Connection**: DisplayPort 1.4 @ 2560x1440 @ 240Hz
- **Results Checklist**:
  - [ ] UEFI Secure Boot: PASS / FAIL
  - [ ] Boot-to-Gamescope Time: XX.X seconds
  - [ ] Display Resolution & Refresh Rate: PASS / FAIL
  - [ ] VRR / Adaptive Sync: PASS / FAIL
  - [ ] PipeWire Audio (Low Latency): PASS / FAIL (Xrun count: 0)
  - [ ] 1000Hz Mouse Polling (`evhz` / `evtest`): PASS / FAIL
  - [ ] Controller (Xbox / DualSense): PASS / FAIL
  - [ ] Suspend / Resume (s2idle): PASS / FAIL
  - [ ] 60-min Game Stability (CS2 / Cyberpunk): PASS / FAIL
- **Issues Observed**: [Document any quirks, frame hitching, or audio dropouts]
- **Tester Signature**: [Human Engineer Name / GitHub handle]
```
