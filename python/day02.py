"""Day 2."""

import common
# Helpers live in common.py: lines, words, integers, Point, Grid, bfs, dijkstra.


class Day02:
    def part1(self, data: str) -> str:
        program = data.strip()
        pattern = "roygbv"

        distance = 0
        current = 0
        for waypoint in program:
            target = pattern.index(waypoint)
            step = (target - current) % len(pattern)
            if step == 0:
                step = len(pattern)

            distance += step
            current = target

        return str(distance)

    # Uncomment and fill in once part 2 is unlocked.

    def part2(self, data: str) -> str:
        program = data.strip()
        pattern = "roygbv"
        counts = {c: program.count(c) for c in pattern}
        current = 0
        distance = 0

        for _ in range(len(program)):
            for d in range(6, 0, -1):
                target = (current + d) % 6
                color = pattern[target]
                if counts[color] > 0:
                    counts[color] -= 1
                    distance += d
                    current = target
                    break

        return str(distance)


