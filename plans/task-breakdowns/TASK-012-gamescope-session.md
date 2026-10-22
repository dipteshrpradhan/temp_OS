# TASK-012: Specify Gamescope Wayland Session Integration

- **Status**: Pending
- **Assigned To**: Person B (Gaming Graphics & Compatibility Lead)
- **Milestone**: M2
- **Created Date**: 2026-10-22
- **Target Completion Date**: 2026-11-27 (PROVISIONAL planning estimate, not an agreed team commitment and not a technical dependency. Person B and the project lead may revise it at any time; specification work does not wait on its confirmation.)

---

## 1. Scope & Functional Boundaries

This task produces a **design specification and implementation-readiness breakdown** for the Gamescope Wayland gaming session. It does not produce runnable artifacts.

**Milestone rationale (M2).** Milestone 1 covers a minimal image and headless VM prototype and excludes production Gamescope compositing. Production Gamescope implementation is deferred to Milestone 2. The specification can be prepared before M2 begins, which is why this card exists now. Runtime implementation and validation of the session remain gated by the approvals and dependencies in Section 3, and nothing in this task authorizes starting them early.

### In Scope

- Write a Gamescope session design specification at the proposed path `docs/architecture/gamescope-session-spec.md` covering:
  - **Session topology:** how the gaming session is started, supervised, and torn down, and how it relates to the login and seat flow owned by Person A.
  - **Service-boundary classification:** every proposed component is explicitly classified as a *user-session service* or a *system service*, with a one-line justification for each.
  - **Non-root requirement:** the gaming session must not run as root. The specification evaluates how it can run unprivileged and records what remains unverified.
  - **Requirements-to-evaluate matrix** with one distinct row for each of the nine items below. Every item is something to investigate and verify. None is assumed to be needed, available, obtainable without privilege, or guaranteed to work until evidence says so.
    1. Direct KMS scanout
    2. Zero-copy buffer paths
    3. Explicit synchronization
    4. Tearing control
    5. Capabilities, including whether `CAP_SYS_NICE` or any other capability is needed and how it could be granted without root
    6. DRM master and DRM lease acquisition
    7. DRM and input device access
    8. Seat management
    9. Session switching

    Each row records: the question to answer, the verification method, the evidence needed to pass, the owner (Person A, B, or C), and the current status (initially `Unverified`).
  - **Privilege and device-access options analysis:** mechanisms that could provide device access to an unprivileged session, presented as options with explicitly unverified assumptions. It does not prescribe specific capability grants and does not assume DRM device access will work.
  - **Interface inventory:** the interfaces the session requires from Person A (platform and boot/session setup) and the validation inputs Person C (test and release) needs.
  - **Implementation-readiness breakdown:** a proposed split of future runtime work into follow-on items (titles and dependencies only, with no task IDs assigned), ordered behind the gate in Section 3.
  - **Risk register and open questions** for the Gamescope session, including how the pending decisions DEC-001, DEC-002, and DEC-004 change the design.
- Mark any base-specific detail (for example, behavior that depends on the DEC-002 upstream choice) as provisional.

### Out of Scope

- Any implementation: **no** service units, session scripts, launch wrappers, package or image configuration, display-manager configuration, or session-switching logic, and nothing created under `src/`, `scripts/`, or `tests/`.
- Any change to TASK-010 or TASK-011, their task cards, or task numbering. Their cards exist on `origin/demo` and are absent from `graphics-manager` and `main`. This task must not merge or copy them, must not assume their outputs are available here, and must not duplicate their scope.
- Assigning task IDs to proposed follow-on items.
- Resolving or pre-empting DEC-001, DEC-002, or DEC-004. This task consumes those decisions and may recommend inputs to them, but does not record them as decided.
- Native Linux hardware validation, GPU driver testing, or any claim that behavior has been observed on real hardware.
- PipeWire/audio tuning, GameMode configuration, and other performance tuning owned elsewhere.
- Anti-cheat, Proton/compatibility policy, and NVIDIA driver packaging beyond what is needed to state their interfaces to the session.
- Modifying existing research documents, ADRs, the ownership matrix, or `project-state/DECISIONS_PENDING.md`.

---

## 2. Architecture & Decision References

All links are relative to `plans/task-breakdowns/TASK-012-gamescope-session.md`.

