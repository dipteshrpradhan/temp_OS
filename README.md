# Arena OS (Working Title)

> **Engineering Foundation & Architecture Repository**  
> A dedicated, reproducible, low-latency operating system foundation engineered for professional and competitive PC gaming.

[![Docs Validation](https://github.com/arena-os/arena-os/actions/workflows/validate-docs.yml/badge.svg)](docs/operations/release-process.md)
[![License: GPL-2.0 / MIT](https://img.shields.io/badge/License-GPL--2.0%20%2F%20MIT-blue.svg)](research/licensing-and-redistribution.md)
[![Stage: Milestone 0 - Scaffolding](https://img.shields.io/badge/Stage-Milestone%200%20(Scaffolding)-orange.svg)](project-state/CURRENT_STATE.md)

---

## 1. Project Purpose & Philosophy

Modern desktop operating systems carry extensive legacy overhead, inconsistent background scheduler jitter, non-deterministic update breakage, and unneeded telemetry services that compromise peak competitive gaming performance.

**Arena OS** aims to establish an appliance-grade, immutable, gaming-first Linux platform engineered around three immutable pillars:
1. **Deterministic Latency & Frame Pacing**: Zero background service interference, optimized CPU topology scheduling (Intel Thread Director / AMD 3D V-Cache aware), and direct Wayland micro-compositing via Gamescope.
2. **Atomic Reliability & Instant Rollback**: An immutable operating system image root (`bootc` / OSTree). System updates are atomic, verifiable, and can be rolled back with a single reboot if any regression occurs.
3. **Reproducibility & Safety**: Built using standard OCI container images. Developers and AI agents can build and test images safely in virtual environments without modifying their host operating systems.

---

## 2. Current Project Scope & Safety Boundary

> [!IMPORTANT]
> **Current Status**: **Milestone 0 (Scaffolding & Architectural Research)**.  
> We are NOT yet building bootable installation media or altering system firmwares.

### What is in scope right now:
- Rigorous comparative research of OS base options.
- Architecture Decision Records (ADRs) establishing core platform choices.
- Threat modeling, hardware matrices, and testing strategies.
- Agent and human collaboration workflows, handoff protocols, and safety rules.
- Safe, non-destructive documentation and link validation automation.

### What is explicitly OUT of scope:
- Flashing physical hardware, altering partitions, or modifying host bootloaders.
- Executing privileged or destructive host commands.
- Speculative kernel patches without automated test harnesses.
- Circumventing kernel-level Windows anti-cheat drivers (e.g. Riot Vanguard, Ricochet). See [Anti-Cheat Landscape](research/anti-cheat-landscape.md).

---

## 3. Recommended Platform Direction

Following our foundational analysis in [ADR 0001: Initial Platform Decision](docs/architecture/adr/0001-initial-platform.md), Arena OS proposes leveraging an **Image-Based Linux Ecosystem** based on **`bootc` / OSTree (Fedora Atomic / Universal Blue base)**:
- **Immutable Root (`/usr`)**: Guards against file corruption and runtime drift.
- **Atomic A/B Rollback**: Updates either succeed completely or do not apply; instant fallback to previous deployment.
- **Container-Native Build Pipeline**: Built via standard `Containerfile` / OCI tooling without root host access.
- **Sandboxed User Apps**: Flatpaks and rootless user containers prevent games and mod loaders from contaminating core system libraries.

---

## 4. Repository Structure & Navigation Map

```text
├── README.md                          # Primary overview, status, and navigation (this file)
├── CONTRIBUTING.md                    # Git workflow, PR conventions, and contribution standards
├── AGENTS.md                          # Strict AI coding agent operational protocols
├── SECURITY.md                        # Security policy, reporting, and least-privilege rules
├── .gitignore                         # Build artifact and secret exclusion rules
│
├── docs/
│   ├── vision/                        # Mission, user profiles, and measurable success metrics
│   │   ├── product-vision.md
│   │   └── success-metrics.md
│   ├── architecture/                  # System topology, component boundaries, and ADRs
│   │   ├── system-overview.md
│   │   ├── component-map.md
│   │   ├── threat-model.md
│   │   └── adr/
│   │       └── 0001-initial-platform.md
│   ├── learning/                      # Staged technical curriculum for the engineering team
│   │   └── os-fundamentals.md
│   ├── testing/                       # Quality assurance, test pyramid, and hardware matrices
│   │   ├── test-strategy.md
│   │   └── hardware-matrix.md
│   └── operations/                    # Build workflows, recovery design, and release cycles
│       ├── build-guide.md
│       ├── recovery-guide.md
│       └── release-process.md
│
├── team/                              # Human roles, RACI ownership, and task handoffs
│   ├── roles.md
│   ├── ownership.md
│   └── handoff-rules.md
│
├── project-state/                     # Ground truth of current progress and pending choices
│   ├── CURRENT_STATE.md
│   ├── ROADMAP.md
│   ├── RISKS.md
│   └── DECISIONS_PENDING.md
│
├── plans/                             # Milestone specs and standardized task cards
│   ├── milestones/
│   │   ├── M0-foundation-scaffold.md
│   │   └── M1-minimal-image-prototype.md
│   └── task-breakdowns/
│       └── TASK-TEMPLATE.md
│
├── research/                          # Deep-dive comparative engineering investigations
│   ├── foundational-os-comparison.md
│   ├── anti-cheat-landscape.md
│   ├── graphics-and-display-stack.md
│   ├── cpu-gpu-optimization.md
│   └── licensing-and-redistribution.md
│
├── src/                               # System overlays, configuration recipes, and future services
│   └── README.md
├── scripts/                           # Safe local automation and validation tools
│   ├── README.md
│   └── validate_docs.py
├── tests/                             # Unit, integration, and smoke test definitions
│   └── README.md
└── .github/                           # CI/CD workflows, issue templates, and CODEOWNERS
```

---

## 5. Quickstart for Contributors & AI Agents

### Prerequisites
- Python 3.10+ (for local validation scripts)
- Git 2.30+
- Markdown viewer / editor with GitHub Flavored Markdown support

### Safe Local Validation
Before submitting any pull request or completing any task, run the non-destructive repository validator:
```bash
python scripts/validate_docs.py
```
This script checks that all files exist, relative markdown links resolve, required scaffolding files are present, and no absolute paths or credentials have been introduced.

---

## 6. How to Collaborate
- **For Human Engineers**: Review [team/roles.md](team/roles.md) and pick up active tasks in [plans/milestones/](plans/milestones/).
- **For AI Agents**: You MUST read and adhere strictly to [AGENTS.md](AGENTS.md) and [project-state/CURRENT_STATE.md](project-state/CURRENT_STATE.md) before proposing changes.
