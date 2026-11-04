#!/usr/bin/env python3
"""
validate_docs.py - THELKA OS Repository Scaffolding & Link Validator
Verifies that all required architecture documents, ADRs, policies, and
scaffolding files exist, are non-empty, and contain valid relative links.
Strictly non-destructive; runs in any standard Python 3.10+ environment.
"""

import os
import sys
import re
from pathlib import Path

REQUIRED_FILES = [
    # Root files
    "README.md",
    "CONTRIBUTING.md",
    "AGENTS.md",
    "SECURITY.md",
    ".gitignore",
    ".editorconfig",

    # docs/vision/
    "docs/vision/README.md",
    "docs/vision/product-vision.md",
    "docs/vision/success-metrics.md",

    # docs/architecture/
    "docs/architecture/README.md",
    "docs/architecture/system-overview.md",
    "docs/architecture/component-map.md",
    "docs/architecture/threat-model.md",
    "docs/architecture/adr/README.md",
    "docs/architecture/adr/0001-initial-platform.md",
    "docs/architecture/adr/0002-update-mechanism.md",
    "docs/architecture/adr/0003-upstream-base-image.md",
    "docs/architecture/adr/0004-kernel-policy.md",

    # docs/learning/
    "docs/learning/README.md",
    "docs/learning/os-fundamentals.md",

    # docs/testing/
    "docs/testing/README.md",
    "docs/testing/test-strategy.md",
    "docs/testing/hardware-matrix.md",

    # docs/operations/
    "docs/operations/README.md",
    "docs/operations/build-guide.md",
    "docs/operations/recovery-guide.md",
    "docs/operations/release-process.md",

    # team/
    "team/README.md",
    "team/roles.md",
    "team/ownership.md",
    "team/handoff-rules.md",

    # project-state/
    "project-state/README.md",
    "project-state/CURRENT_STATE.md",
    "project-state/ROADMAP.md",
    "project-state/RISKS.md",
    "project-state/DECISIONS_PENDING.md",

    # plans/
    "plans/README.md",
    "plans/milestones/README.md",
    "plans/milestones/M0-foundation-scaffold.md",
    "plans/milestones/M1-minimal-image-prototype.md",
    "plans/task-breakdowns/README.md",
    "plans/task-breakdowns/TASK-TEMPLATE.md",
    "plans/task-breakdowns/TASK-010-minimal-container-recipe.md",
    "plans/task-breakdowns/TASK-011-vm-smoke-test-runner.md",
    "plans/task-breakdowns/TASK-012-ci-container-build-workflow.md",

    # research/
    "research/README.md",
    "research/foundational-os-comparison.md",
    "research/anti-cheat-landscape.md",
    "research/graphics-and-display-stack.md",
    "research/cpu-gpu-optimization.md",
    "research/licensing-and-redistribution.md",

    # src/
    "src/README.md",
    "src/images/README.md",
    "src/images/Containerfile.base",

    # scripts/
    "scripts/README.md",
    "scripts/validate_docs.py",

    # tests/
    "tests/README.md",
    "tests/unit/README.md",
    "tests/unit/test_validate_docs.py",
    "tests/integration/README.md",
    "tests/integration/vm-boot-test.sh",

    # .github/
    ".github/CODEOWNERS",
    ".github/pull_request_template.md",
    ".github/ISSUE_TEMPLATE/bug_report.md",
    ".github/ISSUE_TEMPLATE/feature_request.md",
    ".github/ISSUE_TEMPLATE/research_task.md",
    ".github/workflows/validate-docs.yml",
    ".github/workflows/build-container-test.yml",
]

SECRET_PATTERNS = [
    re.compile(r"-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----"),
    re.compile(r"ghp_[a-zA-Z0-9]{36}"),
    re.compile(r"AKIA[0-9A-Z]{16}"),
]

LINK_REGEX = re.compile(r"\[([^\]]+)\]\(([^)]+)\)")
DRIVE_LETTER_REGEX = re.compile(r"^[a-zA-Z]:")


def get_repo_root() -> Path:
    """Resolve repository root relative to this script."""
    return Path(__file__).resolve().parent.parent


def validate_scaffold(repo_root: Path, required_files: list[str] | None = None) -> tuple[int, list[str]]:
    """Check that all required files exist and are non-empty."""
    errors = []
    checked = 0
    file_list = required_files if required_files is not None else REQUIRED_FILES
    for rel_path in file_list:
        target = repo_root / rel_path
        checked += 1
        if not target.exists():
            errors.append(f"Missing required file: {rel_path}")
        elif target.is_file() and target.stat().st_size < 10:
            errors.append(f"File is unexpectedly empty (<10 bytes): {rel_path}")
    return checked, errors


