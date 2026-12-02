# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes seven series, statistics of each, and a theorem for every one of
those values that Lean checks.

usage: lean_statistics.py

The series go to ../series, the values to ../values/lean_statistics.json and
the theorems to spec/XtractSpec/Records/Statistics.lean. Each series is stored
in decimal, as a prefix and a cycle that follows it a number of times, and
the statistics are those of the doubles nearest its values,
which is what the library is given: the theorems state each double as a
fraction. A theorem says that an expected value is the value of the feature's
definition, or within half a unit in its last place of it. This script only
proposes the values; run `lake build` in spec to have them checked.

Four series have a large offset and a small spread, with the values of the
datasets NumAcc1 to NumAcc4 of the NIST Statistical Reference Datasets. The
fifth has eight multiples of 1/4 of both signs and a zero, on which the
library's arithmetic is exact. The sixth repeats the powers of two from 1/4 to
32, a distribution with a long upper tail. The seventh repeats eight values
of both signs with a zero, whose two middle values differ.

Every feature also has a record on each series of VARIATIONS, which
lean_series.py writes, and the record states what its series varies:
`records_on` counts the tolerance of such a record from the values of its
series.
"""

import math
from fractions import Fraction

from certificates import DECIDE, Certificates, adds_exactly, cast, exact_sum, is_double, rounded_up, spread
from lean_series import CONSTANT, LARGE, ONE_VALUE, POSITIVE, SCALE, SCALED_DOWN, SCALED_UP, SIGNED, TWO_VALUES
from lean_series import SERIES as SHARED

# A series is a prefix, then a cycle taken a number of times
OFFSET_SERIES = {
    "offset_1e7_integers": (["10000001", "10000003", "10000002"], [], 0),
    "offset_1_tenths": (["1.2"], ["1.1", "1.3"], 500),
    "offset_1e6_tenths": (["1000000.2"], ["1000000.1", "1000000.3"], 500),
    "offset_1e7_tenths": (["10000000.2"], ["10000000.1", "10000000.3"], 500),
}
QUARTERS = "quarters_with_a_zero"
SERIES = dict(OFFSET_SERIES)
SERIES[QUARTERS] = (["3", "-1.5", "4.25", "0", "2", "9.5", "-6", "1"], [], 0)
POWERS = "powers_of_two_cycle"
SERIES[POWERS] = ([], ["0.25", "0.5", "1", "2", "4", "8", "16", "32"], 125)
SIGNS = "signs_cycle"
SERIES[SIGNS] = ([], ["1", "-0.5", "0", "0.25", "-2", "-4", "0.5", "8"], 125)
LONG = "offset_1_tenths"

# The series that every feature has a record on, and what each varies from
# the first, which has the typical count of values, of one sign
VARIATIONS = {
    POSITIVE: "nothing",
    SIGNED: "sign",
    CONSTANT: "constant",
    SCALED_UP: "level_up",
    SCALED_DOWN: "level_down",
    LARGE: "count_large",
    ONE_VALUE: "count_least",
    # The least count that the definition of the variance accepts
    TWO_VALUES: "count_least",
}
# The power of the level that a feature's value is multiplied by when its
# data is
LEVEL = {
    "mean": 1,
    "variance": 2,
    "standard_deviation": 1,
    "average_deviation": 1,
    "skewness": 0,
    "kurtosis": 0,
    "sum": 1,
    "rms_amplitude": 1,
    "highest_value": 1,
    "lowest_value": 1,
    "nonzero_count": 0,
    "median": 1,
    "median_absolute_deviation": 1,
    "zcr": 0,
    "crest": 0,
}
# -DBL_MAX, the default threshold of lowest_value, and DBL_MIN, the least
# double above 0 that the script that reads a record accepts: it refuses a
# subnormal number
LOWEST = -float.fromhex("0x1.fffffffffffffp+1023")
LEAST_POSITIVE = float.fromhex("0x1p-1022")
ONE_SIGN = "the N - 1 additions of {} of one sign, in any order"
BOTH_SIGNS = "the N - 1 additions, in any order, of {} whose magnitudes sum to {} times the magnitude of their sum"


def data(series):
    return f"({series}.map (↑) : List ℝ)"


def additions(terms, what, each=0):
    """The roundings of the sum of the terms in any order, as a count
    against the magnitude of the sum, and what they are. `each` is the
    roundings in a term, which the count includes."""
    factor = spread(terms)
    count = math.ceil((each + len(terms) - 1) * factor)
    if factor == 1:
        return count, ONE_SIGN.format(what)
    return count, BOTH_SIGNS.format(what, rounded_up(factor))


def records_on(out, series, xs):
    """A record of every feature on the series, whose values are the
    fractions `xs`, each with the arguments that the features before it give.
    Returns the expected values by feature."""
    n = len(xs)
    least = series in (ONE_VALUE, TWO_VALUES)
    expected = {}

    value = sum(xs) / n
    if adds_exactly(xs) and is_double(value) and n & (n - 1) == 0:
        roundings, reason = 0, f"{exact_sum('value', xs)}, and so is the division by N, a power of two"
    else:
        roundings, reason = additions(xs, "values")
        roundings += 2
        reason += "; the division, or a reciprocal and a multiplication"
    # Two values are the least count of the variance, and a small count of
    # the mean
    with out.varying("count_small" if series == TWO_VALUES else out.varies):
        mean = out.rational("mean", series, f"mean {data(series)}", "mean_cast _", value, roundings, reason)
    expected["mean"] = mean

    if series != ONE_VALUE:
        differences = [x - Fraction(mean) for x in xs]
        squares = [d**2 for d in differences]
        value = sum(squares) / (n - 1)
        if all(is_double(d) for d in differences) and adds_exactly(squares) and is_double(value):
            roundings, reason = 0, (
                "each difference from the mean and each square is a double; "
                f"{exact_sum('square', squares)}; the quotient is a double"
            )
        else:
            roundings, reason = n + 3, (
                "the difference from the mean, which its square counts twice, and the square, in every term; "
                "the N - 1 additions of terms of one sign, in any order; the division"
            )
        variance = out.rational(
            "variance",
            series,
            f"variance {data(series)} {cast(mean)}",
            "variance_cast _ _",
            value,
            roundings,
            reason,
            {"mean": mean},
        )
        expected["variance"] = variance
        expected["standard_deviation"] = out.root(
            "standard_deviation",
            series,
            f"standardDeviation {cast(variance)}",
            "rfl",
            Fraction(variance),
            1,
            "the square root, which is correctly rounded",
            False,
            {"variance": variance},
        )
    if series == TWO_VALUES:
        return expected

    distances = [abs(x - Fraction(mean)) for x in xs]
    value = sum(distances) / n
    if adds_exactly(distances) and is_double(value):
        roundings, reason = 0, (
            f"each difference from the mean is a double; {exact_sum('difference', distances)}; "
            "the quotient is a double"
        )
    else:
        roundings, reason = n + 1, (
            "the difference from the mean in every term; the N - 1 additions of terms of one sign, "
            "in any order; the division"
        )
    expected["average_deviation"] = out.rational(
        "average_deviation",
        series,
        f"averageDeviation {data(series)} {cast(mean)}",
        "averageDeviation_cast _ _",
        value,
        roundings,
        reason,
        {"mean": mean},
    )

    # One value has no standard deviation, so the mean and the deviation
    # given with it are doubles that make every operation exact. A constant
    # series has one of 0, for which there is no result: it is given a
    # double just above 0
    if series == ONE_VALUE:
        centre, deviation = 0.5, 0.25
    elif series == CONSTANT:
        centre, deviation = mean, LEAST_POSITIVE
    else:
        centre, deviation = mean, expected["standard_deviation"]
    arguments = {"mean": centre, "standard_deviation": deviation}
    given = f"{cast(centre)} {cast(deviation)}"
    ratios = [(x - Fraction(centre)) / Fraction(deviation) for x in xs]
    powers_exact = all(
        is_double(x - Fraction(centre)) and is_double(r) and is_double(r**2) and is_double(r**3)
        for x, r in zip(xs, ratios)
    )
    exact_powers = "each difference from the mean, each quotient and each power of it is a double"

    # The standard deviation given with the constant series is just above
    # 0, where the two features have no result
    with out.varying("threshold" if series == CONSTANT else out.varies):
        cubes = [r**3 for r in ratios]
        value = sum(cubes) / n
        if powers_exact and adds_exactly(cubes) and is_double(value):
            roundings, reason = 0, f"{exact_powers}; {exact_sum('cube', cubes)}; the quotient by N is a double"
        else:
            factor = spread(cubes)
            roundings = math.ceil((n + 7) * factor) + 1
            reason = (
                "the difference from the mean and the division, which the cube counts three times, and the two "
                "multiplications of the cube, in every term, and the N - 1 additions, in any order, are N + 7 "
                f"roundings of a sum of magnitudes that is {rounded_up(factor)} times the magnitude of the sum; "
                "the division by N"
            )
        expected["skewness"] = out.rational(
            "skewness",
            series,
            f"skewness {data(series)} {given}",
            "skewness_cast _ _ _",
            value,
            roundings,
            reason,
            arguments,
        )

        fourths = [r**4 for r in ratios]
        moment = sum(fourths) / n
        if powers_exact and adds_exactly(fourths) and is_double(moment) and is_double(moment - 3):
            roundings, reason = 0, (
                f"{exact_powers}; {exact_sum('fourth power', fourths)}; the quotient by N and its difference from 3 "
                "are doubles"
            )
        else:
            factor = moment / abs(moment - 3)
            roundings = math.ceil((n + 11) * factor) + 1
            reason = (
                "the difference from the mean and the division, which the fourth power counts four times, and "
                "the three multiplications of the power, in every term, the N - 1 additions, in any order, and the "
                f"division by N are N + 11 roundings of a mean that is {rounded_up(factor)} times the magnitude of "
                "the result; the subtraction of 3"
            )
        expected["kurtosis"] = out.rational(
            "kurtosis",
            series,
            f"kurtosis {data(series)} {given}",
            "kurtosis_cast _ _ _",
            moment - 3,
            roundings,
            reason,
            arguments,
        )

    if adds_exactly(xs):
        roundings, reason = 0, exact_sum("value", xs)
    else:
        roundings, reason = additions(xs, "values")
    expected["sum"] = out.rational("sum", series, f"sum {data(series)}", "sum_cast _", sum(xs), roundings, reason)

    squares = [x**2 for x in xs]
    value = sum(squares) / n
    if adds_exactly(squares) and is_double(value) and n & (n - 1) == 0:
        roundings, reason = 1, (
            f"the square root, which is correctly rounded; {exact_sum('square', squares)}, and so is the division "
            "by N, a power of two"
        )
    else:
        roundings, reason = n + 2, (
            "the square of every value; the N - 1 additions, in any order; the division; the square root"
        )
    expected["rms_amplitude"] = out.root(
        "rms_amplitude", series, f"rmsAmplitude {data(series)}", "(meanSquare_cast _)", value, roundings, reason, True
    )

    highest = out.member(
        "highest_value",
        series,
        f"highestValue {data(series)}",
        f"highestValue_eq_of_rat {DECIDE} {DECIDE}",
        max(xs),
        "the result is a value of the series",
    )
    expected["highest_value"] = highest
    expected["lowest_value"] = out.member(
        "lowest_value",
        series,
        f"lowestValue {data(series)} {cast(LOWEST)}",
        f"lowestValue_eq_of_rat {DECIDE} {DECIDE} {DECIDE}",
        min(xs),
        "the result is a value of the series",
        {"threshold": LOWEST},
    )
    expected["nonzero_count"] = out.rational(
        "nonzero_count",
        series,
        f"nonzeroCount {data(series)}",
        "nonzeroCount_cast _",
        Fraction(sum(1 for x in xs if x != 0)),
        0,
        "the result is a count below 2^53",
    )

    ordered = sorted(xs)
    if n % 2 == 1 or ordered[n // 2 - 1] == ordered[n // 2]:
        roundings, reason = 0, "the result is a value of the series"
    elif is_double((ordered[n // 2 - 1] + ordered[n // 2]) / 2):
        roundings, reason = 0, "the halves of the two middle values are exact, and their sum is a double"
    else:
        roundings, reason = 1, "the sum of the halves of the two middle values, which are exact"
    median = out.middle("median", series, f"median {data(series)}", "{}", xs, roundings, reason)
    expected["median"] = median

    distances = [abs(x - Fraction(median)) for x in xs]
    ordered = sorted(distances)
    middle = ordered[n // 2 - 1 : n // 2 + 1] if n % 2 == 0 else [ordered[n // 2]]
    if all(is_double(d) for d in middle) and is_double(sum(middle) / len(middle)):
        roundings, reason = 0, "each middle distance from the median is a double, and so is the result"
    elif n % 2 == 1:
        roundings, reason = 1, "the difference from the median in the value that is the result"
    else:
        roundings, reason = 2, (
            "the difference from the median in the two middle distances, which are of one sign; "
            "the sum of their halves, which are exact"
        )
    expected["median_absolute_deviation"] = out.middle(
        "median_absolute_deviation",
        series,
        f"medianAbsoluteDeviation {data(series)} {cast(median)}",
        "(medianAbsoluteDeviation_cast _ _).trans ({})",
        distances,
        roundings,
        reason,
        {"median": median},
    )

    nonzero = [x for x in xs if x != 0]
    rate = Fraction(sum(1 for a, b in zip(nonzero, nonzero[1:]) if a * b < 0), n)
    # A division whose quotient is a double gives that double
    assert is_double(rate)
    expected["zcr"] = out.rational(
        "zcr",
        series,
        f"zcr {data(series)}",
        "zcr_cast _",
        rate,
        0,
        "the count is exact, and its division by N gives the quotient itself, which is a double",
    )

    value = Fraction(highest) / Fraction(mean)
    expected["crest"] = out.rational(
        "crest",
        series,
        f"crest {cast(highest)} {cast(mean)}",
        "crest_cast _ _",
        value,
        0 if is_double(value) else 1,
        "the quotient is a double" if is_double(value) else "the division",
        {"maximum": highest, "mean": mean},
        False,
    )
    return expected


def small_records(out):
    """The records on the series of SERIES. Returns the doubles nearest the
    values of each series, as fractions."""
    doubles = {}
    means = {}
    for series, (prefix, cycle, repeats) in SERIES.items():
        doubles[series] = out.series(series, prefix, cycle, repeats)

    for series in OFFSET_SERIES:
        xs = doubles[series]
        n = len(xs)
        # The bound on a sum holds for terms of one sign
        assert all(x > 0 for x in xs)
        mean = out.rational(
            "mean",
            series,
            f"mean {data(series)}",
            "mean_cast _",
            sum(xs) / n,
            n + 1,
            "the N - 1 additions of values of one sign, in any order; the division, "
            "or a reciprocal and a multiplication",
        )
        means[series] = mean
        variance = out.rational(
            "variance",
            series,
            f"variance {data(series)} {cast(mean)}",
            "variance_cast _ _",
            sum((x - Fraction(mean)) ** 2 for x in xs) / (n - 1),
            n + 3,
            "the difference from the mean, which its square counts twice, and the square, in every term; "
            "the N - 1 additions of terms of one sign, in any order; the division",
            {"mean": mean},
        )
        out.root(
            "standard_deviation",
            series,
            f"standardDeviation {cast(variance)}",
            "rfl",
            Fraction(variance),
            1,
            "the square root, which is correctly rounded",
            False,
            {"variance": variance},
        )

    # On the multiples of 1/4 every operation before a square root is exact
    quarters = doubles[QUARTERS]
    assert all((4 * x).denominator == 1 for x in quarters)
    quarters_mean = sum(quarters) / len(quarters)
    assert Fraction(float(quarters_mean)) == quarters_mean and (32 * quarters_mean).denominator == 1
    means[QUARTERS] = float(quarters_mean)
    exact_sums = "every value is a multiple of 1/4, so each addition is exact"

    for series in (QUARTERS, LONG):
        xs = doubles[series]
        n = len(xs)
        short = series == QUARTERS
        mean = means[series]
        out.rational(
            "sum",
            series,
            f"sum {data(series)}",
            "sum_cast _",
            sum(xs),
            0 if short else n - 1,
            exact_sums if short else "the N - 1 additions of values of one sign, in any order",
        )
        out.rational(
            "average_deviation",
            series,
            f"averageDeviation {data(series)} {cast(mean)}",
            "averageDeviation_cast _ _",
            sum(abs(x - Fraction(mean)) for x in xs) / n,
            0 if short else n + 1,
            "every value and the mean are multiples of 1/32, so each difference, each addition "
            "and the division by 8 are exact"
            if short
            else "the difference from the mean in every term; the N - 1 additions of terms of one sign, "
            "in any order; the division",
            {"mean": mean},
        )
        out.root(
            "rms_amplitude",
            series,
            f"rmsAmplitude {data(series)}",
            "(meanSquare_cast _)",
            sum(x**2 for x in xs) / n,
            1 if short else n + 2,
            "the square root, which is correctly rounded; every value is a multiple of 1/4, so each square, "
            "each addition and the division by 8 are exact"
            if short
            else "the square of every value; the N - 1 additions, in any order; the division; the square root",
            True,
        )
        out.member(
            "highest_value",
            series,
            f"highestValue {data(series)}",
            f"highestValue_eq_of_rat {DECIDE} {DECIDE}",
            max(xs),
            "the result is a value of the series",
        )
        # A threshold that is a value of the series: the values above it leave that value out
        threshold = 0.0 if short else float("1.1")
        assert Fraction(threshold) in xs
        with out.varying("setting", "threshold"):
            out.member(
                "lowest_value",
                series,
                f"lowestValue {data(series)} {cast(threshold)}",
                f"lowestValue_eq_of_rat {DECIDE} {DECIDE} {DECIDE}",
                min(x for x in xs if x > Fraction(threshold)),
                "the result is a value of the series",
                {"threshold": threshold},
            )
        out.rational(
            "nonzero_count",
            series,
            f"nonzeroCount {data(series)}",
            "nonzeroCount_cast _",
            Fraction(sum(1 for x in xs if x != 0)),
            0,
            "the result is a count below 2^53",
        )

    # The terms of a skewness cancel, and a kurtosis subtracts 3 from a mean
    # near it: a bound on the rounding is relative to what is summed, which
    # is larger than the result by the factor each reason states
    for series in (QUARTERS, POWERS):
        xs = doubles[series]
        n = len(xs)
        mean = float(sum(xs) / n)
        deviation = math.sqrt(float(sum((x - Fraction(mean)) ** 2 for x in xs) / (n - 1)))
        arguments = {"mean": mean, "standard_deviation": deviation}
        given = f"{cast(mean)} {cast(deviation)}"

        cubes = [((x - Fraction(mean)) / Fraction(deviation)) ** 3 for x in xs]
        factor = sum(abs(term) for term in cubes) / abs(sum(cubes))
        out.rational(
            "skewness",
            series,
            f"skewness {data(series)} {given}",
            "skewness_cast _ _ _",
            sum(cubes) / n,
            math.ceil((n + 7) * factor) + 1,
            "the difference from the mean and the division, which the cube counts three times, and the two "
            "multiplications of the cube, in every term, and the N - 1 additions, in any order, are N + 7 "
            f"roundings of a sum of magnitudes that is {rounded_up(factor)} times the magnitude of the sum; "
            "the division by N",
            arguments,
        )

        fourths = [((x - Fraction(mean)) / Fraction(deviation)) ** 4 for x in xs]
        moment = sum(fourths) / n
        factor = moment / abs(moment - 3)
        out.rational(
            "kurtosis",
            series,
            f"kurtosis {data(series)} {given}",
            "kurtosis_cast _ _ _",
            moment - 3,
            math.ceil((n + 11) * factor) + 1,
            "the difference from the mean and the division, which the fourth power counts four times, and "
            "the three multiplications of the power, in every term, the N - 1 additions, in any order, and the "
            f"division by N are N + 11 roundings of a mean that is {rounded_up(factor)} times the magnitude of "
            "the result; the subtraction of 3",
            arguments,
        )

    exact_halves = "the two middle values are multiples of 1/4, so their halves and the sum of those are exact"
    medians = {}
    for series, roundings, reason in (
        (QUARTERS, 0, exact_halves),
        (LONG, 0, "the result is a value of the series"),
        (SIGNS, 0, exact_halves),
    ):
        medians[series] = out.middle(
            "median", series, f"median {data(series)}", "{}", doubles[series], roundings, reason
        )

    exact_distances = (
        "every value and the median are multiples of 1/8, so each difference, the halves of the two middle "
        "distances and the sum of those are exact"
    )
    for series, roundings, reason in (
        (QUARTERS, 0, exact_distances),
        (LONG, 1, "the difference from the median in the value that is the result"),
        (SIGNS, 0, exact_distances),
    ):
        centre = medians[series]
        out.middle(
            "median_absolute_deviation",
            series,
            f"medianAbsoluteDeviation {data(series)} {cast(centre)}",
            "(medianAbsoluteDeviation_cast _ _).trans ({})",
            [abs(x - Fraction(centre)) for x in doubles[series]],
            roundings,
            reason,
            {"median": centre},
        )

    for series in (QUARTERS, SIGNS):
        xs = doubles[series]
        nonzero = [x for x in xs if x != 0]
        changes = sum(1 for a, b in zip(nonzero, nonzero[1:]) if a * b < 0)
        rate = Fraction(changes, len(xs))
        # A division whose quotient is a double gives that double
        assert Fraction(float(rate)) == rate
        out.rational(
            "zcr",
            series,
            f"zcr {data(series)}",
            "zcr_cast _",
            rate,
            0,
            "the count is exact, and its division by N gives the quotient itself, which is a double",
        )

    for series in (QUARTERS, LONG):
        maximum = float(max(doubles[series]))
        mean = means[series]
        out.rational(
            "crest",
            series,
            f"crest {cast(maximum)} {cast(mean)}",
            "crest_cast _ _",
            Fraction(maximum) / Fraction(mean),
            1,
            "the division",
            {"maximum": maximum, "mean": mean},
            False,
        )

    return doubles


def main():
    out = Certificates()
    with out.varying("count_small"):
        doubles = small_records(out)

    # The settings of lowest_value on a small series: its default threshold,
    # which every value is above, and the double below the highest value,
    # which that value alone is above
    xs = doubles[QUARTERS]
    below_highest = math.nextafter(float(max(xs)), -math.inf)
    for threshold, name, varies, setting in (
        (LOWEST, "default_threshold", "count_small", None),
        (below_highest, "highest_alone", "setting", "threshold"),
    ):
        with out.varying(varies, setting):
            out.member(
                "lowest_value",
                QUARTERS,
                f"lowestValue {data(QUARTERS)} {cast(threshold)}",
                f"lowestValue_eq_of_rat {DECIDE} {DECIDE} {DECIDE}",
                min(x for x in xs if x > Fraction(threshold)),
                "the result is a value of the series",
                {"threshold": threshold},
                f"lowest_value_{QUARTERS}_{name}",
            )

    # crest has no result at a mean of 0. At a mean just above 0 the two
    # arguments are multiples of DBL_MIN, and their quotient is a double
    with out.varying("threshold"):
        out.rational(
            "crest",
            "mean_just_above_0",
            f"crest {cast(3 * LEAST_POSITIVE)} {cast(LEAST_POSITIVE)}",
            "crest_cast _ _",
            Fraction(3),
            0,
            "the quotient is a double",
            {"maximum": 3 * LEAST_POSITIVE, "mean": LEAST_POSITIVE},
            False,
        )

    varied = {}
    for series, varies in VARIATIONS.items():
        with out.varying(varies):
            varied[series] = records_on(out, series, out.shared(series, *SHARED[series]))
    # The doubles of a scaled series are those of the base times a power of
    # two, and so is every expected value, by the power of its feature
    for series, power in ((SCALED_UP, SCALE), (SCALED_DOWN, -SCALE)):
        for feature, value in varied[series].items():
            assert value == varied[POSITIVE][feature] * 2.0 ** (power * LEVEL[feature]), (feature, series)

    out.store("statistics", "Statistics", ["Median", "Statistics"], "the statistics")


if __name__ == "__main__":
    main()
