## Pull Request: THELKA OS

### 1. Associated Task or Issue
- Task ID: `TASK-XXX` or Issue: `#YYY`
- Target Milestone: [e.g. Milestone 0 / Milestone 1]

---

### 2. Summary of Changes
<!-- Provide a clear, technical summary of the changes introduced in this PR -->

---

### 3. Architecture & ADR Alignment
- [ ] Aligns with system layers defined in `docs/architecture/system-overview.md`.
- [ ] If introducing a major architectural shift, an ADR has been added or updated in `docs/architecture/adr/`.
- [ ] No security features (SELinux, Secure Boot, sandboxing) have been disabled.

---

### 4. Verification & Testing Evidence
<!-- Paste terminal command output and exit codes showing non-destructive verification -->
```bash
python scripts/validate_docs.py
```
Output:
```text
[Paste output here]
```

---

### 5. Contributor Checklist
- [ ] Code follows conventional commit standards (`feat:`, `fix:`, `docs:`, `arch:`).
- [ ] Files modified are strictly within the declared scope of the task.
- [ ] `project-state/CURRENT_STATE.md` updated if completing a milestone task.
- [ ] No secrets, private keys, or credentials committed.