- Task template: [`plans/task-breakdowns/TASK-TEMPLATE.md`](TASK-TEMPLATE.md)
- Architecture overview: [`docs/architecture/system-overview.md`](../../docs/architecture/system-overview.md)
- Component map: [`docs/architecture/component-map.md`](../../docs/architecture/component-map.md)
- Threat model: [`docs/architecture/threat-model.md`](../../docs/architecture/threat-model.md)
- Relevant ADR (`bootc`/OSTree recommendation; decision pending): [`docs/architecture/adr/0001-initial-platform.md`](../../docs/architecture/adr/0001-initial-platform.md)
- Graphics and display stack research: [`research/graphics-and-display-stack.md`](../../research/graphics-and-display-stack.md)
- Foundational OS comparison: [`research/foundational-os-comparison.md`](../../research/foundational-os-comparison.md)
- Component boundary and ownership: [`team/ownership.md`](../../team/ownership.md)
- Pending decisions (DEC-001, DEC-002, DEC-004): [`project-state/DECISIONS_PENDING.md`](../../project-state/DECISIONS_PENDING.md)
- Current project state: [`project-state/CURRENT_STATE.md`](../../project-state/CURRENT_STATE.md)
- Status tracker: [`PROJECT-STATUS.md`](../../PROJECT-STATUS.md)
- Person B subsystem protocol: [`AGENT_GRAPHICS.md`](../../AGENT_GRAPHICS.md)
- Governance: [`AGENTS.md`](../../AGENTS.md), [`CONTRIBUTING.md`](../../CONTRIBUTING.md), [`SECURITY.md`](../../SECURITY.md)

### Open technical and design questions

1. How much of the matrix items does [`research/graphics-and-display-stack.md`](../../research/graphics-and-display-stack.md) already address, and which require new investigation?
2. Which component should own session launch and seat acquisition (display manager, autologin, or a user-level service), and what does each option imply for non-root operation?
3. Which mechanisms could give an unprivileged session the DRM and input access it needs, and what evidence would show each mechanism works on the chosen base?
4. Is `CAP_SYS_NICE`, or any other capability, actually needed by the session on the chosen base, and if so, how could it be provided without running as root?
5. Can DRM master or DRM lease acquisition be obtained by an unprivileged session in this architecture, and under which seat-management arrangement?
6. Which matrix items can be examined in a VM, and which require native Linux hardware (to be decided jointly with Person C)?
7. How does the secondary desktop session (DEC-004) interact with session switching and seat handoff?

---

## 3. Prerequisites & Dependencies

### Prerequisites for starting the specification

- [ ] Person B has read [`AGENT_GRAPHICS.md`](../../AGENT_GRAPHICS.md) and [`team/ownership.md`](../../team/ownership.md) and confirmed the Gamescope session is within Person B's ownership and overlaps no other owner.
- [ ] Person B has reviewed [`research/graphics-and-display-stack.md`](../../research/graphics-and-display-stack.md), so the specification builds on recorded findings rather than restating them.

The provisional target completion date is a planning estimate and is not a prerequisite for starting.

### Dependencies on other owners

- [ ] **Person A (platform and boot/session setup):** written answers or agreed interface definitions for:
  - How the session is launched (display manager, autologin, or user service) and which component owns seat acquisition.
  - What the image provides at runtime (login or session manager, seat management, device-permission model).
  - How user-session services are enabled and supervised on the chosen base.
  - How handoff and switching to or from the secondary desktop session (DEC-004) would be wired.
- [ ] **Person C (test and release validation):** agreement on what evidence each matrix row needs to be accepted, which checks can run in a VM or CI, which require native Linux hardware, and how results are recorded for release gating.

### Required approvals (gate for later work, not for writing this specification)

- [ ] DEC-001 (platform foundation, ADR 0001) approved in [`project-state/DECISIONS_PENDING.md`](../../project-state/DECISIONS_PENDING.md). Currently pending.
- [ ] DEC-002 (upstream ecosystem) approved in the same file. Currently pending.
- [ ] DEC-004 (secondary desktop session) approved in the same file. Currently pending.
- [ ] The Milestone 1 minimal image and headless VM prototype exists and is accepted, so the session has a base to run on.

### Gate: runtime implementation

**Do not begin runtime implementation under this task or any follow-on task until all of the following hold:**

1. The architecture decisions the session depends on (at minimum DEC-001, DEC-002, and DEC-004) are recorded as approved.
2. The interfaces listed above for Person A and Person C are available and documented, not merely promised.
3. The Milestone 1 prototype is accepted and the project has moved into Milestone 2.
4. Person B, Person A, and Person C have reviewed the specification and recorded sign-off in the Section 8 report or an equivalent tracked location.

