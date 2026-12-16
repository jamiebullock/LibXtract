# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes series, the parameters of Hjorth of each and of series that
several features share, and a theorem for every one of those values that
Lean checks.

usage: lean_hjorth.py

The series of this script go to ../series, the values to
../values/lean_hjorth.json and the theorems to
spec/XtractSpec/Records/Hjorth.lean. Each series is stored in decimal, as a
prefix and a cycle that follows it a number of times, and the parameters are
those of the doubles nearest its values, which is what the library is given:
the theorems state each double as a fraction. A theorem says that an
expected value is the value of the feature's definition, or within half a
unit in its last place of it. This script only proposes the values; run
`lake build` in spec to have them checked.

Each parameter has a record at each series that lean_series.py writes at
1024 and 4096 values: the record that varies nothing, one of both signs, one
at 4096 values and one at each level. The activity has one at a series of
one value repeated and one at a series of one value, the least count, and
is 0 at both. The mobility and the complexity have no result at a series
whose activity is 0. The least count of the mobility is two values and that
of the complexity three, where each is 0, since one difference has no
variance.

The library takes a variance about a mean in two parts, of each value times
the power of two that brings the largest magnitude into the range from 1/2
to 1, which is exact. The first series of this script has eight whole
numbers of both signs whose mean is a double, on which the library's
arithmetic is exact for the activity. The mean of its differences is no
double. The second repeats eight values between 0.05 and 0.95, 1000 values
in all. The third is the first three values of the first. The fourth is the
first times the least normal double, where the square of every value is
below the least double: the mobility and the complexity are those of the
first.

The mobility and the complexity have a result where the library's activity
is above 0, and the complexity where its variance of the differences is too.
The fifth series states the first threshold of both: three values of 1 and
one a unit in its last place above them, the least difference there is. The
second part of the mean is a quarter of a unit in the last place of the
values that the library carries, and the library's activity is the exact
one, three squares of that quarter. The sixth states the second threshold of
the complexity: steps of 1/4 from 1/4 with the last three units in the last
place of the values shorter, the least such difference at which the
library's variance of the differences is the exact one, two squares of a
unit.
"""

import math
import sys
from fractions import Fraction

from certificates import ROUNDING, Carried, Certificates, mean_in_two_parts
from lean_series import CONSTANT, LARGE, ONE_VALUE, POSITIVE, SCALED_DOWN, SCALED_UP, SIGNED, TWO_VALUES
from lean_series import SERIES as SHARED

SHORT = "whole_numbers_with_a_mean_in_binary"
LONG = "tenths_cycle_for_hjorth"
THREE = "three_values_for_hjorth"
LEAST = "whole_numbers_with_a_mean_in_binary_at_the_least_level"
NEAR_CONSTANT = "three_ones_then_a_value_just_above_for_hjorth"
NEAR_RAMP = "a_ramp_with_a_last_step_just_shorter_for_hjorth"
# A unit in the last place of a value between 1/2 and 1, as the library carries the largest magnitude
UNIT = Fraction(1, 2**53)
EIGHT = ["1", "3", "-1", "5", "-3", "7", "2", "4"]
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (EIGHT, [], 0),
    LONG: ([], ["0.35", "0.8", "0.15", "0.5", "0.95", "0.25", "0.6", "0.05"], 125),
    THREE: (EIGHT[:3], [], 0),
    LEAST: ([repr(float(value) * sys.float_info.min) for value in EIGHT], [], 0),
    NEAR_CONSTANT: (["1", "1", "1", repr(1 + sys.float_info.epsilon)], [], 0),
    NEAR_RAMP: (["0.25", "0.5", "0.75", repr(1 - 3 * sys.float_info.epsilon / 2)], [], 0),
}
# What the records of every parameter at a series of lean_series.py vary
VARIATIONS = {
    POSITIVE: "nothing",
    SIGNED: "sign",
    LARGE: "count_large",
    SCALED_UP: "level_up",
    SCALED_DOWN: "level_down",
}


def unit_of(values):
    """The power of two that the library multiplies each value by: the one
    that brings the largest magnitude into the range from 1/2 to 1, or 1 for
    values that are all 0."""
    largest = max(abs(value) for value in values)
    if largest == 0:
        return Fraction(1)
    exponent = math.frexp(float(largest))[1]
    return Fraction(2) ** (-exponent if exponent >= sys.float_info.min_exp else -sys.float_info.min_exp)


def scaled(values):
    """The values as the library carries them: each times the unit."""
    unit = unit_of(values)
    return [Carried(value * unit) for value in values]


def variance_as_the_library(values, order):
    """The variance, over their count, of the values or of their differences
    of the first or the second order, by the library's operations in its
    order: the mean of the terms in two parts, and the sum of the squares of
    each term less the first part, less the second."""
    assert all(value.bound == 0 for value in values)
    doubles = [float(value.exact) for value in values]
    if order == 0:
        terms, computed = values, doubles
    elif order == 1:
        terms = [after - before for before, after in zip(values, values[1:])]
        computed = [after - before for before, after in zip(doubles, doubles[1:])]
    else:
        triples = zip(values, values[1:], values[2:])
        terms = [(last - middle) - (middle - first) for first, middle, last in triples]
        triples = zip(doubles, doubles[1:], doubles[2:])
        computed = [(last - middle) - (middle - first) for first, middle, last in triples]
    mean, rest = mean_in_two_parts(terms, computed)
    squares = Carried(0)
    for term in terms:
        difference = (term - mean) - rest
        squares = squares + difference * difference
    return squares / len(terms)


def population_variance(values):
    mean = sum(values) / len(values)
    return sum((value - mean) ** 2 for value in values) / len(values)


def data(series):
    """The series as a list of real numbers in Lean."""
    return f"({series}.map (↑) : List ℝ)"


def differences(values):
    return [after - before for before, after in zip(values, values[1:])]


def activity(out, series, xs):
    """Adds the record of the activity of the series, and returns whether
    the library's arithmetic is exact."""
    exact = population_variance(xs)
    # The power of two that the library applies to the variance of the
    # scaled values moves nothing
    carried = variance_as_the_library(scaled(xs), 0)
    assert carried.exact == exact * unit_of(xs) ** 2
    roundings = math.ceil(carried.bound / (ROUNDING * carried.exact)) if exact else 0
    assert exact or carried.bound == 0
    out.rational(
        "hjorth_activity",
        series,
        f"hjorthActivity {data(series)}",
        "hjorthActivity_cast _",
        exact,
        roundings,
        "each part of the mean is a double, and so is the exact result of each of the library's other operations"
        if roundings == 0
        else "the library takes the variance about a mean in two parts; the rounding of each of its operations, "
        f"carried through them from the exact values, moves the result by at most {roundings} times its "
        "rounding",
    )
    return roundings == 0


