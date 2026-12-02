#!/usr/bin/env python3
"""Advent of Code 2026 runner, mirroring `swift run aoc`."""

from __future__ import annotations

import argparse
import importlib
import sys
import time
from pathlib import Path
from types import ModuleType
from typing import Any

PACKAGE_DIR = Path(__file__).resolve().parent
if str(PACKAGE_DIR) not in sys.path:
    sys.path.insert(0, str(PACKAGE_DIR))

from common import AoCError, load_input  # noqa: E402


def available_days() -> list[int]:
    days = []
    for path in sorted(PACKAGE_DIR.glob("day[0-9][0-9].py")):
        day = int(path.stem[3:])
        if 1 <= day <= 25:
            days.append(day)
    return days


def load_day(number: int) -> Any:
    name = f"day{number:02d}"
    try:
        module: ModuleType = importlib.import_module(name)
    except Exception as error:  # noqa: BLE001 - surfaced as a runner error
        raise AoCError(f"could not import {name}.py: {error}") from error

    day_class = getattr(module, f"Day{number:02d}", None)
    if day_class is not None:
        return day_class()
    if hasattr(module, "part1"):
        return module
    raise AoCError(f"{name}.py must define Day{number:02d} or part1")


def parse_day(value: str) -> int:
    try:
        day = int(value)
    except ValueError as error:
        raise argparse.ArgumentTypeError(
            f"day must be an integer from 1 to 25, got {value}"
        ) from error
    if not 1 <= day <= 25:
        raise argparse.ArgumentTypeError(
            f"day must be an integer from 1 to 25, got {value}"
        )
    return day


def parse_args(argv: list[str] | None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        prog="aoc",
        description="Advent of Code 2026 runner",
    )
    parser.add_argument(
        "day",
        nargs="?",
        type=parse_day,
        help="day number (1-25); defaults to every day in python/",
    )
    parser.add_argument(
        "-s",
        "--sample",
        action="store_true",
        help="use Inputs/dayNN.sample.txt",
    )
    parser.add_argument(
        "-q",
        "--quiet",
        action="store_true",
        help="print only answers, one per line",
    )
    parser.add_argument(
        "-p",
        "--part",
        type=int,
        choices=(1, 2),
        help="run only one part",
    )
    parser.add_argument(
        "-t",
        "--timing",
        action="store_true",
        help="print per-part timings and a summary table",
    )
    return parser.parse_args(argv)


def warn(message: str) -> None:
    print(message, file=sys.stderr)


def format_milliseconds(milliseconds: float) -> str:
    if milliseconds >= 1000:
        return f"{milliseconds / 1000:.3f} s"
    if milliseconds >= 10:
        return f"{milliseconds:.1f} ms"
    return f"{milliseconds:.3f} ms"


def print_timing_table(
    timings: list[tuple[int, int, float]],
) -> None:
    print()
    print(f"{'Day':>3}  {'Part':>4}  {'Time':>9}")
    print(f"{'-' * 3}  {'-' * 4}  {'-' * 9}")
    for day, part, milliseconds in timings:
        print(f"{day:>3}  {part:>4}  {format_milliseconds(milliseconds):>9}")
    total = sum(milliseconds for _, _, milliseconds in timings)
    print(f"{'':>3}  {'':>4}  {'-' * 9:>9}")
    print(f"{'':>3}  {'total':>4}  {format_milliseconds(total):>9}")


def run_part(day: Any, part: int, text: str) -> str:
    function = getattr(day, f"part{part}", None)
    if function is None:
        raise NotImplementedError
    answer = function(text)
    if answer is None:
        raise AoCError("part returned no answer")
    return str(answer)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    days = available_days()

    if args.day is None:
        selected = days
    elif args.day in days:
        selected = [args.day]
    else:
        available = ", ".join(str(day) for day in days) or "none"
        warn(f"error: day {args.day} is not registered (available: {available})")
        return 1

    if not selected:
        warn("error: no days are registered")
        return 1

    had_error = False
    timings: list[tuple[int, int, float]] = []

    for number in selected:
        try:
            loaded = load_input(number, sample=args.sample)
        except Exception as error:  # noqa: BLE001 - surfaced as a runner error
            warn(f"error: day {number}: {error}")
            had_error = True
            continue

        if loaded.is_sample and not args.sample:
            warn(
                f"note: Inputs/day{number:02d}.txt is missing or empty; "
                f"using day{number:02d}.sample.txt"
            )

        try:
            day = load_day(number)
        except Exception as error:  # noqa: BLE001 - surfaced as a runner error
            warn(f"error: day {number}: {error}")
            had_error = True
            continue

        if not args.quiet:
            suffix = " (sample)" if loaded.is_sample else ""
            print(f"Day {number}{suffix}")

        parts = [args.part] if args.part is not None else [1, 2]
        for part in parts:
            started = time.perf_counter()
            try:
                answer = run_part(day, part, loaded.text)
            except NotImplementedError:
                if not args.quiet:
                    print(f"  Part {part}: not implemented")
                continue
            except Exception as error:  # noqa: BLE001 - surfaced as a runner error
                warn(f"error: day {number} part {part}: {error}")
                had_error = True
                continue

            milliseconds = (time.perf_counter() - started) * 1000
            timings.append((number, part, milliseconds))

            if args.quiet:
                print(answer)
            elif args.timing:
                print(
                    f"  Part {part}: {answer}  "
                    f"({format_milliseconds(milliseconds)})"
                )
            else:
                print(f"  Part {part}: {answer}")

    if args.timing and not args.quiet and timings:
        print_timing_table(timings)

    return 1 if had_error else 0


if __name__ == "__main__":
    raise SystemExit(main())
