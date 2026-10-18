# ADR 0002: OS Update Mechanism

- **Status**: Proposed (Awaiting sign-off before M1 image publication)
- **Date**: 2026-10-18
- **Authors**: Platform Engineering Lead
- **Deciders**: Arena OS Engineering Team
- **Supersedes**: Portion of ADR 0001

---

## 1. Context and Problem Statement

Arena OS images must deliver atomic, verifiable OS updates that:
- Never leave the system in a half-updated, unbootable state.
- Allow instant rollback without requiring user intervention.
- Can be cryptographically signed and verified before staging.
- Integrate into an OCI-container-native build pipeline.

Two tooling paths exist in the Fedora ecosystem:

| Tool | Description |
|---|---|
| `rpm-ostree` | Traditional OSTree management tool; ships in Fedora Atomic today. |
| `bootc` | Next-generation tool treating the OS as a standard OCI container image. |

---

## 2. Considered Options

### Option A: `rpm-ostree` (Traditional Fedora Atomic)
- Mature; ships in Silverblue / Kinoite today.
- Update unit: individual RPM packages layered on top of a base commit.
- User interface well-documented; large community knowledge base.
- **Limitation**: Image builds and distribution are not fully OCI-native; integration with
  standard container registries requires additional tooling.

### Option B: `bootc` (Bootable Containers — Red Hat / Fedora upstream)
- The entire OS is a standard OCI container image; `podman pull` and `bootc upgrade`
  are the update primitives.
- Natively integrates with GitHub Container Registry (GHCR), Quay.io, etc.
- Cryptographic signing via Cosign/Sigstore is first-class.
- `rpm-ostree` remains available on disk as a compatibility layer for package layering.
- **Status**: In active upstream development; API stabilising in Fedora 41+.
- **Risk**: Tooling is newer and some edge cases (e.g. NVIDIA signed-module
  injection post-deploy) have not yet been fully demonstrated in production.

---

## 3. Decision

**Recommended: Option B (`bootc`).**

Rationale:
1. The OCI-native model allows Arena OS to use standard container CI tooling
   (`podman build`, GitHub Actions) without privileged host access for image authoring.
2. Cosign integration provides supply-chain integrity without custom signing infrastructure.
3. The Universal Blue / Bazzite ecosystem has already validated this path in production
   for a gaming-focused audience.

> [!IMPORTANT]
> **Open Questions Requiring Human Sign-off**
> 1. Should Arena OS expose `bootc upgrade` directly to end users, or wrap it in a
>    custom update daemon / GUI that enforces pre-upgrade health checks?
> 2. Acceptable update cadence for the Stable channel: weekly, bi-weekly, or
>    triggered only by security CVEs?

---

## 4. Consequences

- **Positive**: Single OCI image artifact covers both dev/CI and deployment flows.
- **Positive**: Standard container tooling lowers onboarding friction for engineers
  familiar with Docker/Podman but not OSTree internals.
- **Negative/Risk**: `bootc` is not yet at 1.0; breaking changes may require migration
  work before the first public release.
- **Mitigation**: Pin exact `bootc` release in Containerfile; watch upstream changelog.
