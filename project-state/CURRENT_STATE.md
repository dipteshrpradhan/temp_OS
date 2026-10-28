# Project State: Ground Truth (CURRENT_STATE.md)

> **Last Updated**: 2026-10-28  
> **Status**: Verified Active  
> **Current Milestone**: Milestone 2 — Gaming Shell & Core Runtime (In Progress)  
> **Concurrency Lock**: Single Active Agent (Antigravity) | No concurrent file modifications permitted without explicit handoff.

---

## 1. Verified Operational State

- **Current Repository Status**: Milestone 0 Scaffold Complete; Milestone 1 Base Image & VM Boot Verified; Milestone 2 Execution in Progress.
- **Host Status**: Safe; zero destructive commands, host modifications, or kernel changes executed.
- **Repository Health**:
  - Documentation, scaffolding, and CI workflows complete; safe Python verification suite active.
  - 69 required files verified (non-empty).
  - Internal relative markdown links verified (0 broken).
  - Unit test suite: 11 tests passed (`python -m unittest discover -s tests/unit` -> OK).
  - Secret scan: 0 private keys, tokens, or credentials detected.
- **Active Branch**: `demo` (tracked against origin).

---

## 2. Completed Tasks & Evidence Chain

| Task ID | Component | Summary | Verifiable Evidence | Completed By | Date |
|---|---|---|---|---|---|
| **TASK-001** | Architecture | Research foundational OS options (LFS, Distro, Image-Based, Scratch) | `research/foundational-os-comparison.md` (AI-Assisted synthesis) | AI Development Agents | 2026-10-16 |
| **TASK-002** | ADR | Author ADR 0001 (split into Meta-ADR 0001 and Sub-ADRs 0002, 0003, 0004) | `docs/architecture/adr/` (ADR 0001–0004 Accepted) | Systems Architect / AI | 2026-10-18 |
| **TASK-003** | Governance | Author AGENTS.md, CONTRIBUTING.md, and SECURITY.md with Windows-aware safety rules | `AGENTS.md` Sec 6; `scripts/validate_docs.py` exit code 0 | Systems Architect / AI | 2026-10-18 |
| **TASK-004** | Architecture | System overview, component map, STRIDE threat model (hypotheses labeled) | `docs/architecture/` (Target specifications marked) | Systems Architect / AI | 2026-10-18 |
| **TASK-005** | Research | Anti-cheat landscape, graphics stack, CPU/GPU, licensing | `research/*.md` (AI-Assisted synthesis headers added) | AI Development Agents | 2026-10-18 |
| **TASK-006** | Operations | Build guide (privileged vs unprivileged), recovery guide (destructive cmd removed), release process | `docs/operations/` (`validate_docs.py` exit code 0) | Systems Architect / AI | 2026-10-18 |
| **TASK-007** | Team | Roles, ownership matrix, task handoff rules | `team/` (`validate_docs.py` exit code 0) | Systems Architect / AI | 2026-10-18 |
| **TASK-008** | Automation | Non-destructive scaffold & link validator with root-relative and host-leak checks | `scripts/validate_docs.py` exit code 0; unit tests pass | Systems Architect / AI | 2026-10-18 |
| **TASK-009** | Architecture | Formal approval of ADR 0001 and x86_64 desktop scope | `project-state/DECISIONS_PENDING.md` (DEC-001, DEC-005 Approved) | Engineering Team | 2026-10-18 |
| **TASK-010** | Platform | Scaffold minimal safe base Containerfile recipe with digest pinning guidance | `src/images/Containerfile.base`; `plans/task-breakdowns/TASK-010-minimal-container-recipe.md` | Google Antigravity | 2026-10-18 |
| **TASK-011** | QA / Testing | Headless QEMU/KVM VM smoke-test runner script with snapshot isolation | `tests/integration/vm-boot-test.sh`; `tests/unit/test_validate_docs.py` | Google Antigravity | 2026-10-18 |
| **TASK-012** | Platform / CI | Author CI container build & lint workflow with Hadolint and size budgets | `.github/workflows/build-container-test.yml`; `plans/task-breakdowns/TASK-012-ci-container-build-workflow.md` | Google Antigravity | 2026-10-23 |
| **TASK-013** | Platform | Resolve and pin Fedora 44 bootc base image SHA-256 digest | src/images/Containerfile.base pinned to sha256:1a17d180... | Google Antigravity | 2026-10-24 |
| **TASK-014** | QA / CI | Author & execute Tier 3 headless QEMU VM smoke-test CI workflow | `.github/workflows/vm-smoke-test.yml` (Verified passing in GitHub Actions CI run) | Google Antigravity | 2026-10-26 |
| **TASK-015** | Platform / Security | Configure unprivileged `gamer` user identity and uinput udev rules | `src/images/Containerfile.base`; `plans/task-breakdowns/TASK-015-user-identity-security-model.md` | Google Antigravity | 2026-10-28 |

---

## 3. Current Blockers & Pending Decisions

1. **Sub-ADR Approvals**:
   - [ADR 0001](../docs/architecture/adr/0001-initial-platform.md), [ADR 0002](../docs/architecture/adr/0002-update-mechanism.md), [ADR 0003](../docs/architecture/adr/0003-upstream-base-image.md), [ADR 0004](../docs/architecture/adr/0004-kernel-policy.md) are **Approved** (DEC-001 through DEC-004 in [`DECISIONS_PENDING.md`](DECISIONS_PENDING.md)).
2. **Pending Human Approvals for Milestone 2** (Tracked in [`DECISIONS_PENDING.md`](DECISIONS_PENDING.md)):
   - **DEC-006**: Secondary Desktop Session (KDE Plasma vs lightweight compositor).
   - **DEC-008**: Game Client Packaging Mechanism (Flatpak or isolated user-space runtime for itch.io).
   - **DEC-009**: Wine Runner & 32-bit Architecture for itch.io (Base multilib vs isolated runtime).
   - **DEC-010**: Unprivileged `gamer` Authentication Model (Standard user with password prompt for sudo).
   - **DEC-011**: Steam Integration Scope Policy (Excluded from initial M2 scope).

---

## 4. Reconciled Next Actionable Tasks (Milestone 2 Sequence)

1. **TASK-016**: Core Mesa Vulkan Stack & Gamescope Wayland User Session (Focus on Native Linux game launching).
2. **TASK-017**: Establish Empirical Audio & Performance Baselines (PipeWire latency & CPU/frame profiling benchmarks before tuning).
3. **TASK-018**: Target-Game Compatibility Matrix & 32-bit Userspace Policy Definition (profiling sample itch.io titles).
4. **TASK-019**: Wine Compatibility Evaluation for Windows-only itch.io titles (isolated from base image).
5. **TASK-020**: Game Distribution Isolation & itch.io Client Packaging Strategy (Flatpak/sandbox evaluation).
6. **TASK-021**: Evidence-Based Low-Latency Tuning & Validation (applying PipeWire/GameMode tuning backed by baseline measurements).
