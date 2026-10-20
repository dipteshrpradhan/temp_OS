# Release Process & Versioning Policy: THELKA OS

> **Objective**: Ensure that all released THELKA OS images are reproducible, cryptographically verifiable, and thoroughly qualified before distribution to competitive gamers.

---

## 1. Versioning Scheme

THELKA OS follows **Semantic Versioning 2.0.0** (`vMAJOR.MINOR.PATCH`):

- **MAJOR**: Fundamental architectural changes, major base OS upgrades (e.g. Fedora 41 to 42 rebase), or breaking filesystem layout transitions.
- **MINOR**: New user-facing features, major graphics stack updates (Mesa major releases, NVIDIA major driver branches), or new hardware platform enablement.
- **PATCH**: Security CVE remediations, stability hotfixes, and minor performance tuning tweaks.

*Pre-release tags*: `v0.1.0-alpha.1`, `v0.2.0-beta.1`, `v1.0.0-rc.1`.

---

## 2. Release Channels

```mermaid
graph LR
    Main[Git main branch] -->|Automated Build| Canary[Canary Channel (Nightly)]
    Canary -->|Tier 3 VM Smoke Pass| Beta[Beta / Staging Channel (Weekly)]
    Beta -->|Tier 4 & 5 Hardware Validation| Stable[Stable Channel (Tournament Ready)]
```

### 1. Canary Channel (Nightly / Experimental)
- Target Audience: Core developers, automated test benches, and AI agents.
- Cadence: Built automatically on every merge to `main`.
- Validation: Passes Tier 1 (linting) and Tier 3 (automated QEMU boot test).
- Image Tag: `ghcr.io/thelka-os/thelka-os:canary`

### 2. Beta Channel (Staging)
- Target Audience: Community testers, early adopters, secondary gaming rigs.
- Cadence: Bi-weekly release.
- Validation: Validated across active hardware benches in [`docs/testing/hardware-matrix.md`](../testing/hardware-matrix.md).
- Image Tag: `ghcr.io/thelka-os/thelka-os:beta`

### 3. Stable Channel (Tournament-Grade)
- Target Audience: Professional esports competitors, LAN centers, and daily gaming rigs.
- Cadence: Monthly or quarterly cadence following rigorous soak testing.
- Validation: Zero open P0/P1 bugs, 100% pass on physical hardware matrix, zero frame-time regressions ($P_{99.9}$) in benchmark suites.
- Image Tag: `ghcr.io/thelka-os/thelka-os:v1.0.0`

---

## 3. Cryptographic Signing & Supply Chain Security

Every official THELKA OS container image and release artifact must be cryptographically signed before publication:

1. **OCI Image Signing with Cosign**:
   - Automated GitHub Actions build pipeline signs container images using Sigstore / Cosign:
     ```bash
     cosign sign --key env://COSIGN_PRIVATE_KEY ghcr.io/thelka-os/thelka-os:v1.0.0
     ```
2. **Client-Side Signature Verification**:
   - The on-device `bootc` update agent verifies the cryptographic signature against the THELKA OS public key before staging any image swap.
3. **Reproducible SBOM**:
   - Every release image generates a Software Bill of Materials (SBOM) using `syft`, cataloging exact versions of all bundled RPM packages, Mesa libraries, and kernel modules.

---

## 4. Release Qualification Checklist

Before promoting any Beta build to Stable, the Release Engineer must sign off on:
- [ ] Tier 1 Lint & Doc Validation passed (`python scripts/validate_docs.py`).
- [ ] Tier 2 Image Build succeeded without dependency layering errors.
- [ ] Tier 3 QEMU Automated VM boot and shutdown succeeded without failed units.
- [ ] Tier 4 Physical hardware matrix verified on AMD and NVIDIA reference benches.
- [ ] Tier 5 Frame pacing verification confirms zero degradation in $P_{99}$ and $P_{99.9}$.
- [ ] CVE vulnerability scan clean of unpatched Critical / High vulnerabilities (`trivy image`).
- [ ] Release notes and changelog published.
- [ ] Dual-key cryptographic signature applied.
