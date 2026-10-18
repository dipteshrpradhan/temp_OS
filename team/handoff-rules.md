# Task Handoff Protocol: Humans & AI Agents

> **Objective**: Maintain lossless context, absolute technical accuracy, and zero file contention across multi-turn human engineering sessions and AI agent collaborations.

---

## 1. The Core Handoff Contract

Every unit of work—whether assigned to a human developer, Google Antigravity, Claude, or GPT—must be initiated and completed according to this contract.

```text
               ┌────────────────────────────────────────────────────────┐
               │ 1. Read CURRENT_STATE.md & Architecture References     │
               └──────────────────────────┬─────────────────────────────┘
                                          │
                                          ▼
               ┌────────────────────────────────────────────────────────┐
               │ 2. Claim Task ID & Declare Files-In-Scope              │
               └──────────────────────────┬─────────────────────────────┘
                                          │
                                          ▼
               ┌────────────────────────────────────────────────────────┐
               │ 3. Execute Isolated Changes (Zero Contention)          │
               └──────────────────────────┬─────────────────────────────┘
                                          │
                                          ▼
               ┌────────────────────────────────────────────────────────┐
               │ 4. Run Verification & Record Tangible Evidence         │
               └──────────────────────────┬─────────────────────────────┘
                                          │
                                          ▼
               ┌────────────────────────────────────────────────────────┐
               │ 5. Update CURRENT_STATE.md & Submit Handoff Report     │
               └────────────────────────────────────────────────────────┘
```

---

## 2. Required Elements in Every Task Card

Every task in [`plans/task-breakdowns/`](../plans/task-breakdowns/) must contain:

1. **Unique Task ID**: e.g., `TASK-014`.
2. **Clear Scope & Objective**: Plain-language description of what is implemented and what is excluded.
3. **Architecture References**: Explicit links to relevant ADRs and architecture docs.
4. **Prerequisites & Dependencies**: Preceding tasks that must be verified first.
5. **Declared Files in Scope**: Exhaustive list of paths allowed to be created or modified.
6. **Acceptance Criteria**: Measurable, testable conditions for completion.
7. **Verification Plan**: Exact commands to run and expected outputs.
8. **Risks & Rollback Plan**: Specific instructions to revert changes if verification fails.
9. **Final Handoff Report**: Structured summary for the incoming engineer or agent.

---

## 3. Concurrency & Anti-Collision Rules

1. **Exclusive File Scope**: No two agents (or an agent and a human) may edit the same file concurrently.
2. **Ground Truth Lock**: An agent must check [`project-state/CURRENT_STATE.md`](../project-state/CURRENT_STATE.md) to ensure no other active task is modifying the target directory.
3. **Branch Isolation**: When working concurrently, agents must operate on isolated git feature branches (`feature/<task-id>-*`).

---

## 4. Verification Evidence & Anti-Hallucination Policy

> [!CAUTION]
> **The Zero-Assumption Rule**: Do not trust an agent's claim that a task passed tests without inspecting the actual terminal output and exit code.
> - An agent reporting success must include raw console output showing exit code `0`.
> - If an automated check fails, the task CANNOT be marked complete. The agent must document the error under "Current Blockers" in [`CURRENT_STATE.md`](../project-state/CURRENT_STATE.md).

---

## 5. Standard Completion Report Format

Upon task completion, the outgoing agent or human must format their report as follows:

```markdown
## Task Completion Report: [TASK-ID] - [Task Title]

- **Status**: Completed / Blocked
- **Executor**: [Agent Name / Human Name]
- **Date**: YYYY-MM-DD
- **Files Modified/Created**:
  - `path/to/file1` (Created)
  - `path/to/file2` (Modified)
- **Verification Evidence**:
  - Command: `python scripts/validate_docs.py`
  - Output: `Scaffold check passed: 42 files verified. 0 broken links.`
  - Exit Code: `0`
- **Blockers / Unresolved Questions**: [None, or list pending decisions]
- **Next Actionable Task**: [TASK-ID+1]
```
