# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes five pairs of frames, the correlation of two of them, the
correlation at every lag of two, the lag of the largest correlation of two,
and a theorem for every one of those values and lists of values that Lean
checks.

usage: lean_correlation.py

The series go to ../series, the values to ../values/lean_correlation.json
and the theorems to spec/XtractSpec/Records/Correlation.lean. A series is
two frames, the first and then the second. It is stored in decimal, as a
prefix and a cycle that follows it a number of times, and the correlation is
that of the doubles nearest its values, which is what the library is given:
the theorems state each double as a fraction. A theorem says that an
expected value is within half a unit in its last place of the value of the
feature's definition. This script only proposes the values; run `lake build`
in spec to have them checked.

The first pair has two frames of four multiples of 1/2 whose means are whole
numbers, on which the library's sums are exact, and a correlation above
zero. The second has two frames of 500 values, a cycle of eight that the
second frame starts half way through, and a correlation below zero. The
third has two frames of 20 of those values, for the correlation at every
lag, whose result is nearly as long as its data.

The last two are for the lag of the largest correlation. One has two frames
of eight whole numbers with a period of four, the second a quarter of the
period behind the first, so that the correlation is as large two lags below
zero as two above, and the library's arithmetic is exact up to the division
that every lag shares. The other has two frames of 52 values with a period
of seven, the second three values ahead of the first.
"""

import math
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    Carried,
    Certificates,
    cast,
    half_unit,
    nearest_root,
    pairs,
    stated_signed_roots,
)

SHORT = "two_frames_of_4_with_whole_means"
LONG = "two_frames_of_500_for_correlation"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["1", "2", "3", "6"] + ["2.5", "0.5", "1", "4"], [], 0),
    LONG: ([], ["0.3", "0.8", "0.15", "0.55", "0.95", "0.2", "0.65", "0.05"], 125),
}
TIED = "two_frames_of_8_with_equal_lags"
SEVENS = ["0.3", "0.8", "0.15", "0.55", "0.95", "0.2", "0.65"]
AHEAD = "two_frames_of_52_three_apart"
LAGS = {
    TIED: (["1", "3", "2", "0", "1", "3", "2", "0"] + ["2", "0", "1", "3", "2", "0", "1", "3"], [], 0),
    AHEAD: (SEVENS[1:], SEVENS, 14),
}
LAGGED = "two_frames_of_20_for_correlation"
LAGGED_SERIES = ([], SERIES[LONG][1], 5)


def lagged_sums_as_the_library(first, second):
    """The sum of the products of the differences of two frames from their
    means at each lag, by the library's operations in its order. The library
    multiplies the differences of each frame by a power of two first, which
    is exact and scales each sum and its bound alike."""

    def mean(values):
        offset = Carried(0)
        for value in values[1:]:
            offset = offset + (value - values[0])
        return values[0] + offset / len(values)

    count = len(first)
    mean_first, mean_second = mean(first), mean(second)
    sums = []
    for lag in range(-(count - 1), count):
        total = Carried(0)
        for n in range(max(0, -lag), min(count, count - lag)):
            total = total + (first[n + lag] - mean_first) * (second[n] - mean_second)
        sums.append(total)
    return sums


def sums_as_the_library(first, second):
    """The sum of the products of the differences of two frames from their
    means, and the sum of the squares of those of each, by the library's
    operations in its order. The library multiplies the differences of each
    frame by a power of two first, which is exact and scales each sum and
    its bound alike."""

    def mean(values):
        offset = Carried(0)
        for value in values[1:]:
            offset = offset + (value - values[0])
        return values[0] + offset / len(values)

    def squares(values, centre):
        total = Carried(0)
        for value in values:
            total = total + (value - centre) * (value - centre)
        return total

    mean_first, mean_second = mean(first), mean(second)
    products = Carried(0)
    for a, b in zip(first, second):
        products = products + (a - mean_first) * (b - mean_second)
    return products, squares(first, mean_first), squares(second, mean_second)


def main():
    out = Certificates()

    def data(series):
        return f"({series}.map (↑) : List ℝ)"

    for series, (prefix, cycle, repeats) in SERIES.items():
        xs = out.series(series, prefix, cycle, repeats)
        half = len(xs) // 2
        first, second = xs[:half], xs[half:]
        mean_first, mean_second = sum(first) / half, sum(second) / half
        products = sum((a - mean_first) * (b - mean_second) for a, b in zip(first, second))
        squares = [sum((a - mean_first) ** 2 for a in first), sum((b - mean_second) ** 2 for b in second)]
        carried = sums_as_the_library([Carried(x) for x in first], [Carried(x) for x in second])
        assert [value.exact for value in carried] == [products] + squares
        sign = 1 if products >= 0 else -1
        square = products**2 / (squares[0] * squares[1])
        expected = sign * nearest_root(square)
        assert Fraction(expected) ** 2 != square
        # The quotient moves by what its sums move, and the square root of a sum by no more than the sum
        moved = [value.bound / abs(value.exact) for value in carried]
        of_sums = math.ceil(((1 + moved[0]) / ((1 - moved[1]) * (1 - moved[2])) - 1) / ROUNDING)
        exact = series == SHORT
        assert exact == (of_sums == 0) and (products > 0) == exact
        # The library limits the quotient to the range from -1 to 1, which it is well inside
        assert abs(expected) < 0.99
        theorem = (
            f"|pearsonCorrelation {data(series)} - {cast(expected)}| ≤ {cast(half_unit(expected))} :=\n"
            f"  pearsonCorrelation_within_of_rat {' '.join([DECIDE] * 7)}"
        )
        out.add(
            "pearson_correlation",
            series,
            theorem,
            expected,
            True,
            None,
            of_sums + 4,
            "the two square roots, their product and the division; every value is a multiple of 1/2 and each "
            "mean is a whole number, so each difference, each product and each addition is exact"
            if exact
            else "the rounding of each of the library's operations on the way to its three sums, carried "
            f"through them from the exact values, moves the quotient by at most {of_sums} times its rounding; "
            "the two square roots, their product and the division",
            False,
        )

    for series in (SHORT, LAGGED):
        if series == SHORT:
            xs = [Fraction(float(value)) for value in SERIES[SHORT][0]]
        else:
            xs = out.series(series, *LAGGED_SERIES)
        half = len(xs) // 2
        first, second = xs[:half], xs[half:]
        mean_first, mean_second = sum(first) / half, sum(second) / half
        squares = [sum((a - mean_first) ** 2 for a in first), sum((b - mean_second) ** 2 for b in second)]
        products = [
            sum(
                (first[n + lag] - mean_first) * (second[n] - mean_second)
                for n in range(max(0, -lag), min(half, half - lag))
            )
            for lag in range(-(half - 1), half)
        ]
        carried = lagged_sums_as_the_library([Carried(x) for x in first], [Carried(x) for x in second])
        assert [value.exact for value in carried] == products
        signed = [(1 if value >= 0 else -1, value**2 / (squares[0] * squares[1])) for value in products]
        correlations, bounds = stated_signed_roots(signed)
        largest = max(abs(value) for value in correlations)
        # Both signs among the correlations, and none at a limit
        assert min(correlations) < 0 < max(correlations) and largest < 0.99
        _, spread_first, spread_second = sums_as_the_library(
            [Carried(x) for x in first], [Carried(x) for x in second]
        )
        assert [spread_first.exact, spread_second.exact] == squares
        # A quotient moves by what its sum moves over the divisor, and by what the two sums under the
        # square roots move, each root by no more than its sum
        gain = 1 / ((1 - spread_first.bound / squares[0]) * (1 - spread_second.bound / squares[1]))
        divisor = Fraction(nearest_root(squares[0] * squares[1])) * (1 - 2 * ROUNDING)
        of_sums = math.ceil(
            max(
                gain * value.bound / divisor + abs(Fraction(correlation)) * (gain - 1)
                for value, correlation in zip(carried, correlations)
            )
            / (ROUNDING * Fraction(largest))
        )
        exact = series == SHORT
        assert exact == (of_sums == 0)
        out.add(
            "normalised_cross_correlation",
            series,
            f"EachWithin (normalisedCrossCorrelation {data(series)})\n    {pairs(correlations, bounds)} :=\n"
            f"  normalisedCrossCorrelation_within {' '.join([DECIDE] * 4)}",
            correlations,
            True,
            None,
            of_sums + 4,
            "the two square roots, their product and the division; every value is a multiple of 1/2 and each "
            "mean is a whole number, so each difference, each product and each addition is exact"
            if exact
            else "the rounding of each of the library's operations on the way to its sums, carried through "
            f"them from the exact values, moves a quotient by at most {of_sums} times the rounding of the "
            "largest; the two square roots, their product and the division",
            False,
        )

    for series, (prefix, cycle, repeats) in LAGS.items():
        xs = out.series(series, prefix, cycle, repeats)
        half = len(xs) // 2
        first, second = xs[:half], xs[half:]
        mean_first, mean_second = sum(first) / half, sum(second) / half
        products = [
            sum(
                (first[n + lag] - mean_first) * (second[n] - mean_second)
                for n in range(max(0, -lag), min(half, half - lag))
            )
            for lag in range(-(half - 1), half)
        ]
        # The search of the library: outward from a lag of zero, the lag below zero first
        best = half - 1
        for distance in range(1, half):
            for index in (half - 1 - distance, half - 1 + distance):
                if products[index] > products[best]:
                    best = index
        lag = best - (half - 1)
        others = [value for index, value in enumerate(products) if index != best]
        tied = series == TIED
        if tied:
            # As large at the opposite lag, and every sum is exact, so the library's quotients are equal too
            assert lag < 0 and products[half - 1 - lag] == products[best]
            carried = lagged_sums_as_the_library([Carried(x) for x in first], [Carried(x) for x in second])
            assert all(value.bound == 0 for value in carried)
        else:
            # Larger than at any other lag by far more than the rounding of the library's sums
            assert lag > 0 and all(products[best] - value > Fraction(1, 1000) * products[best] for value in others)
        theorem = (
            f"crossCorrelationLag {data(series)} = {cast(lag)} :=\n"
            f"  crossCorrelationLag_eq_of_rat {best} {' '.join([DECIDE] * 5)}"
        )
        out.add(
            "cross_correlation_lag",
            series,
            theorem,
            float(lag),
            True,
            None,
            0,
            "the lag is a whole number; the correlation is as large at the opposite lag, and each sum of the "
            "library's is exact, so its two quotients are equal and it keeps the lag below zero as the "
            "definition does"
            if tied
            else "the lag is a whole number; the sum of the products at that lag is above the sum at any other "
            "by more than a thousandth of itself, which is far more than the rounding of the library's sums",
            True,
        )

    out.store("correlation", "Correlation", ["Correlation"], "the correlation of two frames")


if __name__ == "__main__":
    main()
