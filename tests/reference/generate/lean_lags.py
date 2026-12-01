# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two series, features of each against itself at every lag, and a
theorem for every list of those values that Lean checks.

usage: lean_lags.py

The series go to ../series, the values to ../values/lean_lags.json and the
theorems to spec/XtractSpec/Records/Lags.lean. Each series is stored in
decimal, as a prefix and a cycle that follows it a number of times, and the
features are those of the doubles nearest its values, which is what the
library is given: the theorems state each double as a fraction. A theorem
says of each expected value of a record that it is the value of the feature's
definition at its place, or within half a unit in its last place of it. This
script only proposes the values; run `lake build` in spec to have them
checked.

A result is as long as its series, so the series are short. The first has
eight multiples of 1/4 of both signs with a zero, on which the library's
arithmetic is exact. The second repeats eight values of both signs between
-0.8 and 0.9 five times.

`autocorrelation_fft` has the definition of `autocorrelation`, and records
on the first series and on a third, which repeats the eight values of the
second eight times: the library takes a power of two of at least 2 values.
The library computes it by a transform, whose cosines are no rationals.
Its tolerance is the bound that transform_bound.cpp carries through the
library's own operations, with the tables of the transform of a context
made for the longest series here, as the test makes it, and the script
asserts that the values the tool computes are within that bound of the
exact ones. Each call of `cos`, `sin` and `atan` that makes the tables is
taken as within two units in the last place of its value, which is above
every largest known error of the three in Gladman, Innocente, Mather, Ozaki
and Zimmermann, "Accuracy of Mathematical Functions in Single, Double,
Double Extended, and Quadruple Precision" (hal-03141101, table 3): below one
unit for GNU libc, Apple's library and Microsoft's. Those are the largest
errors a search found and no library promises a bound, so the figure is an
assumption that the tests on the three platforms check.
"""

import math
from fractions import Fraction

from certificates import ROUNDING, Certificates, transform_bounds

SHORT = "eight_quarters_of_both_signs"
LONG = "tenths_of_both_signs_cycle"
POWER = "sixty_four_tenths_of_both_signs"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["1", "-2", "0.5", "0", "3", "-1.25", "2", "-0.75"], [], 0),
    LONG: ([], ["0.6", "-0.1", "0.9", "-0.3", "0.05", "-0.7", "0.2", "-0.8"], 5),
    POWER: ([], ["0.6", "-0.1", "0.9", "-0.3", "0.05", "-0.7", "0.2", "-0.8"], 8),
}
# The series of autocorrelation_fft, whose length is a power of two
TRANSFORMED = [SHORT, POWER]


def all_doubles(values):
    return all(Fraction(float(value)) == value for value in values)


def main():
    out = Certificates()
    doubles = {}
    for series, (prefix, cycle, repeats) in SERIES.items():
        doubles[series] = out.series(series, prefix, cycle, repeats)

    def data(series):
        return f"({series}.map (↑) : List ℝ)"

    assert all((4 * value).denominator == 1 for value in doubles[SHORT])
    # Every result is as long as its series, so the test makes its context for the longest
    longest = max(len(xs) for xs in doubles.values())
    for series in TRANSFORMED:
        xs = doubles[series]
        n = len(xs)
        correlations = [sum(a * b for a, b in zip(xs, xs[lag:])) / n for lag in range(n)]
        computed = transform_bounds("autocorrelation_fft", xs, longest)
        assert len(computed) == n
        assert all(abs(value - exact) <= bound for (value, bound), exact in zip(computed, correlations))
        largest = Fraction(max(abs(float(value)) for value in correlations))
        roundings = math.ceil(max(bound for _, bound in computed) / (ROUNDING * largest))
        out.vector(
            "autocorrelation_fft",
            series,
            f"autocorrelation {data(series)}",
            "autocorrelation_cast _",
            correlations,
            roundings,
            f"at most {roundings} times the rounding of the largest value: the most that the library's operations "
            f"can move a value, which tests/reference/generate/transform_bound.cpp carries through them, the "
            f"transform of the series padded to twice its length by Ooura's file compiled on a type that carries "
            f"each value with a bound, the squares, the cosine transform and the division, with the tables of a "
            f"context made for {longest} values; each call of cos, sin and atan that makes the tables is taken as "
            f"within two units in the last place of its value (an assumption: the largest known errors of the "
            f"three in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, hal-03141101, are below one "
            f"unit, and no library promises a bound)",
        )

    for series in [SHORT, LONG]:
        xs = doubles[series]
        n = len(xs)
        exact = series == SHORT

        products = [[a * b for a, b in zip(xs, xs[lag:])] for lag in range(n)]
        correlations = [sum(terms) / n for terms in products]
        # The terms have both signs, and their magnitudes at any lag sum to
        # at most the sum at lag zero, which is N times the largest result
        assert all(sum(abs(term) for term in terms) <= n * correlations[0] for terms in products)
        assert correlations[0] == max(abs(value) for value in correlations)
        assert not exact or all_doubles(correlations)
        out.vector(
            "autocorrelation",
            series,
            f"autocorrelation {data(series)}",
            "autocorrelation_cast _",
            correlations,
            0 if exact else n + 1,
            "every value is a multiple of 1/4, so each product and each addition is exact, and the division by "
            "8 gives the quotient itself, which is a double"
            if exact
            else "the product in every term and at most N - 1 additions, in a sum whose magnitudes are at most "
            "those of the sum at lag zero, which gives the largest result; the division",
        )

        distances = [sum(abs(a - b) for a, b in zip(xs, xs[lag:])) / n for lag in range(n)]
        assert not exact or all_doubles(distances)
        out.vector(
            "amdf",
            series,
            f"amdf {data(series)}",
            "amdf_cast _",
            distances,
            0 if exact else n + 1,
            "every value is a multiple of 1/4, so each difference and each addition is exact, and the division "
            "by 8 gives the quotient itself, which is a double"
            if exact
            else "the difference in every term and at most N - 1 additions of terms of one sign; the division",
        )

        squares = [sum((a - b) ** 2 for a, b in zip(xs, xs[lag:])) / n for lag in range(n)]
        assert not exact or all_doubles(squares)
        out.vector(
            "asdf",
            series,
            f"asdf {data(series)}",
            "asdf_cast _",
            squares,
            0 if exact else n + 3,
            "every value is a multiple of 1/4, so each difference, each square and each addition is exact, and "
            "the division by 8 gives the quotient itself, which is a double"
            if exact
            else "the difference, which its square counts twice, and the square, in every term, and at most "
            "N - 1 additions of terms of one sign; the division",
        )

    out.store("lags", "Lags", ["Lags"], "the features of a series against itself at every lag")


if __name__ == "__main__":
    main()
