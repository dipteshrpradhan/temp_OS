# ADR 0001: Initial Platform Architecture Decision — Meta-ADR

- **Status**: Accepted (Revised 2026-10-18 — Split into sub-ADRs)
- **Date**: 2026-10-16 | **Accepted**: 2026-10-18
- **Authors**: Senior Systems Architect & Engineering Planning Lead
- **Deciders**: Arena OS Engineering Team

---

## 1. Context and Purpose

This meta-ADR establishes the high-level architectural direction for Arena OS.
Because the original single record conflated three distinct decision axes, it has been
decomposed into focused sub-ADRs that each carry their own alternatives, evidence,
and open questions.

| Sub-ADR | Topic | Status |
|---|---|---|
| [ADR 0002](0002-update-mechanism.md) | OS update mechanism (bootc vs rpm-ostree vs traditional) | Accepted (2026-10-23) |
| [ADR 0003](0003-upstream-base-image.md) | Upstream base image choice (Fedora vs Bazzite vs other) | Accepted (2026-10-23) |
| [ADR 0004](0004-kernel-policy.md) | Kernel policy (stock Fedora kernel vs custom builds) | Accepted (2026-10-23) |

---

## 2. Direction Recorded Here (Unchanged)

Arena OS will be an **image-based, atomically-updating OS** rather than a traditional
mutable Linux distribution or a from-scratch kernel project.

This direction is **accepted**. The implementation details (which upstream, which update
tool, which kernel) are deferred to ADR 0002–0004 and require sign-off before
Milestone 1 container image work is finalised.

---

## 3. Evaluation Summary

See [`research/foundational-os-comparison.md`](../../../research/foundational-os-comparison.md) for
the nine-dimension comparison that supports this direction.

> [!IMPORTANT]
> ADR 0002, ADR 0003, and ADR 0004 are in **Accepted** status (approved 2026-10-23).  
> No Milestone 1 container images should be published or promoted to Beta until all
> three are **Accepted** and recorded in [`project-state/DECISIONS_PENDING.md`](../../../project-state/DECISIONS_PENDING.md).

---

## 4. Open Questions Resolved by Sub-ADRs

1. Do we pull from Fedora Atomic directly or extend the Universal Blue / Bazzite base? → ADR 0003
2. What update tool (`bootc` vs `rpm-ostree`) will Arena OS expose to end users? → ADR 0002
3. Will we ship the stock Fedora kernel, apply a patch set, or eventually maintain a fork? → ADR 0004
