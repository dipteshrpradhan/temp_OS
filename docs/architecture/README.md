# Architecture Documentation

This directory details the architectural topology, component boundaries, threat models, and architectural decisions governing THELKA OS.

## Documents:
- [`system-overview.md`](system-overview.md): Layered architecture from hardware and firmware through graphics compositing to user-space runtimes.
- [`component-map.md`](component-map.md): Subsystem interconnections, communication protocols, privilege levels, and sandboxing boundaries.
- [`threat-model.md`](threat-model.md): Comprehensive STRIDE threat analysis covering immutable root security, game sandboxing, Secure Boot chain of trust, and hardware telemetry.
- [`adr/`](adr/): Architecture Decision Records (ADRs) recording major irreversible design choices.
  - [`0001-initial-platform.md`](adr/0001-initial-platform.md): Selection of an image-based (`bootc` / OSTree) foundation over LFS, custom distro, or scratch OS.
