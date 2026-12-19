# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two series, the Nyquist coefficient of each and of each series that
several features share, and a theorem for each that Lean checks.

usage: lean_nyquist.py

The series go to ../series, the values to ../values/lean_nyquist.json and the
theorems to spec/XtractSpec/Records/Nyquist.lean. Each series is stored in
decimal, and the coefficient is that of the doubles nearest its values, which
is what the library is given: the theorems state each double as a fraction.
A theorem says that an expected value is the value of the feature's
definition, or within half a unit in its last place of it. This script only
proposes the values; run `lake build` in spec to have them checked.

The feature has a record at each series of VARIATIONS, which lean_series.py
writes, and the record states what its series varies. The first series of
this script has six values of both signs, a small count that is not a power
of two. The second repeats two values 0.2 apart on an offset of 1e7, so that
the coefficient is a hundred millionth of the values it is taken from.

The tolerance of a record is the most that the library's operations move its
result: each difference of a pair, each addition of the differences in the
library's order and the division by the count, carried from the values with
the bound of each rounding.
"""

import math
from fractions import Fraction

from certificates import ROUNDING, Carried, Certificates, rounded_up
from lean_series import CONSTANT, LARGE, POSITIVE, SCALED_DOWN, SCALED_UP, SIGNED, TWO_VALUES
from lean_series import SERIES as SHARED

SMALL = "six_values_of_both_signs"
OFFSET = "alternation_on_an_offset_of_1e7"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SMALL: (["3", "-1.5", "4.25", "0.5", "2", "-6"], [], 0),
    OFFSET: ([], ["10000000.3", "10000000.1"], 512),
}
# The series that the feature has a record on, and what each varies from the
# first, which has the typical count of values, of one sign. The record on the
# offset states no variation
VARIATIONS = {
    POSITIVE: "nothing",
    SIGNED: "sign",
    CONSTANT: "constant",
    SCALED_UP: "level_up",
    SCALED_DOWN: "level_down",
    LARGE: "count_large",
    TWO_VALUES: "count_least",
    SMALL: "count_small",
    OFFSET: None,
}


def nyquist_coefficient(out, series, xs):
    n = len(xs)
    assert n >= 2 and n % 2 == 0
    differences = [first - second for first, second in zip(xs[0::2], xs[1::2])]
    coefficient = sum(differences) / n
    total = Carried(0)
    for first, second in zip(xs[0::2], xs[1::2]):
        total = total + (Carried(first) - second)
    library = total / n
    assert library.exact == coefficient
    exact = library.bound == 0
    assert exact or coefficient != 0
    # The differences have both signs: a bound on the rounding of their sum is
    # relative to the sum of their magnitudes, which is larger than the
    # result by the factor the reason states
    factor = Fraction(0) if exact else sum(abs(difference) for difference in differences) / abs(sum(differences))
    roundings = 0 if exact else math.ceil(library.bound / (ROUNDING * abs(coefficient)))
    out.rational(
        "nyquist_coefficient",
        series,
        f"nyquistCoefficient ({series}.map (↑) : List ℝ)",
        "nyquistCoefficient_cast _",
        coefficient,
        roundings,
        "each difference of a pair, each addition of the differences, in the library's order, and the division by "
        "the count gives a double"
        if exact
        else f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
        "values, each with its bound, through the difference of each pair, the additions of the differences in its "
        "order and the division by the count; the magnitudes of the differences sum to "
        f"{rounded_up(factor)} times the magnitude of their sum",
    )


def main():
    out = Certificates()
    for series, varies in VARIATIONS.items():
        xs = out.series(series, *SERIES[series]) if series in SERIES else out.shared(series, *SHARED[series])
        with out.varying(varies):
            nyquist_coefficient(out, series, xs)
    out.store("nyquist", "Nyquist", ["Nyquist"], "the Nyquist coefficient")


if __name__ == "__main__":
    main()
