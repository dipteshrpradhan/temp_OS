# Subsystem Ownership Matrix: THELKA OS

This document maps all subsystems, repository paths, and architectural boundaries in THELKA OS to accountable human leads and reviewing roles.

---

## 1. Ownership & Review Matrix

| Subsystem Path | Primary Functional Scope | Accountable Human Owner | Mandatory Reviewer | Associated AI Assistant Roles |
|---|---|---|---|---|
| `/` (Root files) | Project governance, licensing, security policies | Project Lead | Security Lead | General systems architect |
| `docs/vision/` | Product strategy, target users, metrics | Product Lead | Platform Lead | Product planner |
| `docs/architecture/` | System topology, ADRs, threat models | Systems Architect | Security Lead | Systems architect |
| `docs/learning/` | Developer onboarding & curriculum | Research Coordinator | Platform Lead | Technical mentor |
| `docs/testing/` | QA strategy, hardware matrix | QA Lead | Performance Lead | QA engineer |
| `docs/operations/` | Build, recovery, and release guides | Release Lead | Platform Lead | DevOps engineer |
| `src/images/` | Containerfiles, base image recipes | Platform Engineer | QA Lead | Container specialist |
| `src/session/` | Gamescope session, desktop configs | Graphics Engineer | QA Lead | Wayland/display specialist |
| `src/tuning/` | sysctl parameters, udev rules, GameMode | Performance Engineer | Platform Lead | Linux kernel tuner |
| `scripts/` | Local validation, build automation | DevOps / Automation Lead | Security Lead | Scripting assistant |
| `tests/` | Unit, integration, VM smoke tests | QA Lead | Systems Engineer | Test author |
| `.github/` | CI/CD workflows, issue templates | DevOps / Release Lead | Security Lead | CI specialist |

---

## 2. Code Review Escalation Policy

1. **Architecture Decisions**: Modifying or adding any file under `docs/architecture/adr/` requires unanimous consent of the Core Engineering Team.
2. **Security & Signing Changes**: Any change touching `.github/workflows/`, cryptographic keys, or user privilege configurations requires explicit review by the Security & Release Engineer.
3. **Performance Parameters**: Adjusting kernel parameters or scheduler settings requires accompanying benchmark data reviewed by the Performance Engineer.
