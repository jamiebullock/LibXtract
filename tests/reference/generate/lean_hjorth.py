# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two series, the parameters of Hjorth of each, and a theorem for
every one of those values that Lean checks.

usage: lean_hjorth.py

The series go to ../series, the values to ../values/lean_hjorth.json and the
theorems to spec/XtractSpec/Records/Hjorth.lean. Each series is stored in
decimal, as a prefix and a cycle that follows it a number of times, and the
parameters are those of the doubles nearest its values, which is what the
library is given: the theorems state each double as a fraction. A theorem
says that an expected value is the value of the feature's definition, or
within half a unit in its last place of it. This script only proposes the
values; run `lake build` in spec to have them checked.

The library takes a variance by a running mean. The first series has eight
whole numbers and multiples of 1/4 of both signs, chosen so that each
running mean is a double, on which the library's arithmetic is exact for the
activity. The running means of its differences are not all doubles. The
second repeats eight values between 0.05 and 0.95, 1000 values in all.
"""

import math
from fractions import Fraction

from certificates import ROUNDING, Carried, Certificates

SHORT = "running_means_in_binary"
LONG = "tenths_cycle_for_hjorth"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["1", "3", "-1", "5", "-3", "7", "2", "4"], [], 0),
    LONG: ([], ["0.35", "0.8", "0.15", "0.5", "0.95", "0.25", "0.6", "0.05"], 125),
}


def variance_as_the_library(values, order):
    """The variance, over their count, of the values or of their differences
    of the first order, by the library's operations in its order: a running
    mean, and the sum of the products of the difference of each term from
    the mean before it and from the mean after it."""
    terms = values if order == 0 else [after - before for before, after in zip(values, values[1:])]
    mean = Carried(0)
    squares = Carried(0)
    for n, term in enumerate(terms):
        delta = term - mean
        mean = mean + delta / (n + 1)
        squares = squares + delta * (term - mean)
    return squares / len(terms)


def population_variance(values):
    mean = sum(values) / len(values)
    return sum((value - mean) ** 2 for value in values) / len(values)


def main():
    out = Certificates()

    def data(series):
        return f"({series}.map (↑) : List ℝ)"

    for series, (prefix, cycle, repeats) in SERIES.items():
        xs = out.series(series, prefix, cycle, repeats)
        activity = population_variance(xs)
        carried = variance_as_the_library([Carried(x) for x in xs], 0)
        assert carried.exact == activity
        roundings = math.ceil(carried.bound / (ROUNDING * activity))
        assert (roundings == 0) == (series == SHORT)
        out.rational(
            "hjorth_activity",
            series,
            f"hjorthActivity {data(series)}",
            "hjorthActivity_cast _",
            activity,
            roundings,
            "each running mean is a double, and so is the exact result of each of the library's other operations"
            if roundings == 0
            else "the library takes the variance by a running mean; the rounding of each of its operations, "
            f"carried through them from the exact values, moves the result by at most {roundings} times its "
            "rounding",
        )

        # The root of a ratio moves by no more, relatively, than the ratio
        of_differences = population_variance([after - before for before, after in zip(xs, xs[1:])])
        ratio = variance_as_the_library([Carried(x) for x in xs], 1) / carried
        assert ratio.exact == of_differences / activity
        moved = math.ceil(ratio.bound / (ROUNDING * ratio.exact))
        out.root(
            "hjorth_mobility",
            series,
            f"hjorthMobility {data(series)}",
            "(mobilityRatio_cast _)",
            ratio.exact,
            moved + 1,
            "the library takes each variance by a running mean; the rounding of each of its operations, carried "
            f"through them from the exact values, moves the ratio of the variances by at most {moved} times its "
            "rounding, and its square root by no more; the square root, which is correctly rounded",
            True,
        )

    out.store("hjorth", "Hjorth", ["Hjorth"], "the parameters of Hjorth")


if __name__ == "__main__":
    main()
