"""Exact decimal display and JSON presentation for the offline summaries."""
from decimal import Decimal, ROUND_HALF_UP
import json


def rounded(value, unit="0.01"):
    result = value.quantize(Decimal(unit), rounding=ROUND_HALF_UP)
    return result if result else abs(result)


def billions(value):
    # Keep even a single unit visible, without scientific notation.
    return format(rounded(value, "0.000000001"), "f").rstrip("0").rstrip(".")


def format_report(result):
    # Preserve exact decimal strings and JSON null for unknowns.
    return json.dumps(result, ensure_ascii=False, default=str, indent=2)
