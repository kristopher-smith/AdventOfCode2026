"""Shared helpers for the Python side, mirroring Sources/AoCCore/Support."""

from __future__ import annotations

import heapq
import math
import os
import re
from collections import deque
from dataclasses import dataclass
from itertools import permutations as _permutations
from pathlib import Path
from typing import Callable, Hashable, Iterable, Iterator, TypeVar

Node = TypeVar("Node", bound=Hashable)


class AoCError(Exception):
    """A user-facing Advent of Code error."""


# ---------------------------------------------------------------------------
# Text


def lines(text: str) -> list[str]:
    """Lines with the final newline removed; interior blank lines are kept."""
    return text.splitlines()


def words(text: str) -> list[str]:
    """Whitespace-separated tokens."""
    return text.split()


def integers(text: str) -> list[int]:
    """Every signed decimal integer in the string, in order."""
    return [int(match) for match in re.findall(r"-?[0-9]+", text)]


# ---------------------------------------------------------------------------
# Points and vectors


@dataclass(frozen=True, slots=True)
class Vector:
    dx: int
    dy: int

    @property
    def opposite(self) -> Vector:
        return Vector(-self.dx, -self.dy)

    @property
    def manhattan(self) -> int:
        return abs(self.dx) + abs(self.dy)

    def __add__(self, other: Vector) -> Vector:
        return Vector(self.dx + other.dx, self.dy + other.dy)

    def __sub__(self, other: Vector) -> Vector:
        return Vector(self.dx - other.dx, self.dy - other.dy)


UP = Vector(0, -1)
DOWN = Vector(0, 1)
LEFT = Vector(-1, 0)
RIGHT = Vector(1, 0)
UP_LEFT = Vector(-1, -1)
UP_RIGHT = Vector(1, -1)
DOWN_LEFT = Vector(-1, 1)
DOWN_RIGHT = Vector(1, 1)

DIRECTIONS4 = (UP, RIGHT, DOWN, LEFT)
DIRECTIONS8 = (
    UP_LEFT,
    UP,
    UP_RIGHT,
    LEFT,
    RIGHT,
    DOWN_LEFT,
    DOWN,
    DOWN_RIGHT,
)


@dataclass(frozen=True, slots=True)
class Point:
    x: int
    y: int

    @property
    def manhattan(self) -> int:
        return abs(self.x) + abs(self.y)

    def manhattan_to(self, other: Point) -> int:
        return abs(self.x - other.x) + abs(self.y - other.y)

    def moved(self, vector: Vector, steps: int = 1) -> Point:
        return Point(self.x + vector.dx * steps, self.y + vector.dy * steps)

    @property
    def neighbors4(self) -> list[Point]:
        return [self.moved(vector) for vector in DIRECTIONS4]

    @property
    def neighbors8(self) -> list[Point]:
        return [self.moved(vector) for vector in DIRECTIONS8]

    def __add__(self, vector: Vector) -> Point:
        return self.moved(vector)

    def __sub__(self, other: Point | Vector) -> Point | Vector:
        if isinstance(other, Point):
            return Vector(self.x - other.x, self.y - other.y)
        return Point(self.x - other.dx, self.y - other.dy)


# ---------------------------------------------------------------------------
# Grid


class Grid:
    """A rectangular character grid; short rows are padded with spaces."""

    def __init__(self, data: str | Iterable[str]) -> None:
        rows = lines(data) if isinstance(data, str) else list(data)
        self.width = max((len(row) for row in rows), default=0)
        self.height = len(rows)
        self.rows = [row.ljust(self.width) for row in rows]
        self.cells = list("".join(self.rows))

    def __contains__(self, point: object) -> bool:
        if isinstance(point, Point):
            return 0 <= point.x < self.width and 0 <= point.y < self.height
        if isinstance(point, tuple) and len(point) == 2:
            x, y = point
            return 0 <= x < self.width and 0 <= y < self.height
        return False

    def __getitem__(self, key: Point | tuple[int, int]) -> str | None:
        if isinstance(key, Point):
            x, y = key.x, key.y
        else:
            x, y = key
        if 0 <= x < self.width and 0 <= y < self.height:
            return self.cells[y * self.width + x]
        return None

    @property
    def points(self) -> list[Point]:
        return [Point(x, y) for y in range(self.height) for x in range(self.width)]

    @property
    def text(self) -> str:
        return "\n".join(self.rows)

    def row(self, y: int) -> list[str] | None:
        if 0 <= y < self.height:
            return list(self.rows[y])
        return None

    def column(self, x: int) -> list[str] | None:
        if not 0 <= x < self.width:
            return None
        return [self.cells[y * self.width + x] for y in range(self.height)]

    def positions(self, character: str) -> list[Point]:
        return [point for point in self.points if self[point] == character]

    def neighbors4(self, point: Point) -> list[Point]:
        return [neighbor for neighbor in point.neighbors4 if neighbor in self]

    def neighbors8(self, point: Point) -> list[Point]:
        return [neighbor for neighbor in point.neighbors8 if neighbor in self]


