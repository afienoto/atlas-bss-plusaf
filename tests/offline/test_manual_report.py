"""Run the local command against tab-separated rows and journal excerpts."""
import json
from decimal import Decimal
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


def run_report(rows, *args):
    result = subprocess.run(
        [sys.executable, "-I", "-B", str(ROOT / "offline/manual_report.py"), *args],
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


def window(time, amount, label="travel and other activities", shares=(60, 10, 30)):
    a, b, c = shares
    return (f"{time}  10 minutes: {amount} honey, "
            f"{a}% in the field, {b}% converting, {c}% {label}")


class JournalReport(unittest.TestCase):
    def test_marker_and_passive_events(self):
        lines = [window("12:10:00", "8B"), "12:10:33  Stopped farming",
                 "12:11:00  Scorching Star started", "12:12:00  [after stop] Precision x10",
                 window("12:20:00", "70B")]
        data = run_report(lines, "--journal")
        self.assertEqual(data, {
            "reportedMinutes": 10, "displayedHoneyB": "8", "nominalBPerHour": "48",
            "lastExplicitMarker": "stopped", "skippedDuplicates": 0,
            "skippedAfterStop": 1, "invalidSummaries": 0,
        })

    def test_restart_and_midnight(self):
        lines = ["\ufeff23:31:00  Started farming", window("23:41:00", "250M", "on the way"),
                 "23:44:00  Stopped farming", "23:57:00  Started farming",
                 window("00:07:01", "1.2T")]
        data = run_report(lines * 3, "--journal")
        self.assertEqual(data["reportedMinutes"], 20)
        self.assertEqual(data["displayedHoneyB"], "1200.25")
        self.assertEqual(data["nominalBPerHour"], "3600.75")
        self.assertEqual(data["skippedDuplicates"], 4)
        self.assertEqual(data["lastExplicitMarker"], "started")

    def test_compressed_markers_and_pasted_copy(self):
        lines = ["12:00:00  Stopped farming  x2", window("12:10:00", "70B"),
                 "12:10:01  Started farming  x10", window("12:20:01", "2B")]
        data = run_report(lines * 2, "--journal")
        self.assertEqual(data["lastExplicitMarker"], "started")
        self.assertEqual(data["displayedHoneyB"], "2")
        self.assertEqual((data["skippedAfterStop"], data["skippedDuplicates"]), (1, 2))

    def test_mobile_copy_spacing_and_utf8_signatures(self):
        lines = ["\ufeff12:00:00  Stopped farming x3", window("12:10:00", "5B"),
                 "12:10:01\tStarted farming\tx12", window("12:20:01", "8B")]
        data = run_report(lines + ["  " + lines[0]] + lines[1:], "--journal")
        self.assertEqual((data["skippedAfterStop"], data["skippedDuplicates"]), (1, 2))
        self.assertEqual(data["displayedHoneyB"], "8")

    def test_boundaries_in_the_same_second_keep_input_order(self):
        start, stop = "12:00:00  Started farming", "12:00:00  Stopped farming"
        for marks, value in (([start, stop, start], "3"), ([stop, start, stop], None)):
            with self.subTest(marks=marks):
                data = run_report((marks + [window("12:10:00", "3B")]) * 2, "--journal")
                self.assertEqual(data["displayedHoneyB"], value)
                self.assertEqual(data["skippedDuplicates"], 1)

    def test_long_forward_gap_after_midnight(self):
        lines = [window("23:45:00", "1B"), window("00:01:00", "2B"), window("13:00:00", "3B")]
        data = run_report(lines, "--journal")
        self.assertEqual(data["displayedHoneyB"], "6")
        self.assertEqual(data["reportedMinutes"], 30)

    def test_unusable_boundary_never_returns_partial_data(self):
        for marker in ("Stopped farming", "25:00:00  Stopped farming",
                       "12:60:00  Started farming", "12:00:00  Stopped farming  x0",
                       "12:00:00  Started farming  x1", "12:00:00  Stopped farming x?",
                       "12:00:00  Stopped farming x", "private-text  Stopped farming"):
            with self.subTest(marker=marker):
                with self.assertRaises(subprocess.CalledProcessError) as err:
                    run_report([window("11:50:00", "2B"), marker, window("12:10:00", "7B")], "--journal")
                self.assertEqual(err.exception.stdout, "")
                self.assertNotIn("private-text", err.exception.stderr)

    def test_invalid_clock_new_rounding_and_compressed_reports(self):
        lines = [window("24:00:00", "3B"), window("00:30:60", "4B"),
                 window("00:50:00", "9B", shares=(33, 33, 33)),
                 window("01:00:00", "2B", shares=(34, 33, 34)),
                 window("01:10:00", "4B") + "  x2", window("01:20:00", "10B")]
        data = run_report(lines, "--journal")
        self.assertEqual(data["invalidSummaries"], 5)
        self.assertEqual(data["displayedHoneyB"], "10")

    def test_no_totals_without_windows(self):
        raw = window("10:00:00", "1B").replace("  10 minutes", "  [after stop] 10 minutes")
        data = run_report([raw, "10:05:00  private-text"], "--journal")
        self.assertEqual(data["skippedAfterStop"], 1)
        self.assertIsNone(data["displayedHoneyB"])
        self.assertIsNone(data["nominalBPerHour"])
        self.assertIsNone(data["lastExplicitMarker"])
        self.assertNotIn("private-text", json.dumps(data))

    def test_legacy_rounding_and_invalid_values(self):
        lines = [window("08:00:00", "3B", "on the way", (33, 33, 33)),
                 window("08:10:00", "4B", "on the way", (17, 17, 67)),
                 window("08:20:00", "5B", shares=(101, 0, 0)),
                 window("08:30:00", "6B", shares=(0, 12, 0)),
                 window("08:40:00", "1Z"), window("08:50:00", "-8B"),
                 "09:00:00  10 minutes: private-text"]
        data = run_report(lines, "--journal")
        self.assertEqual(data["invalidSummaries"], 5)
        self.assertEqual(data["displayedHoneyB"], "7")
        self.assertEqual(data["nominalBPerHour"], "21")
        self.assertNotIn("private-text", json.dumps(data))

    def test_reported_zero_and_small_amounts(self):
        zero = run_report([window("10:00:00", "0")], "--journal")
        self.assertEqual(zero["displayedHoneyB"], "0")
        tiny = run_report([window("10:00:00", "1"), window("10:10:00", "1k")], "--journal")
        self.assertEqual(tiny["nominalBPerHour"], "0.000003003")

    def test_all_display_units(self):
        units = ("", "k", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "O", "N")
        for i, suffix in enumerate(units):
            with self.subTest(unit=suffix):
                data = run_report([window("09:10:00", "1" + suffix)], "--journal")
                value = Decimal(1000) ** (i - 3)
                self.assertEqual(Decimal(data["displayedHoneyB"]), value)
                self.assertEqual(Decimal(data["nominalBPerHour"]), 6 * value)

    def test_repeated_paste_and_unknown_start(self):
        lines = [window(f"{i // 6:02}:{(i % 6) * 10:02}:00", "2B") for i in range(144)]
        data = run_report(lines * 3, "--journal")
        self.assertEqual(data["skippedDuplicates"], 288)
        self.assertEqual(data["reportedMinutes"], 1440)
        self.assertEqual(data["displayedHoneyB"], "288")
        self.assertIsNone(data["lastExplicitMarker"])

    def test_conflicting_or_overlapping_windows(self):
        for second in ("08:00:00", "08:05:00", "07:59:00"):
            with self.subTest(second=second):
                with self.assertRaises(subprocess.CalledProcessError) as err:
                    run_report(["private-text", window("08:00:00", "1B"),
                                window(second, "2B")], "--journal")
                self.assertEqual(err.exception.stdout, "")
                self.assertNotIn("private-text", err.exception.stderr)


if __name__ == "__main__":
    unittest.main()
