# Project State: Ground Truth (CURRENT_STATE.md)

> **Last Updated**: 2026-10-24  
> **Status**: Verified Active  
> **Current Milestone**: Milestone 1 — Minimal Container Image Prototype  
> **Concurrency Lock**: Single Active Agent (Antigravity) | No concurrent file modifications permitted without explicit handoff.

---

## 1. Verified Operational State

- **Current Repository Status**: Milestone 0 Scaffold Complete; Milestone 1 Active Execution in Progress.
- **Host Status**: Safe; zero destructive commands, host modifications, or kernel changes executed.
- **Repository Health**:
  - Documentation, scaffolding, and CI workflows complete; safe Python verification suite active.
  - 68 required files verified (non-empty).
  - 93 internal relative markdown links verified (0 broken).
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
| **TASK-009** | Architecture | Formal approval of ADR 0001 and x86_64 desktop scope | `project-state/DECISIONS_PENDING.md` (DEC-001, DEC-003 Approved) | Engineering Team | 2026-10-18 |
| **TASK-010** | Platform | Scaffold minimal safe base Containerfile recipe with digest pinning guidance | `src/images/Containerfile.base`; `plans/task-breakdowns/TASK-010-minimal-container-recipe.md` | Google Antigravity | 2026-10-18 |
| **TASK-011** | QA / Testing | Headless QEMU/KVM VM smoke-test runner script with snapshot isolation | `tests/integration/vm-boot-test.sh`; `tests/unit/test_validate_docs.py` | Google Antigravity | 2026-10-18 |
| **TASK-012** | Platform / CI | Author CI container build & lint workflow with Hadolint and size budgets | `.github/workflows/build-container-test.yml`; `plans/task-breakdowns/TASK-012-ci-container-build-workflow.md` | Google Antigravity | 2026-10-23 |
| **TASK-013** | Platform | Resolve and pin Fedora 44 bootc base image SHA-256 digest | src/images/Containerfile.base pinned to sha256:1a17d180... | Google Antigravity | 2026-10-24 |
| **TASK-014** | QA / CI | Author Tier 3 headless QEMU VM smoke-test CI workflow | .github/workflows/vm-smoke-test.yml; plans/task-breakdowns/TASK-014-vm-smoke-test-workflow.md | Google Antigravity | 2026-10-24 |

---

## 3. Current Blockers & Pending Decisions

1. **Sub-ADR Approvals**:
   - [ADR 0001](../docs/architecture/adr/0001-initial-platform.md), [ADR 0002](../docs/architecture/adr/0002-update-mechanism.md), [ADR 0003](../docs/architecture/adr/0003-upstream-base-image.md), [ADR 0004](../docs/architecture/adr/0004-kernel-policy.md) are **Approved** (DEC-001 through DEC-004 in [`DECISIONS_PENDING.md`](DECISIONS_PENDING.md)). Blockers resolved.
2. **Digest Pinning Requirement**:
   - Resolved. src/images/Containerfile.base pinned to immutable manifest index digest sha256:1a17d180491130098b6881300ff3bbe74d37cc40968af4fbf3d5945a9779bb73 (TASK-013 completed).
3. **Environment Requirement for Disk Conversion**:
   - `bootc-image-builder` requires `--privileged` container execution to create loop devices and partition tables. Must be run on a dedicated Linux CI runner or isolated VM, not on developer host machines.

---

## 4. Reconciled Next Actionable Tasks (Milestone 1 Sequence)

1. **TASK-014**: Execute headless QEMU VM smoke test with `tests/integration/vm-boot-test.sh` on Linux runner and record first verified systemd boot evidence log.
2. **TASK-015**: Demonstrate and record verifiable `bootc rollback` evidence in test VM environment.
3. **TASK-016 (Milestone 2 Transition)**: Scaffold Gamescope Wayland session systemd user unit definitions in `src/session/`.
4. **TASK-017 (Milestone 2 Transition)**: Configure low-latency PipeWire quantum presets and GameMode configuration in `src/tuning/`.
