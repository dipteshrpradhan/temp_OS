# Contributing to THELKA OS

Thank you for contributing to THELKA OS! This document outlines our branching model, commit conventions, code review standards, and safety expectations.

---

## 1. Core Principles

THELKA OS is built on principles of **reproducibility, security, deterministic latency, and reversibility**. Every change must maintain these properties:
- **No untested claims**: Performance tuning or configuration tweaks must include measurable benchmarks.
- **Security-first**: Never disable security controls (e.g. SELinux, Secure Boot, sandboxing) to gain minor benchmark margins.
- **Safe host separation**: Build workflows must run inside isolated containerized environments; host-level mutations are strictly prohibited.

---

## 2. Git Branching Strategy

We follow a structured trunk-based branching workflow:

- `main`: Production-ready branch. Always passes automated CI and smoke testing. Direct pushes to `main` are strictly blocked.
- `feature/<task-id>-<short-description>`: Feature work (e.g. `feature/TASK-102-gamescope-session`).
- `research/<topic>`: Exploratory technical spikes and benchmarking (e.g. `research/nvidia-explicit-sync`).
- `fix/<issue-id>-<short-description>`: Bug fixes and security patches.

---

## 3. Commit Message Convention

We follow the **Conventional Commits** specification:

```text
<type>(<scope>): <short imperative summary>

[optional body explaining motivation, trade-offs, and verification]

[optional footer: Task-ID: TASK-XXX, Fixes: #YYY]
```

### Types:
- `feat`: New user-facing capability, service, or configuration.
- `fix`: Bug fix, stability patch, or regression correction.
- `docs`: Documentation, ADRs, or learning materials.
- `arch`: Architectural diagrams, specifications, and threat models.
- `test`: Adding or refining unit, integration, or VM tests.
- `ci`: CI workflows, build scripts, or validation automation.
- `chore`: Maintenance, dependency updates, or repository hygiene.

### Example:
```text
feat(display): configure gamescope session with tearing control

Enable Wayland tearing protocol protocol wp_tearing_control_v1 to allow
unlocked framerates on variable refresh rate (VRR) monitors without
display compositing lag.

Task-ID: TASK-042
```

---

## 4. Pull Request Requirements

Every pull request must:
1. Reference a valid Task ID from [`plans/milestones/`](plans/milestones/) or an approved Issue.
2. Fill out the complete Pull Request template in [`.github/pull_request_template.md`](.github/pull_request_template.md).
3. Pass all automated CI checks:
   - Markdown structure and link verification (`scripts/validate_docs.py`).
   - Container image build linting (when applicable).
4. Update [`project-state/CURRENT_STATE.md`](project-state/CURRENT_STATE.md) if completing or unblocking milestone tasks.
5. Receive approval from the designated subsystem code owner in [`.github/CODEOWNERS`](.github/CODEOWNERS).

---

## 5. Development Environment Setup

THELKA OS development relies on containerized tooling:

### Requirements:
- Git 2.30+
- Python 3.10+ (for documentation and configuration validation)
- Podman or Docker (for upcoming container image building)

### Running Validation Locally:
```bash
# Run safe docs and scaffold validation
python scripts/validate_docs.py
```
