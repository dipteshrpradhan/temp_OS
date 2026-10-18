# Task Definition Template (TASK-TEMPLATE.md)

Use this schema when creating a new engineering task card for humans or AI agents.

---

```markdown
# [TASK-ID]: [Imperative Task Title]

- **Status**: [Pending | In Progress | Blocked | Completed]
- **Assigned To**: [Human Name | Google Antigravity | Claude | GPT]
- **Milestone**: [M0 | M1 | M2 | M3 | M4 | M5]
- **Created Date**: YYYY-MM-DD
- **Target Completion Date**: YYYY-MM-DD

---

## 1. Scope & Functional Boundaries

### In Scope:
- [Explicitly describe what this task implements]

### Out of Scope:
- [Explicitly describe what must NOT be touched or attempted]

---

## 2. Architecture & Decision References

- Architecture Docs: [`docs/architecture/system-overview.md`](../../docs/architecture/system-overview.md)
- Relevant ADRs: [`docs/architecture/adr/0001-initial-platform.md`](../../docs/architecture/adr/0001-initial-platform.md)
- Component Boundary: [`team/ownership.md`](../../team/ownership.md)

---

## 3. Prerequisites & Dependencies

- [ ] Dependency Task: [e.g., TASK-008]
- [ ] Required Approvals: [e.g., ADR-0001 sign-off in DECISIONS_PENDING.md]

---

## 4. Declared Files in Scope

Only the following files may be created or modified:
- `path/to/target/file1.ext`
- `path/to/target/file2.ext`

---

## 5. Acceptance Criteria

- [ ] Criterion 1: [Quantifiable condition]
- [ ] Criterion 2: [Quantifiable condition]
- [ ] Automated validation passes cleanly.

---

## 6. Test & Verification Plan

```bash
# Exact non-destructive commands to run:
python scripts/validate_docs.py
```

Expected Output:
```text
Exit code: 0
All checks passed.
```

---

## 7. Risks & Rollback Plan

- **Risk**: [What could break]
- **Rollback Procedure**:
  ```bash
  git restore <files>
  # or specific reversal commands
  ```

---

## 8. Completion & Handoff Report

*(To be filled out by the executor upon completion)*
- **Completed Date**: YYYY-MM-DD
- **Executor**: [Name/Agent]
- **Evidence Produced**: [Paste test output and exit code]
- **Blockers Encountered**: [None or list]
- **Next Task Recommended**: [TASK-ID+1]
```
