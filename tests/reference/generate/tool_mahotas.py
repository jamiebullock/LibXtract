# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes mahotas's values of the features it computes, on the grids that
series.py writes, to tests/reference/values/tool_mahotas.json.

usage: tool_mahotas.py
"""

from importlib.metadata import version

import mahotas
import numpy as np

import grids
import series as stored
import tools

# The (column offset, row offset) of each of mahotas's four directions
DIRECTIONS = [(1, 0), (1, 1), (0, 1), (-1, 1)]
# The column of each feature in mahotas's Haralick features
HARALICK = [(0, "angular_second_moment"), (1, "cooccurrence_contrast"), (2, "cooccurrence_correlation"),
            (4, "inverse_difference_moment")]


def main():
    out = tools.Values("tool_mahotas", "mahotas", f"mahotas {version('mahotas')}, numpy {np.__version__}",
                       "https://github.com/luispedro/mahotas", "MIT", "tool_mahotas.py")
    for name, width, _ in grids.grids():
        levels = tools.series(stored.quantised_name(name, stored.GRID_LEVELS)).reshape(-1, width).astype(np.uint8)
        haralick = mahotas.features.haralick(levels, ignore_zeros=False, return_mean=False)
        for direction, (column_offset, row_offset) in enumerate(DIRECTIONS):
            data = stored.cooccurrence_name(name, column_offset, row_offset, True)
            for column, feature in HARALICK:
                out.add(feature, data, haralick[direction, column],
                        f"mahotas.features.haralick(g, ignore_zeros=False, return_mean=False)[{direction}, {column}], "
                        f"g the grid of {stored.GRID_LEVELS} levels that x counts the pairs of",
                        arguments=None)
    out.write()


if __name__ == "__main__":
    main()
