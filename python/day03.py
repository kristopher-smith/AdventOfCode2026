"""Day 3."""
import common
# Helpers live in common.py: lines, words, integers, Point, Grid, bfs, dijkstra.


class Day03:
    def find_all_indices(self, s: str, char: str) -> list[int]:
        """Helper function for locating trees within a mapped forest row.
        takes the full string and char as input, returns all indices within string of char."""
        return [i for i, c in enumerate(s) if c == char]


    def part1(self, data: str) -> str:
        # Parse with lines(data) / words(data) / integers(data), or Grid(data).
        map = common.lines(data)
        tree_loc = {}

        for idx, row in enumerate(map):
            tree_loc[idx] = self.find_all_indices(row, '#')

        pairs = {}
        for row, cols in tree_loc.items():
            for a in range(len(cols)):
                for b in range(a + 1, len(cols)):
                    key = (cols[a], cols[b])
                    if key not in pairs:
                        pairs[key] = []
                    pairs[key].append(row)

        matches = {k: v for k, v in pairs.items() if len(v) > 1}

        square_count = 0
        for (c1, c2), rows in matches.items():
            width = c2 - c1
            for i in range(len(rows)):
                for j in range(i + 1, len(rows)):
                    if rows[j] - rows[i] == width:
                        square_count += 1

        return str(square_count)



    def part2(self, data: str) -> str:
        grid = common.lines(data)

        trees = []
        for r, row in enumerate(grid):
            for c in self.find_all_indices(row, '#'):
                trees.append((r, c))
        # print(trees)
        tree_set = set(trees)
        # print(tree_set)

        count = 0
        for r1, c1 in trees:
            for r2, c2 in trees:
                if (r1, c1) == (r2, c2):
                    continue
                dr = r2 - r1
                dc = c2 - c1
                # Rotate the side vector 90 degrees: (dr, dc) -> (-dc, dr)
                r3, c3 = r2 - dc, c2 + dr
                r4, c4 = r1 - dc, c1 + dr
                if (r3, c3) in tree_set and (r4, c4) in tree_set:
                    count += 1

        return str(count // 4)