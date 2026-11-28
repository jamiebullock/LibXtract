# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes three series, the norm of each at an order of 2, two pairs of
frames, the flux of each at that order, and a theorem for every one of those
values that Lean checks.

usage: lean_norms.py

The series go to ../series, the values to ../values/lean_norms.json and the
theorems to spec/XtractSpec/Records/Norms.lean. Each series is stored in
decimal, as a prefix and a cycle that follows it a number of times, and the
norm is that of the doubles nearest its values, which is what the library is
given: the theorems state each double as a fraction. A theorem says that an
expected value is the value of the feature's definition, or within half a
unit in its last place of it. This script only proposes the values; run
`lake build` in spec to have them checked.

The first two series have whole numbers and halves of both signs and a zero.
The squares of the first sum to 25, and so do the squares of the values of
the second that are above zero, so each norm is a whole number or a half and
the library's arithmetic is exact. The third repeats eight values of both
signs, 1000 values in all, and its record takes the values below zero.

A pair of frames is the first frame and then the second. The differences of
the first pair are the values of the first series. The second pair has two
frames of 500 values, a cycle of eight that the second frame starts half
way through, and its record takes the differences above zero.
"""

from certificates import Certificates

# A series is a prefix, then a cycle taken a number of times
SERIES = {
    "squares_that_sum_to_25": (["2", "-1", "0", "4", "-2"], [], 0),
    "squares_above_zero_that_sum_to_25": (["1.5", "-2", "0", "4.5", "-0.5", "1.5", "0.5"], [], 0),
    "tenths_of_both_signs_for_the_norm": ([], ["0.4", "-0.9", "0.05", "-0.3", "0.7", "-0.2", "0.6", "-0.1"], 125),
}
# The number of a filter: every value, the values above zero, the values below zero
FILTER = {"squares_that_sum_to_25": 0, "squares_above_zero_that_sum_to_25": 1, "tenths_of_both_signs_for_the_norm": 2}
FRAMES = {
    "frames_whose_differences_have_squares_that_sum_to_25": (
        ["3", "0.5", "1", "4.5", "-1"] + ["1", "1.5", "1", "0.5", "1"],
        [],
        0,
    ),
    "two_frames_of_500_tenths": ([], ["0.7", "0.2", "0.9", "0.05", "0.4", "0.6", "0.1", "0.3"], 125),
}
FILTER.update({"frames_whose_differences_have_squares_that_sum_to_25": 0, "two_frames_of_500_tenths": 1})


def selected(values, number):
    if number == 0:
        return values
    return [value for value in values if (value > 0 if number == 1 else value < 0)]


def main():
    out = Certificates()

    def data(series):
        return f"({series}.map (↑) : List ℝ)"

    for series, (prefix, cycle, repeats) in SERIES.items():
        xs = out.series(series, prefix, cycle, repeats)
        number = FILTER[series]
        kept = selected(xs, number)
        exact = len(xs) < 10
        # The filter leaves values out, and a value of zero is among them
        assert number == 0 or (0 < len(kept) < len(xs) and (not exact or 0 in xs))
        if exact:
            assert all((2 * x).denominator == 1 for x in xs)
        out.root(
            "lnorm",
            series,
            f"lnorm {data(series)} 2 {number}",
            "",
            sum(x**2 for x in kept),
            0 if exact else len(kept) + 1,
            "every value is a multiple of 1/2, so each square and each addition is exact, and the sum is the "
            "square of the result"
            if exact
            else "the square of every value that the filter selects; the additions of the squares, one fewer "
            "than the squares, in any order; the square root",
            True,
            {"order": 2.0, "filter": number},
            exactly="lnorm_two_eq_of_rat",
            within="lnorm_two_within_of_rat",
        )

    for series, (prefix, cycle, repeats) in FRAMES.items():
        xs = out.series(series, prefix, cycle, repeats)
        half = len(xs) // 2
        number = FILTER[series]
        differences = [a - b for a, b in zip(xs[:half], xs[half:])]
        kept = selected(differences, number)
        exact = len(xs) < 20
        assert number == 0 or 0 < len(kept) < half
        if exact:
            assert all((2 * x).denominator == 1 for x in xs) and 0 in differences
        out.root(
            "flux",
            series,
            f"flux {data(series)} 2 {number}",
            "",
            sum(difference**2 for difference in kept),
            0 if exact else len(kept) + 3,
            "every value is a multiple of 1/2, so each difference, each square and each addition is exact, and "
            "the sum is the square of the result"
            if exact
            else "the difference, which its square counts twice, and the square, for every difference that the "
            "filter selects; the additions of the squares, one fewer than the squares, in any order; the square "
            "root",
            True,
            {"order": 2.0, "filter": number},
            exactly="flux_two_eq_of_rat",
            within="flux_two_within_of_rat",
        )

    out.store("norms", "Norms", ["Norms"], "the norm of a series and the flux of two frames")


if __name__ == "__main__":
    main()
