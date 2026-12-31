"""Validate the manual-session format and canonicalize labels."""
from pathlib import Path
import unicodedata


PROFILE = Path(__file__).resolve().parents[2] / "docs/red-hive-21.report.json"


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
