#!/usr/bin/env python3
"""Regression tests for the USA P2 RAM-watch CSV analyzer."""

import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).with_name("analyze-usa-p2-ram-watch.py")
HEADER = "frame,pc,prg_bank_8k,coop_mode,address,value\n"


class AnalyzerTests(unittest.TestCase):
    def run_analyzer(self, text):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "trace.csv"
            path.write_text(text, encoding="utf-8")
            return subprocess.run(
                [sys.executable, str(SCRIPT), str(path)],
                text=True, capture_output=True, check=False,
            )

    def test_empty_trace_is_not_claimed_as_proof(self):
        result = self.run_analyzer(HEADER)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("Captured writes: 0", result.stdout)
        self.assertIn("only for the modes and paths exercised", result.stdout)

    def test_runtime_write_is_reported_as_conflict(self):
        result = self.run_analyzer(
            HEADER
            + "120,$8123,3,$01,$05E3,$A5\n"
            + "240,$C456,14,$00,$05EF,$00\n"
        )
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        self.assertIn("Captured writes: 2", result.stdout)
        self.assertIn("$05E3: 1", result.stdout)
        self.assertIn("$05EF: 1", result.stdout)
        self.assertIn("CONFLICT", result.stdout)

    def test_rejects_out_of_range_address(self):
        result = self.run_analyzer(HEADER + "1,$8000,0,$00,$05F0,$01\n")
        self.assertEqual(result.returncode, 2)
        self.assertIn("outside watched range", result.stderr)

    def test_rejects_wrong_header(self):
        result = self.run_analyzer("frame,address\n")
        self.assertEqual(result.returncode, 2)
        self.assertIn("unexpected CSV header", result.stderr)

    def test_rejects_invalid_bank_without_traceback(self):
        result = self.run_analyzer(HEADER + "1,$8000,not-a-bank,$00,$05E3,$01\n")
        self.assertEqual(result.returncode, 2)
        self.assertIn("invalid prg_bank_8k", result.stderr)
        self.assertNotIn("Traceback", result.stderr)

    def test_rejects_missing_field_without_traceback(self):
        result = self.run_analyzer(HEADER + "1,$8000,,$00,$05E3\n")
        self.assertEqual(result.returncode, 2)
        self.assertIn("invalid value", result.stderr)
        self.assertNotIn("Traceback", result.stderr)

    def test_rejects_out_of_range_bank(self):
        result = self.run_analyzer(HEADER + "1,$8000,16,$00,$05E3,$01\n")
        self.assertEqual(result.returncode, 2)
        self.assertIn("PRG bank outside 0..15", result.stderr)

    def test_rejects_truncated_bank_column(self):
        result = self.run_analyzer(HEADER + "1,$8000\\n")
        self.assertEqual(result.returncode, 2)
        self.assertIn("missing prg_bank_8k field", result.stderr)
        self.assertNotIn("Traceback", result.stderr)

    def test_rejects_extra_csv_columns(self):
        result = self.run_analyzer(HEADER + "1,$8000,0,$00,$05E3,$01,unexpected\\n")
        self.assertEqual(result.returncode, 2)
        self.assertIn("unexpected extra CSV columns", result.stderr)


if __name__ == "__main__":
    unittest.main()
