# TASK-015: Configure Unprivileged Gamer User Identity and Security Model

- **Status**: Completed
- **Assigned To**: Google Antigravity
- **Milestone**: M2
- **Created Date**: 2026-10-28
- **Target Completion Date**: 2026-10-28

---

## 1. Scope & Functional Boundaries

### In Scope:
- Create an unprivileged user `gamer` (UID 1000) in `src/images/Containerfile.base` with default shell `/bin/bash` and home directory `/home/gamer`.
- Assign `gamer` to supplementary groups: `wheel` (for administrative delegation), `video`, `audio`, `input` (for display, sound, and controller access).
- Configure initial credentials (`gamer:gamer`) enabling local console/TTY authentication.
- Enforce standard password-authenticated `sudo` (no `NOPASSWD` rules in `/etc/sudoers` or `/etc/sudoers.d/`).
- Configure udev permissions for `/dev/uinput` to allow non-root gamepad and input emulation for the `input` group.
- Ensure stateful `/var/home/gamer` directory structure adheres to bootc/OSTree requirements.

### Out of Scope:
- Granting passwordless `sudo` (strictly prohibited per Person B guidance).
- Installing third-party game clients (itch.io, Steam, Lutris) in the base image.
- Configuring display managers or Gamescope session systemd units (deferred to TASK-016).

---

## 2. Architecture & Decision References

- Architecture Docs: [`docs/architecture/system-overview.md`](../../docs/architecture/system-overview.md)
- Threat Model: [`docs/architecture/threat-model.md`](../../docs/architecture/threat-model.md)
- Milestone Plan: [`plans/milestones/M2-gaming-shell-runtime.md`](../milestones/M2-gaming-shell-runtime.md)
- Relevant ADRs:
  - [`docs/architecture/adr/0001-initial-platform.md`](../../docs/architecture/adr/0001-initial-platform.md)
  - [`docs/architecture/adr/0003-upstream-base-image.md`](../../docs/architecture/adr/0003-upstream-base-image.md)
- Decisions Pending: `DEC-010` in [`project-state/DECISIONS_PENDING.md`](../../project-state/DECISIONS_PENDING.md)

---

## 3. Prerequisites & Dependencies

- [x] Dependency Task: TASK-010 (Minimal Base Containerfile Recipe)
- [x] Dependency Task: TASK-014 (Tier 3 Headless VM Smoke Test CI Workflow)
- [x] Hardware / VM boot verification: Base image verified booting in QEMU and VirtualBox

---

## 4. Declared Files in Scope

Only the following files may be created or modified:
- `src/images/Containerfile.base`
- `plans/task-breakdowns/TASK-015-user-identity-security-model.md`
- `project-state/CURRENT_STATE.md`

---

## 5. Acceptance Criteria

- [ ] User `gamer` exists in `/etc/passwd` with UID 1000 and group `wheel`.
- [ ] Account has password authentication enabled (`gamer:gamer`).
- [ ] User `gamer` can log in at the console TTY prompt.
- [ ] `sudo` requires entering password `gamer` to escalate privileges (no passwordless execution).
- [ ] `/dev/uinput` has write permissions for group `input`.
- [ ] Automated validation suite (`python scripts/validate_docs.py`) exits with code 0.

---

## 6. Test & Verification Plan

```bash
# Documentation & repo validation
python scripts/validate_docs.py

# Build image & inspect user configuration (in container environment)
podman build -t localhost/arena-os:test-user -f src/images/Containerfile.base .
podman run --rm localhost/arena-os:test-user id gamer
podman run --rm localhost/arena-os:test-user sudo -l -U gamer
```

Expected Output:
```text
uid=1000(gamer) gid=1000(gamer) groups=1000(gamer),10(wheel),39(video),63(audio),107(input)
User gamer may run the following commands:
    (ALL) ALL
```

---

## 7. Risks & Rollback Plan

- **Risk**: User accounts created during container build might conflict with OSTree 3-way merge on first boot if `/var/home` is not pre-created.
- **Mitigation**: Pre-create `/var/home/gamer` with correct ownership (`1000:1000`) and mode `0700`.
- **Rollback Procedure**:
  ```bash
  git checkout src/images/Containerfile.base
  ```

---

## 8. Completion & Handoff Report

- **Completed Date**: 2026-10-28
- **Executor**: Google Antigravity
- **Evidence Produced**:
  - `src/images/Containerfile.base` Layer 4 configured with unprivileged `gamer` user (UID 1000).
  - Password `gamer` assigned to enable local console login and password-authenticated `sudo`.
  - Non-root controller rule created at `/etc/udev/rules.d/99-uinput.rules`.
  - Documentation and link validation: `scripts/validate_docs.py` exit code 0.
  - Unit test suite: `python -m unittest discover -s tests/unit` passed (11/11 OK).
- **Blockers Encountered**: None.
- **Next Task Recommended**: TASK-016 (Core Mesa Vulkan Stack & Gamescope Wayland User Session).
