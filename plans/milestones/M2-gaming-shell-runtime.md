# Milestone 2: Gaming Shell & Core Runtime (itch.io & Native Linux Focus)

- **Status**: Planning (Scope Reconciled with Person B Guidance)
- **Target Date**: TBD (Post-M1 Verification)
- **Milestone Owner**: Platform & Graphics Engineering Leads
- **Prerequisites**: Milestone 1 Image Boot Verification (`plans/milestones/M1-minimal-image-prototype.md`)

---

## 1. Objective

Deliver a bootable, immutable Arena OS gaming environment focused on **native Linux and itch.io games**, executing under a dedicated **Gamescope Wayland session** managed by systemd as an unprivileged user (`gamer`). The milestone establishes measurable baseline audio and performance profiles, evaluates isolated Wine execution for Windows-only itch.io titles, and defines an empirical 32-bit userspace policy—while keeping third-party game clients strictly separated from the base OS image.

---

## 2. Reconciled Architectural Decisions & Scope Boundaries

Following feedback and scope clarifications from Person B, Milestone 2 scope is structured around the following constraints:

1. **Primary Game Distribution Platform**:
   - **itch.io** is the primary target platform for game acquisition and library execution.
   - **Steam integration is explicitly excluded** from the initial Milestone 2 scope and deferred until approved.
2. **Execution Priority**:
   - Priority is given to **native Linux game launching** and open-source Mesa Vulkan graphics compatibility.
   - **Wine evaluation** is conducted specifically for Windows-only itch.io titles, isolated from the base OS.
3. **Immutability & Packaging Isolation**:
   - Game clients (including the itch.io app) MUST NOT be baked directly into the immutable base image.
   - Client packaging (Flatpak, AppImage, or user-space runtime) will be evaluated as an isolated layer.
4. **32-Bit Userspace Policy**:
   - Rather than pre-installing a blanket 32-bit multilib package set in the base image, 32-bit support will be decided based on empirical compatibility testing of target itch.io games.
5. **Least-Privilege User Model**:
   - A dedicated `gamer` account will be configured as an unprivileged user.
   - **Passwordless `sudo` is prohibited by default**; standard administrative privilege escalation with password authentication will be enforced.
6. **Empirical Tuning Methodology**:
   - Measurable audio round-trip latency, frame-time jitter, and CPU scheduling baselines MUST be recorded before applying aggressive quantum limits or GameMode overrides.

---

## 3. Dependency-Ordered Task Sequence

```mermaid
graph TD
    T15[TASK-015: User Identity & Security Model] --> T16[TASK-016: Mesa Vulkan & Gamescope Session]
    T16 --> T17[TASK-017: Audio & Performance Baselines]
    T16 --> T18[TASK-018: Target-Game 32-bit Compatibility Matrix]
    T18 --> T19[TASK-019: Wine Evaluation for Windows itch.io Games]
    T16 --> T20[TASK-020: itch.io Client Packaging & Isolation]
    T17 --> T21[TASK-021: Evidence-Based Performance & Audio Tuning]
    T19 --> T21
    T20 --> T21
```

### Phase 2.1: Foundation & Identity
- **TASK-015**: Scaffold unprivileged `gamer` user account, systemd seat management, and uinput/joystick udev rules without passwordless sudo.

### Phase 2.2: Core Graphics & Display Session
- **TASK-016**: Integrate Mesa open-source Vulkan drivers (RADV/ANV/NVK) and scaffold the Gamescope Wayland session as a `systemd --user` unit. Verify native Linux test application execution.

### Phase 2.3: Baseline Performance & Audio Profiling
- **TASK-017**: Deploy standard PipeWire audio stack. Build automated profiling harness to establish empirical baselines for audio latency (ms), frame timing (ms), and context switching before applying tuning.

### Phase 2.4: Compatibility Profiling & Runtime Strategy
- **TASK-018**: Profile representative itch.io native Linux titles (x86_64 and i686) to establish empirical data on whether 32-bit multilib belongs in the base image or isolated in an application runtime.
- **TASK-019**: Evaluate isolated Wine execution (Wine-staging, Proton-GE, or containerized runners) for Windows-only itch.io games without polluting the base OS image.

### Phase 2.5: Game Distribution & Packaging
- **TASK-020**: Evaluate and select packaging strategy for the itch.io client (Flatpak vs AppImage vs containerized sub-runtime in `/var/home/gamer`).

### Phase 2.6: Evidence-Based Tuning & End-to-End Validation
- **TASK-021**: Apply PipeWire quantum presets and GameMode optimizations backed by comparative delta data against TASK-017 baselines. Validate end-to-end game launch under Gamescope.

---

## 4. Decisions Requiring Team Approval

The following decisions require explicit sign-off in [`project-state/DECISIONS_PENDING.md`](../../project-state/DECISIONS_PENDING.md):
- **DEC-008**: Game Client Packaging Mechanism (Flatpak vs user-space container for itch.io).
- **DEC-009**: Wine Runner & 32-Bit Architecture (Base multilib vs containerized runtime).
- **DEC-010**: User Authentication & Privilege Escalation Model for unprivileged `gamer` account.
- **DEC-011**: Scope Exclusion of Steam Integration for initial M2.

---

## 5. Verification & Acceptance Criteria

1. **User Security**: The `gamer` account cannot execute `sudo` without entering a valid password; root account is locked.
2. **Display Session**: System boots directly into Gamescope Wayland user session on TTY1/VT with hardware acceleration.
3. **Native Linux Execution**: At least one native Linux itch.io title launches and renders correctly via Vulkan under Gamescope.
4. **Performance Measurement**: Published benchmark report demonstrating measurable latency before and after PipeWire/kernel tuning.
5. **Base Image Hygiene**: Zero game store clients baked into `/usr`; base image delta remains within defined size budget.
