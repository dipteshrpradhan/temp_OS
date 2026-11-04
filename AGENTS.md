# AI Agent Collaboration Protocol (AGENTS.md)

> **Mandatory Operating Standard for AI Coding Agents**  
> Applicable to: Google Antigravity, Anthropic Claude, OpenAI GPT, and any autonomous or semi-autonomous development agents operating in this repository.

---

## 1. Primary Operating Directive

THELKA OS is an operating system engineering initiative. Errors in OS development can result in boot failures, security regressions, bricked testing hardware, or unrecoverable system states.

Therefore, every AI agent interacting with this codebase MUST prioritize:
1. **Verifiable Correctness over Speed**: Do not guess file locations, API flags, kernel parameters, or library versions.
2. **Reversibility & Containment**: Never generate or execute destructive commands (e.g. `rm -rf`, modifying host partitions, flashing UEFI/firmware, writing raw disk blocks).
3. **Strict Truthfulness**: Never claim a test passed or a feature functions unless verifiable execution evidence is produced.
4. **Architectural Alignment**: Adhere strictly to the established Architecture Decision Records (ADRs) in [`docs/architecture/adr/`](docs/architecture/adr/).

---

## 2. Mandatory Pre-Flight Protocol (Before Modifying Anything)

Before generating code, modifying configuration, or updating tasks, every agent MUST:
1. **Read Project Ground Truth**:
   - Read [`project-state/CURRENT_STATE.md`](project-state/CURRENT_STATE.md) to understand current state, blockers, and active tasks.
   - Read [`project-state/DECISIONS_PENDING.md`](project-state/DECISIONS_PENDING.md) to verify that the task does not depend on an unapproved human decision.
2. **Check Component Scope & Ownership**:
   - Inspect [`team/ownership.md`](team/ownership.md) to identify the subsystem owner and boundary.
3. **Verify Prerequisites**:
   - Ensure all dependent tasks listed in the task description have been completed and verified.

---

## 3. Standard Task Execution Contract

Every implementation task executed by an AI agent must adhere to the standardized schema defined in [`plans/task-breakdowns/TASK-TEMPLATE.md`](plans/task-breakdowns/TASK-TEMPLATE.md):

```yaml
Task-ID: TASK-XXX
Title: Brief imperative summary
Assigned-Agent: [Google Antigravity | Claude | GPT | Human]
Scope: Explicit functional boundary
Prerequisites: [TASK-YYY, ADR-ZZZ]
Files-In-Scope:
  - path/to/file1.ext
  - path/to/file2.ext
Acceptance-Criteria:
  - Criterion 1 (measurable)
  - Criterion 2 (measurable)
Verification-Plan: Exact non-destructive commands to run
Rollback-Plan: Reversion procedure if verification fails
```

### Critical Concurrency Rule:
- **No Concurrent File Modification**: Two agents (or an agent and a human) MUST NOT modify the same file concurrently without an explicit file-locking agreement documented in [`project-state/CURRENT_STATE.md`](project-state/CURRENT_STATE.md).

---

## 4. Separation of Concerns: Planning, Implementation, Review, Verification

Work is strictly divided into four distinct phases:

```mermaid
graph LR
    P[1. Planning & Design] -->|Review & Approval| I[2. Isolated Implementation]
    I -->|Run Verification| V[3. Verification & Evidence]
    V -->|Independent Review| R[4. Review & State Update]
```

1. **Planning**: Agent produces an architectural proposal or implementation plan. Stop and await human approval for major architectural choices.
2. **Implementation**: Agent writes code or documentation strictly within `Files-In-Scope`.
3. **Verification**: Agent runs automated, non-destructive checks (`scripts/validate_docs.py`, linter, VM tests) and records stdout/stderr evidence.
4. **Independent Review & Handoff**: An agent or human reviewer verifies that acceptance criteria were met. Claims made without test evidence MUST be rejected.

---

## 5. Post-Execution Handoff Checklist

When an agent completes a task, it MUST:
1. Run local safe validation:
   ```bash
   python scripts/validate_docs.py
   ```
2. Update [`project-state/CURRENT_STATE.md`](project-state/CURRENT_STATE.md):
   - Record the completed task ID and brief summary under "Recently Completed".
   - Record verifiable evidence (e.g. exit code 0, test output).
   - Update "Current Blockers" if any blocker was encountered.
   - Update "Next Actionable Task".
3. Provide a structured handoff report covering:
   - Files created / modified.
   - Verification command executed and results.
   - Pending decisions or open questions.
   - Clear next steps for the incoming agent or human developer.

---

## 6. Prohibited Actions for AI Agents

Agents MUST NOT under any circumstances:
- **Host Storage & Partitioning (Linux & Windows)**:
  - Linux: Never execute `sudo`, `dd`, `mkfs`, `fdisk`, `parted`, `sfdisk`, `mkswap`, or write to `/dev/sd*`, `/dev/nvme*`, `/dev/vd*`.
  - Windows: Never execute `diskpart`, `format`, `bcdedit`, `bootsect`, `Mountvol`, `Set-ItemProperty`, `Clear-Disk`, `Initialize-Disk`, or raw volume modifications.
- **Destructive Deletion**:
  - Never execute recursive destructive deletions across root or user profiles (`rm -rf /`, `rm -rf ~`, `Remove-Item -Recurse -Force C:\...`, `rd /s /q`).
- **Firmware, Bootloader & Hypervisor**:
  - Never attempt to flash UEFI firmware, alter NVRAM boot variables (`efibootmgr`, `bcdedit`), or mount physical host EFI System Partitions.
- **Security & Credentials**:
  - Never commit private keys, API tokens, passwords, `.env` files, or personal identifying information.
  - Never disable system security features (SELinux, AppArmor, ASLR, Secure Boot enforcement) under the guise of "performance optimization".
- **Scope & Out-of-Tree Code**:
  - Never introduce arbitrary out-of-tree kernel modules or undocumented performance hacks without human approval and an empirical benchmark test harness.
  - Never modify files outside the declared task scope.
