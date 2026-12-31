"""Parse saved, chronological journal excerpts without keeping message text."""
from decimal import Decimal
import re

from .formatting import billions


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
