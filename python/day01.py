"""Day 1."""
import common
# Helpers live in common.py: lines, words, integers, Point, Grid, bfs, dijkstra.


class Day01:
    def part1(self, data: str) -> str:
        counts = {}
        for value in common.integers(data):
            counts[value] = counts.get(value, 0) + 1

        top_three = sorted(counts, key=counts.get, reverse=True)[:3]

        return str(top_three[0]*top_three[1]*top_three[2])


    def part2(self, data: str) -> str:
        counts = {}
        for value in common.integers(data):
            counts[value] = counts.get(value, 0) + 1

        top_three = sorted(counts, key=counts.get, reverse=False)[:3]

        return str(top_three[0]*top_three[1]*top_three[2])