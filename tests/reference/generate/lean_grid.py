# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the moments and the central moments of grids, four lists of
central moments with the normalised moments of each, four lists of
normalised moments with the invariants of Hu of each, and a theorem for
every list of those values that Lean checks.

usage: lean_grid.py

The series go to ../series, the values to ../values/lean_grid.json and the
theorems to spec/XtractSpec/Records/Grid.lean. A series is a grid stored by
rows. It is stored in decimal, as a prefix and a cycle that follows it a
number of times, and the moments are those of the doubles nearest its
values, which is what the library is given: the theorems state each double
as a fraction. A theorem says of each expected value of a record that it is
the value of the feature's definition at its place, or within half a unit in
its last place of it. This script only proposes the values; run `lake build`
in spec to have them checked.

GRIDS gives the grid of each record of the moments and of the central
moments, its width, and what the record varies. Lean takes the sums of a
moment in whole numbers, at doubles that are each a whole number over the
power of two that the theorem names, and for a central moment the theorem
names the sum of the numerators and their two moments of the first order,
which give the centre. The seeded series of
lean_series.py are grids of 32 rows of 32 values, of one sign and of both,
and of 64 rows of 64, and the first is there at two levels, where the level
law of each feature gives its values. The others are 1024 values of one
value, the series of one value, and two grids of this script. The first of
those has three rows of four multiples of 1/4, two of them zero, that sum to
16, on which the library's arithmetic is exact. The second has 30 rows of 32
values, a cycle of six values between 0.05 and 0.9, so that each row begins
two values further into the cycle than the one before it.

The central moments are not those of a stored grid either:
`normalised_moments` reads eight of them in the order of the result of
`grid_central_moments`. The first list has moments above zero, and varies
nothing. The second has a sum of 16, whose square root is 4, and multiples
of powers of two, one of them zero and two below zero, on which the
library's arithmetic is exact. The third has decimals of both signs and a
sum of 440, and the fourth is the value 4 eight times.

