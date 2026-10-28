# Decisions Pending Human Approval: Arena OS

The following architectural, technical, and product decisions require formal review and sign-off by the human engineering team before Phase 1 / Phase 2 implementation begins.

---

## 1. Decisions Register

| Decision ID | Topic | Recommended Option | Alternatives Considered | Impact / Urgency | Status |
|---|---|---|---|---|---|
| **DEC-001** | **Platform Direction (ADR 0001)** | **Image-Based (`bootc` / OSTree)** | Custom Distro (Arch/Debian), LFS, OS from scratch | Foundational / Critical | **Approved (2026-10-18)** |
| **DEC-002** | **Update Mechanism (ADR 0002)** | **`bootc` (Bootable Containers)** | `rpm-ostree` layered packages | High: OS distribution & update primitive | **Approved (2026-10-23)** |
| **DEC-003** | **Upstream Base Image (ADR 0003)** | **Fedora Bootc (`quay.io/fedora/fedora-bootc:44`)** | Universal Blue / Bazzite base | High: Dictates gaming layer maintenance burden | **Approved (2026-10-23)** |
| **DEC-004** | **Kernel Policy (ADR 0004)** | **Stock Fedora Kernel + Parameter Presets** | CachyOS / Bore patch set, Custom kernel fork | High: Maintenance vs scheduler optimization | **Approved (2026-10-23)** |
| **DEC-005** | **Phase 1 Target Hardware Focus** | **Standard x86_64 Desktop Gaming PCs** | Handhelds (Steam Deck, ROG Ally), HTPCs | Medium: Determines display defaults & power tuning | **Approved (2026-10-18)** |
| **DEC-006** | **Secondary Desktop Session** | **KDE Plasma (Wayland)** | GNOME (Wayland), Custom lightweight compositor | Low: User experience outside gaming session | Pending Human Review |
| **DEC-007** | **Permanent Project Brand Name** | **Evaluate Post-M1 ("Arena OS" working title)** | N/A | Low: Branding does not block engineering | Deferred Post-M1 |
| **DEC-008** | **Game Client Packaging Mechanism** | **Flatpak or Isolated User-Space Runtime for itch.io** | Bake client directly into base image, Layered rpm-ostree | High: Enforces base OS immutability vs application bloat | Pending Human Review |
| **DEC-009** | **Wine Runner & 32-bit Architecture for itch.io** | **Target-profiled Wine runner isolated in runtime** | Blanket 32-bit multilib in base OS, System-wide Wine install | High: Determines base image attack surface & multilib bloat | Pending Human Review |
| **DEC-010** | **Unprivileged `gamer` Authentication Model** | **Standard unprivileged user with explicit password prompt for sudo** | Passwordless sudo, Locked root with no sudo, Auto-elevating polkit rules | Medium: Balances gamer ease-of-use with least-privilege security | Pending Human Review |
| **DEC-011** | **Steam Integration Scope Policy** | **Explicitly Excluded from M2 Initial Scope (Evaluate M3)** | Include Steam in M2, Support dual Steam + itch.io simultaneously | Medium: Preserves developer focus on itch.io and native Linux compatibility | Pending Human Review |

---

## 2. Decision Review Workflow

To resolve any pending decision:
1. Human stakeholders review the corresponding analysis document (e.g. [`docs/architecture/adr/0001-initial-platform.md`](../docs/architecture/adr/0001-initial-platform.md)).
2. Stakeholders document consensus in the Pull Request or Team Review.
3. Update this file: Change `Status` to `Approved` or `Rejected`, record deciders and date, and update [`CURRENT_STATE.md`](CURRENT_STATE.md).
