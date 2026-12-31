"""Exercise the reviewed text, time and journal formatters on Lua 5.3 or 5.4."""
import argparse
import hashlib
from pathlib import Path
import shutil
import subprocess
import tempfile


TESTS = Path(__file__).resolve().parent
MODULE = TESTS.parents[1] / "src/core/errors_core.luau"
REVIEWED = "dcf85f880cca7e0463ef383734072483406926731451cc59b1b1a53955273781"
TIME_MODULE = TESTS.parents[1] / "src/utils/report_time.luau"
TIME_REVIEWED = "aa4c26af93135e78dede773f8a2e39aa4a763a661b4537e56e7046bab221d757"
JOURNAL_MODULE = TESTS.parents[1] / "src/utils/report_journal.luau"
JOURNAL_REVIEWED = "81f76e7d5c1c7cb447d0b5913ae7aa0249b4c1840da12ab5410a2cbc4080885b"


def helpers():
    content = MODULE.read_text(encoding="utf-8")
    start = content.index("local function safePrefix(")
    end = content.index("--- One line of an error", start)
    block = content[start:end]
    if hashlib.sha256(block.encode()).hexdigest() != REVIEWED:
        raise SystemExit("Text helper block changed. Review the isolated source before updating REVIEWED.")
    return block


def suite(name, module, digest, cases):
    source = module.read_text(encoding="utf-8")
    if hashlib.sha256(source.encode()).hexdigest() != digest:
        raise SystemExit(f"{name} changed. Review the module before updating its checksum.")
    tests = (TESTS / cases).read_text(encoding="utf-8")
    return f"do\nlocal {name} = (function()\n{source}\nend)()\n{tests}\nend\n"


def program(rounds, benchmark=False, journal_benchmark=False):
    preamble = f"local ROUNDS = {rounds}\n"
    if benchmark:
        return preamble + helpers() + (TESTS / "report_benchmark.lua").read_text(encoding="utf-8")
    journal = suite("Journal", JOURNAL_MODULE, JOURNAL_REVIEWED,
                    "journal_benchmark.lua" if journal_benchmark else "journal_cases.lua")
    if journal_benchmark:
        return preamble + journal
    text_tests = (TESTS / "report_cases.lua").read_text(encoding="utf-8")
    clock = suite("ReportTime", TIME_MODULE, TIME_REVIEWED, "time_cases.lua")
    return preamble + "do\n" + helpers() + text_tests + "\nend\n" + clock + journal


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--engine", choices=("lua5.4", "lua5.3", "texlua"), default="texlua")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--stress", action="store_true", help="Repeat the report checks 5,000 times")
    mode.add_argument("--benchmark", action="store_true", help="Compare trim and summary CPU times")
    mode.add_argument("--journal-benchmark", action="store_true", help="Compare journal grouping CPU and heap")
    args = parser.parse_args()
    binary = shutil.which(args.engine)
    if not binary:
        raise SystemExit(f"{args.engine} unavailable")
    flags = ["--safer"] if args.engine == "texlua" else ["-E"]
    rounds = 5000 if args.stress else 10
    source = program(rounds, args.benchmark, args.journal_benchmark)
    with tempfile.TemporaryDirectory(prefix="plusaf-report-") as directory:
        test = Path(directory) / "check.lua"
        test.write_text(source, encoding="utf-8")
        subprocess.run([binary, *flags, test.name], cwd=directory, check=True, timeout=180)


if __name__ == "__main__":
    main()
