"""Summarize pasted Jurnal columns A:G or completed ten-minute reports from a saved log."""
import argparse
from decimal import getcontext
import json
from pathlib import Path
import sys


# Isolated Python (-I) omits the script directory. Resolve only our own package,
# then restore the search path. Keep the existing functions available to callers.
sys.path.insert(0, str(Path(__file__).resolve().parent))
try:
    from plusaf_reports.formatting import billions, format_report, rounded
    from plusaf_reports.journal import Coverage, clock_seconds, journal_report, out_of_order, parse_window
    from plusaf_reports.profile import PROFILE, checked_label, label_key, profile_groups, unique_fields
    from plusaf_reports.sessions import PauseBand, Pauses, Total, amount, summarize
finally:
    sys.path.pop(0)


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
    print(format_report(result))
