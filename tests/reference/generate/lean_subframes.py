# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two pairs of frames, features of each pair and of the series that
several features share, and a theorem for every list of those values that
Lean checks.

usage: lean_subframes.py

The series go to ../series, the values to ../values/lean_subframes.json and
the theorems to spec/XtractSpec/Records/Subframes.lean. A series is two
frames of one length, the first and then the second. It is stored in
decimal, as a prefix and a cycle that follows it a number of times, and the
features are those of the doubles nearest its values, which is what the
library is given: the theorems state each double as a fraction. A theorem
says of each expected value of a record that it is the value of the feature's
definition at its place, or within half a unit in its last place of it. This
script only proposes the values; run `lake build` in spec to have them
checked.

Each feature has a record at each series of lean_series.py of its count,
taken as two frames: the record that varies nothing, one of both signs, one
of a constant, one at each level, which gives the power of two that the
expected values of the first record are each times, and one at the series of
two values, the least count. The difference of two frames takes the series
of 1024 values, and has a record at 4096 values. The correlation of two
frames at every lag, whose cost grows as the square of the count, takes the
series of 256 values.

The first pair of this script has frames of four multiples of 1/4, of both
signs, with two values that are equal at one place. The second has frames of
20 values, of a cycle of eight between 0.05 and 0.9.
"""

import math
from fractions import Fraction

from certificates import ROUNDING, Carried, Certificates
from lean_series import (
    CONSTANT,
    CONSTANT_256,
    LARGE,
    POSITIVE,
    POSITIVE_256,
    SCALE,
    SCALED_DOWN,
    SCALED_DOWN_256,
    SCALED_UP,
    SCALED_UP_256,
    SIGNED,
    SIGNED_256,
    TWO_VALUES,
)
from lean_series import SERIES as SHARED

SHORT = "two_frames_of_quarters"
LONG = "two_frames_of_tenths_cycle"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["2", "-1.5", "0.25", "3"] + ["0.5", "-1.5", "1", "-2.25"], [], 0),
    LONG: ([], ["0.7", "0.2", "0.9", "0.05", "0.4", "0.6", "0.1", "0.3"], 5),
}
# For each feature: its definition in spec/XtractSpec/Subframes.lean, what a
# record at each series of lean_series.py varies, the series at each level,
# and the power of the level that its values are times
UP, DOWN = Fraction(2**SCALE), Fraction(1, 2**SCALE)
FEATURES = {
    "difference_vector": (
        "differenceVector",
        {POSITIVE: "nothing", SIGNED: "sign", CONSTANT: "constant", LARGE: "count_large"},
        {SCALED_UP: ("level_up", UP), SCALED_DOWN: ("level_down", DOWN)},
        1,
    ),
    "cross_correlation": (
        "crossCorrelation",
        {POSITIVE_256: "nothing", SIGNED_256: "sign", CONSTANT_256: "constant"},
        {SCALED_UP_256: ("level_up", UP), SCALED_DOWN_256: ("level_down", DOWN)},
        2,
    ),
}


def call(feature, series):
    return f"{FEATURES[feature][0]} ({series}.map (↑) : List ℝ)"


def difference(out, series, xs, **form):
    """Adds the record of the difference of the two frames of the series,
    and returns whether every difference is a double."""
    half = len(xs) // 2
    differences = [a - b for a, b in zip(xs[:half], xs[half:])]
    exact = all(Fraction(float(value)) == value for value in differences)
    out.vector(
        "difference_vector",
        series,
        call("difference_vector", series),
        "differenceVector_cast _",
        differences,
        0 if exact else 1,
        "every difference is a double, so each subtraction is exact" if exact else "the difference",
        **form,
    )
    return exact


def correlation(out, series, xs, **form):
    """Adds the record of the correlation of the two frames of the series at
    every lag, and returns whether the library's operations are exact. The
    library adds the products of a lag in order and divides the sum by the
    length of a frame."""
    half = len(xs) // 2
    first, second = xs[:half], xs[half:]
    carried = []
    for lag in range(-(half - 1), half):
        total = Carried(0)
        for n in range(max(0, -lag), min(half, half - lag)):
            total = total + Carried(first[n + lag]) * Carried(second[n])
        carried.append(total / half)
    correlations = [value.exact for value in carried]
    assert correlations == [
        sum(first[n + lag] * second[n] for n in range(max(0, -lag), min(half, half - lag))) / half
        for lag in range(-(half - 1), half)
    ]
    moved = max(value.bound for value in carried)
    roundings = math.ceil(moved / (ROUNDING * max(abs(value) for value in correlations)))
    out.vector(
        "cross_correlation",
        series,
        call("cross_correlation", series),
        "crossCorrelation_cast _",
        correlations,
        roundings,
        "each product and each addition is exact, and the division gives the quotient itself, which is a double"
        if moved == 0
        else "the rounding of each product, of each addition and of the division, carried through the library's "
        f"operations from the exact values, moves a result by at most {roundings} times the rounding of the largest",
        **form,
    )
    return moved == 0


RECORDS = {"difference_vector": difference, "cross_correlation": correlation}


def main():
    out = Certificates()
    doubles = {series: out.series(series, *of) for series, of in SERIES.items()}
    assert all((4 * value).denominator == 1 for value in doubles[SHORT])

    for feature, (_, variations, levels, power) in FEATURES.items():
        record = RECORDS[feature]
        for series, varies in variations.items():
            xs = out.shared(series, *SHARED[series])
            with out.varying(varies):
                form = {"repeated": (feature, varies) == ("difference_vector", "constant"), "named": varies == "nothing"}
                exact = record(out, series, xs, **form)
            # The seeded values round, and the operations on one value repeated are exact
            assert exact == (varies == "constant")
            assert (min(xs) < 0 < max(xs)) == (varies == "sign")
        for series, (varies, level) in levels.items():
            out.shared(series, *SHARED[series])
            with out.varying(varies):
                base = next(series for series, varies in variations.items() if varies == "nothing")
                law = f"{FEATURES[feature][0]}_level"
                out.level(feature, series, call(feature, series), law, f"{feature}_{base}", level, power)
        with out.varying("count_least"):
            record(out, TWO_VALUES, out.shared(TWO_VALUES, *SHARED[TWO_VALUES]))
        with out.varying("count_small"):
            exact = record(out, SHORT, doubles[SHORT]), record(out, LONG, doubles[LONG])
        assert exact == (True, False)

    out.store("subframes", "Subframes", ["Subframes"], "the features of two frames")


if __name__ == "__main__":
    main()
