"""Summarize pasted Jurnal columns A:G or completed ten-minute reports from a saved log."""
import argparse
from dataclasses import dataclass
from decimal import Decimal, ROUND_HALF_UP, getcontext
import json
from pathlib import Path
import re
import sys
import unicodedata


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


@dataclass
class PauseBand:
    low: Decimal
    high: Decimal
    count: int = 1


class Pauses:
    """At most 1,001 bands, one for each displayed tenth of a percent."""

    def __init__(self):
        self.bands = {}
        self.measured = self.invalid = 0

    def add(self, minutes, seconds):
        duration = minutes * 60 if minutes else None
        if not duration or seconds is None or seconds > duration:
            self.invalid += 1
            return
        value = seconds * 1000 / duration
        index = int(value.to_integral_value(rounding=ROUND_HALF_UP))
        self.measured += 1
        band = self.bands.get(index)
        if band is None:
            self.bands[index] = PauseBand(value, value)
        else:
            band.count += 1
            if value < band.low:
                band.low = value
            elif value > band.high:
                band.high = value

    def median_pct(self):
        # If the middle pair straddles two bands, average the unrounded values at
        # their touching edges. Inside one band every possible midpoint rounds alike.
        remaining = self.measured
        indices = iter(sorted(self.bands))
        for index in indices:
            band = self.bands[index]
            remaining -= 2 * band.count
            if remaining < 0:
                return Decimal(index).scaleb(-1)
            if remaining == 0:
                other = self.bands[next(indices)]
                return rounded((band.high + other.low) / 20, "0.1")
        return None

    def report(self):
        return {
            "measured": self.measured, "invalid": self.invalid,
            "medianPct": self.median_pct(),
            "maxPct": Decimal(max(self.bands)).scaleb(-1) if self.measured else None,
        }


def unique_fields(pairs):
    fields = dict(pairs)
    if len(fields) != len(pairs):
        raise ValueError("Duplicate profile field")
    return fields


def label_key(text):
    return unicodedata.normalize("NFC", " ".join(text.split())).casefold()


def checked_label(text):
    if (not isinstance(text, str) or not text or text != text.strip()
            or any(not c.isprintable() and unicodedata.category(c) != "Zs" for c in text)):
        raise ValueError("Invalid profile label")
    return label_key(text)


def profile_groups(profile):
    if profile["reportFormat"] != "plusaf.manual-session.v1" or profile["observationUnits"] != {
        "earnedAndSpent": "B", "sessionDuration": "minutesIncludingPauses",
        "measuredPauses": "seconds", "netRate": "B/hour",
    }:
        raise ValueError("Unsupported reporting profile")
    checked_label(profile["profileLabel"])
    toys = profile["singleToyLabels"]
    if not isinstance(toys, list):
        raise ValueError("Expected a list of labels")
    # A label excluded by the profile must never double as an eligible group.
    for included, extra in (
        ([profile["referenceLabel"], *toys], "otherToyLabels"),
        ([profile["comparisonMaterial"]], "otherMaterialLabels"),
        ([profile["comparableContext"]], "otherContextLabels"),
    ):
        other = profile.get(extra, [])
        if not isinstance(other, list):
            raise ValueError("Expected a list of labels")
        labels = included + other
        if len({checked_label(name) for name in labels}) != len(labels):
            raise ValueError("Duplicate profile label")
    return {label_key(name): name for name in [profile["referenceLabel"], *toys]}


def summarize(lines, profile):
    canonical = profile_groups(profile)
    reference = profile["referenceLabel"]
    groups = {name: Total() for name in canonical.values()}
    target = profile["comparisonMaterial"], profile["comparableContext"]
    normalized = tuple(map(label_key, target))
    complete, comparable = Total(), Total()
    invalid = missing = 0
    pauses = Pauses()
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
            pauses.add(minutes, amount(stopped))
        if not cost:
            missing += 1
        elif not minutes or earned is None or spent is None:
            invalid += 1
        else:
            net = earned - spent
            complete.add(minutes, net)
            label = toy if toy in groups else canonical.get(label_key(toy))
            if label and ((material, context) == target or (label_key(material), label_key(context)) == normalized):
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
        "pauses": pauses.report(),
    }


CLOCK = re.compile(r"([01][0-9]|2[0-3]):([0-5][0-9]):([0-5][0-9])")
DAY = 24 * 60 * 60
PERIOD = 10 * 60
TIMER = re.compile(r"Stopped after ([0-9]{1,6}) hours?, like you chose on Home")
FRAMES = re.compile(r"[0-9]{1,5} FPS, froze ([0-9]{1,9}) times?")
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


def clock_seconds(clock):
    h, m, s = map(int, clock.groups())
    return h * 3600 + m * 60 + s


