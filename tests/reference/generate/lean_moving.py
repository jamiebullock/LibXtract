# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes three series, statistics of a window moved along each, and a
theorem for every list of those values that Lean checks.

usage: lean_moving.py

The series go to ../series, the values to ../values/lean_moving.json and the
theorems to spec/XtractSpec/Records/Moving.lean. Each series is stored in
decimal, as a prefix and a cycle that follows it a number of times, and the
statistics are those of the doubles nearest its values, which is what the
library is given: the theorems state each double as a fraction. A theorem
says of each expected value of a record that it is the value of the feature's
definition at its place, or within half a unit in its last place of it. This
script only proposes the values; run `lake build` in spec to have them
checked.

The first series has nine multiples of 1/4 of both signs with a zero, on
which the library's sums are exact, and its window has four values. The
second repeats eight values between 0.05 and 0.9, 1000 values in all, and
its window has 993 of them, which leaves eight windows. The third repeats
eight other values five times, with a window of three for the largest and
the smallest value of a window: the largest of the eight leaves a window
before the next one enters, so the results change along the series.
"""

from fractions import Fraction

from certificates import ROUNDING, Certificates

SHORT = "quarters_of_both_signs"
LONG = "tenths_cycle_of_1000"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["1", "3", "-2", "0", "4.5", "2", "-1", "0.5", "6"], [], 0),
    LONG: ([], ["0.4", "0.9", "0.05", "0.3", "0.7", "0.2", "0.6", "0.1"], 125),
}
MIDDLE = "tenths_cycle_of_40"
SERIES[MIDDLE] = ([], ["0.3", "0.8", "0.1", "0.5", "0.95", "0.2", "0.6", "0.05"], 5)
WINDOW = {SHORT: 4, LONG: 993, MIDDLE: 3}


def main():
    out = Certificates()
    doubles = {}
    for series, (prefix, cycle, repeats) in SERIES.items():
        doubles[series] = out.series(series, prefix, cycle, repeats)

    def data(series):
        return f"({series}.map (↑) : List ℝ)"

    assert all((4 * value).denominator == 1 for value in doubles[SHORT])
    # The bound on a sum holds for terms of one sign
    assert all(value > 0 for value in doubles[LONG])
    for series in (SHORT, MIDDLE):
        xs = doubles[series]
        width = WINDOW[series]
        windows = [xs[first : first + width] for first in range(len(xs) - width + 1)]
        for feature, definition, extreme in (("moving_max", "movingMax", max), ("moving_min", "movingMin", min)):
            results = [extreme(window) for window in windows]
            # More than two values among the results of the longer series
            assert series == SHORT or len(set(results)) > 2
            out.vector(
                feature,
                series,
                f"{definition} {data(series)} {width}",
                f"{definition}_cast _ _",
                results,
                0,
                "each result is a value of the series",
                {"window": width},
            )

    for series in (SHORT, LONG):
        xs = doubles[series]
        width = WINDOW[series]
        exact = series == SHORT
        windows = [xs[first : first + width] for first in range(len(xs) - width + 1)]
        out.vector(
            "moving_sum",
            series,
            f"movingSum {data(series)} {width}",
            "movingSum_cast _ _",
            [sum(window) for window in windows],
            0 if exact else width - 1,
            "every value is a multiple of 1/4, so each addition is exact"
            if exact
            else "the w - 1 additions of the w values of a window, of one sign, in any order",
            {"window": width},
        )

        out.vector(
            "moving_average",
            series,
            f"movingAverage {data(series)} {width}",
            "movingAverage_cast _ _",
            [sum(window) / width for window in windows],
            0 if exact else width + 1,
            "every value is a multiple of 1/4, so each addition and the division by 4 are exact"
            if exact
            else "the w - 1 additions of the w values of a window, of one sign, in any order; the division, or "
            "a reciprocal and a multiplication",
            {"window": width},
        )

        # The library takes the variance about the rounded mean of a window,
        # which adds the square of the rounding of the mean to every term
        variances = []
        for window in windows:
            mean = sum(window) / width
            squares = sum((x - mean) ** 2 for x in window)
            variances.append(squares / (width - 1))
            assert exact or width * ((width + 1) * ROUNDING * mean) ** 2 < ROUNDING * squares
        out.vector(
            "moving_variance",
            series,
            f"movingVariance {data(series)} {width}",
            "movingVariance_cast _ _",
            variances,
            1 if exact else width + 4,
            "the division by 3; every value is a multiple of 1/4 and so is the mean of every window, so each "
            "difference, each square and each addition is exact"
            if exact
            else "the rounding of the mean of a window, which changes the sum of the squares by less than one "
            "rounding; the difference from the mean, which its square counts twice, and the square, in every "
            "term; the w - 1 additions of the terms, in any order; the division",
            {"window": width},
        )

        out.roots(
            "moving_standard_deviation",
            series,
            f"movingStandardDeviation {data(series)} {width}",
            "movingStandardDeviation_cast _ _",
            variances,
            2 if exact else width + 5,
            "the division by 3 and the square root; every value is a multiple of 1/4 and so is the mean of every "
            "window, so each difference, each square and each addition is exact"
            if exact
            else "the rounding of the mean of a window, which changes the sum of the squares by less than one "
            "rounding; the difference from the mean, which its square counts twice, and the square, in every "
            "term; the w - 1 additions of the terms, in any order; the division; the square root, which these "
            "move by no more than they move the variance",
            {"window": width},
        )

    out.store("moving", "Moving", ["Moving"], "the statistics of a moving window")


if __name__ == "__main__":
    main()
