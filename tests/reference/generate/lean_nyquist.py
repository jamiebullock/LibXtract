# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the records of the Nyquist coefficient and of the complex spectrum
that holds the Nyquist bin, their series, and a theorem for each record that
Lean checks.

usage: lean_nyquist.py

The series go to ../series, the values to ../values/lean_nyquist.json and the
theorems to spec/XtractSpec/Records/Nyquist.lean. Each series is stored in
decimal, and the coefficient is that of the doubles nearest its values, which
is what the library is given: the theorems state each double as a fraction.
A theorem says that an expected value is the value of the feature's
definition, or within half a unit in its last place of it. This script only
proposes the values; run `lake build` in spec to have them checked.

`nyquist_coefficient` has a record at each series of VARIATIONS, which
lean_series.py writes, and the record states what its series varies. The
first series of this script has six values of both signs, a small count that
is not a power of two. The second repeats two values 0.2 apart on an offset
of 1e7, so that the coefficient is a hundred millionth of the values it is
taken from.

The tolerance of a record is the most that the library's operations move its
result: each difference of a pair, each addition of the differences in the
library's order and the division by the count, carried from the values with
the bound of each rounding.

`spectrum_with_nyquist` has a record at each series of SPECTRA, which is a
complex spectrum as the library is given it: the real parts of its bins, then
the imaginary parts. The record gives the coefficient as its argument, and a
record at another level gives the coefficient of the first times the level.
Every expected value is a value of the data, the coefficient or zero, so the
tolerance is zero. The third series of this script has three bins whose parts
are multiples of 1/4, and the fourth is the result for it and a coefficient
of -2: four bins, of which the last is the Nyquist bin. `magnitude_spectrum`
and `phase_spectrum` have a record on the fourth, written as lean_spectra.py
writes theirs, where the magnitude of the last bin is 2 and its phase is π.
"""

import math
from fractions import Fraction

from certificates import ROUNDING, Carried, Certificates, cast, rounded_up
from lean_series import (
    COMPLEX_CYCLE,
    CONSTANT,
    LARGE,
    POSITIVE,
    SCALE,
    SCALED_DOWN,
    SCALED_UP,
    SIGNED,
    TWO_VALUES,
)
from lean_series import SERIES as SHARED
from lean_spectra import magnitude_spectrum, phase_spectrum

SMALL = "six_values_of_both_signs"
OFFSET = "alternation_on_an_offset_of_1e7"
THREE_BINS = "three_complex_bins"
WITH_NYQUIST = "three_complex_bins_and_a_negative_nyquist_bin"
# The coefficient that the record on the three bins gives
NEGATIVE = Fraction(-2)
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SMALL: (["3", "-1.5", "4.25", "0.5", "2", "-6"], [], 0),
    OFFSET: ([], ["10000000.3", "10000000.1"], 512),
    THREE_BINS: (["0.5", "-1.25", "0.75"] + ["0", "1.5", "-0.25"], [], 0),
    WITH_NYQUIST: (["0.5", "-1.25", "0.75", "-2"] + ["0", "1.5", "-0.25", "0"], [], 0),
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
# The spectra that `spectrum_with_nyquist` has a record on, what each varies
# from the first, and the coefficient that the record gives
COEFFICIENT = Fraction("-0.8125")
SPECTRA = {
    POSITIVE: ("nothing", COEFFICIENT),
    SIGNED: ("sign", COEFFICIENT),
    CONSTANT: ("constant", COEFFICIENT),
    SCALED_UP: ("level_up", COEFFICIENT * 2**SCALE),
    SCALED_DOWN: ("level_down", COEFFICIENT / 2**SCALE),
    LARGE: ("count_large", COEFFICIENT),
    TWO_VALUES: ("count_least", COEFFICIENT),
    COMPLEX_CYCLE: ("count_small", COEFFICIENT),
    THREE_BINS: ("count_small", NEGATIVE),
}
# The bin spacing of the two records on the spectrum that holds the Nyquist bin
SPACING = Fraction(0.25)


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


def spectrum_with_nyquist(out, series, xs, coefficient):
    half = len(xs) // 2
    assert len(xs) >= 2 and len(xs) % 2 == 0 and Fraction(float(coefficient)) == coefficient
    values = xs[:half] + [coefficient] + xs[half:] + [Fraction(0)]
    out.vector(
        "spectrum_with_nyquist",
        series,
        f"spectrumWithNyquist ({series}.map (↑) : List ℝ) {cast(coefficient)}",
        "spectrumWithNyquist_cast _ _",
        values,
        0,
        "each value of the result is a value of the data, the coefficient or zero",
        {"nyquist_coefficient": float(coefficient)},
    )
    return values


def values(out, series):
    return out.series(series, *SERIES[series]) if series in SERIES else out.shared(series, *SHARED[series])


def main():
    out = Certificates()
    for series, varies in VARIATIONS.items():
        xs = values(out, series)
        with out.varying(varies):
            nyquist_coefficient(out, series, xs)
    results = {}
    for series, (varies, coefficient) in SPECTRA.items():
        xs = values(out, series)
        with out.varying(varies):
            results[series] = spectrum_with_nyquist(out, series, xs, coefficient)
    # The level of a record at another level moves its coefficient with its data
    assert all(
        up == base * 2**SCALE and down * 2**SCALE == base
        for base, up, down in zip(results[POSITIVE], results[SCALED_UP], results[SCALED_DOWN])
    )
    held = values(out, WITH_NYQUIST)
    assert held == results[THREE_BINS]
    with out.varying(None):
        magnitude_spectrum(out, WITH_NYQUIST, held, lambda largest: SPACING)
        phase_spectrum(out, WITH_NYQUIST, held, lambda largest: SPACING, False)
    out.store(
        "nyquist",
        "Nyquist",
        ["Nyquist", "Spectra", "Interval", "Trigonometry"],
        "the Nyquist coefficient and the spectrum that holds the Nyquist bin",
    )


if __name__ == "__main__":
    main()