# ---------------------------------------------------------------------------
# Search


def bfs(
    start: Node,
    neighbors: Callable[[Node], Iterable[Node]],
) -> dict[Node, int]:
    """Shortest number of steps from one start node."""
    return bfs_multi([start], neighbors)


def bfs_multi(
    starts: Iterable[Node],
    neighbors: Callable[[Node], Iterable[Node]],
) -> dict[Node, int]:
    """Multi-source BFS; every start has distance zero."""
    distances: dict[Node, int] = {}
    queue: deque[Node] = deque()

    for start in starts:
        if start not in distances:
            distances[start] = 0
            queue.append(start)

    while queue:
        node = queue.popleft()
        distance = distances[node]
        for neighbor in neighbors(node):
            if neighbor not in distances:
                distances[neighbor] = distance + 1
                queue.append(neighbor)

    return distances


def dijkstra(
    start: Node,
    neighbors: Callable[[Node], Iterable[tuple[Node, int]]],
) -> dict[Node, int]:
    """Dijkstra's algorithm for non-negative integer edge costs."""
    distances: dict[Node, int] = {start: 0}
    heap: list[tuple[int, int, Node]] = [(0, 0, start)]
    counter = 1

    while heap:
        cost, _, node = heapq.heappop(heap)
        if cost > distances.get(node, math.inf):
            continue

        for neighbor, step in neighbors(node):
            candidate = cost + step
            if candidate < distances.get(neighbor, math.inf):
                distances[neighbor] = candidate
                heapq.heappush(heap, (candidate, counter, neighbor))
                counter += 1

    return distances


# ---------------------------------------------------------------------------
# Math


def gcd(a: int, b: int) -> int:
    return math.gcd(a, b)


def lcm(a: int, b: int) -> int:
    return abs(a * b) // math.gcd(a, b) if a and b else 0


def gcd_all(values: Iterable[int]) -> int:
    result = 0
    for value in values:
        result = gcd(result, value)
    return result


def lcm_all(values: Iterable[int]) -> int:
    result = 1
    for value in values:
        result = lcm(result, value)
    return result


def mod_pow(base: int, exponent: int, modulus: int) -> int:
    return pow(base, exponent, modulus)


def permutations(elements: Iterable[object]) -> Iterator[tuple[object, ...]]:
    return _permutations(elements)


# ---------------------------------------------------------------------------
# Inputs


@dataclass(frozen=True, slots=True)
class LoadedInput:
    text: str
    path: Path
    is_sample: bool


def repo_root(start: Path | None = None) -> Path:
    """Find the package root from AOC_ROOT, this file, the cwd, or `start`."""
    override = os.environ.get("AOC_ROOT")
    if override:
        return Path(override).expanduser().resolve()

    starts: list[Path] = []
    if start is not None:
        starts.append(Path(start).resolve())
    starts.append(Path(__file__).resolve().parent)
    starts.append(Path.cwd().resolve())

    for start_path in starts:
        for directory in (start_path, *start_path.parents):
            if (directory / "Package.swift").exists():
                return directory

    return Path.cwd().resolve()


def _read_input(path: Path, is_sample: bool) -> LoadedInput:
    try:
        text = path.read_text(encoding="utf-8")
    except OSError as error:
        raise AoCError(f"could not read {path}: {error}") from error
    return LoadedInput(text, path, is_sample)


def load_input(day: int, sample: bool = False, root: Path | None = None) -> LoadedInput:
    """Load a day's input, falling back to the sample for a missing real input."""
    root = Path(root) if root is not None else repo_root()
    inputs = root / "Inputs"
    sample_path = inputs / f"day{day:02d}.sample.txt"
    input_path = inputs / f"day{day:02d}.txt"

    if sample:
        if not sample_path.exists():
            raise AoCError(f"missing sample for day {day}: {sample_path}")
        return _read_input(sample_path, True)

    if input_path.exists() and input_path.stat().st_size > 0:
        return _read_input(input_path, False)

    if sample_path.exists():
        return _read_input(sample_path, True)

    raise AoCError(f"missing input for day {day}: {input_path}")
