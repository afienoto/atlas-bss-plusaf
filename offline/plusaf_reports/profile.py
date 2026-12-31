"""Validate the manual-session format and canonicalize labels."""
import json
import os
from pathlib import Path
import stat
import tempfile
import unicodedata


PROFILE = Path(__file__).resolve().parents[2] / "docs/red-hive-21.report.json"
MAX_BYTES = 64 * 1024
MAX_LABEL = 128
MAX_LABELS = 128
FORMAT = "plusaf.manual-session.v1"
UNITS = {
    "earnedAndSpent": "B", "sessionDuration": "minutesIncludingPauses",
    "measuredPauses": "seconds", "netRate": "B/hour",
}
REQUIRED = {
    "reportFormat", "profileLabel", "comparisonMaterial", "observationUnits",
    "referenceLabel", "singleToyLabels", "comparableContext",
}
ALLOWED = REQUIRED | {"otherToyLabels", "otherMaterialLabels", "otherContextLabels"}


def factory_profile():
    """Recover even if the editable JSON is missing. Tests check parity with the shipped file."""
    return {
        "reportFormat": FORMAT,
        "profileLabel": "Red Hive 21",
        "comparisonMaterial": "Red Extract",
        "observationUnits": UNITS.copy(),
        "referenceLabel": "Fără jucării",
        "singleToyLabels": ["Red Field Booster", "Wealth Clock", "Honeystorm", "Samovar"],
        "otherToyLabels": ["Mai multe", "Alta", "Necunoscută"],
        "otherMaterialLabels": ["Niciunul", "Alt material", "Mai multe", "Necunoscut"],
        "comparableContext": "Comparabilă",
        "otherContextLabels": ["Robo Bear Challenge", "Puffshrooms", "Stick Bug", "Alt context", "Necunoscut"],
    }


def unique_fields(pairs):
    fields = dict(pairs)
    if len(fields) != len(pairs):
        raise ValueError("Duplicate profile field")
    return fields


def label_key(text):
    compact = " ".join(text.split())
    # A profile label has a small bounded length. Avoid normalizing arbitrarily
    # long combining sequences pasted into a TSV cell.
    if len(compact) > 8 * MAX_LABEL:
        return ""
    return unicodedata.normalize("NFC", compact).casefold()


def checked_label(text):
    if (not isinstance(text, str) or not text or len(text) > MAX_LABEL or text != text.strip()
            or any(not c.isprintable() and unicodedata.category(c) != "Zs" for c in text)):
        raise ValueError("Invalid profile label")
    return label_key(text)


def profile_groups(profile):
    if not isinstance(profile, dict) or not REQUIRED <= profile.keys() <= ALLOWED:
        raise ValueError("Unexpected reporting fields")
    if profile["reportFormat"] != FORMAT or profile["observationUnits"] != UNITS:
        raise ValueError("Unsupported reporting profile")
    checked_label(profile["profileLabel"])
    toys = profile["singleToyLabels"]
    if not isinstance(toys, list) or len(toys) > MAX_LABELS:
        raise ValueError("Expected a list of labels")
    # A label excluded by the profile must never double as an eligible group.
    for included, extra in (
        ([profile["referenceLabel"], *toys], "otherToyLabels"),
        ([profile["comparisonMaterial"]], "otherMaterialLabels"),
        ([profile["comparableContext"]], "otherContextLabels"),
    ):
        other = profile.get(extra, [])
        if not isinstance(other, list) or len(other) > MAX_LABELS:
            raise ValueError("Expected a list of labels")
        labels = included + other
        if len({checked_label(name) for name in labels}) != len(labels):
            raise ValueError("Duplicate profile label")
    return {label_key(name): name for name in [profile["referenceLabel"], *toys]}


def load_profile(path):
    """Read only a bounded, regular local file. Never wait for a pipe writer."""
    def regular_file(name, flags):
        return os.open(name, flags | getattr(os, "O_NONBLOCK", 0) | getattr(os, "O_NOFOLLOW", 0))

    with open(path, "rb", opener=regular_file) as stream:
        if not stat.S_ISREG(os.fstat(stream.fileno()).st_mode):
            raise ValueError("Regular file required")
        data = stream.read(MAX_BYTES + 1)
    if len(data) > MAX_BYTES:
        raise ValueError("Profile too large")
    profile = json.loads(data.decode("utf-8-sig"), object_pairs_hook=unique_fields)
    profile_groups(profile)
    return profile


def recover_profile(destination, backup=None):
    """Publish only a complete new file. A pre-existing name, even a symlink, wins."""
    profile = factory_profile() if backup is None else load_profile(backup)
    profile_groups(profile)
    data = (json.dumps(profile, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
    if len(data) > MAX_BYTES:
        # Compact input at the size limit must remain readable after recovery.
        data = json.dumps(profile, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
        if len(data) > MAX_BYTES:
            raise ValueError("Recovered profile too large")
    # Link within one directory. Filesystems without hard links fail closed.
    directory = Path(destination).parent
    temp = tempfile.NamedTemporaryFile(dir=directory, prefix=".plusaf-", delete=False)
    try:
        with temp:
            temp.write(data)
            temp.flush()
            os.fsync(temp.fileno())
        os.link(temp.name, destination)
    finally:
        os.unlink(temp.name)
