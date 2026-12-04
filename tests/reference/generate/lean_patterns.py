# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the shares of the classes of local binary pattern of grids, and
a theorem for each list of shares that Lean checks.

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

GRIDS gives the grid of each record, its width, and what the record varies.
Lean compares whole numbers, at doubles that are each a whole number over
the power of two that the theorem names.
The seeded series of lean_series.py are grids of 32 rows of 32 values, of
one sign and of both, and of 64 rows of 64, and the first is there at two
levels, where the level law gives the shares of the first. A grid of 1024
values of one value has every element in the class of eight neighbours at
or above it. The others are three grids of this script. The first has three
rows of three values, the least with an element that has a neighbour on
every side. The second has four rows of six multiples of 1/4, and so eight
elements with a neighbour on every side, which fall in seven classes. Three
of their neighbours beside, above or below are equal to the element, and
count as at or above it, and six diagonal neighbours are on the other side
of the element from the corner of the grid in their direction. The third
grid has 30 rows of 32 values between 0.05 and 0.95.
"""

import math
from fractions import Fraction

from certificates import DECIDE, Certificates
from lean_series import CONSTANT, LARGE, POSITIVE, SCALE, SCALED_DOWN, SCALED_UP, SIGNED
from lean_series import SERIES as SHARED

LEAST = "grid_of_3_rows_of_3"
SHORT = "grid_of_4_rows_of_6"
LONG = "grid_of_30_rows_of_32_cycle"
# A grid is a prefix, then a cycle taken a number of times, and with it its
# width
SERIES = {
    LEAST: ((["1.5", "0.25", "2"] + ["1", "1.25", "0.5"] + ["2.75", "1.25", "0.75"], [], 0), 3),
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
# What each record varies, with its grid and the width of the grid
GRIDS = [
    ("nothing", POSITIVE, 32),
    ("sign", SIGNED, 32),
    ("constant", CONSTANT, 32),
    ("count_small", LEAST, 3),
    ("count_small", SHORT, 6),
    ("count_small", LONG, 32),
    ("count_large", LARGE, 64),
]
# What the grid of each level varies, and the level
LEVELS = {SCALED_UP: ("level_up", Fraction(2) ** SCALE), SCALED_DOWN: ("level_down", Fraction(1, 2**SCALE))}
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
    doubles = {series: out.series(series, *stored) for series, (stored, _) in SERIES.items()}

    for varies, series, width in GRIDS:
        if series not in doubles:
            doubles[series] = out.shared(series, *SHARED[series])
        xs = doubles[series]
        assert len(xs) % width == 0
        classes, equal, unlike_corner = pattern_classes(xs, width)
        assert len(classes) == (width - 2) * (len(xs) // width - 2)
        if series == LEAST:
            assert len(classes) == 1
        elif varies == "constant":
            assert set(classes) == {8}
        else:
            assert 9 in classes and len(set(classes)) > 5
        if series == SHORT:
            assert all((4 * x).denominator == 1 for x in xs)
            assert len(classes) == 8 and len(set(classes)) == 7 and equal == 3 and unlike_corner == 6
        shares = [Fraction(classes.count(c), len(classes)) for c in range(10)]
        exact = all(Fraction(float(share)) == share for share in shares)
        assert exact == (series in (LEAST, SHORT) or varies == "constant")
        power = max(x.denominator.bit_length() - 1 for x in xs)
        with out.varying(varies):
            out.vector(
                "local_binary_patterns",
                series,
                f"localBinaryPatterns ({series}.map (↑) : List ℝ) {width}",
                f"localBinaryPatterns_rows_whole _ {width} (2 ^ {power}) {DECIDE} {DECIDE}",
                shares,
                0 if exact else 1,
                f"each share is a count over {len(classes)} that is a double"
                if exact
                else "each share is the quotient of two whole numbers, which the division rounds once",
                {"width": width},
                named=varies == "nothing",
            )
        if varies != "nothing":
            continue
        for scaled, (level_varies, level) in LEVELS.items():
            moved = out.shared(scaled, *SHARED[scaled])
            assert moved == [x * level for x in xs]
            # The level leaves every comparison of the library as well
            assert pattern_classes(moved, width) == (classes, equal, unlike_corner)
            with out.varying(level_varies):
                out.level(
                    "local_binary_patterns",
                    scaled,
                    f"localBinaryPatterns ({scaled}.map (↑) : List ℝ) {width}",
                    f"localBinaryPatterns_level _ {width} (by norm_num)",
                    f"local_binary_patterns_{series}",
                    level,
                    0,
                    {"width": width},
                )

    out.store("patterns", "Patterns", ["Patterns"], "the local binary patterns of a grid")


if __name__ == "__main__":
    main()
