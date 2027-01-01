"""Aggregate manual TSV rows without retaining the input or an unbounded list of pauses."""
from dataclasses import dataclass
from decimal import Decimal, ROUND_HALF_UP
import re

from .formatting import rounded
from .profile import label_key, profile_groups


NUMBER = re.compile(r"[0-9]+(?:[.,][0-9]+)?")


def amount(cell):
    if len(cell) <= 16 and NUMBER.fullmatch(cell):
        return Decimal(cell.replace(",", "."))
    return None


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
