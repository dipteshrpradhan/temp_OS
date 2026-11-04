# Research: Anti-Cheat Landscape & Compatibility Realities

- **Authors**: AI-Assisted Synthesis (Google Antigravity / AI Development Agents) | Human Engineering Review Pending
- **Date**: 2026-10-16 (Relabeled: 2026-10-18)
- **Status**: Completed Initial Research Synthesis (Subject to Human Verification)

---

## 1. Executive Summary & Core Engineering Reality

For a gaming-focused operating system aimed at competitive players, anti-cheat compatibility is the single most critical factor dictating game availability.

> [!WARNING]
> **Fundamental Technical Constraint**: Windows kernel-level (Ring 0) anti-cheat drivers **cannot and will not** execute under Wine or Proton on Linux. Wine is a user-space implementation of the Windows Win32/NT user-mode API; it does not implement the Windows NT kernel driver architecture (`ntoskrnl.exe` driver dispatch, IRPs, undocumented kernel offsets) or Microsoft Kernel Patch Protection (PatchGuard).
>
> **THELKA OS Policy**: THELKA OS will **never** attempt to forge kernel driver environments or bypass anti-cheat mechanisms. Such attempts result in immediate player account bans, violate anti-cheat terms of service, and introduce severe system security risks.

---

## 2. Taxonomy of Anti-Cheat Engines

```text
┌────────────────────────────────────────────────────────────────────────┐
│ Type 1: Kernel-Level Drivers (Ring 0 - Windows NT Exclusive)           │
│ - Riot Vanguard (Valorant, League of Legends)                          │
│ - Call of Duty Ricochet                                                │
│ - EA Anti-Cheat (EA Sports FC, Battlefield 2042)                       │
│ - FACEIT Client                                                        │
│ ──> Status on Linux: IMPOSSIBLE. Zero compatibility.                   │
└────────────────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────────────────┐
│ Type 2: Hybrid Client-Server Anti-Cheat with Proton Bridge             │
│ - Epic Easy Anti-Cheat (EAC)                                           │
│ - BattlEye                                                             │
│ ──> Status on Linux: FUNCTIONAL IF PUBLISHER OPTS IN.                  │
└────────────────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────────────────┐
│ Type 3: Native Linux / Server-Side / User-Space Anti-Cheat             │
│ - Valve Anti-Cheat (VAC / VACNet)                                      │
│ - Blizzard Warden (Overwatch 2, Diablo IV)                             │
│ ──> Status on Linux: EXCELLENT. Fully functional out of the box.       │
└────────────────────────────────────────────────────────────────────────┘
```

---

## 3. How Proton Anti-Cheat Bridges Function

### 1. Easy Anti-Cheat (EAC) Proton Integration
- **Mechanism**: Epic Games provides a dedicated Linux-native bridge module (`easyanticheat_x64.so`). When a game launches in Proton, the Windows `EasyAntiCheat_x64.dll` delegates verification calls across the Wine boundary to the native Linux `.so` module.
- **Publisher Action**: The game developer must explicitly enable Linux/Proton support in their Epic Developer Portal and package the Linux EAC library.
- **Titles Supporting Proton EAC**: Apex Legends (Historically; note recent publisher policies), The Finals, War Thunder, Brawlhalla, Warhammer: Vermintide 2.

### 2. BattlEye Proton Integration
- **Mechanism**: BattlEye provides a native Linux shared object that communicates with the BattlEye master servers.
- **Publisher Action**: The game publisher must request BattlEye to enable Proton support for their Steam App ID.
- **Titles Supporting Proton BattlEye**: Rainbow Six Siege (Experimental), DayZ, ARK: Survival Evolved, Destiny 2 (Blocked by Bungie policy, not technology).

---

## 4. Current Competitive Game Compatibility Matrix

| Game Title | Anti-Cheat Engine | Functional on THELKA OS? | Cause / Limitation |
|---|---|---|---|
| **Counter-Strike 2** | Valve Anti-Cheat (VACNet) | **Yes (100% Native Vulkan)** | Native Linux client built by Valve |
| **Dota 2** | Valve Anti-Cheat (VAC) | **Yes (100% Native Vulkan)** | Native Linux client built by Valve |
| **Overwatch 2** | Blizzard Warden | **Yes (100% via Proton)** | User-space memory scanner compatible with Wine |
| **Apex Legends** | Easy Anti-Cheat (EAC) | **Blocked by Publisher (2024+)** | EA opted out of Linux support citing cheating concerns |
| **Valorant** | Riot Vanguard | **No (Permanent Block)** | Requires Windows NT Ring 0 driver + TPM attestation |
| **League of Legends** | Riot Vanguard | **No (Permanent Block)** | Migrated to Vanguard in 2024; broke Linux/Wine support |
| **Call of Duty: Warzone** | Ricochet | **No (Permanent Block)** | Requires Windows NT Ring 0 driver |
| **Fortnite** | BattlEye / EAC | **No (Blocked by Epic)** | Tim Sweeney / Epic explicitly opted out for Linux client |
| **Rainbow Six Siege** | BattlEye | **Limited / Vulkan Test** | Official BattlEye Proton module status varies by season |
| **Rocket League** | Custom / EAC | **Yes (100% via Proton)** | Gold / Platinum Proton rating |

---

## 5. Strategic Recommendations for THELKA OS

1. **Target the Supported Esports Ecosystem**:
   - Focus engineering optimization on premier competitive titles that fully embrace Linux: Counter-Strike 2, Dota 2, Overwatch 2, Team Fortress 2, and community competitive platforms.
2. **Transparent User Communication**:
   - Clearly inform gamers before installation which titles are supported and which are blocked by publisher kernel requirements.
3. **Automate Proton Anti-Cheat Bridge Dependencies**:
   - Ensure the THELKA OS base image pre-bundles `wine-ge-custom`, `proton-ge`, and the required glibc/libpulse 32-bit and 64-bit compatibility libraries.
