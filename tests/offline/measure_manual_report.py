"""Check pause statistics against exact fractions and measure both streaming readers offline."""
from decimal import Decimal, getcontext
from fractions import Fraction
import gc
from itertools import chain, repeat
import json
from pathlib import Path
from random import Random
import runpy
from statistics import median
from time import process_time
import tracemalloc


ROOT = Path(__file__).resolve().parents[2]


def percent(ratio):
    scaled = ratio * 1000 + Fraction(1, 2)
    return Decimal(scaled.numerator // scaled.denominator).scaleb(-1)


def verify(pauses):
    rng = Random(407)
    rows = 0
    for test in range(4000):
        actual = pauses()
        expected = []
        for _ in range(test % 60 + 1):
            minutes = Decimal(rng.randrange(1, 10**10)).scaleb(-rng.randrange(7))
            duration = minutes * 60
            if test % 3 == 0:
                seconds = rng.randrange(10001) * duration / 10000
            elif test % 3 == 1:
                # Include exact ties at display rounding boundaries.
                seconds = (2 * rng.randrange(1000) + 1) * duration / 2000
            else:
                seconds = Decimal(rng.randrange(int(duration) + 1))
            actual.add(minutes, seconds)
            expected.append(Fraction(seconds) / Fraction(duration))
        report = actual.report()
        assert report["medianPct"] == percent(median(expected))
        assert report["maxPct"] == percent(max(expected))
        assert report["measured"] == len(expected)
        assert len(actual.bands) <= 1001
        rows += len(expected)
    print(f"Exact median and maximum verified on 4,000 sets, {rows:,} measurements")


def measure(summarize, profile, size):
    def records():
        for i in range(size):
            yield f"Fără jucării\t2000\t2\t1\tRed Extract\tComparabilă\t{(i * 6997) % 120001}\n"

    # Measure CPU and Python allocation separately. This excludes input file buffering.
    gc.collect()
    start = process_time()
    result = summarize(records(), profile)
    elapsed = process_time() - start
    gc.collect()
    tracemalloc.start()
    repeated = summarize(records(), profile)
    peak = tracemalloc.get_traced_memory()[1]
    tracemalloc.stop()
    assert result == repeated
    assert result["pauses"]["measured"] == result["complete"]["sessions"] == size
    print(f"{size:,} rows | {elapsed:.4f} CPU s | {peak / 1024:.2f} KiB peak")


def measure_journal(journal_report):
    def window(clock, value):
        return f"{clock} 10 minutes: {value}B honey, 60% in the field, 10% converting, 30% on the way"

    lines = (
        "23:40:00 Started farming", window("23:50:00", 5), "23:50:00 60 FPS, froze 0 times",
        "23:55:00 Unrecognized message", window("00:00:00", 6), "00:00:00 60 FPS, froze 1 time",
        "00:01:00 Stopped after 1 hour, like you chose on Home", "00:01:00 Stopped farming",
        window("00:11:00", 4), "00:11:00 60 FPS, froze 9 times", "00:12:00 Passive event", "",
    )
    copies = 10000
    gc.collect()
    tracemalloc.start()
    data = journal_report(chain.from_iterable(repeat(lines, copies)), coverage=True)
    peak = tracemalloc.get_traced_memory()[1]
    tracemalloc.stop()
    assert data["skippedDuplicates"] == 3 * (copies - 1)
    assert data["displayedHoneyB"] == "11" and data["reportedMinutes"] == 20
    assert data["skippedAfterStop"] == data["coverage"]["reportedFreezes"] == 1
    assert data["coverage"]["lastReportToStopSeconds"] == 60
    assert data["coverage"]["lastStopToLastEntrySeconds"] == 660
    assert peak < 2 * 1024 * 1024, "Repeated excerpts should not be retained"
    print(f"{len(lines) * copies:,} journal lines across midnight | {peak / 1024:.2f} KiB peak")


if __name__ == "__main__":
    getcontext().prec = 56
    module = runpy.run_path(str(ROOT / "offline/manual_report.py"))
    settings = json.loads(module["PROFILE"].read_text(encoding="utf-8-sig"), object_pairs_hook=module["unique_fields"])
    verify(module["Pauses"])
    for rows in (1000, 30000, 120001):
        measure(module["summarize"], settings, rows)
    measure_journal(module["journal_report"])