def resolve_markdown_link(md_file: Path, link_target: str, repo_root: Path) -> tuple[Path | None, str | None]:
    """
    Resolve markdown link target safely.
    Handles:
    - Skipping external schemas (http, https, mailto, anchor only)
    - Detecting prohibited hardcoded host absolute paths (file://, drive letters)
    - Resolving repo-root-relative links (/docs/...) against repo_root
    - Resolving document-relative links (../docs/...) against md_file.parent
    Returns (resolved_path, error_message).
    """
    raw_target = link_target.strip()
    if raw_target.startswith(("http://", "https://", "mailto:", "#")):
        return None, None

    clean_target = raw_target.split("#")[0].split("?")[0]
    if not clean_target:
        return None, None

    # Check for hardcoded host absolute paths
    if clean_target.startswith("file://") or DRIVE_LETTER_REGEX.match(clean_target):
        return None, f"Prohibited hardcoded host absolute path: '{link_target}'"

    # Repo-root-relative link (/docs/...)
    if clean_target.startswith(("/", "\\")):
        rel_clean = clean_target.lstrip("/\\")
        resolved = (repo_root / rel_clean).resolve()
    else:
        # Document-relative link
        resolved = (md_file.parent / clean_target).resolve()

    return resolved, None


def validate_markdown_links(repo_root: Path) -> tuple[int, list[str]]:
    """Validate relative markdown links inside all .md files in the repository."""
    errors = []
    links_checked = 0

    for md_file in repo_root.rglob("*.md"):
        # Ignore git or cache directories
        if any(part.startswith(".") for part in md_file.parts):
            continue

        try:
            content = md_file.read_text(encoding="utf-8")
        except Exception as e:
            errors.append(f"Cannot read {md_file.relative_to(repo_root)}: {e}")
            continue

        for match in LINK_REGEX.finditer(content):
            link_text, link_target = match.groups()
            link_target = link_target.strip()

            # Skip external links, anchors, or mailto
            if link_target.startswith(("http://", "https://", "mailto:", "#")):
                continue

            resolved_target, err = resolve_markdown_link(md_file, link_target, repo_root)
            if err:
                rel_source = md_file.relative_to(repo_root)
                errors.append(f"Link error in {rel_source}: '[{link_text}]({link_target})' -> {err}")
                continue

            if resolved_target is None:
                continue

            links_checked += 1
            if not resolved_target.exists():
                rel_source = md_file.relative_to(repo_root)
                errors.append(
                    f"Broken link in {rel_source}: '[{link_text}]({link_target})' -> target not found: {resolved_target}"
                )

    return links_checked, errors


def check_for_secrets(repo_root: Path) -> list[str]:
    """Scan tracked text files for potential committed credentials or private keys."""
    errors = []
    for file_path in repo_root.rglob("*"):
        if file_path.is_dir() or any(part.startswith(".") and part != ".github" for part in file_path.parts):
            continue

        if file_path.suffix in [".md", ".py", ".sh", ".yml", ".yaml", ".txt"]:
            try:
                content = file_path.read_text(encoding="utf-8", errors="ignore")
            except Exception:
                continue

            for pattern in SECRET_PATTERNS:
                if pattern.search(content):
                    rel = file_path.relative_to(repo_root)
                    errors.append(f"Security Alert: Potential secret pattern matched in {rel}")
    return errors


def main() -> int:
    repo_root = get_repo_root()
    print("=" * 70)
    print("THELKA OS Engineering Repository Scaffolding & Link Validator")
    print(f"Repository Root: {repo_root}")
    print("=" * 70)

    total_errors = []

    # 1. Scaffold Check
    print("\n[1/3] Checking required scaffolding files...")
    files_checked, scaffold_errors = validate_scaffold(repo_root)
    print(f"Checked {files_checked} required files.")
    if scaffold_errors:
        print(f"FAILED: {len(scaffold_errors)} scaffold errors found.")
        total_errors.extend(scaffold_errors)
    else:
        print("PASSED: All required scaffolding files exist and are non-empty.")

    # 2. Markdown Link Check
    print("\n[2/3] Checking relative markdown links...")
    links_checked, link_errors = validate_markdown_links(repo_root)
    print(f"Checked {links_checked} internal markdown links.")
    if link_errors:
        print(f"FAILED: {len(link_errors)} broken links found.")
        total_errors.extend(link_errors)
    else:
        print("PASSED: All internal markdown links resolve successfully.")

    # 3. Secret Pattern Scan
    print("\n[3/3] Scanning for accidental secrets or credentials...")
    secret_errors = check_for_secrets(repo_root)
    if secret_errors:
        print(f"FAILED: {len(secret_errors)} potential credential leaks detected.")
        total_errors.extend(secret_errors)
    else:
        print("PASSED: No secrets or private keys detected.")

    # Summary
    print("\n" + "=" * 70)
    if total_errors:
        print(f"VALIDATION FAILED with {len(total_errors)} issue(s):")
        for err in total_errors:
            print(f"  - {err}")
        print("=" * 70)
        return 1

    print("VALIDATION SUCCESS: Repository scaffolding and link integrity verified!")
    print("=" * 70)
    return 0


if __name__ == "__main__":
    sys.exit(main())
