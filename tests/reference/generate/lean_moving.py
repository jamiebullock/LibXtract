# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes series, statistics of a window moved along each, and a theorem
for every list of those values that Lean checks.

usage: lean_moving.py

The series of this script go to ../series, the values to
../values/lean_moving.json and ../values/lean_moving_large.json, and the
theorems to spec/XtractSpec/Records/Moving.lean and MovingLarge.lean. Each
series is stored in decimal, as a prefix and a cycle that follows it a
number of times, and the statistics are those of the doubles nearest its
values, which is what the library is given: the theorems state each double
as a fraction. A theorem says of each expected value of a record that it is
the value of the feature's definition at its place, or within half a unit in
its last place of it. This script only proposes the values; run `lake build`
in spec to have them checked.

Every feature has a record at each series that lean_series.py writes for
data of any sign, with a window of five values, its default: the record
that varies nothing, one at 4096 values, which is in the second file, one of
both signs, one of a constant, which gives its one expected value with its
count, and one at each level, which gives the power of two that the expected
values of the first record are each times. The series of this script are
short. One has nine multiples of 1/4 of both signs with a zero, and takes a
window of the default, of four values, of all nine and of the least the
feature accepts. One is its first five values, the least count for a window
of five. One repeats eight values between 0.05 and 0.9, 1000 values in all,
and its window has 993 of them, which leaves eight windows. One repeats
eight other values five times, with a window of three for the largest and
the smallest value of a window: the largest of the eight leaves a window
before the next one enters, so the results change along the series.
"""

import math
from fractions import Fraction

from certificates import ROUNDING, Certificates, adds_exactly, is_double, mean_is_exact, stated, stated_roots
from lean_series import CONSTANT, LARGE, POSITIVE, SCALE, SCALED_DOWN, SCALED_UP, SIGNED
from lean_series import SERIES as SHARED

SHORT = "quarters_of_both_signs"
LEAST = "five_quarters_of_both_signs"
LONG = "tenths_cycle_of_1000"
MIDDLE = "tenths_cycle_of_40"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["1", "3", "-2", "0", "4.5", "2", "-1", "0.5", "6"], [], 0),
    LEAST: (["1", "3", "-2", "0", "4.5"], [], 0),
    LONG: ([], ["0.4", "0.9", "0.05", "0.3", "0.7", "0.2", "0.6", "0.1"], 125),
    MIDDLE: ([], ["0.3", "0.8", "0.1", "0.5", "0.95", "0.2", "0.6", "0.05"], 5),
}
DEFAULT_WINDOW = 5
# What a record at a series of lean_series.py varies, with the default
# window
VARIATIONS = {POSITIVE: "nothing", SIGNED: "sign", CONSTANT: "constant", LARGE: "count_large"}
LEVELS = {SCALED_UP: ("level_up", Fraction(2**SCALE)), SCALED_DOWN: ("level_down", Fraction(1, 2**SCALE))}
# The windows off the default that every feature has a record of, and those
# of the features that accept a window of one value and of the two that need
# two
SETTINGS = [(SHORT, 4), (SHORT, 9)]
EXTREMES = [(SHORT, 1), (MIDDLE, 3)]
SUMS = [(SHORT, 1), (LONG, 993)]
DEVIATIONS = [(SHORT, 2), (LONG, 993)]
# The definition of each feature in spec/XtractSpec/Moving.lean, its level
# law with the arguments that the theorem takes after the data, the power of
# the level that its values are times, and what its evaluation takes of each
# window
WINDOW_VARIANCE = "(fun window => variance window (mean window))"
FEATURES = {
    "moving_max": ("movingMax", "movingMax_level _ _ (by norm_num)", 1, "highestValue"),
    "moving_min": ("movingMin", "movingMin_level _ _ (by norm_num)", 1, "leastValue"),
    "moving_sum": ("movingSum", "movingSum_level", 1, "List.sum"),
    "moving_average": ("movingAverage", "movingAverage_level", 1, "mean"),
    "moving_variance": ("movingVariance", "movingVariance_level", 2, WINDOW_VARIANCE),
    "moving_standard_deviation": (
        "movingStandardDeviation",
        "movingStandardDeviation_level _ _ (by norm_num)",
        1,
        WINDOW_VARIANCE,
    ),
}
# The most windows that one theorem evaluates
PART = 1024


def call(feature, series, width):
    return f"{FEATURES[feature][0]} ({series}.map (↑) : List ℝ) {width}"


def against_largest(bounds, values):
    """The roundings of a record whose windows have the bounds given, each
    a count of roundings times the magnitude they are relative to: the count
    against the largest magnitude among the values, which is what the
    tolerance of a record is relative to."""
    largest = max(abs(value) for value in values)
    return math.ceil(max(bounds) / largest) if largest else 0


def sums(windows):
    """The roundings of the sum of each window, against the largest sum,
    and what they are."""
    if all(adds_exactly(window) for window in windows):
        return 0, "the values of every window add without rounding in any order"
    width = len(windows[0])
    totals = [sum(window) for window in windows]
    count = against_largest([(width - 1) * sum(abs(x) for x in window) for window in windows], totals)
    if all(x >= 0 for window in windows for x in window):
        return count, "the w - 1 additions of the w values of a window, of one sign, in any order"
    return count, (
        "the w - 1 additions of the w values of a window, in any order, each relative to the sum of their "
        "magnitudes, which is the most over the windows against the largest magnitude of a sum"
    )


def averages(windows):
    """The roundings of the mean of each window, against the largest mean,
    and what they are."""
    if all(mean_is_exact(window) for window in windows):
        return 0, (
            "the values of every window add without rounding in any order, and their sum over w is a double, "
            "which its product with the reciprocal of w rounds to as well"
        )
    width = len(windows[0])
    means = [sum(window) / width for window in windows]
    count = against_largest([(width + 1) * sum(abs(x) for x in window) / width for window in windows], means)
    if all(x >= 0 for window in windows for x in window):
        return count, (
            "the w - 1 additions of the w values of a window, of one sign, in any order; the division, or a "
            "reciprocal and a multiplication"
        )
    return count, (
        "the w - 1 additions of the w values of a window, in any order, and the division, or a reciprocal and a "
        "multiplication, each relative to the mean of their magnitudes, which is the most over the windows "
        "against the largest magnitude of a mean"
    )


def variances(windows):
    """The variance of each window about its mean, and the roundings of
    the library's, against the largest variance, with what they are. The
    library takes the variance about its rounded mean of the window, which
    adds w times the square of the rounding of the mean to the sum of the
    squares."""
    width = len(windows[0])
    values, exact, divides = [], True, True
    for window in windows:
        mean = sum(window) / width
        squares = [(x - mean) ** 2 for x in window]
        values.append(sum(squares) / (width - 1))
        if mean_is_exact(window) and all(is_double(x - mean) for x in window) and adds_exactly(squares):
            divides = divides and is_double(values[-1])
            continue
        exact = False
        moved = (width + 1) * ROUNDING * sum(abs(x) for x in window) / width
        assert width * moved**2 < ROUNDING * sum(squares)
    if exact:
        reason = (
            "the mean of every window is a double, which the library's is, and each difference from it, each "
            "square and each sum of squares is a double"
        )
        return values, (0, reason) if divides else (1, f"the division by w - 1; {reason}")
    return values, (
        width + 4,
        "the rounding of the mean of a window, which changes the sum of the squares by less than one rounding; "
        "the difference from the mean, which its square counts twice, and the square, in every term; the w - 1 "
        "additions of the terms, in any order; the division",
    )


def record(out, feature, series, xs, width, name=None, **form):
    """Adds the record of the feature at the series with the window.
    `name` names its theorem where the feature has another record at the
    series, and `form` is the form of its expected values."""
    windows = [xs[first : first + width] for first in range(len(xs) - width + 1)]
    certificate = out.vector
    if feature in ("moving_max", "moving_min"):
        extreme = max if feature == "moving_max" else min
        values, roundings, reason = [extreme(window) for window in windows], 0, "each result is a value of the series"
    elif feature == "moving_sum":
        values, (roundings, reason) = [sum(window) for window in windows], sums(windows)
    elif feature == "moving_average":
        values, (roundings, reason) = [sum(window) / width for window in windows], averages(windows)
    else:
        values, (roundings, reason) = variances(windows)
    if feature == "moving_standard_deviation":
        certificate = out.roots
        if any(stated_roots(values)[1]):
            roundings += 1
            reason += "; the square root, which these move by no more than they move the variance"
        else:
            reason += "; each square root is a double"
    lemma = f"{FEATURES[feature][0]}_cast _ _"
    arguments = {"window": width}
    definition = call(feature, series, width)
    if len(windows) <= PART:
        certificate(feature, series, definition, lemma, values, roundings, reason, arguments, name, **form)
        return

    # The theorem of the record is that of each part of the windows in turn
    name = name or f"{feature}_{series}"
    of_window = FEATURES[feature][3]
    relation, proves, (expected, bounds) = "EachWithin", "eachWithin_of_rat", stated(values)
    if feature == "moving_standard_deviation":
        relation, proves, (expected, bounds) = "EachSquareWithin", "eachWithin_sqrt_of_rat", stated_roots(values)
    whole, parts, counts = out.parts(
        name,
        series,
        relation,
        lambda skipped, count: f"windowsPart {of_window} {width} {skipped} {count} {series}",
        (expected, bounds),
        PART,
    )
    total = " + (".join(str(count) for count in counts[:-1]) + f" + {counts[-1]}" + ")" * (len(counts) - 2)
    unfolds = "variancesInOrder, " * (of_window == WINDOW_VARIANCE)
    theorem = (
        f"EachWithin ({definition})\n    {whole} :=\n  {proves} ({lemma}) (by\n"
        f"    rw [{unfolds}map_windowsInOrder,\n"
        f"      show {series}.length + 1 - {width} = {total} from by decide +kernel,\n"
        f"      {', '.join(['windowsPart_add'] * (len(counts) - 1))}]\n"
        f"    exact {parts})"
    )
    out.add(feature, series, theorem, expected, True, arguments, roundings, reason, not any(bounds), name)


def main():
    out, large = Certificates(), Certificates()
    doubles = {series: out.series(series, *SERIES[series]) for series in SERIES}
    assert all((4 * value).denominator == 1 for value in doubles[SHORT])
    # More than two values among the results of a window of three
    middle = [doubles[MIDDLE][first : first + 3] for first in range(len(doubles[MIDDLE]) - 2)]
    assert len({max(window) for window in middle}) > 2 and len({min(window) for window in middle}) > 2

    for feature, (_, law, power, _) in FEATURES.items():
        for series, varies in VARIATIONS.items():
            into = large if series == LARGE else out
            xs = into.shared(series, *SHARED[series])
            with into.varying(varies):
                form = {"repeated": series == CONSTANT, "named": series == POSITIVE}
                record(into, feature, series, xs, DEFAULT_WINDOW, **form)
        for series, (varies, level) in LEVELS.items():
            out.shared(series, *SHARED[series])
            with out.varying(varies):
                out.level(
                    feature,
                    series,
                    call(feature, series, DEFAULT_WINDOW),
                    law,
                    f"{feature}_{POSITIVE}",
                    level,
                    power,
                    {"window": DEFAULT_WINDOW},
                )
        with out.varying("count_least"):
            record(out, feature, LEAST, doubles[LEAST], DEFAULT_WINDOW)
        with out.varying("count_small"):
            record(out, feature, SHORT, doubles[SHORT], DEFAULT_WINDOW)
        settings = {"moving_max": EXTREMES, "moving_min": EXTREMES, "moving_sum": SUMS, "moving_average": SUMS}
        with out.varying("setting", "window"):
            for series, width in SETTINGS + settings.get(feature, DEVIATIONS):
                name = f"{feature}_{series}_window_{width}" if series == SHORT else None
                record(out, feature, series, doubles[series], width, name)

    out.store("moving", "Moving", ["Moving"], "the statistics of a moving window")
    large.store(
        "moving_large",
        "MovingLarge",
        ["Moving"],
        "the statistics of a moving window at a large count of values",
        script="moving",
    )


if __name__ == "__main__":
    main()