If any condition is unmet, this task may still complete its specification deliverable, but the unmet condition must be recorded as a blocker for the follow-on implementation work.

### Repository-state caveat

TASK-010 and TASK-011 exist only on `origin/demo`. Treat any reference to their outputs as unverified on this branch. Do not merge, copy, rely on, or edit them as part of this task.

---

## 4. Declared Files in Scope

The only intended deliverables are the TASK-012 task card and the Gamescope specification, plus a narrowly scoped tracking update to `PROJECT-STATUS.md` if the tracking protocol requires it.

Only the following files may be created or modified:

- `plans/task-breakdowns/TASK-012-gamescope-session.md` (this task card)
- `docs/architecture/gamescope-session-spec.md` (the specification deliverable)
- `PROJECT-STATUS.md` (tracked file; only a session-tracking entry for this task, and only if required)

Explicitly not permitted:

- Creating or modifying anything under `src/`, `scripts/`, or `tests/`.
- Modifying any ADR, any other task card (including TASK-010 and TASK-011), `team/ownership.md`, or `project-state/DECISIONS_PENDING.md`.

---

## 5. Acceptance Criteria

- [ ] **Matrix completeness (manual check):** the specification contains nine distinct matrix rows: direct KMS scanout, zero-copy buffer paths, explicit synchronization, tearing control, capabilities (including `CAP_SYS_NICE`), DRM master and lease acquisition, DRM and input device access, seat management, and session switching. A reviewer confirms by reading that every row has all required fields: verification question, verification method, evidence required to pass, owner (Person A, B, or C), and status (`Unverified` at completion). A text-search count is not accepted as proof.
- [ ] **No unsupported claims:** no row or prose statement describes any matrix item as implemented, working, supported, universally required, available, or guaranteed without cited evidence.
- [ ] **Service classification:** every proposed component is labeled user-session service or system service with a justification, and the specification states that the gaming session must not run as root.
- [ ] **Privilege analysis:** the specification evaluates device-access and privilege options with explicit unverified assumptions, prescribes no specific capability grants, and does not assume DRM device access succeeds.
- [ ] **Interfaces:** the specification lists the interfaces required from Person A and the validation inputs for Person C, each with a named owner and a status such as `Requested` or `Agreed`.
- [ ] **Decision handling:** the specification states how each of DEC-001, DEC-002, and DEC-004 changes the design and marks base-specific content as provisional. No decision is recorded as made.
- [ ] **Readiness breakdown:** follow-on work is listed as titled items with dependencies and the Section 3 gate, with no task IDs assigned and no overlap with TASK-010 or TASK-011.
- [ ] **Risks and open questions:** the specification includes a risk register and a numbered open-questions list that includes the unresolved questions from Section 2.
- [ ] **No hardware claims:** neither the specification nor the handoff report states that native Linux or GPU hardware validation has occurred.
- [ ] **File-scope compliance:** `git status --short` and `git diff --name-only` show changes only to the files declared in Section 4, and there are no tracked or untracked changes under `src/`, `scripts/`, or `tests/`.
- [ ] **Links:** every repository-relative link in this card and in the specification resolves.
- [ ] `python scripts/validate_docs.py` exits with code 0.

---

## 6. Test & Verification Plan

The shell commands below are intended for the repository's Fedora WSL/Bash environment and are read-only or validation-only. Run them from the repository root. Use whichever Python interpreter that environment provides (`python` or `python3`).

```bash
# 1. Repository validation script (record the exit code and actual output)
if command -v python >/dev/null 2>&1; then
    python scripts/validate_docs.py
else
    python3 scripts/validate_docs.py
fi
echo "exit code: $?"

# 2. Confirm only declared files changed (staged, unstaged, and untracked)
git status --short
git diff --name-only
git diff --cached --name-only

# 3. Confirm nothing changed under src/, scripts/, or tests/
# (covers modified, staged, and untracked files; expected output is empty)
git status --short --untracked-files=all -- src scripts tests
```

Expected results:

- The documentation validator exits with code 0. Record the actual output verbatim in Section 8. Do not assume a particular success message unless that exact output has been observed.
- `git status --short`, `git diff --name-only`, and `git diff --cached --name-only` list only files declared in Section 4, apart from unrelated pre-existing changes, which must be identified and left untouched.
- The command in step 3 produces no output.

