# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two grids, the shares of the classes of local binary pattern of
each, and a theorem for each list of shares that Lean checks.

usage: lean_patterns.py

The grids go to ../series, the values to ../values/lean_patterns.json and the
theorems to spec/XtractSpec/Records/Patterns.lean. Each grid is stored by
rows in decimal, as a prefix and a cycle that follows it a number of times,
and the shares are those of the doubles nearest its values, which is what
the library is given: the theorems state each double as a fraction. A theorem
says of each expected value of a record that it is the value of the feature's
definition at its place, or within half a unit in its last place of it. This
script only proposes the values; run `lake build` in spec to have them
checked.

The first grid has four rows of six multiples of 1/4, and so eight elements
with a neighbour on every side, which fall in seven classes. Three of their
neighbours beside, above or below are equal to the element, and count as at
or above it, and six diagonal neighbours are on the other side of the
element from the corner of the grid in their direction. The second grid has
30 rows of 32 values between 0.05 and 0.95.
"""

import math
from fractions import Fraction

from certificates import Certificates

SHORT = "grid_of_4_rows_of_6"
LONG = "grid_of_30_rows_of_32_cycle"
# A grid is a prefix, then a cycle taken a number of times, and with it its
# width
SERIES = {
    SHORT: (
        (
            ["2.5", "2", "0.5", "2.25", "2.5", "2.25"]
            + ["1.25", "0.5", "1", "2.25", "3.75", "1.25"]
            + ["0.25", "0.5", "3", "0.25", "1.75", "2.75"]
            + ["2", "3.5", "3.25", "1", "0.25", "0.25"],
            [],
            0,
        ),
        6,
    ),
    LONG: (
        (
            ["0.35", "0.6", "0.15"],
            ["0.3", "0.8", "0.1", "0.5", "0.95", "0.2", "0.6", "0.05", "0.7", "0.4", "0.85"],
            87,
        ),
        32,
    ),
}
# The square root of 2 is between these
ROOT_BELOW = Fraction(math.isqrt(2 * 10**60), 10**30)
ROOT_ABOVE = ROOT_BELOW + Fraction(1, 10**30)
# The weight the library gives the two elements beside a diagonal neighbour
SIDE_WEIGHT = 0.70710678118654752440 - 0.5


def diagonal_at_or_above(centre, side, other_side, corner):
    """Whether the value at a distance of 1 from the centre towards a corner
    is at or above the centre: the sign of (sqrt 2 / 2 - 1/2) times the
    differences of the two sides from the centre, plus half that of the
    corner. Decided by comparing squares, as the theorem decides it, and
    checked against the library's rounded sum."""
    sides, of_corner = (side - centre) + (other_side - centre), corner - centre
    if sides >= 0:
        at_or_above = sides - of_corner <= 0 or (sides - of_corner) ** 2 <= 2 * sides**2
    else:
        at_or_above = sides - of_corner <= 0 and 2 * sides**2 <= (sides - of_corner) ** 2
    ends = [(root / 2 - Fraction(1, 2)) * sides + of_corner / 2 for root in (ROOT_BELOW, ROOT_ABOVE)]
    # The sum is zero only when both of its terms are, and is otherwise
    # further from zero than the rounding of the library's operations, fused
    # or not, can move it
    assert (sides == 0 and of_corner == 0) or min(abs(end) for end in ends) > (abs(sides) + abs(of_corner)) / 2**40
    assert all((end >= 0) == at_or_above for end in ends)
    rounded_sides = (float(side) - float(centre)) + (float(other_side) - float(centre))
    assert (SIDE_WEIGHT * rounded_sides + 0.5 * (float(corner) - float(centre)) >= 0.0) == at_or_above
    return at_or_above


def pattern_classes(xs, width):
    """The class of each element with a neighbour on every side, and how
    many neighbours beside, above or below are equal to their element and
    how many diagonal neighbours compare as their corner does not."""
    height = len(xs) // width
    classes, equal, unlike_corner = [], 0, 0

    def at(row, column):
        return xs[row * width + column]

    for y in range(1, height - 1):
        for x in range(1, width - 1):
            centre = at(y, x)
            around = []
            for p, (down, right) in enumerate(((0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1), (1, 0), (1, 1))):
                if p % 2 == 0:
                    around.append(at(y + down, x + right) >= centre)
                    equal += at(y + down, x + right) == centre
                else:
                    around.append(
                        diagonal_at_or_above(centre, at(y + down, x), at(y, x + right), at(y + down, x + right))
                    )
                    unlike_corner += around[-1] != (at(y + down, x + right) >= centre)
            changes = sum(1 for p in range(8) if around[p] != around[(p + 1) % 8])
            classes.append(sum(around) if changes <= 2 else 9)
    return classes, equal, unlike_corner


def main():
    out = Certificates()

    for series, ((prefix, cycle, repeats), width) in SERIES.items():
        xs = out.series(series, prefix, cycle, repeats)
        exact = series == SHORT
        assert len(xs) % width == 0
        classes, equal, unlike_corner = pattern_classes(xs, width)
        assert len(classes) == (width - 2) * (len(xs) // width - 2)
        assert 9 in classes and len(set(classes)) > 5
        if exact:
            assert all((4 * x).denominator == 1 for x in xs)
            assert len(classes) == 8 and len(set(classes)) == 7 and equal == 3 and unlike_corner == 6
        out.vector(
            "local_binary_patterns",
            series,
            f"localBinaryPatterns ({series}.map (↑) : List ℝ) {width}",
            "localBinaryPatterns_rows _ _",
            [Fraction(classes.count(c), len(classes)) for c in range(10)],
            0 if exact else 1,
            "each share is a count over 8, which is a double"
            if exact
            else "each share is the quotient of two whole numbers, which the division rounds once",
            {"width": width},
        )

    out.store("patterns", "Patterns", ["Patterns"], "the local binary patterns of a grid")


if __name__ == "__main__":
    main()
