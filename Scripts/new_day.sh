#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$ROOT"

usage() {
    echo "usage: $0 <day 1-25> [--tests]" >&2
}

if [[ $# -lt 1 ]]; then
    usage
    exit 2
fi

DAY="$1"
WITH_TESTS=0
if [[ "${2:-}" == "--tests" ]]; then
    WITH_TESTS=1
elif [[ $# -gt 1 ]]; then
    usage
    exit 2
fi

if ! [[ "$DAY" =~ ^[0-9]+$ ]]; then
    echo "error: day must be an integer from 1 to 25, got '$DAY'" >&2
    exit 2
fi

DAY="$((10#$DAY))"
if (( DAY < 1 || DAY > 25 )); then
    echo "error: day must be an integer from 1 to 25, got '$DAY'" >&2
    exit 2
fi

printf -v NN '%02d' "$DAY"

SWIFT_FILE="Sources/AoCCore/Days/Day${NN}.swift"
PYTHON_FILE="python/day${NN}.py"
SAMPLE_FILE="Inputs/day${NN}.sample.txt"
TEST_FILE="Tests/AoCCoreTests/Day${NN}Tests.swift"

mkdir -p "$(dirname "$SWIFT_FILE")" "$(dirname "$PYTHON_FILE")" "$(dirname "$SAMPLE_FILE")" "$(dirname "$TEST_FILE")"

created=()

if [[ -e "$SWIFT_FILE" ]]; then
    echo "exists: $SWIFT_FILE"
else
    cat > "$SWIFT_FILE" <<SWIFT
struct Day${NN}: Day {
    static let number = ${DAY}

    func part1(_ input: String) throws -> String {
        // Parse with input.lines / .words / .integers, or build a Grid.
        throw AoCError.notImplemented
    }

    // Uncomment and fill in once part 2 is unlocked.
    //
    // func part2(_ input: String) throws -> String {
    //     throw AoCError.notImplemented
    // }
}
SWIFT
    created+=("$SWIFT_FILE")
fi

if [[ -e "$PYTHON_FILE" ]]; then
    echo "exists: $PYTHON_FILE"
else
    cat > "$PYTHON_FILE" <<PYTHON
"""Day ${DAY}."""

# Helpers live in common.py: lines, words, integers, Point, Grid, bfs, dijkstra.


class Day${NN}:
    def part1(self, data: str) -> str:
        # Parse with lines(data) / words(data) / integers(data), or Grid(data).
        raise NotImplementedError

    # Uncomment and fill in once part 2 is unlocked.
    #
    # def part2(self, data: str) -> str:
    #     raise NotImplementedError
PYTHON
    created+=("$PYTHON_FILE")
fi

if [[ -e "$SAMPLE_FILE" ]]; then
    echo "exists: $SAMPLE_FILE"
else
    : > "$SAMPLE_FILE"
    created+=("$SAMPLE_FILE")
fi

if (( WITH_TESTS )); then
    if [[ -e "$TEST_FILE" ]]; then
        echo "exists: $TEST_FILE"
    else
        cat > "$TEST_FILE" <<TEST
import Testing

@testable import AoCCore

@Suite("Day ${NN} edge cases")
struct Day${NN}Tests {
    @Test func edgeCase() throws {
        // let day = Day${NN}()
        // #expect(try day.part1("sample") == "answer")
        _ = Day${NN}()
    }
}
TEST
        created+=("$TEST_FILE")
    fi
fi

python3 - "$ROOT/Sources/AoCCore/Registry.swift" "$NN" <<'PY'
import re
import sys

path, nn = sys.argv[1], sys.argv[2]
entry = f"    Day{nn}(),"
marker = "    // new days are added here by Scripts/new_day.sh"

with open(path, encoding="utf-8") as handle:
    text = handle.read()

if entry in text:
    print(f"registry: Day{nn}() already registered")
    raise SystemExit(0)

# Default to the marker (or the end of the array if the marker was removed).
insert_at = text.find(marker)
if insert_at == -1:
    declaration = text.find("public let allDays")
    assignment = text.find("= [", declaration)
    closing = text.find("]", assignment + 2) if assignment != -1 else -1
    if declaration == -1 or assignment == -1 or closing == -1:
        raise SystemExit("error: could not find the allDays array in Registry.swift")
    insert_at = closing

# Keep the registry sorted even if days are scaffolded out of order.
number = int(nn)
for match in re.finditer(r"^    Day(\d+)\(\),$", text, re.MULTILINE):
    if int(match.group(1)) > number:
        insert_at = min(insert_at, match.start())
        break

text = text[:insert_at] + entry + "\n" + text[insert_at:]

with open(path, "w", encoding="utf-8") as handle:
    handle.write(text)

print(f"registry: added Day{nn}()")
PY

if ((${#created[@]})); then
    printf 'created: %s\n' "${created[@]}"
fi

echo "next: run 'make fetch DAY=$DAY' to download the input and sample, or add the sample to $SAMPLE_FILE manually"
