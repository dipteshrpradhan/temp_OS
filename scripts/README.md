# Automation Scripts (`scripts/`)

This directory contains developer automation, repository health checks, and non-destructive validation tools for THELKA OS.

> [!IMPORTANT]
> All scripts located here must be **non-destructive**, execute without root privileges, and avoid making persistent changes to the host operating system.

## Utilities:
- [`validate_docs.py`](validate_docs.py): Validates repository scaffolding integrity, checks that required markdown files exist and are non-empty, checks that internal relative markdown links resolve, and verifies that no credentials or forbidden patterns are present.