The normalised moments are not those of a stored grid: `hu_moments` reads
seven of them in the order of the result of `normalised_moments`. The first
list has decimals above zero, and varies nothing. The second has powers of
two and small multiples of them, of both signs, on which the library's
arithmetic is exact, the third has decimals of both signs, and the fourth is
a quarter seven times.
"""

import math
from fractions import Fraction

from certificates import DECIDE, ROUNDING, Carried, Certificates, pairs, stated, stated_signed_roots
from lean_series import CONSTANT, LARGE, ONE_VALUE, POSITIVE, SCALE, SCALED_DOWN, SCALED_UP, SIGNED
from lean_series import SERIES as SHARED

SHORT = "grid_of_3_rows_of_4"
LONG = "grid_of_30_rows_cycle"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["1", "0", "2.5", "0.5", "3", "1.5", "0", "2", "0.25", "4", "1", "0.25"], [], 0),
    LONG: ([], ["0.5", "0.05", "0.8", "0.2", "0.9", "0.3"], 160),
}
# What each record of the moments and of the central moments of a grid
# varies, with its grid and the width of the grid
GRIDS = [
    ("nothing", POSITIVE, 32),
    ("sign", SIGNED, 32),
    ("constant", CONSTANT, 32),
    ("count_small", SHORT, 4),
    ("count_small", LONG, 32),
    ("count_least", ONE_VALUE, 1),
    ("count_large", LARGE, 64),
]
# What the grid of each level varies, and the level
LEVELS = {SCALED_UP: ("level_up", Fraction(2) ** SCALE), SCALED_DOWN: ("level_down", Fraction(1, 2**SCALE))}
# The lists of central moments, each with what its record varies
CENTRAL_MOMENTS = {
    "central_moments_above_zero": (
        "nothing",
        (["440", "37500.5", "812.25", "32950.1", "1200.75", "640.3", "310.9", "95.6"], [], 0),
    ),
    "central_moments_of_a_sum_of_16": ("sign", (["16", "17.5", "-1.75", "9.25", "5.5", "0", "1.25", "-1"], [], 0)),
    "central_moments_in_decimal": (
        "sign",
        (["440", "37500.5", "-812.25", "32950.1", "1200.75", "-640.3", "310.9", "-95.6"], [], 0),
    ),
    "central_moments_of_4": ("constant", ([], ["4"], 8)),
}
# The lists whose normalised moments are doubles
EXACT_CENTRAL_MOMENTS = ("central_moments_of_a_sum_of_16", "central_moments_of_4")
# The lists of normalised moments, each with what its record varies
MOMENTS = {
    "moments_above_zero": ("nothing", (["0.19", "0.013", "0.11", "0.041", "0.023", "0.017", "0.036"], [], 0)),
    "moments_in_powers_of_two": ("sign", (["0.5", "0.125", "0.25", "0.25", "-0.125", "0.0625", "-0.375"], [], 0)),
    "moments_in_decimal": ("sign", (["0.19", "0.013", "0.11", "0.041", "-0.023", "0.017", "-0.036"], [], 0)),
    "moments_of_a_quarter": ("constant", ([], ["0.25"], 7)),
}
ORDERS = [(0, 0), (1, 0), (0, 1), (2, 0), (1, 1), (0, 2), (3, 0), (2, 1), (1, 2), (0, 3)]
CENTRAL = [(0, 0), (2, 0), (1, 1), (0, 2), (3, 0), (2, 1), (1, 2), (0, 3)]


def central_as_the_library(values, width, zero):
    """The central moments by the library's operations in its order, on
    values of the type of `zero`, and every value met on the way."""
    height = len(values) // width
    met = []
    total = total_x = total_y = zero
    for y in range(height):
        row = values[y * width : (y + 1) * width]
        row_sum = row_x = zero
        for x, value in enumerate(row):
            row_sum = row_sum + value
            row_x = row_x + x * value
            met += [row_sum, x * value, row_x]
        total = total + row_sum
        total_x = total_x + row_x
        total_y = total_y + y * row_sum
        met += [total, total_x, y * row_sum, total_y]
    centre_x = total_x / total
    centre_y = total_y / total
    met += [centre_x, centre_y]
    mu20 = mu11 = mu02 = mu30 = mu21 = mu12 = mu03 = zero
    for y in range(height):
        dy = y - centre_y
        row = values[y * width : (y + 1) * width]
        row_sum = row_x = row_xx = row_xxx = zero
        for x, value in enumerate(row):
            dx = x - centre_x
            row_sum = row_sum + value
            row_x = row_x + dx * value
            row_xx = row_xx + dx * dx * value
            row_xxx = row_xxx + dx * dx * dx * value
            met += [dx, dx * value, dx * dx, dx * dx * value, dx * dx * dx, dx * dx * dx * value]
            met += [row_sum, row_x, row_xx, row_xxx]
        mu20 = mu20 + row_xx
        mu11 = mu11 + dy * row_x
        mu02 = mu02 + dy * dy * row_sum
        mu30 = mu30 + row_xxx
        mu21 = mu21 + dy * row_xx
        mu12 = mu12 + dy * dy * row_x
        mu03 = mu03 + dy * dy * dy * row_sum
        met += [dy, dy * row_x, dy * dy, dy * dy * row_sum, dy * row_xx, dy * dy * row_x, dy * dy * dy]
        met += [dy * dy * dy * row_sum, mu20, mu11, mu02, mu30, mu21, mu12, mu03]
    return [total, mu20, mu11, mu02, mu30, mu21, mu12, mu03], met


def central_roundings(xs, width, centre_x, centre_y, p, q):
    """A bound on the rounding of a central moment, in roundings: of each
    deviation from the centre, which is a ratio of rounded sums, of each
    product and of each addition."""
    height = len(xs) // width
    total = abs(sum(xs))
    magnitudes = sum(abs(value) for value in xs)
    of_centre_x = (width + height) * (
        sum(index % width * abs(value) for index, value in enumerate(xs)) + abs(centre_x) * magnitudes
    ) / total
    of_centre_y = (width + height) * (
        sum(index // width * abs(value) for index, value in enumerate(xs)) + abs(centre_y) * magnitudes
    ) / total
    bound = Fraction(0)
    for index, value in enumerate(xs):
        dx = abs(index % width - centre_x)
        dy = abs(index // width - centre_y)
        term = dx**p * dy**q * abs(value)
        if p:
            bound += abs(value) * p * dx ** (p - 1) * dy**q * (dx + of_centre_x)
        if q:
            bound += abs(value) * q * dy ** (q - 1) * dx**p * (dy + of_centre_y)
        bound += (p + q + width + height - 2) * term
    return bound


def hu_as_the_library(nu20, nu11, nu02, nu30, nu21, nu12, nu03):
    """The invariants of Hu by the library's operations in its order."""
    spread = nu20 - nu02
    sum_x = nu30 + nu12
    sum_y = nu21 + nu03
    difference_x = nu30 - 3 * nu12
    difference_y = 3 * nu21 - nu03
    return [
        nu20 + nu02,
        spread * spread + 4 * nu11 * nu11,
        difference_x * difference_x + difference_y * difference_y,
        sum_x * sum_x + sum_y * sum_y,
        difference_x * sum_x * (sum_x * sum_x - 3 * sum_y * sum_y)
        + difference_y * sum_y * (3 * sum_x * sum_x - sum_y * sum_y),
        spread * (sum_x * sum_x - sum_y * sum_y) + 4 * nu11 * sum_x * sum_y,
        difference_y * sum_x * (sum_x * sum_x - 3 * sum_y * sum_y)
        - difference_x * sum_y * (3 * sum_x * sum_x - sum_y * sum_y),
    ]


