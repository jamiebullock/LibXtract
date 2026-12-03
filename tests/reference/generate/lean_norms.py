# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes series and pairs of frames, the norm of each series and the flux
of each pair, and a theorem for every one of those values that Lean checks.

usage: lean_norms.py

The series of this script go to ../series, the values to
../values/lean_norms.json and the theorems to
spec/XtractSpec/Records/Norms.lean. Each series is stored in decimal, as a
prefix and a cycle that follows it a number of times, and the norm is that
of the doubles nearest its values, which is what the library is given: the
theorems state each double as a fraction. A theorem says that an expected
value is the value of the feature's definition, or within half a unit in its
last place of it. This script only proposes the values; run `lake build` in
spec to have them checked.

Each feature has a record at each series that lean_series.py writes at 1024
and 4096 values, at an order of 2 and of every value: the record that varies
nothing, one of both signs, one at 4096 values, one at each level, one at a
series of one value repeated and one at the least count. The flux takes a
series as two frames, the first half and then the second, so its least
count is two values.

The first two series of this script have whole numbers and halves of both
signs and a zero. The squares of the first sum to 25, and so do the squares
of the values of the second that are above zero, so each norm is a whole
number or a half and the library's arithmetic is exact. The first has a
record at an order of 1 as well, the sum of its magnitudes. The third
repeats eight values of both signs, 1000 values in all, and its record
takes the values below zero.

A pair of frames is the first frame and then the second. The differences of
the first pair are the values of the first series, and it has a record at
an order of 1 too. The second pair has two frames of 500 values, a cycle of
eight that the second frame starts half way through, with a record of the
differences above zero and one of those below.
"""

from fractions import Fraction

from certificates import Certificates
from lean_series import CONSTANT, LARGE, ONE_VALUE, POSITIVE, SCALED_DOWN, SCALED_UP, SIGNED, TWO_VALUES
from lean_series import SERIES as SHARED

SHORT = "squares_that_sum_to_25"
ABOVE = "squares_above_zero_that_sum_to_25"
LONG = "tenths_of_both_signs_for_the_norm"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["2", "-1", "0", "4", "-2"], [], 0),
    ABOVE: (["1.5", "-2", "0", "4.5", "-0.5", "1.5", "0.5"], [], 0),
    LONG: ([], ["0.4", "-0.9", "0.05", "-0.3", "0.7", "-0.2", "0.6", "-0.1"], 125),
}
SHORT_FRAMES = "frames_whose_differences_have_squares_that_sum_to_25"
LONG_FRAMES = "two_frames_of_500_tenths"
FRAMES = {
    SHORT_FRAMES: (["3", "0.5", "1", "4.5", "-1"] + ["1", "1.5", "1", "0.5", "1"], [], 0),
    LONG_FRAMES: ([], ["0.7", "0.2", "0.9", "0.05", "0.4", "0.6", "0.1", "0.3"], 125),
}
# The number of a filter: every value, the values above zero, the values below zero
EVERY, ABOVE_ZERO, BELOW_ZERO = 0, 1, 2
# What the records of both features at a series of lean_series.py vary
VARIATIONS = {
    POSITIVE: "nothing",
    SIGNED: "sign",
    LARGE: "count_large",
    SCALED_UP: "level_up",
    SCALED_DOWN: "level_down",
    CONSTANT: "constant",
}


def data(series):
    """The series as a list of real numbers in Lean."""
    return f"({series}.map (↑) : List ℝ)"


def selected(values, number):
    if number == EVERY:
        return values
    return [value for value in values if (value > 0 if number == ABOVE_ZERO else value < 0)]


def differences(xs):
    """Each value of the first frame less the value at its place in the
    second."""
    half = len(xs) // 2
    return [a - b for a, b in zip(xs[:half], xs[half:])]


def in_doubles(values):
    """Whether the squares of the values and every sum of them from the
    first are doubles, so the library's squares and additions are exact."""
    total, exact = Fraction(0), True
    for value in values:
        total += value**2
        exact = exact and Fraction(float(value**2)) == value**2 and Fraction(float(total)) == total
    return exact


