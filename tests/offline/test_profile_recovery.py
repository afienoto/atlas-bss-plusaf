"""Exercise the actual CLI against temporary files, including failing and competing writers."""
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import shutil
import stat
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[2]
CLI = ROOT / "offline/manual_report.py"
PROFILE = json.loads((ROOT / "docs/red-hive-21.report.json").read_bytes())
FORMAT = PROFILE["reportFormat"]
PRIVATE = "unshared-local-text"


class RecoveryTests(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = Path(folder.name)
        self.backup = self.folder / "old.json"
        self.new = self.folder / "new.json"

    def run_cli(self, *args, data=b"", cli=CLI):
        return subprocess.run(
            [sys.executable, "-I", "-B", cli, *args], cwd=self.folder,
            input=data, capture_output=True, timeout=12, check=False,
        )

    def success(self, *args, **kwargs):
        result = self.run_cli(*args, **kwargs)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stderr, b"")
        return json.loads(result.stdout)

    def failure(self, *args, **kwargs):
        result = self.run_cli(*args, **kwargs)
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(result.stdout, b"")
        self.assertNotIn(PRIVATE.encode(), result.stderr)
        self.assertNotIn(b"Traceback", result.stderr)

    def tearDown(self):
        self.assertEqual(list(self.folder.glob(".plusaf-*")), [])

    def test_factory_matches_shipped_profile_even_with_corrupt_default(self):
        local = self.folder / "offline"
        local.mkdir()
        shutil.copyfile(CLI, local / CLI.name)
        shutil.copytree(CLI.parent / "plusaf_reports", local / "plusaf_reports")
        default = self.folder / "docs/red-hive-21.report.json"
        default.parent.mkdir()
        default.write_text(PRIVATE, encoding="utf-8")
        self.failure("--check-profile", cli=local / CLI.name)
        info = self.success("--recover-profile", self.new, cli=local / CLI.name)
        self.assertEqual(info, {"reportFormat": FORMAT, "created": True})
        self.assertEqual(json.loads(self.new.read_bytes()), PROFILE)
        self.assertEqual(default.read_text(encoding="utf-8"), PRIVATE)
        self.assertEqual(self.success("--profile", self.new, "--check-profile"),
                         {"reportFormat": FORMAT, "valid": True})
        if os.name == "posix":
            self.assertEqual(stat.S_IMODE(self.new.stat().st_mode) & 0o077, 0)

    def test_valid_custom_backup_is_usable_and_unchanged(self):
        values = dict(PROFILE, referenceLabel="Măsurătoare", profileLabel=PRIVATE)
        payload = json.dumps(values).encode("utf-8")
        self.backup.write_bytes(b"\xef\xbb\xbf" + payload)
        checked = self.success("--profile", self.backup, "--check-profile", data=b"\xff")
        self.assertEqual(checked, {"reportFormat": FORMAT, "valid": True})
        saved = self.success("--recover-profile", self.new, "--profile", self.backup)
        self.assertEqual(saved, {"reportFormat": FORMAT, "created": True})
        self.assertEqual(json.loads(self.new.read_bytes()), values)
        self.assertEqual(self.backup.read_bytes(), b"\xef\xbb\xbf" + payload)
        row = "Măsurătoare\t15\t3\t1\tRed Extract\tComparabilă\n".encode()
        result = self.success("--profile", self.new, data=row)
        self.assertEqual(result["comparable"]["netBPerHour"], "8.00")

    def test_no_overwrite_or_in_place_repair(self):
        self.backup.write_bytes(json.dumps(PROFILE).encode())
        self.new.write_bytes(b"\x00\xff")
        files = {p: p.read_bytes() for p in (self.backup, self.new)}
        for dest in (self.new, self.backup, self.folder, self.folder / PRIVATE / "missing.json"):
            self.failure("--profile", self.backup, "--recover-profile", dest)
        for file, original in files.items():
            self.assertEqual(file.read_bytes(), original)

    @unittest.skipUnless(os.name == "posix", "POSIX file semantics")
    def test_live_and_dangling_symlinks_are_never_replaced(self):
        self.backup.write_bytes(json.dumps(PROFILE).encode())
        self.new.symlink_to(self.backup)
        self.failure("--recover-profile", self.new)
        self.assertEqual(json.loads(self.backup.read_bytes()), PROFILE)
        self.backup.unlink()
        self.failure("--recover-profile", self.new)
        self.assertTrue(self.new.is_symlink())
        self.assertFalse(self.backup.exists())

    @unittest.skipUnless(hasattr(os, "mkfifo"), "requires a real FIFO")
    def test_pipe_does_not_hang(self):
        os.mkfifo(self.backup)
        self.failure("--profile", self.backup, "--check-profile")

    def test_competing_writers_create_one_complete_file(self):
        with ThreadPoolExecutor(max_workers=4) as pool:
            runs = list(pool.map(lambda _: self.run_cli("--recover-profile", self.new), range(4)))
        self.assertEqual(sum(run.returncode == 0 for run in runs), 1)
        for run in runs:
            if run.returncode:
                self.assertEqual(run.stdout, b"")
                self.assertIn(b"Destination exists", run.stderr)
        self.assertEqual(json.loads(self.new.read_bytes()), PROFILE)

    def test_untrusted_backup_fails_without_disclosure_or_partial_files(self):
        valid = json.dumps(PROFILE).encode()
        invalid = [
            b"", b"\xff", valid[:-1], valid + b" " * 65536,
            b"[" * 1300 + b"]" * 1300,
            valid.replace(b'"netRate":', b'"netRate": null, "netRate":'),
            json.dumps(dict(PROFILE, token=PRIVATE)).encode(),
            json.dumps(dict(PROFILE, profileLabel=PRIVATE * 20)).encode(),
            json.dumps(dict(PROFILE, profileLabel="\ud800")).encode(),
            json.dumps(dict(PROFILE, singleToyLabels=[str(i) for i in range(129)])).encode(),
            json.dumps(dict(PROFILE, observationUnits={"sessionDuration": PRIVATE})).encode(),
        ]
        for index, raw in enumerate(invalid):
            with self.subTest(case=index):
                self.backup.write_bytes(raw)
                self.failure("--profile", self.backup, "--recover-profile", self.new)
                self.assertFalse(self.new.exists())
                self.assertEqual(self.backup.read_bytes(), raw)
        self.backup.unlink()
        self.failure("--profile", self.backup, "--recover-profile", self.new)
        self.assertFalse(self.new.exists())

    def test_input_size_limits_are_inclusive_and_no_partial_output(self):
        valid = json.dumps(PROFILE).encode()
        self.backup.write_bytes(valid.ljust(65536))
        self.success("--check-profile", "--profile", self.backup)
        for opts in ((), ("--journal", "--coverage")):
            self.success(*opts, data=b"a" * 65536 + b"\r\n")
            for ending in (b"", b"\n"):
                self.failure(*opts, data=b"first line\n" + PRIVATE.encode() + b"a" * 65536 + ending)
        row = "A" + "\u0301\u0327" * 30000 + "\t5\t3\t1\tRed Extract\tComparabilă\n"
        data = self.success(data=row.encode())
        self.assertEqual(data["complete"]["sessions"], 1)
        self.assertEqual(data["comparable"]["sessions"], 0)

    def test_disjoint_modes_and_unknown_options(self):
        for args in (("--journal", "--profile", PRIVATE), ("--coverage", "--check-profile"),
                     ("--journal", "--recover-profile", self.new), ("--recover", self.new),
                     ("--check-profile", "--recover-profile", self.new), ("--unexpected", PRIVATE)):
            self.failure(*args)
            self.assertFalse(self.new.exists())


if __name__ == "__main__":
    unittest.main()