def out_of_order(first, previous, stamp):
    old, new = (previous - first) % DAY, (stamp - first) % DAY
    # No date is recorded. A short backward jump could be a gap over 12 hours.
    return new < old or (stamp < previous and new - old > DAY // 2)


class Coverage:
    """Optional timing evidence only. Never retain or echo original messages."""

    def __init__(self):
        self.first = self.latest = None
        self.ordered = True
        self.seen = bytearray(DAY)
        self.timers, self.freezes = {}, {}

    def observe(self, line):
        fields = line.split(maxsplit=1)
        if len(fields) != 2:
            return
        clock = CLOCK.fullmatch(fields[0])
        if not clock:
            return
        stamp = clock_seconds(clock)
        if not self.seen[stamp]:
            self.seen[stamp] = 1
            if self.first is None:
                self.first = stamp
            elif out_of_order(self.first, self.latest, stamp):
                self.ordered = False
            self.latest = stamp

        # A same-second match is evidence. Never attach a nearby event by guessing.
        if "froze" in line:
            pattern, values = FRAMES, self.freezes
        elif "Stopped" in line and "after" in line:
            pattern, values = TIMER, self.timers
        else:
            return
        match = pattern.fullmatch(" ".join(fields[1].split(maxsplit=12)))
        if match:
            value = int(match[1])
            if values.setdefault(stamp, value) != value:
                values[stamp] = None

    def report(self, ends, stop):
        matched = [self.freezes[t] for t in ends if t in self.freezes]
        known = [count for count in matched if count is not None]
        gaps = None
        if len(ends) >= 2:
            gaps = (ends[-1] - ends[0]) % DAY - PERIOD * (len(ends) - 1)
        return {
            "windows": len(ends),
            "betweenWindowGapSeconds": gaps,
            "lastReportToStopSeconds": (stop - ends[-1]) % DAY if stop is not None and ends else None,
            "lastStopToLastEntrySeconds": (self.latest - stop) % DAY if stop is not None and self.ordered else None,
            "lastStopTimerHours": self.timers.get(stop),
            "matchedFrameWindows": len(known),
            "conflictingFrameWindows": len(matched) - len(known),
            "reportedFreezes": sum(known) if known else None,
        }


def journal_report(lines, coverage=False):
    """One chronological excerpt under 24 hours. Store only numeric windows and boundary times."""
    windows, markers = {}, set()
    total = Decimal(0)
    duplicates = excluded = invalid = 0
    first = previous = boundary = stop = None
    ends = []
    details = Coverage() if coverage else None
    for line in lines:
        if details:
            details.observe(line.strip().lstrip("\ufeff"))
        if "minutes:" not in line and "farming" not in line:
            continue
        # Mobile copy/paste may insert nonbreaking spaces, tabs or a new UTF-8 signature.
        # Bound the split even for malformed input. A valid record has fewer than 24 words.
        normalized = " ".join(line.strip().lstrip("\ufeff").split(maxsplit=24))
        record = RECORD.fullmatch(normalized)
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
        stamp = clock_seconds(clock)
        if first is None:
            first = stamp
        if mark:
            # An older pasted marker is a duplicate. Within one second retain the original
            # sequence, including start/stop/start, even if the first and last labels match.
            if stamp != previous and (stamp, mark) in markers:
                continue
            markers.add((stamp, mark))
        else:
            if stamp in windows:
                if windows[stamp] != (window, flagged):
                    raise ValueError("Conflicting reports at the same time")
                duplicates += 1
                continue
            windows[stamp] = window, flagged

        if previous is not None and out_of_order(first, previous, stamp):
            raise ValueError("Ambiguous log order")
        previous = stamp
        if mark:
            boundary = mark
            stop = stamp if mark == "stopped" else None
        elif flagged or boundary == "stopped":
            excluded += 1
        else:
            if ends and (stamp - ends[-1]) % DAY < PERIOD:
                raise ValueError("Overlapping reports")
            ends.append(stamp)
            total += window[0]

    accepted = len(ends)
    result = {
        "reportedMinutes": accepted * 10,
        "displayedHoneyB": billions(total) if accepted else None,
        "nominalBPerHour": billions(total * 6 / accepted) if accepted else None,
        "lastExplicitMarker": boundary,
        "skippedDuplicates": duplicates,
        "skippedAfterStop": excluded,
        "invalidSummaries": invalid,
    }
    if details:
        result["coverage"] = details.report(ends, stop)
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--journal", action="store_true", help="Read a saved journal instead of TSV rows")
    parser.add_argument("--coverage", action="store_true", help="With --journal, include gaps and freeze counts")
    args = parser.parse_args()
    if args.coverage and not args.journal:
        parser.error("--coverage requires --journal")
    getcontext().prec = 56
    sys.stdin.reconfigure(encoding="utf-8-sig")
    sys.stdout.reconfigure(encoding="utf-8")
    try:
        if args.journal:
            result = journal_report(sys.stdin, coverage=args.coverage)
        else:
            profile = json.loads(PROFILE.read_text(encoding="utf-8-sig"), object_pairs_hook=unique_fields)
            result = summarize(sys.stdin, profile)
    except (OSError, ValueError, KeyError, TypeError, AttributeError, RecursionError):
        if args.journal:
            raise SystemExit("Check UTF-8, timestamps, session boundaries and overlapping or conflicting windows.") from None
        raise SystemExit("Check the local report profile and UTF-8 input.") from None
    # Decimal strings keep the output exact. Unknowns stay null and input text is never echoed.
    print(json.dumps(result, ensure_ascii=False, default=str, indent=2))
