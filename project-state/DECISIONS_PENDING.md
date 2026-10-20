# Decisions Pending Human Approval: THELKA OS

The following architectural, technical, and product decisions require formal review and sign-off by the human engineering team before Phase 1 implementation begins.

---

## 1. Pending Decisions Register

| Decision ID | Topic | Recommended Option | Alternatives Considered | Impact / Urgency | Status |
|---|---|---|---|---|---|
| **DEC-001** | **Platform Base Foundation (ADR 0001)** | **Image-Based (`bootc` / OSTree)** | Custom Distro (Arch/Debian), LFS, OS from scratch | Foundational / Critical | Pending Human Review |
| **DEC-002** | **Upstream Base Ecosystem** | **Fedora Atomic / Universal Blue Base** | Arch Linux OSTree, Debian Read-Only root | High: Determines packaging & container tooling | Pending Human Review |
| **DEC-003** | **Phase 1 Target Hardware Focus** | **Standard x86_64 Desktop Gaming PCs** | Handhelds (Steam Deck, ROG Ally), HTPCs | Medium: Determines display defaults & power tuning | Pending Human Review |
| **DEC-004** | **Secondary Desktop Session** | **KDE Plasma (Wayland)** | GNOME (Wayland), Custom lightweight compositor | Low: User experience outside gaming session | Pending Human Review |
| **DEC-005** | **Permanent Project Brand Name** | **THELKA OS** | Arena OS (former working title) | Low: Resolved (officially renamed to THELKA OS) | Approved (2026-10-20) |

---

## 2. Decision Review Workflow

To resolve any pending decision:
1. Human stakeholders review the corresponding analysis document (e.g. [`docs/architecture/adr/0001-initial-platform.md`](../docs/architecture/adr/0001-initial-platform.md)).
2. Stakeholders document consensus in the Pull Request or Team Review.
3. Update this file: Change `Status` to `Approved` or `Rejected`, record deciders and date, and update [`CURRENT_STATE.md`](CURRENT_STATE.md).
