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

        total_count = len(program)
        unique_count = len(list(set(program)))
        print((total_count - unique_count)*6)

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