Manual review checklist (record the result in Section 8):

- [ ] A reader counts the matrix rows and confirms there are nine distinct rows, each with all required fields filled in.
- [ ] A reader confirms no row or paragraph claims implemented, verified, universally required, or guaranteed behavior.
- [ ] Person A confirms the platform and boot/session interface entries are accurate.
- [ ] Person C confirms the evidence requirements and the VM-versus-native-hardware split are accurate.
- [ ] A reader confirms nothing states that native Linux hardware testing has occurred.
- [ ] All links were checked and resolve.

---

## 7. Risks & Rollback Plan

- **Risk: specification built on unapproved decisions.** DEC-001, DEC-002, and DEC-004 are pending, so base-specific content may need rework. *Mitigation:* mark such content provisional and keep it in clearly labeled sections.
- **Risk: privilege and device-access assumptions are wrong.** Whether an unprivileged session can obtain DRM master or lease, device access, or any needed capability depends on the chosen base and seat-management arrangement. *Mitigation:* present options with unverified assumptions only, and carry them as evidence requirements in the matrix.
- **Risk: scope drift into implementation.** Draft unit files or wrappers could be added as "examples". *Mitigation:* the declared-files list and the `src/`, `scripts/`, and `tests/` check in Section 6 forbid them.
- **Risk: overlap or numbering conflict with `origin/demo`.** TASK-010 and TASK-011 are unmerged and may later collide with this card or its follow-on items. *Mitigation:* no task IDs are assigned to follow-on items, and those cards are not touched.
- **Risk: unverifiable graphics requirements.** Direct scanout, zero-copy, explicit synchronization, and tearing control depend on hardware, driver, and compositor behavior that a VM may not reproduce. *Mitigation:* the matrix records which checks may need native Linux hardware and leaves them `Unverified` until Person C's validation produces evidence.
- **Risk: mixing this task's changes with other work in tracked files.** `PROJECT-STATUS.md` and `AGENT_GRAPHICS.md` are tracked and committed, and the working tree was clean before this card was created. If `PROJECT-STATUS.md` is edited, later edits by others could end up in the same diff. *Mitigation:* keep the `PROJECT-STATUS.md` edit minimal, do not edit `AGENT_GRAPHICS.md`, and use the inspect-first rollback below.

### Rollback Procedure (inspect before any change; never restore or delete blindly)

1. Review the full working-tree state first.

   ```bash
   git status --short
   ```

2. For `PROJECT-STATUS.md` (tracked), inspect its diff before acting.

   ```bash
   git diff -- PROJECT-STATUS.md
   ```

   - If the diff consists exclusively of this task's tracking entry and no other work would be lost, restore the file:

     ```bash
     git restore -- PROJECT-STATUS.md
     ```

   - If the diff includes anything else, do not restore the file. Edit it by hand to remove only this task's entry.

3. For the task card and specification, inspect Git status and the file contents or relevant diff first. Remove a file only after confirming it belongs exclusively to TASK-012 and contains no unrelated work. Do not assume either file is untracked. If a file is tracked, staged, or committed, inspect the exact changes and use a targeted, reviewed reversal rather than deleting it blindly. Never remove or overwrite unrelated work.

   If a task-created file is confirmed safe to remove and is untracked, remove it individually after reviewing the path:

   ```bash
   rm -i -- plans/task-breakdowns/TASK-012-gamescope-session.md
   rm -i -- docs/architecture/gamescope-session-spec.md
   ```

   Run only the command for the file confirmed safe to remove. Do not use bulk or recursive cleanup commands such as `git clean` or `git reset --hard`.

4. If the changes were already committed and the commit contains only this task's changes, revert that commit:

   ```bash
   git revert <commit-sha>
   ```

   If the commit includes unrelated work, revert only the relevant changes by hand instead.

5. Run `git status --short` again and confirm the working tree matches the state before this task, apart from unrelated pre-existing changes. Do not switch, merge, or rebase branches as part of rollback.

---

## 8. Completion & Handoff Report

*(To be filled out by the executor upon completion, after actual validation has been run.)*

- **Completed Date**: YYYY-MM-DD
- **Executor**: [Name/Agent]
- **Evidence Produced**: [Paste test output and exit code]
- **Blockers Encountered**: [None or list. Record any unmet Section 3 gate conditions here.]
- **Next Task Recommended**: Follow-on task title; task ID to be assigned by the project lead.