def mobility(out, series, xs):
    """Adds the record of the mobility of the series and returns its
    square. The root of a ratio moves by no more, relatively, than the
    ratio."""
    carried = variance_as_the_library(scaled(xs), 0)
    ratio = variance_as_the_library(scaled(xs), 1) / carried
    assert ratio.exact == population_variance(differences(xs)) / population_variance(xs)
    moved = math.ceil(ratio.bound / (ROUNDING * ratio.exact)) if ratio.exact else 0
    assert ratio.exact or ratio.bound == 0
    out.root(
        "hjorth_mobility",
        series,
        f"hjorthMobility {data(series)}",
        "(mobilityRatio_cast _)",
        ratio.exact,
        moved + 1,
        "the library takes each variance about a mean in two parts; the rounding of each of its operations, "
        f"carried through them from the exact values, moves the ratio of the variances by at most {moved} times "
        "its rounding, and its square root by no more; the square root, which is correctly rounded",
        True,
    )
    return ratio.exact


def complexity(out, series, xs):
    """Adds the record of the complexity of the series and returns its
    square. The library multiplies the roots of two ratios, each moved by no
    more than its ratio and rounded, and rounds the product."""
    carried = variance_as_the_library(scaled(xs), 0)
    first = variance_as_the_library(scaled(xs), 1)
    ratios = (variance_as_the_library(scaled(xs), 2) / first, carried / first)
    square = ratios[0].exact * ratios[1].exact
    of_differences = population_variance(differences(xs))
    second = population_variance(differences(differences(xs)))
    assert square == (second / of_differences) / (of_differences / population_variance(xs))
    product = 1 + ROUNDING
    for value in ratios:
        assert value.exact or value.bound == 0
        if value.exact:
            product *= (1 + value.bound / value.exact) * (1 + ROUNDING)
    moved = math.ceil((product - 1) / ROUNDING)
    out.root(
        "hjorth_complexity",
        series,
        f"hjorthComplexity {data(series)}",
        "",
        square,
        moved,
        "the library takes each variance about a mean in two parts and multiplies the square roots of two ratios "
        "of variances; the rounding of each of its operations, carried through them from the exact values, "
        f"the two square roots and the product move the result by at most {moved} times its rounding",
        True,
        within="hjorthComplexity_within_of_rat",
        exactly=None,
    )
    return square


def main():
    out = Certificates()

    for series, varies in VARIATIONS.items():
        xs = out.shared(series, *SHARED[series])
        with out.varying(varies):
            exact = activity(out, series, xs)
            squares = (mobility(out, series, xs), complexity(out, series, xs))
            assert not exact and squares[0] > 0 and squares[1] > 0
    with out.varying("constant"):
        activity(out, CONSTANT, out.shared(CONSTANT, *SHARED[CONSTANT]))
    with out.varying("count_least"):
        activity(out, ONE_VALUE, out.shared(ONE_VALUE, *SHARED[ONE_VALUE]))
        square = mobility(out, TWO_VALUES, out.shared(TWO_VALUES, *SHARED[TWO_VALUES]))
        assert square == 0
    doubles = {series: out.series(series, *of) for series, of in SERIES.items()}
    with out.varying("count_least"):
        square = complexity(out, THREE, doubles[THREE])
        assert square == 0
    with out.varying("count_small"):
        for series in (SHORT, LONG):
            exact = activity(out, series, doubles[series])
            squares = (mobility(out, series, doubles[series]), complexity(out, series, doubles[series]))
            assert exact == (series == SHORT) and squares[0] > 0 and squares[1] > 0
    # The level leaves the mobility and the complexity as they are
    squares = (mobility(out, LEAST, doubles[LEAST]), complexity(out, LEAST, doubles[LEAST]))
    assert squares[0] == population_variance(differences(doubles[SHORT])) / population_variance(doubles[SHORT])
    assert squares[1] > 0
    with out.varying("threshold"):
        xs = doubles[NEAR_CONSTANT]
        carried = variance_as_the_library(scaled(xs), 0)
        assert carried.bound == 0 and carried.exact == 3 * (UNIT / 4) ** 2
        squares = (mobility(out, NEAR_CONSTANT, xs), complexity(out, NEAR_CONSTANT, xs))
        assert squares[0] > 0 and squares[1] > 0
        xs = doubles[NEAR_RAMP]
        carried = variance_as_the_library(scaled(xs), 1)
        assert carried.bound == 0 and carried.exact == 2 * UNIT**2
        square = complexity(out, NEAR_RAMP, xs)
        assert square > 0

    out.store("hjorth", "Hjorth", ["Hjorth"], "the parameters of Hjorth")


if __name__ == "__main__":
    main()
