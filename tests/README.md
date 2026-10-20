# Automated Test Suites (`tests/`)

This directory contains test definitions, test runners, and verification harnesses across all tiers of the THELKA OS test pyramid.

## Subdirectories:
- [`unit/`](unit/): Fast, unprivileged unit tests for validation scripts, configuration parsers, and metadata schemas.
- [`integration/`](integration/): Multi-component integration tests and automated QEMU/KVM virtual machine smoke-test runners.

Refer to [`docs/testing/test-strategy.md`](../docs/testing/test-strategy.md) for testing guidelines and gate criteria.
