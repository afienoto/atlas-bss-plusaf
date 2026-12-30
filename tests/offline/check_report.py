"""Exercise the reviewed text and time formatters on Lua 5.3 or 5.4."""
import argparse
import hashlib
from pathlib import Path
import shutil
import subprocess
import tempfile


TESTS = Path(__file__).resolve().parent
MODULE = TESTS.parents[1] / "src/core/errors_core.luau"
REVIEWED = "88b880f8cf3fa09a9e635a8e2add7f4a4fa12a75dad76af69420378bc3390d98"
TIME_MODULE = TESTS.parents[1] / "src/utils/report_time.luau"
TIME_REVIEWED = "aa4c26af93135e78dede773f8a2e39aa4a763a661b4537e56e7046bab221d757"


def helpers():
    content = MODULE.read_text(encoding="utf-8")
    start = content.index("local function safePrefix(")
    end = content.index("--- One line of an error", start)
    block = content[start:end]
    if hashlib.sha256(block.encode()).hexdigest() != REVIEWED:
        raise SystemExit("Text helper block changed. Review the isolated source before updating REVIEWED.")
    return block


def program(rounds, benchmark=False):
    preamble = f"local ROUNDS = {rounds}\n"
    if benchmark:
        return preamble + helpers() + (TESTS / "report_benchmark.lua").read_text(encoding="utf-8")
    clock = TIME_MODULE.read_text(encoding="utf-8")
    if hashlib.sha256(clock.encode()).hexdigest() != TIME_REVIEWED:
        raise SystemExit("Time formatter changed. Review it before updating TIME_REVIEWED.")
    text_tests = (TESTS / "report_cases.lua").read_text(encoding="utf-8")
    time_tests = (TESTS / "time_cases.lua").read_text(encoding="utf-8")
    return (preamble + "do\n" + helpers() + text_tests + "\nend\n"
            + "local ReportTime = (function()\n" + clock + "\nend)()\n" + time_tests)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--engine", choices=("lua5.4", "lua5.3", "texlua"), default="texlua")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--stress", action="store_true", help="Repeat the report checks 5,000 times")
    mode.add_argument("--benchmark", action="store_true", help="Compare trim and summary CPU times")
    args = parser.parse_args()
    binary = shutil.which(args.engine)
    if not binary:
        raise SystemExit(f"{args.engine} unavailable")
    flags = ["--safer"] if args.engine == "texlua" else ["-E"]
    rounds = 5000 if args.stress else 10
    source = program(rounds, args.benchmark)
    with tempfile.TemporaryDirectory(prefix="plusaf-report-") as directory:
        test = Path(directory) / "check.lua"
        test.write_text(source, encoding="utf-8")
        subprocess.run([binary, *flags, test.name], cwd=directory, check=True, timeout=180)


if __name__ == "__main__":
    main()
