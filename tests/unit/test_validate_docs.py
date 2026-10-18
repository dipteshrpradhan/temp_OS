#!/usr/bin/env python3
"""
test_validate_docs.py - Unit Tests for validate_docs.py Validator
Tests scaffold verification, link resolution, absolute path handling, and secret scanning.
"""

import unittest
import tempfile
from pathlib import Path
import sys

# Ensure scripts directory is in sys.path
REPO_ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(REPO_ROOT / "scripts"))

from validate_docs import (
    validate_scaffold,
    resolve_markdown_link,
    check_for_secrets,
)


class TestValidateScaffold(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory()
        self.root = Path(self.temp_dir.name)

    def tearDown(self):
        self.temp_dir.cleanup()

    def test_missing_file_reported(self):
        checked, errors = validate_scaffold(self.root, required_files=["missing.md"])
        self.assertEqual(checked, 1)
        self.assertEqual(len(errors), 1)
        self.assertIn("Missing required file", errors[0])

    def test_empty_file_reported(self):
        empty_file = self.root / "empty.md"
        empty_file.write_text("tiny", encoding="utf-8")
        checked, errors = validate_scaffold(self.root, required_files=["empty.md"])
        self.assertEqual(checked, 1)
        self.assertEqual(len(errors), 1)
        self.assertIn("unexpectedly empty", errors[0])

    def test_valid_file_passes(self):
        valid_file = self.root / "valid.md"
        valid_file.write_text("# Valid Content Header\nThis is more than 10 bytes.", encoding="utf-8")
        checked, errors = validate_scaffold(self.root, required_files=["valid.md"])
        self.assertEqual(checked, 1)
        self.assertEqual(len(errors), 0)


class TestMarkdownLinkResolver(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory()
        self.root = Path(self.temp_dir.name)
        self.docs_dir = self.root / "docs"
        self.docs_dir.mkdir(parents=True)
        self.doc_file = self.docs_dir / "page.md"
        self.doc_file.write_text("# Page", encoding="utf-8")
        self.target_file = self.root / "README.md"
        self.target_file.write_text("# Readme", encoding="utf-8")

    def tearDown(self):
        self.temp_dir.cleanup()

    def test_relative_link_resolution(self):
        resolved, err = resolve_markdown_link(self.doc_file, "../README.md", self.root)
        self.assertIsNone(err)
        self.assertEqual(resolved, self.target_file.resolve())

    def test_repo_root_relative_link_resolution(self):
        resolved, err = resolve_markdown_link(self.doc_file, "/README.md", self.root)
        self.assertIsNone(err)
        self.assertEqual(resolved, self.target_file.resolve())

    def test_prohibited_file_uri_rejected(self):
        resolved, err = resolve_markdown_link(self.doc_file, "file:///c:/secret/file.md", self.root)
        self.assertIsNone(resolved)
        self.assertIsNotNone(err)
        self.assertIn("Prohibited hardcoded host absolute path", err)

    def test_prohibited_windows_drive_letter_rejected(self):
        resolved, err = resolve_markdown_link(self.doc_file, "C:/Users/file.md", self.root)
        self.assertIsNone(resolved)
        self.assertIsNotNone(err)
        self.assertIn("Prohibited hardcoded host absolute path", err)

    def test_external_links_skipped(self):
        resolved, err = resolve_markdown_link(self.doc_file, "https://github.com", self.root)
        self.assertIsNone(resolved)
        self.assertIsNone(err)

    def test_anchor_only_skipped(self):
        resolved, err = resolve_markdown_link(self.doc_file, "#section-1", self.root)
        self.assertIsNone(resolved)
        self.assertIsNone(err)


class TestSecretScanner(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory()
        self.root = Path(self.temp_dir.name)

    def tearDown(self):
        self.temp_dir.cleanup()

    def test_private_key_detected(self):
        key_file = self.root / "bad.txt"
        # Construct pattern dynamically at runtime to avoid static source scanner detection
        mock_header = "-----" + "BEGIN RSA PRIVATE KEY" + "-----"
        key_file.write_text(f"{mock_header}\nMIIEowIBAAKCAQEA...", encoding="utf-8")
        errors = check_for_secrets(self.root)
        self.assertEqual(len(errors), 1)
        self.assertIn("Security Alert", errors[0])

    def test_clean_file_passes(self):
        clean_file = self.root / "clean.md"
        clean_file.write_text("# No secrets here\nJust documentation.", encoding="utf-8")
        errors = check_for_secrets(self.root)
        self.assertEqual(len(errors), 0)


if __name__ == "__main__":
    unittest.main()
