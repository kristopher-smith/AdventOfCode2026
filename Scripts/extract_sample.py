#!/usr/bin/env python3
"""Extract the first sample input from a saved Advent of Code puzzle page."""

from __future__ import annotations

import html
import re
import sys
from pathlib import Path

CODE_BLOCK = re.compile(
    r"<pre\b[^>]*>\s*<code\b[^>]*>(.*?)</code>\s*</pre>",
    re.IGNORECASE | re.DOTALL,
)
TAG = re.compile(r"<[^>]+>")


def extract_blocks(page: str) -> list[str]:
    blocks: list[str] = []
    for match in CODE_BLOCK.finditer(page):
        content = TAG.sub("", match.group(1))
        content = html.unescape(content)
        content = content.replace("\r\n", "\n").replace("\r", "\n").strip("\n")
        if content:
            blocks.append(content)
    return blocks


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(f"usage: {argv[0]} <puzzle.html>", file=sys.stderr)
        return 2

    path = Path(argv[1])
    try:
        page = path.read_text(encoding="utf-8", errors="replace")
    except OSError as error:
        print(f"error: could not read {path}: {error}", file=sys.stderr)
        return 1

    blocks = extract_blocks(page)
    if not blocks:
        print(f"error: no <pre><code> blocks found in {path}", file=sys.stderr)
        return 1

    # The first block is the canonical sample for most puzzles. Days with
    # several worked examples may need a manual adjustment.
    sys.stdout.write(blocks[0])
    if not blocks[0].endswith("\n"):
        sys.stdout.write("\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
