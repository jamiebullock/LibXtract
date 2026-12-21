# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two series, features of each and of the series of
lean_series.py against itself at every lag, and a theorem for every list of
those values that Lean checks.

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

A result is as long as its series, and the cost of one grows as the square
of the count, so each feature takes the series of 256 values of
lean_series.py: the record that varies nothing, one of both signs, one of a
constant, one at each level, which gives the power of two that the expected
values of the first record are each times, and one at the series of one
value, the least count.

The first series of this script has eight multiples of 1/4 of both signs
with a zero, on which the library's arithmetic is exact. The second repeats
eight values of both signs between -0.8 and 0.9 five times.

`autocorrelation_fft` has the definition of `autocorrelation`, and records
on the first series and on a third, which repeats the eight values of the
second eight times: the library takes a power of two of at least 2 values.
Its other records are at the series of 1024 values of lean_series.py, the
one that varies nothing, one of both signs, one of a constant and one at
each level, at the series of 4096 values and at the series of two values,
the least count. There Lean takes the sums of the products at every lag as
the digits of one product of two integers, each double a whole number over
one power of two, and `lag_sums` of certificates.py is the same arithmetic.
The library computes it by a transform, whose cosines are no rationals.
Its tolerance is the bound that transform_bound.cpp carries through the
library's own operations, with the tables of the transform of a context
made for the longest series here, as the test makes it, and the script
asserts that the values the tool computes are within that bound of the
exact ones. Each call of `cos`, `sin` and `atan` that makes the tables is
taken as within two units in the last place of its value, which is above the
largest known errors of the three on the platforms the tests run on in
Gladman, Innocente, Mather, Ozaki and Zimmermann, "Accuracy of Mathematical
Functions in Single, Double, Double Extended, and Quadruple Precision"
(hal-03141101, table 3): below one unit for GNU libc, Apple's library and
Microsoft's. Those are the largest errors a search found and no library
promises a bound, so the figure is an assumption that the tests on the three
platforms check.
"""

import math
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    Carried,
    UNLIMITED,
    Certificates,
    half_base_bits,
    lag_sums,
    transform_bounds,
    whole_numbers,
)
from lean_series import (
    CONSTANT,
    CONSTANT_256,
    LARGE,
    ONE_VALUE,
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

SHORT = "eight_quarters_of_both_signs"
LONG = "tenths_of_both_signs_cycle"
POWER = "sixty_four_tenths_of_both_signs"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["1", "-2", "0.5", "0", "3", "-1.25", "2", "-0.75"], [], 0),
    LONG: ([], ["0.6", "-0.1", "0.9", "-0.3", "0.05", "-0.7", "0.2", "-0.8"], 5),
    POWER: ([], ["0.6", "-0.1", "0.9", "-0.3", "0.05", "-0.7", "0.2", "-0.8"], 8),
}
# The series of autocorrelation_fft, whose length is a power of two, and what
# the record at each varies
TRANSFORMED = [SHORT, POWER]
TRANSFORMED_GRID = {
    POSITIVE: "nothing",
    SIGNED: "sign",
    CONSTANT: "constant",
    LARGE: "count_large",
    TWO_VALUES: "count_least",
}
TRANSFORMED_LEVELS = {
    SCALED_UP: ("level_up", Fraction(2**SCALE)),
    SCALED_DOWN: ("level_down", Fraction(1, 2**SCALE)),
}


# For each feature: its definition in spec/XtractSpec/Lags.lean, the term of
# its sum for a value and the value a lag after it, as the library computes
# it, its level law, the power of the level that its values are times, and
# what its evaluation in whole numbers takes after the power of two
FEATURES = {
    "autocorrelation": ("autocorrelation", lambda a, b: a * b, "autocorrelation_level", 2, ""),
    "amdf": ("amdf", lambda a, b: abs(a - b), "amdf_level _ (by norm_num)", 1, " (by norm_num)"),
    "asdf": ("asdf", lambda a, b: (a - b) * (a - b), "asdf_level", 2, ""),
}
# What a record at each series of lean_series.py varies
VARIATIONS = {POSITIVE_256: "nothing", SIGNED_256: "sign", CONSTANT_256: "constant"}
LEVELS = {
    SCALED_UP_256: ("level_up", Fraction(2**SCALE)),
    SCALED_DOWN_256: ("level_down", Fraction(1, 2**SCALE)),
}


def data(series):
    return f"({series}.map (↑) : List ℝ)"


def at_every_lag(out, feature, series, xs, **form):
    """Adds the record of the feature at the series, and returns whether the
    library's operations are exact. The library adds the terms of a lag in
    order and divides the sum by the count of the values. Lean takes the
    sums in whole numbers, at doubles that are each a whole number over the
    power of two that the theorem names."""
    definition, term, _, _, positive = FEATURES[feature]
    n = len(xs)
    carried = []
    for lag in range(n):
        total = Carried(0)
        for a, b in zip(xs, xs[lag:]):
            total = total + term(Carried(a), Carried(b))
        carried.append(total / n)
    values = [value.exact for value in carried]
    assert values == [sum(term(a, b) for a, b in zip(xs, xs[lag:])) / n for lag in range(n)]
    moved = max(value.bound for value in carried)
    roundings = math.ceil(moved / (ROUNDING * max(abs(value) for value in values))) if moved else 0
    power = max(x.denominator.bit_length() - 1 for x in xs)
    out.wholes(
        feature,
        series,
        f"{definition} {data(series)}",
        f"{definition}_cast_whole _ (2 ^ {power}){positive} {DECIDE}",
        values,
        roundings,
        "each term and each addition is exact, and each division gives the quotient itself, which is a double"
        if roundings == 0
        else "the rounding of each term, of each addition and of the division, carried through the library's "
        f"operations from the exact values, moves a result by at most {roundings} times the rounding of the largest",
        **form,
    )
    return roundings == 0


def main():
    out = Certificates()
    doubles = {}
    for series, (prefix, cycle, repeats) in SERIES.items():
        doubles[series] = out.series(series, prefix, cycle, repeats)

    assert all((4 * value).denominator == 1 for value in doubles[SHORT])
    for series in TRANSFORMED_GRID:
        doubles[series] = out.shared(series, *SHARED[series])
    # Every result is as long as its series, so the test makes its context for the longest
    shared = [prefix + cycle * repeats for prefix, cycle, repeats in (SHARED[series] for series in VARIATIONS)]
    longest = max(len(xs) for xs in list(doubles.values()) + shared)
    for series in TRANSFORMED + list(TRANSFORMED_GRID):
        xs = doubles[series]
        n = len(xs)
        power, wholes = whole_numbers(xs)
        correlations = [Fraction(total, 4**power * n) for total in lag_sums(wholes)]
        if n <= 1024:
            assert correlations == [sum(a * b for a, b in zip(xs, xs[lag:])) / n for lag in range(n)]
        computed = transform_bounds("autocorrelation_fft", xs, longest)
        assert len(computed) == n
        assert all(abs(value - exact) <= bound for (value, bound), exact in zip(computed, correlations))
        largest = Fraction(max(abs(float(value)) for value in correlations))
        roundings = math.ceil(max(bound for _, bound in computed) / (ROUNDING * largest))
        bits, half_bits = half_base_bits(wholes)
        # The lists are packed by halves of this depth
        depth = (n - 1).bit_length()
        packed = f"autocorrelation_cast_packed _ (2 ^ {power}) {depth} (H := 2 ^ {half_bits}) (M := 2 ^ {bits})"
        varies = TRANSFORMED_GRID.get(series, "count_small")
        add, lemma = out.vector, "autocorrelation_cast _"
        if series in TRANSFORMED_GRID:
            add, lemma = out.wholes, f"{packed} {DECIDE} {DECIDE} {DECIDE} {DECIDE}"
        # Lean's default limit of work is too little to state 4096 expected values
        limit = UNLIMITED if n > 1024 else ""
        with out.varying(varies):
            add(
                "autocorrelation_fft",
                series,
                f"autocorrelation {data(series)}",
                lemma,
                correlations,
                roundings,
                f"at most {roundings} times the rounding of the largest value: the most that the library's operations "
                f"can move a value, which tests/reference/generate/transform_bound.cpp carries through them, the "
                f"transform of the series padded to twice its length by Ooura's file compiled on a type that carries "
                f"each value with a bound, the squares, the cosine transform and the division, with the tables of a "
                f"context made for {longest} values; each call of cos, sin and atan that makes the tables is taken as "
                f"within two units in the last place of its value (an assumption: the largest known errors of the "
                f"three in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, hal-03141101, are below one "
                f"unit for GNU libc, Apple's library and Microsoft's, and no library promises a bound)",
                named=varies == "nothing",
                limit=limit,
            )

    for series, (varies, level) in TRANSFORMED_LEVELS.items():
        out.shared(series, *SHARED[series])
        with out.varying(varies):
            call, base = f"autocorrelation {data(series)}", f"autocorrelation_fft_{POSITIVE}"
            out.level("autocorrelation_fft", series, call, "autocorrelation_level", base, level, 2)

    for feature, (definition, _, law, power, _) in FEATURES.items():
        for series, varies in VARIATIONS.items():
            xs = out.shared(series, *SHARED[series])
            assert (min(xs) < 0 < max(xs)) == (varies == "sign")
            with out.varying(varies):
                # A difference of two values of the constant is 0 at every lag
                flat = varies == "constant" and feature != "autocorrelation"
                exact = at_every_lag(out, feature, series, xs, named=varies == "nothing", repeated=flat)
            assert exact == (varies == "constant")
        for series, (varies, level) in LEVELS.items():
            out.shared(series, *SHARED[series])
            with out.varying(varies):
                call = f"{definition} {data(series)}"
                out.level(feature, series, call, law, f"{feature}_{POSITIVE_256}", level, power)
        with out.varying("count_least"):
            exact = at_every_lag(out, feature, ONE_VALUE, out.shared(ONE_VALUE, *SHARED[ONE_VALUE]))
        assert exact
        with out.varying("count_small"):
            exact = at_every_lag(out, feature, SHORT, doubles[SHORT]), at_every_lag(out, feature, LONG, doubles[LONG])
        assert exact == (True, False)

    out.store("lags", "Lags", ["Lags"], "the features of a series against itself at every lag")


if __name__ == "__main__":
    main()
