# Security Policy (SECURITY.md)

THELKA OS is designed for competitive gamers, esports athletes, and performance enthusiasts. Because gaming systems frequently run untrusted third-party code, community mods, and network-connected services, security is a foundational requirement, not an afterthought.

---

## 1. Supported Versions

During the initial development and pre-release phases, security patches are applied exclusively to the `main` branch.

| Version | Status | Supported |
|---|---|---|
| Milestone 0 (Scaffolding & Architecture) | Current | Yes |
| Pre-release / Experimental Images | Future | Yes (latest commit only) |

---

## 2. Core Security Tenets

1. **Immutable Base Operating System**:
   - The root filesystem (`/usr`) is mounted strictly read-only.
   - Operating system updates are delivered as cryptographically signed OCI container images via `bootc` / OSTree.
   - Malware or misconfigured game installers cannot permanently alter base system binaries.

2. **Least Privilege & Sandboxing**:
   - Applications, game launchers, and games run unprivileged in user space.
   - Flatpak sandbox boundaries isolate untrusted game binaries from sensitive user documents and hardware configuration interfaces.
   - Privileged daemons (such as hardware performance controllers) must expose minimal, strictly typed D-Bus interfaces with authorization polkit rules.

3. **Secure Boot & Cryptographic Attestation**:
   - All production boot stages (shim loader, bootloader, kernel, initramfs) will be signed using authenticated cryptographic keys.
   - In-tree and out-of-tree kernel modules (such as NVIDIA proprietary drivers) must be signed before loading.

4. **Zero Telemetry by Default**:
   - THELKA OS collects no behavioral, keystroke, or gameplay telemetry.
   - Crash reporting and performance diagnostic logging are strictly local and opt-in only.

---

## 3. Reporting a Vulnerability

We appreciate responsible disclosure of security issues.

### Reporting Process:
1. **Do not create public GitHub issues for security vulnerabilities.**
2. Send an email to the security coordinator (contact: `security@thelka-os.internal` or via GitHub Private Vulnerability Reporting).
3. Include:
   - Detailed description of the vulnerability and attack vector.
   - Affected components, configurations, and reproduction steps.
   - Proof-of-concept (PoC) code or demonstration, if safe to provide.
4. The Security and Release Lead will acknowledge receipt within 48 hours and provide a timeline for triage and resolution.

---

## 4. Prohibited Engineering Practices

Contributors and AI agents MUST NOT:
- Disable SELinux, AppArmor, or kernel address space layout randomization (KASLR) to boost synthetic benchmarks.
- Embed hardcoded passwords, private keys, SSH keys, or cloud credentials anywhere in the repository.
- Grant arbitrary root execution permissions to user-facing utilities or game-mode scripts.
- Run build processes that require unrestricted root privileges on developer host workstations.
