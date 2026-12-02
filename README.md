# Advent of Code 2026

Swift and Python solutions for [Advent of Code 2026](https://adventofcode.com/2026/).

The Swift package has no external dependencies, so `swift build` works offline.
The Python side is a direct mirror used to practise translating a working
solution into Swift.

## Layout

```
Package.swift
Sources/
  AoCCore/                  all real Swift code (library, so tests can import it)
    Day.swift               Day protocol + AoCError
    Registry.swift          allDays: [any Day]
    Runner.swift            CLI, timing, output
    Inputs.swift            repo-root discovery, input/sample loading
    Support/                Lines, Point/Vector, Grid, Heap, Search, Math
    Days/Day01.swift ...    one self-contained file per day
  aoc/main.swift            thin executable: AoCCore.Runner.main()
Tests/AoCCoreTests/
  Answers.swift             the only test file you normally edit
  GenericTests.swift        answers-driven suite over allDays
  SupportTests.swift        smoke tests for the shared helpers
Inputs/
  dayNN.sample.txt          committed
  dayNN.txt                 gitignored, fetched
Puzzles/
  dayNN.html                gitignored, saved by the fetch script
python/
  main.py, common.py, day01.py ...
Scripts/
  new_day.sh, fetch_input.sh, extract_sample.py
Makefile
.env.example
Journal.md
```

## Quick start

```sh
swift build
swift run aoc 1 -s          # day 1, sample input
swift test

python3 python/main.py 1 -s
```

Before the real input exists, the runner falls back to the sample file and says
so on stderr, so running at 00:05 is safe.

## Daily loop

1. `make new DAY=3` creates `Day03.swift`, `python/day03.py`, an empty
   `Inputs/day03.sample.txt`, and adds `Day03()` to the registry.
2. `make fetch DAY=3` downloads the real input, saves the puzzle page, and
   extracts the first sample block into `Inputs/day03.sample.txt` (it never
   overwrites a sample you have already filled in).
3. Solve it in Python in `python/day03.py`.
4. Check the sample: `make py DAY=3 SAMPLE=1`.
5. Translate the solution into `Sources/AoCCore/Days/Day03.swift`.
6. Check the translation: `make compare DAY=3 SAMPLE=1`, then against the real
   input with `make compare DAY=3`.
7. Add the known sample answers to `Tests/AoCCoreTests/Answers.swift` and run
   `make test`.
8. Add a line to `Journal.md` about the Swift thing you learned.
9. Commit.

`make compare` is the point of the two-language setup: it runs both
implementations quietly and diffs their answers. A mismatch means the
translation is wrong (or the Python version is).

## CLI

The Swift and Python runners accept the same arguments:

```sh
swift run aoc                  # every registered day, both parts
swift run aoc 1                # day 1
swift run aoc 1 -s             # sample input
swift run aoc 1 --part 2       # only part 2
swift run aoc -q 1             # quiet: answers only, one per line
swift run aoc --timing         # per-part ms + summary table
swift run aoc --help

python3 python/main.py 1 -s -q
```

Quiet mode writes only answers to stdout, which is what `make compare` diffs.
Notices and errors go to stderr.

## Inputs and fetching

Copy `.env.example` to `.env` and paste the value of your `session` cookie from
a logged-in `adventofcode.com` browser session:

```sh
cp .env.example .env
$EDITOR .env
```

Then:

```sh
make fetch DAY=3
```

The script fetches `Inputs/day03.txt` and saves the puzzle HTML to
`Puzzles/day03.html` (gitignored) so part 2 can be read offline. It then extracts
the first `<pre><code>` block from the puzzle page into
`Inputs/day03.sample.txt`; a sample you have already edited is left alone. If a
puzzle has several worked examples, keep the first block and adjust the sample
manually. Existing non-empty inputs and puzzle pages are kept rather than
overwritten, so rerunning the command is safe. The script gives a clear error if
the cookie is missing, rejected, or the puzzle is not unlocked yet.
`AOC_USER_AGENT` defaults to the GitHub URL from `git remote get-url origin`.

`Inputs/*.txt` is gitignored, with `Inputs/*.sample.txt` re-included. Never
commit your real inputs or session cookie.

## Tests

`Tests/AoCCoreTests/Answers.swift` holds known sample answers keyed as
`"day.part"`:

```swift
let sampleAnswers: [String: String] = [
    "1.1": "142",
    "1.2": "281",
]
```

The generic suite loops over `allDays`, loads each day's sample, and checks the
parts that have an entry. Unsolved/absent entries are skipped, so `swift test`
stays green mid-puzzle and turns red when a refactor breaks a solved day.

For a day that needs real edge-case tests (not just sample answers), scaffold
one with:

```sh
./Scripts/new_day.sh 3 --tests
```

## Python mirror

`python/common.py` provides the Python counterparts of the Swift support
library: `lines`, `words`, `integers`, `Point`/`Vector`, `Grid`, `bfs`,
`dijkstra`, `gcd`/`lcm`, `mod_pow`, and `permutations`. Day files are
discovered automatically from `python/dayNN.py`, so there is no Python
registry to maintain.

## Xcode

```sh
open Package.swift
```

Choose the `aoc` scheme and add launch arguments such as `1 -s` (or `3 --timing`)
under Product > Scheme > Edit Scheme > Run > Arguments.

Timings from a debug build are not meaningful. Use `make bench DAY=3`, which
runs the release build.

## Journal

`Journal.md` is a place for one line per day about the Swift (or Python) thing
you learned. It is more useful in January than another puzzle solution.
