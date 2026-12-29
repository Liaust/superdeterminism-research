"""Focused rejection tests for the aggregate proof audit's coverage boundary."""

import importlib.util
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

SPEC = importlib.util.spec_from_file_location("verify_all", Path(__file__).with_name("verify_all.py"))
VERIFY = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(VERIFY)


class AuditRejectionTests(unittest.TestCase):
    def test_version_pin(self):
        VERIFY.check_toolchain("Lean (version 4.35.0, x86_64-unknown-linux-gnu)",
                               "leanprover/lean4:v4.35.0\n")
        with self.assertRaises(ValueError):
            VERIFY.check_toolchain("Lean (version 4.34.0, x86_64-unknown-linux-gnu)",
                                   "leanprover/lean4:v4.35.0\n")

    def test_standard_and_axiom_free_reports(self):
        output = "'A' depends on axioms: [propext, Classical.choice, Quot.sound]\n" \
                 "'B' does not depend on any axioms\n"
        self.assertEqual(set(VERIFY.parse_audit(output, {"A", "B"})), {"A", "B"})

    def test_missing_declaration_is_rejected(self):
        with self.assertRaises(ValueError):
            VERIFY.parse_audit("'A' depends on axioms: [propext]", {"A", "B"})

    def test_unexpected_declaration_is_rejected(self):
        with self.assertRaises(ValueError):
            VERIFY.parse_audit("'A' depends on axioms: []\n'B' depends on axioms: []", {"A"})

    def test_duplicate_report_is_rejected(self):
        with self.assertRaises(ValueError):
            VERIFY.parse_audit("'A' depends on axioms: []\n'A' depends on axioms: []", {"A"})

    def test_proof_escape_axiom_is_rejected(self):
        for axiom in ("sorryAx", "Lean.ofReduceBool", "UnprovedBridge"):
            with self.subTest(axiom=axiom), self.assertRaises(ValueError):
                VERIFY.parse_audit(f"'A' depends on axioms: [{axiom}]", {"A"})

    def test_omitted_module_is_rejected(self):
        _, _, files = VERIFY.source_inventory()
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            for name in files:
                target = root / name
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes((VERIFY.ROOT / name).read_bytes())
            (root / "PathA.lean").write_text("module\npublic import PathA.FourState\n")
            with patch.object(VERIFY, "ROOT", root), self.assertRaises(ValueError):
                VERIFY.source_inventory()

    def test_extra_module_is_rejected(self):
        _, _, files = VERIFY.source_inventory()
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            for name in files:
                target = root / name
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes((VERIFY.ROOT / name).read_bytes())
            (root / "PathA/Uncovered.lean").write_text("theorem hidden : True := True.intro\n")
            with patch.object(VERIFY, "ROOT", root), self.assertRaises(ValueError):
                VERIFY.source_inventory()


if __name__ == "__main__":
    unittest.main()