def lnorm(out, series, xs, number=EVERY):
    """Adds the record of the norm of the series at an order of 2."""
    kept = selected(xs, number)
    exact = in_doubles(kept)
    assert kept
    out.root(
        "lnorm",
        series,
        f"lnorm {data(series)} 2 {number}",
        "",
        sum(x**2 for x in kept),
        0 if exact else len(kept) + 1,
        "each square and each addition is exact, and the sum is the square of the result"
        if exact
        else "the square of every value that the filter selects; the additions of the squares, one fewer than "
        "the squares, in any order; the square root",
        True,
        {"order": 2.0, "filter": number},
        exactly="lnorm_two_eq_of_rat",
        within="lnorm_two_within_of_rat",
    )
    return exact


def flux(out, series, xs, number=EVERY, name=None):
    """Adds the record of the flux of the two frames at an order of 2."""
    kept = selected(differences(xs), number)
    exact = in_doubles(kept) and all(Fraction(float(x)) == x for x in kept)
    assert kept
    out.root(
        "flux",
        series,
        f"flux {data(series)} 2 {number}",
        "",
        sum(difference**2 for difference in kept),
        0 if exact else len(kept) + 3,
        "each difference, each square and each addition is exact, and the sum is the square of the result"
        if exact
        else "the difference, which its square counts twice, and the square, for every difference that the "
        "filter selects; the additions of the squares, one fewer than the squares, in any order; the square "
        "root",
        True,
        {"order": 2.0, "filter": number},
        exactly="flux_two_eq_of_rat",
        within="flux_two_within_of_rat",
        name=name,
    )
    return exact


def of_magnitudes(out, feature, series, values):
    """Adds the record of the feature at an order of 1, where it is the
    sum of the magnitudes of the values, which the library adds exactly."""
    total = sum(abs(value) for value in values)
    assert all((2 * value).denominator == 1 for value in values)
    out.rational(
        feature,
        series,
        f"{feature} {data(series)} 1 {EVERY}",
        f"{feature}_one_cast _ _",
        total,
        0,
        "every value is a multiple of 1/2, so each magnitude and each addition is exact",
        {"order": 1.0, "filter": EVERY},
        name=f"{feature}_{series}_at_order_1",
    )


def main():
    out = Certificates()

    for series, varies in VARIATIONS.items():
        xs = out.shared(series, *SHARED[series])
        with out.varying(varies):
            exact = lnorm(out, series, xs), flux(out, series, xs)
            # The squares of one value repeated sum in doubles, and its differences are zero
            assert exact == (series == CONSTANT, series == CONSTANT)
            assert (min(xs) < 0 < max(xs)) == (series == SIGNED)
    with out.varying("count_least"):
        exact = (
            lnorm(out, ONE_VALUE, out.shared(ONE_VALUE, *SHARED[ONE_VALUE])),
            flux(out, TWO_VALUES, out.shared(TWO_VALUES, *SHARED[TWO_VALUES])),
        )
        assert exact == (True, True)

    doubles = {series: out.series(series, *of) for series, of in SERIES.items()}
    with out.varying("count_small"):
        exact = lnorm(out, SHORT, doubles[SHORT])
        assert exact and 0 in doubles[SHORT]
    with out.varying("setting", "order"):
        of_magnitudes(out, "lnorm", SHORT, doubles[SHORT])
    for series, number in ((ABOVE, ABOVE_ZERO), (LONG, BELOW_ZERO)):
        xs = doubles[series]
        # The filter leaves values out, and a value of zero is among them
        assert 0 < len(selected(xs, number)) < len(xs) and (series == LONG or 0 in xs)
        with out.varying("setting", "filter"):
            exact = lnorm(out, series, xs, number)
            assert exact == (series == ABOVE)

    frames = {series: out.series(series, *of) for series, of in FRAMES.items()}
    with out.varying("count_small"):
        exact = flux(out, SHORT_FRAMES, frames[SHORT_FRAMES])
        assert exact and 0 in differences(frames[SHORT_FRAMES])
    with out.varying("setting", "order"):
        of_magnitudes(out, "flux", SHORT_FRAMES, differences(frames[SHORT_FRAMES]))
    xs = frames[LONG_FRAMES]
    for number, name in ((ABOVE_ZERO, None), (BELOW_ZERO, f"flux_{LONG_FRAMES}_falling")):
        assert 0 < len(selected(differences(xs), number)) < len(xs) // 2
        with out.varying("setting", "filter"):
            exact = flux(out, LONG_FRAMES, xs, number, name)
            assert not exact

    out.store("norms", "Norms", ["Norms"], "the norm of a series and the flux of two frames")


if __name__ == "__main__":
    main()
