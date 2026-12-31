"""Summarize pasted Jurnal columns A:G or completed ten-minute reports from a saved log."""
import argparse
from dataclasses import dataclass
from decimal import Decimal, ROUND_HALF_UP, getcontext
import json
from pathlib import Path
import re
from statistics import median
import sys


PROFILE = Path(__file__).resolve().parents[1] / "docs/red-hive-21.report.json"
NUMBER = re.compile(r"[0-9]+(?:[.,][0-9]+)?")


def amount(cell):
    if len(cell) <= 16 and NUMBER.fullmatch(cell):
        return Decimal(cell.replace(",", "."))
    return None


def rounded(value, unit="0.01"):
    result = value.quantize(Decimal(unit), rounding=ROUND_HALF_UP)
    return result if result else abs(result)


@dataclass
class Total:
    sessions: int = 0
    minutes: Decimal = Decimal(0)
    net: Decimal = Decimal(0)

    def add(self, minutes, net):
        self.sessions += 1
        self.minutes += minutes
        self.net += net

    def rate(self):
        return rounded(60 * self.net / self.minutes) if self.sessions else None

    def report(self):
        return {
            "sessions": self.sessions,
            "minutes": self.minutes if self.sessions else None,
            "netB": self.net if self.sessions else None,
            "netBPerHour": self.rate(),
        }


def summarize(lines, profile):
    if profile["reportFormat"] != "plusaf.manual-session.v1" or profile["observationUnits"] != {
        "earnedAndSpent": "B", "sessionDuration": "minutesIncludingPauses",
        "measuredPauses": "seconds", "netRate": "B/hour",
    }:
        raise ValueError("Unsupported reporting profile")
    reference = profile["referenceLabel"]
    names = [reference, *profile["singleToyLabels"]]
    canonical = {name.casefold(): name for name in names}
    if len(canonical) != len(names):
        raise ValueError("Duplicate group label")
    groups = {name: Total() for name in names}
    target = profile["comparisonMaterial"].casefold(), profile["comparableContext"].casefold()
    complete, comparable = Total(), Total()
    invalid = missing = bad_pauses = 0
    pauses = []
    for line in lines:
        if not line.strip():
            continue
        row = [s.strip() for s in line.rstrip("\r\n").split("\t", 7)]
        if not 4 <= len(row) <= 7:
            invalid += 1
            continue
        toy, duration, gross, cost, material, context, stopped = row + [""] * (7 - len(row))
        minutes, earned, spent = map(amount, (duration, gross, cost))
        if stopped:
            seconds = amount(stopped)
            if minutes and seconds is not None and seconds <= 60 * minutes:
                pauses.append(seconds / (60 * minutes))
            else:
                bad_pauses += 1
        if not cost:
            missing += 1
        elif not minutes or earned is None or spent is None:
            invalid += 1
        else:
            net = earned - spent
            complete.add(minutes, net)
            label = canonical.get(toy.casefold())
            if label and (material.casefold(), context.casefold()) == target:
                groups[label].add(minutes, net)
                comparable.add(minutes, net)

    rates = {name: group.rate() for name, group in groups.items() if group.sessions}
    best = max(rates.values()) if len(rates) >= 2 else None
    gain = None
    if best is not None and rates.get(reference, 0) > 0:
        gain = rounded(100 * (best / rates[reference] - 1), "0.1")
    return {
        "profile": profile["profileLabel"],
        "complete": complete.report(),
        "comparable": comparable.report(),
        "missingCosts": missing,
        "invalidRows": invalid,
        "groups": {name: group.report() for name, group in groups.items()},
        "highestObserved": [name for name, rate in rates.items() if rate == best],
        "versusReferencePct": gain,
        "pauses": {
            "measured": len(pauses), "invalid": bad_pauses,
            "medianPct": rounded(100 * median(pauses), "0.1") if pauses else None,
            "maxPct": rounded(100 * max(pauses), "0.1") if pauses else None,
        },
    }


CLOCK = re.compile(r"([01][0-9]|2[0-3]):([0-5][0-9]):([0-5][0-9])")
RECORD = re.compile(
    r"(?:(?P<clock>\S+)\s+)?"
    r"(?:(?P<mark>Started farming|Stopped farming)(?:\s+x(?P<count>\S*))?"
    r"|(?P<flag>\[after stop\] )?(?P<summary>10 minutes:.*))"
)
WINDOW = re.compile(
    r"10 minutes: ([0-9]{1,3}(?:\.[0-9]{1,2})?)([A-Za-z]{0,2}) honey, "
    r"([0-9]{1,3})% in the field, ([0-9]{1,3})% converting, "
    r"([0-9]{1,3})% (on the way|travel and other activities)"
)
# Display units from src/utils/format.luau, expressed as powers of ten relative to B.
UNITS = ("", "k", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "O", "N")
EXPONENT = {unit: i * 3 - 9 for i, unit in enumerate(UNITS)}
BOUNDARIES = {"Started farming": "started", "Stopped farming": "stopped"}


