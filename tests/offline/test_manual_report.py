"""Run the real local report command against deterministic tab-separated rows."""
import json
from pathlib import Path
import subprocess
import sys
import unittest


ROOT = Path(__file__).resolve().parents[2]
PROFILE = json.loads((ROOT / "docs/red-hive-21.report.json").read_text(encoding="utf-8"))
BASE, *TOYS = [PROFILE["referenceLabel"], *PROFILE["singleToyLabels"]]
ALL = [BASE, *TOYS]


def row(toy, minutes, gross, cost, material="Red Extract", context="Comparabilă", pause=""):
    return "\t".join(map(str, (toy, minutes, gross, cost, material, context, pause)))


def run_report(rows):
    result = subprocess.run(
        [sys.executable, "-I", "-B", str(ROOT / "offline/manual_report.py")],
        input="\r\n".join(rows), text=True, encoding="utf-8",
        capture_output=True, timeout=15, check=True,
    )
    if result.stderr:
        raise AssertionError("Unexpected diagnostic output")
    return json.loads(result.stdout)


class ManualReport(unittest.TestCase):
    def test_blank(self):
        data = run_report(["", "  ", "\t\t\t\t"])
        self.assertEqual(data["complete"]["sessions"], 0)
        self.assertIsNone(data["complete"]["netBPerHour"])
        self.assertEqual(data["highestObserved"], [])
        self.assertIsNone(data["pauses"]["maxPct"])

    def test_cost_and_duration(self):
        data = run_report([row(BASE, 60, 100, 0), row(TOYS[0], 30, 60, ""),
                           row(TOYS[1], 0, 100, 0), row(BASE, "0,5", "1.25", "0,25")])
        self.assertEqual((data["missingCosts"], data["invalidRows"]), (1, 1))
        self.assertEqual(data["highestObserved"], [])
        self.assertEqual(data["complete"]["netBPerHour"], "100.17")

    def test_weighted(self):
        data = run_report([row(BASE, 60, 100, 0), row(TOYS[0], 30, 60, 10),
                           row(TOYS[0], 90, 45, 5), row(TOYS[1], 60, 10, 20, context="Stick Bug")])
        self.assertEqual(data["groups"][TOYS[0]]["netBPerHour"], "45.00")
        self.assertEqual((data["complete"]["netB"], data["comparable"]["netB"]), ("180", "190"))
        self.assertEqual(data["highestObserved"], [BASE])
        self.assertEqual(data["versusReferencePct"], "0.0")

    def test_unrelated_sessions_remain_in_total(self):
        rows = [row(BASE, 60, 1, 0, context=c) for c in PROFILE["otherContextLabels"]]
        rows += [row(t, 60, 1, 0) for t in PROFILE["otherToyLabels"]]
        rows += [row(BASE, 60, 1, 0, material=m) for m in PROFILE["otherMaterialLabels"]]
        data = run_report(rows)
        self.assertEqual(data["complete"]["sessions"], len(rows))
        self.assertEqual(data["comparable"]["sessions"], 0)
        self.assertIsNone(data["versusReferencePct"])

    def test_pause_limits(self):
        data = run_report([row(BASE, 1, 1, "", pause=x) for x in ("", "bad", "-1", 0, 15, 60, 61)])
        self.assertEqual(data["pauses"], {
            "measured": 3, "invalid": 3, "medianPct": "25.0", "maxPct": "100.0",
        })
        self.assertEqual(data["complete"]["sessions"], 0)

    def test_zero_and_ties(self):
        rows = [row(TOYS[0], 1, 0, 1), row(TOYS[1], 1, 0, 0)]
        self.assertEqual(run_report(rows)["highestObserved"], [TOYS[1]])
        data = run_report([row(BASE, 1, 0, 0), row(TOYS[1], 1, 0, 0)])
        self.assertEqual(data["highestObserved"], [BASE, TOYS[1]])
        self.assertIsNone(data["versusReferencePct"])
        losses = run_report([row(TOYS[0], 1, 0, 1), row(TOYS[1], 1, "1.00001", 2)])
        self.assertEqual(losses["highestObserved"], TOYS[:2])

    def test_no_unknown_text_echo(self):
        rows = [row("private-text", 1, 2, 0)]
        rows += [row(BASE, 1, v, 0) for v in ("NaN", "inf", "1e10", "=4+2", "-2", "1" * 100)]
        rows += ["private-text", "\t".join(["private-text"] * 9)]
        data = run_report(rows)
        self.assertEqual(data["invalidRows"], 8)
        self.assertEqual(data["complete"]["sessions"], 1)
        self.assertNotIn("private-text", json.dumps(data))

    def test_all_rows_and_long_run(self):
        rows = [row(ALL[i % 5], 60, 100 + i % 5, 1, pause=i * 60) for i in range(60)]
        for repeats in (1, 100):
            data = run_report(rows * repeats)
            self.assertEqual(data["groups"][BASE]["sessions"], 12 * repeats)
            self.assertEqual(data["comparable"]["netBPerHour"], "101.00")
            self.assertEqual(data["complete"]["netB"], str(6060 * repeats))
            self.assertEqual(data["highestObserved"], TOYS[-1:])
            self.assertEqual(data["pauses"]["maxPct"], "98.3")
            self.assertEqual(data["pauses"]["medianPct"], "49.2")

    def test_comparison(self):
        data = run_report(["\ufeff" + row(BASE, 60, 100, 0), row(TOYS[0].lower(), 30, 60, 0)])
        self.assertEqual(data["versusReferencePct"], "20.0")

    def test_bad_encoding_stops_without_partial_summary(self):
        result = subprocess.run(
            [sys.executable, "-I", "-B", str(ROOT / "offline/manual_report.py")],
            input=row(BASE, 1, 5, 0).encode() + b"\nprivate-text\xff",
            capture_output=True, timeout=15,
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(result.stdout, b"")
        self.assertNotIn(b"private-text", result.stderr)


if __name__ == "__main__":
    unittest.main()