def moments_of_grids(out):
    """Adds the records of `grid_moments` and of `grid_central_moments`."""
    doubles = {}
    for series, (prefix, cycle, repeats) in SERIES.items():
        doubles[series] = out.series(series, prefix, cycle, repeats)
    assert all((4 * value).denominator == 1 for value in doubles[SHORT])

    def data(series):
        return f"({series}.map (↑) : List ℝ)"

    for varies, series, width in GRIDS:
        if series not in doubles:
            doubles[series] = out.shared(series, *SHARED[series])
        xs = doubles[series]
        height = len(xs) // width
        exact = series in (SHORT, ONE_VALUE)
        named = varies == "nothing"
        terms = [[(index % width) ** p * (index // width) ** q * x for index, x in enumerate(xs)] for p, q in ORDERS]
        moments = [sum(of_order) for of_order in terms]
        # The bound on a sum is that of the magnitudes of its terms
        magnitudes = max(sum(abs(term) for term in of_order) for of_order in terms)
        roundings = math.ceil((width + height + 4) * magnitudes / max(abs(moment) for moment in moments))
        power = max(x.denominator.bit_length() - 1 for x in xs)
        with out.varying(varies):
            out.wholes(
                "grid_moments",
                series,
                f"gridMoments {data(series)} {width}",
                f"gridMoments_cast_whole _ {width} (2 ^ {power}) {DECIDE}",
                moments,
                0 if exact else roundings,
                "every value is a multiple of 1/4 and every column and row is a whole number, so each product and "
                "each addition is exact"
                if exact
                else "for a moment, at most three multiplications by a column in every term, the W - 1 additions "
                "along a row, at most three multiplications of the sum of a row by its row and the H - 1 additions "
                f"of the rows: at most {width + height + 4} roundings of the sum of the magnitudes of its terms, "
                f"which is at most {roundings} of the largest moment",
                {"width": width},
                named=named,
            )

        total = sum(xs)
        # The certificate divides by a power of the sum, which it requires to be above zero
        assert total > 0
        numerators = [int(moment * 2**power) for moment in moments[:3]]
        assert [Fraction(numerator, 2**power) for numerator in numerators] == moments[:3]
        centre_x = moments[1] / total
        centre_y = moments[2] / total
        central = [
            sum((index % width - centre_x) ** p * (index // width - centre_y) ** q * x for index, x in enumerate(xs))
            for p, q in CENTRAL
        ]
        if exact:
            in_doubles, met_in_doubles = central_as_the_library([float(x) for x in xs], width, 0.0)
            in_fractions, met_in_fractions = central_as_the_library(xs, width, Fraction(0))
            assert in_fractions == central
            assert all(Fraction(a) == b for a, b in zip(met_in_doubles, met_in_fractions))
        bound = max(central_roundings(xs, width, centre_x, centre_y, p, q) for p, q in CENTRAL) / max(
            abs(moment) for moment in central
        )
        with out.varying(varies):
            out.wholes(
                "grid_central_moments",
                series,
                f"gridCentralMoments {data(series)} {width}",
                f"gridCentralMoments_cast_whole _ {width} (2 ^ {power}) (T := {numerators[0]}) "
                f"(A := {numerators[1]}) (B := {numerators[2]}) {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}",
                central,
                0 if exact else math.ceil(bound),
                "every value that the library's operations give on the way, repeated in doubles, is the exact one"
                if exact
                else "the centre is a ratio of rounded sums and a deviation from it is a difference of rounded "
                "values; the bound that this, the products and the additions give for a moment, term by term from "
                f"the exact values, is at most {math.ceil(bound)} roundings of the largest moment",
                {"width": width},
                named=named,
            )
        if not named:
            continue
        for scaled, (level_varies, level) in LEVELS.items():
            moved = out.shared(scaled, *SHARED[scaled])
            assert moved == [x * level for x in xs]
            for feature, definition in (("grid_moments", "gridMoments"), ("grid_central_moments", "gridCentralMoments")):
                with out.varying(level_varies):
                    out.level(
                        feature,
                        scaled,
                        f"{definition} {data(scaled)} {width}",
                        f"{definition}_level",
                        f"{feature}_{series}",
                        level,
                        arguments={"width": width},
                    )


def main():
    out = Certificates()
    moments_of_grids(out)

    def data(series):
        return f"({series}.map (↑) : List ℝ)"

    for series, (varies, (prefix, cycle, repeats)) in CENTRAL_MOMENTS.items():
        mu = out.series(series, prefix, cycle, repeats)
        total = mu[0]
        second = [moment / total**2 for moment in mu[1:4]]
        signed = [(1 if moment >= 0 else -1, moment**2 / total**5) for moment in mu[4:]]
        shares, share_bounds = stated(second)
        thirds, third_bounds = stated_signed_roots(signed)
        exact = not any(share_bounds + third_bounds)
        assert exact == (series in EXACT_CENTRAL_MOMENTS)
        # A list of both signs has a moment of the third order below zero, and one of them a moment of zero
        assert any(sign < 0 for sign, _ in signed) == (varies == "sign")
        assert any(square == 0 for _, square in signed) == (series == "central_moments_of_a_sum_of_16")
        # The library divides by the sum twice, and for the third order by its rounded root as well
        largest = max(abs(value) for value in shares + thirds)
        roundings = 0 if exact else math.ceil(max(2 * max(map(abs, shares)), 4 * max(map(abs, thirds))) / largest)
        with out.varying(varies):
            out.add(
                "normalised_moments",
                series,
                f"EachWithin (normalisedMoments {data(series)})\n"
                f"    ({pairs(shares, share_bounds)} ++\n    {pairs(thirds, third_bounds)}) :=\n"
                f"  normalisedMoments_within {DECIDE} {DECIDE} {DECIDE}",
                shares + thirds,
                True,
                None,
                roundings,
                f"the sum is {total} and its square root {math.isqrt(int(total))}, and every moment is a multiple "
                "of a power of two, so each division is exact"
                if exact
                else "the two divisions by the sum, for a moment of the second order; the square root of the sum "
                "and the three divisions, for one of the third, which is smaller",
                exact,
            )

    for series, (varies, (prefix, cycle, repeats)) in MOMENTS.items():
        nu = out.series(series, prefix, cycle, repeats)
        carried = hu_as_the_library(*[Carried(value) for value in nu])
        invariants = [value.exact for value in carried]
        assert invariants == hu_as_the_library(*nu)
        # Where the moments differ no invariant is zero or equal to another, so each has its own place and sign
        assert varies == "constant" or len({abs(value) for value in invariants}) == 7 and 0 not in invariants
        largest = max(abs(value) for value in invariants)
        roundings = math.ceil(max(value.bound for value in carried) / (ROUNDING * largest))
        with out.varying(varies):
            out.vector(
                "hu_moments",
                series,
                f"huMoments {data(series)}",
                "huMoments_cast _",
                invariants,
                roundings,
                "every moment is a small multiple of a power of two, and so is the exact result of each of the "
                "library's operations, which is then a double"
                if roundings == 0
                else "the rounding of each of the library's operations, carried through its expressions from the "
                f"exact values, moves an invariant by at most {roundings} times the rounding of the largest "
                "invariant",
            )

    out.store("grid", "Grid", ["Grid"], "the moments of a grid and the invariants of Hu")


if __name__ == "__main__":
    main()
