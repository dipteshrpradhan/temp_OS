# ADR 0003: Upstream Base Image Selection

- **Status**: Proposed (Awaiting sign-off before M1 image publication)
- **Date**: 2026-10-18
- **Authors**: Platform Engineering Lead
- **Deciders**: Arena OS Engineering Team
- **Supersedes**: Portion of ADR 0001

---

## 1. Context and Problem Statement

The Arena OS OCI container image must `FROM` a known, maintained upstream image.
Choosing the wrong upstream creates an unsustainable maintenance burden or locks
us into assumptions we cannot control.

The primary options are:

| Option | Base Image | Managed By |
|---|---|---|
| A | `quay.io/fedora/fedora-bootc:41` | Fedora Project (Red Hat) |
| B | `ghcr.io/ublue-os/base-main:41` | Universal Blue (community) |
| C | `ghcr.io/ublue-os/bazzite:stable` | Universal Blue / Bazzite (community) |
| D | Custom: self-maintained Fedora minimal re-spin | Arena OS team |

---

## 2. What Arena OS Adds Over Each Baseline

### If FROM Bazzite (Option C)
Bazzite already ships: Gamescope session, Steam via Flatpak bootstrap, Proton-GE
integration, controller firmware, PipeWire tuning, MangoHud, and Mesa RADV / NVIDIA.

Arena OS would **add or modify**:
- Competitive-focus sysctl / udev tuning presets not in Bazzite.
- Custom Arena UI shell (long-term) replacing Steam Big Picture.
- Tighter SELinux policy for sandboxed game mods.
- Reproducible, pinned-digest image builds with Arena OS-specific signing keys.
- Any future custom services (hardware telemetry daemon, network quality monitor).

> [!CAUTION]
> Starting from Bazzite makes Milestone 1–2 faster but means Arena OS inherits every
> policy decision Bazzite makes. If Bazzite diverges from Arena OS requirements
> (e.g. ships a package Arena OS must exclude), rebasing to a lower-level image
> later is high-effort.

### If FROM fedora-bootc (Option A)
Arena OS builds the full gaming stack itself: Mesa packages, Gamescope, PipeWire tuning,
Steam bootstrap, controller firmware. More work; full control.

---

## 3. Decision

**Recommended: Option A (`fedora-bootc:41`) for Milestone 1, with Option C (Bazzite)
evaluated as a possible shortcut for Milestone 2 if team capacity is insufficient.**

Rationale:
1. Starting from bare Fedora bootc teaches the team what every layer does — which is
   consistent with our learning mandate.
2. The Bazzite base can be adopted later as a rebase without invalidating prior work.
3. Bazzite is a community project with no SLA; depending on it for a tournament-grade
   release introduces an uncontrolled external risk.

> [!IMPORTANT]
> **Open Questions Requiring Human Sign-off**
> 1. **Which Fedora major release?** — Fedora 41 is used in current Containerfile.base.
>    Should we track the latest stable Fedora release, or pin to a specific version for
>    12-month stability?
> 2. **Bazzite as intermediate step?** — Does the team want to evaluate Bazzite-based
>    builds in parallel with the bare-Fedora track (separate branch) for faster
>    game-compatibility testing during M2?

---

## 4. Consequences

- **Positive (Option A)**: Full control; no dependency on external community project schedule.
- **Negative (Option A)**: Milestone 2 (Gamescope session, GPU drivers) requires more
  implementation work than Bazzite would.
- **Accepted Risk**: Using floating `fedora-bootc:41` tag currently.
  The Containerfile must be migrated to a **pinned digest** before M1 Beta publication
  (see Issue B5 in `project-state/RISKS.md`).
