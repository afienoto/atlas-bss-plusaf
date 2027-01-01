"""Summarize pasted Jurnal columns A:G or completed ten-minute reports from a saved log."""
import argparse
from decimal import DecimalException, localcontext
from pathlib import Path
import sys


# Isolated Python (-I) omits the script directory. Resolve only our own package,
# then restore the search path. Keep the existing functions available to callers.
sys.path.insert(0, str(Path(__file__).resolve().parent))
try:
    from plusaf_reports.formatting import billions, format_report, rounded
    from plusaf_reports.journal import Coverage, clock_seconds, journal_report, out_of_order, parse_window
    from plusaf_reports.profile import PROFILE, checked_label, label_key, profile_groups, unique_fields
    from plusaf_reports.profile import FORMAT, load_profile, recover_profile
    from plusaf_reports.sessions import PauseBand, Pauses, Total, amount, summarize
finally:
    sys.path.pop(0)


MAX_LINE = 65536


def read_lines(stream):
    """Reject overlong rows without allocating a full, unbounded input line."""
    while line := stream.readline(MAX_LINE + 1):
        if len(line.removesuffix("\n")) > MAX_LINE:
            raise ValueError("Input line too long")
        yield line


def arguments():
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--journal", action="store_true", help="Read a saved journal instead of TSV rows")
    modes.add_argument("--check-profile", action="store_true", help="Validate without reading TSV or printing labels")
    modes.add_argument("--recover-profile", type=Path, metavar="NEW",
                       help="Create a new default profile, or recover a validated --profile backup")
    parser.add_argument("--profile", type=Path, help="Read a local manual-session JSON profile")
    parser.add_argument("--coverage", action="store_true", help="With --journal, include gaps and freeze counts")
    args, unknown = parser.parse_known_args()
    if unknown:
        parser.error("Unknown argument. Use --help for supported options.")
    if args.coverage and not args.journal:
        parser.error("--coverage requires --journal")
    if args.profile is not None and args.journal:
        parser.error("--profile cannot be combined with --journal")
    return args


def run(args, stream):
    if args.journal:
        return journal_report(read_lines(stream), coverage=args.coverage)
    if args.recover_profile is not None:
        recover_profile(args.recover_profile, args.profile)
        return {"reportFormat": FORMAT, "created": True}
    profile = load_profile(args.profile or PROFILE)
    if args.check_profile:
        return {"reportFormat": FORMAT, "valid": True}
    return summarize(read_lines(stream), profile)


def main():
    args = arguments()
    sys.stdin.reconfigure(encoding="utf-8-sig", errors="strict", newline=None)
    sys.stdout.reconfigure(encoding="utf-8", errors="strict")
    try:
        with localcontext() as context:
            context.prec = 56
            result = run(args, sys.stdin)
    except FileExistsError:
        raise SystemExit("Destination exists. Choose a new filename. No file was replaced.") from None
    except (OSError, ValueError, DecimalException, RecursionError):
        if args.recover_profile is not None:
            raise SystemExit("Check the backup and select a new destination on a disk supporting hard links.") from None
        if args.journal:
            raise SystemExit("Check UTF-8, line length, timestamps, boundaries and conflicting windows.") from None
        raise SystemExit("Check the report profile, UTF-8 and line length. See --help for recovery.") from None
    print(format_report(result))


if __name__ == "__main__":
    main()
