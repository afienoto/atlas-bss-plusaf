"""Summarize manually recorded sessions pasted as tab-separated Jurnal columns A:G."""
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


if __name__ == "__main__":
    getcontext().prec = 56
    sys.stdin.reconfigure(encoding="utf-8-sig")
    sys.stdout.reconfigure(encoding="utf-8")
    try:
        profile = json.loads(PROFILE.read_text(encoding="utf-8"))
        result = summarize(sys.stdin, profile)
    except (OSError, ValueError, KeyError, TypeError, AttributeError):
        raise SystemExit("Check the local report profile and UTF-8 input.") from None
    # Decimal strings keep the output exact. Unknowns stay null and input text is never echoed.
    print(json.dumps(result, ensure_ascii=False, default=str, indent=2))