def parse_window(text):
    window = WINDOW.fullmatch(text)
    if not window or window[2] not in EXPONENT:
        return None
    shares = tuple(map(int, window.groups()[2:5]))
    # Only the older format rounded the three categories independently.
    tolerance = 1 if window[6] == "on the way" else 0
    if max(shares) > 100 or abs(sum(shares) - 100) > tolerance:
        return None
    return Decimal(window[1]).scaleb(EXPONENT[window[2]]), shares


def billions(value):
    # Keep even a single unit visible, without scientific notation.
    return format(rounded(value, "0.000000001"), "f").rstrip("0").rstrip(".")


def journal_report(lines):
    """One chronological excerpt under 24 hours. Store only numeric windows and boundary times."""
    windows, markers = {}, set()
    total = Decimal(0)
    accepted = duplicates = excluded = invalid = 0
    first = previous = last = last_window = None
    boundary = None
    for line in lines:
        if "10 minutes:" not in line and " farming" not in line:
            continue
        # An excerpt pasted twice can include a second UTF-8 signature mid-file.
        record = RECORD.fullmatch(line.strip().lstrip("\ufeff"))
        if not record:
            continue
        clock = CLOCK.fullmatch(record["clock"] or "")
        mark = BOUNDARIES.get(record["mark"])
        if mark:
            # Journal.Line compresses identical entries. A repeated boundary still applies once.
            count = record["count"]
            if not clock or (count is not None and not re.fullmatch(r"[2-9]|[1-9][0-9]+", count)):
                raise ValueError("Invalid session boundary")
        else:
            window = parse_window(record["summary"])
            if not clock or window is None:
                invalid += 1
                continue
            flagged = bool(record["flag"])
        h, m, s = map(int, clock.groups())
        stamp = h * 3600 + m * 60 + s
        if first is None:
            first = stamp
        elapsed = (stamp - first) % 86400
        if mark:
            # An older pasted marker is a duplicate. Within one second retain the original
            # sequence, including start/stop/start, even if the first and last labels match.
            if elapsed != last and (stamp, mark) in markers:
                continue
            markers.add((stamp, mark))
        else:
            if stamp in windows:
                if windows[stamp] != (window, flagged):
                    raise ValueError("Conflicting reports at the same time")
                duplicates += 1
                continue
            windows[stamp] = window, flagged

        # Clock times carry no date. Allow midnight but reject a short backward jump
        # that would otherwise look like more than half a day of missing data.
        if last is not None and (elapsed < last or (stamp < previous and elapsed - last > 43200)):
            raise ValueError("Ambiguous log order")
        previous, last = stamp, elapsed
        if mark:
            boundary = mark
        elif flagged or boundary == "stopped":
            excluded += 1
        else:
            if last_window is not None and elapsed - last_window < 600:
                raise ValueError("Overlapping reports")
            last_window = elapsed
            accepted += 1
            total += window[0]

    return {
        "reportedMinutes": accepted * 10,
        "displayedHoneyB": billions(total) if accepted else None,
        "nominalBPerHour": billions(total * 6 / accepted) if accepted else None,
        "lastExplicitMarker": boundary,
        "skippedDuplicates": duplicates,
        "skippedAfterStop": excluded,
        "invalidSummaries": invalid,
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--journal", action="store_true", help="Read a saved journal instead of TSV rows")
    args = parser.parse_args()
    getcontext().prec = 56
    sys.stdin.reconfigure(encoding="utf-8-sig")
    sys.stdout.reconfigure(encoding="utf-8")
    try:
        if args.journal:
            result = journal_report(sys.stdin)
        else:
            profile = json.loads(PROFILE.read_text(encoding="utf-8"))
            result = summarize(sys.stdin, profile)
    except (OSError, ValueError, KeyError, TypeError, AttributeError):
        if args.journal:
            raise SystemExit("Check UTF-8, timestamps, session boundaries and overlapping or conflicting windows.") from None
        raise SystemExit("Check the local report profile and UTF-8 input.") from None
    # Decimal strings keep the output exact. Unknowns stay null and input text is never echoed.
    print(json.dumps(result, ensure_ascii=False, default=str, indent=2))
