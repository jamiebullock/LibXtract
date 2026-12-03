# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two harmonic spectra, two series of coefficients and two spectra,
features of the shape of each, and a theorem for every one of those values
that Lean checks.

usage: lean_spectral_shape.py

The series go to ../series, the values to ../values/lean_spectral_shape.json
and the theorems to spec/XtractSpec/Records/SpectralShape.lean. Each series
is stored in decimal, as a prefix and a cycle that follows it a number of
times, and the features are those of the doubles nearest its values, which
is what the library is given: the theorems state each double as a fraction. A
theorem says that an expected value is the value of the feature's
definition, or within half a unit in its last place of it. This script only
proposes the values; run `lake build` in spec to have them checked.

A harmonic spectrum is the coefficients of its bins, then their frequencies,
and a bin that holds no harmonic is empty, with a frequency below zero. The
first has seven harmonics among 16 bins, one with a coefficient of zero, and
an empty bin with a coefficient left in it. The coefficients of the harmonics
are multiples of 1/4 and sum to 16, on which the library's arithmetic is
exact. The second has 200 harmonics among 401 bins, each after an empty bin,
whose coefficients repeat eight that fall from 0.9 to 0.05.

The tristimulus, `odd_even_ratio` and `irregularity_j` are taken of the
harmonic spectra, and `rolloff` of the two series of coefficients. The first
series is the coefficients of the harmonics of the first harmonic spectrum,
and the second repeats the eight coefficients, 1000 in all.

A spectrum is the coefficients of its bins, then their frequencies. The
first has five bins: the first is empty, the second has a frequency and
a coefficient of zero, and the four that hold a point have means that are
whole numbers. The second has the 64 bins of a transform of 128 samples at 44100
Hz, from 0 Hz, with a coefficient in bin k of 1 / (k + 1) cut to four decimal
places.

Every feature also has a record on each series of its variations, which
lean_series.py writes, and the record states what its series varies: the
harmonic spectra for the tristimulus, `odd_even_ratio` and
`irregularity_j`, the series of the statistics as coefficients for
`rolloff`, and the spectra of the spectral moments for `spectral_slope`.
The tolerance of a record is counted from the values of its series.
"""

import math
from decimal import Decimal
from fractions import Fraction

from certificates import ROUNDING, Certificates, adds_exactly, cast, exact_sum, is_double, rounded_up
from lean_series import (
    ADJACENT,
    CONSTANT,
    FLAT_HARMONICS,
    FLAT_SPECTRUM,
    HARMONICS,
    HARMONICS_DOWN,
    HARMONICS_UP,
    LARGE,
    LARGE_HARMONICS,
    LARGE_SPECTRUM,
    LEAST_AMPLITUDE,
    LEAST_HARMONICS,
    LEAST_SPREAD,
    LEAST_SQUARE,
    ONE_BIN,
    ONE_VALUE,
    POSITIVE,
    SAMPLE_RATE,
    SCALED_DOWN,
    SCALED_UP,
    SPECTRUM,
    SPECTRUM_DOWN,
    SPECTRUM_UP,
)
from lean_series import SERIES as SHARED

SHORT = "harmonics_with_a_zero"
LONG = "falling_harmonics_cycle"
HARMONICS_WITH_A_ZERO = ["6", "3", "0", "2.5", "1.5", "0.25", "2.75"]
FALLING = ["0.9", "0.7", "0.5", "0.3", "0.2", "0.1", "0.1", "0.05"]
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (HARMONICS_WITH_A_ZERO, [], 0),
    LONG: ([], FALLING, 125),
}


def harmonic_spectrum(coefficients, bins, fundamental, left_in=None):
    """The coefficients of `bins` bins, then their frequencies, with harmonic
    h in bin 2h at h times the fundamental, every other bin empty, and a
    coefficient left in the empty bin `left_in`, when it is given."""
    amplitudes = ["0"] * bins
    frequencies = ["-1"] * bins
    for harmonic, coefficient in enumerate(coefficients, start=1):
        amplitudes[2 * harmonic] = coefficient
        frequencies[2 * harmonic] = str(harmonic * fundamental)
    if left_in is not None:
        amplitudes[left_in] = "1"
    return amplitudes + frequencies


EXACT = "harmonic_spectrum_with_a_zero"
MANY = "falling_harmonics_between_empty_bins"
HARMONIC_SPECTRA = {
    EXACT: (harmonic_spectrum(HARMONICS_WITH_A_ZERO, 16, 100, left_in=7), [], 0),
    MANY: (harmonic_spectrum(FALLING * 25, 401, 110), [], 0),
}
SPARSE = "spectrum_with_an_empty_first_bin"
FALLING = "falling_spectrum_64_bins"
BIN_WIDTH = Decimal(44100) / 128
SPECTRA = {
    SPARSE: (["0", "0", "4", "3", "1"] + ["-1", "0", "100", "200", "300"], [], 0),
    FALLING: (
        [str(Decimal(10000 // (k + 1)) / 10000) for k in range(64)] + [str(k * BIN_WIDTH) for k in range(64)],
        [],
        0,
    ),
}


# The shared series that a feature has a record on, and what each varies
# from the first, which has the typical count. A feature has no record on a
# series that its definition gives no result for.
TRISTIMULUS = ("tristimulus_1", "tristimulus_2", "tristimulus_3")
HARMONIC_VARIATIONS = {
    HARMONICS: ("nothing", TRISTIMULUS + ("odd_even_ratio", "irregularity_j")),
    FLAT_HARMONICS: ("constant", TRISTIMULUS + ("odd_even_ratio", "irregularity_j")),
    HARMONICS_UP: ("level_up", TRISTIMULUS + ("odd_even_ratio", "irregularity_j")),
    HARMONICS_DOWN: ("level_down", TRISTIMULUS + ("odd_even_ratio", "irregularity_j")),
    LARGE_HARMONICS: ("count_large", TRISTIMULUS + ("odd_even_ratio", "irregularity_j")),
    # One harmonic, which the second and third tristimulus and the ratio
    # have no result for
    ONE_BIN: ("count_least", ("tristimulus_1", "irregularity_j")),
    # The sums of amplitudes that a result divides or is a part of, and the
    # sum of their squares
    LEAST_HARMONICS: ("threshold", TRISTIMULUS + ("odd_even_ratio",)),
    LEAST_SQUARE: ("threshold", ("irregularity_j",)),
}
COEFFICIENT_VARIATIONS = {
    POSITIVE: "nothing",
    CONSTANT: "constant",
    SCALED_UP: "level_up",
    SCALED_DOWN: "level_down",
    LARGE: "count_large",
    ONE_VALUE: "count_least",
}
SLOPE_VARIATIONS = {
    SPECTRUM: "nothing",
    FLAT_SPECTRUM: "constant",
    SPECTRUM_UP: "level_up",
    SPECTRUM_DOWN: "level_down",
    LARGE_SPECTRUM: "count_large",
    # The sum of the coefficients, and the sum of the squared deviations of
    # the frequencies
    LEAST_AMPLITUDE: "threshold",
    LEAST_SPREAD: "threshold",
    ADJACENT: "count_small",
}
DEFAULT_PERCENT = 95.0


def data(series):
    return f"({series}.map (↑) : List ℝ)"


def harmonic_records(out, series, values, features):
    """A record of each of the features on the harmonic spectrum, whose
    values are the fractions `values`. Returns the expected values by
    feature."""
    half = len(values) // 2
    xs = [a for a, f in zip(values[:half], values[half:]) if f >= 0]
    # The bound on a sum holds for terms of one sign
    assert all(value >= 0 for value in xs)
    n = len(xs)
    expected = {}

    all_of_them = "the K - 1 additions of the coefficients of all K harmonics, of one sign, in any order; the division"
    for number, shared, roundings, reason in (
        (1, xs[:1], n, all_of_them),
        (
            2,
            xs[1:4],
            n + 2,
            f"the two additions of the coefficients of the second, third and fourth harmonics; {all_of_them}",
        ),
        (
            3,
            xs[4:],
            2 * n - 5,
            f"the K - 5 additions of the coefficients from the fifth harmonic, of one sign, in any order; {all_of_them}",
        ),
    ):
        feature = f"tristimulus_{number}"
        if feature not in features:
            continue
        share = sum(shared) / sum(xs)
        exact = adds_exactly(xs)
        expected[feature] = out.rational(
            feature,
            series,
            f"tristimulus{number} {data(series)}",
            f"tristimulus{number}_cast _",
            share,
            (0 if is_double(share) else 1) if exact else roundings,
            f"{exact_sum('coefficient', xs)}; " + ("the quotient is a double" if is_double(share) else "the division")
            if exact
            else reason,
        )

    if "odd_even_ratio" in features:
        odd, even = xs[0::2], xs[1::2]
        ratio = sum(odd) / sum(even)
        exact = adds_exactly(xs)
        expected["odd_even_ratio"] = out.rational(
            "odd_even_ratio",
            series,
            f"oddEvenRatio {data(series)}",
            "oddEvenRatio_cast _",
            ratio,
            (0 if is_double(ratio) else 1) if exact else n - 1,
            f"{exact_sum('coefficient', xs)}; " + ("the quotient is a double" if is_double(ratio) else "the division")
            if exact
            else "the additions of the coefficients of the odd harmonics, one fewer than those harmonics, and of "
            "the coefficients of the even harmonics likewise, each of one sign, in any order; the division",
        )

    if "irregularity_j" in features:
        differences = [a - b for a, b in zip(xs, xs[1:] + [Fraction(0)])]
        steps = [d**2 for d in differences]
        squares = [x**2 for x in xs]
        value = sum(steps) / sum(squares)
        exact = all(map(is_double, differences)) and adds_exactly(steps) and adds_exactly(squares)
        expected["irregularity_j"] = out.rational(
            "irregularity_j",
            series,
            f"irregularityJ {data(series)}",
            "irregularityJ_cast _",
            value,
            (0 if is_double(value) else 1) if exact else 2 * n + 3,
            "each difference of two amplitudes is a double; "
            f"{exact_sum('square of a difference', steps)}; {exact_sum('square of an amplitude', squares)}; "
            + ("the quotient is a double" if is_double(value) else "the division")
            if exact
            else "the difference of two amplitudes, which its square counts twice, and the square, in every term "
            "that is divided, and the K - 1 additions of those terms, in any order; the square of every "
            "amplitude and the K - 1 additions of the squares, in any order; the division",
        )
    return expected


def rolloff_record(out, series, xs, spacing, percent, name=None):
    """The record of `rolloff` on the coefficients `xs` with the spacing of
    the bins and the percentage given. `name` names its theorem. Returns the
    expected value."""
    n = len(xs)
    assert all(value >= 0 for value in xs)
    target = Fraction(percent) / 100 * sum(xs)
    running = [sum(xs[: k + 1]) for k in range(n)]
    index = next(k for k in range(n) if running[k] >= target)
    frequency = Fraction(spacing) * index
    assert Fraction(float(frequency)) == frequency
    product = "the product of its number and the spacing is a double, which the multiplication gives"
    # The library's share and its running sums are each within N + 1
    # roundings of the exact ones
    margin = 2 * (n + 1) * ROUNDING * target
    if percent == 0:
        reason = f"the share is 0, which the first coefficient reaches, so the bin is the first, and {product}"
    elif percent == 100:
        # The library's total is its last running sum, and the one before
        # is below it when the last coefficient is more than their rounding
        assert index == n - 1 and xs[-1] > margin
        reason = (
            "the share is the whole sum, which the library adds in the order of its running sum, so the running "
            "sum reaches it at the last coefficient, and that coefficient is more than the roundings of the sums "
            f"before it can amount to, so the bin is that of the definition, and {product}"
        )
    elif running[index] == target:
        assert adds_exactly(xs) and Fraction(percent / 100.0) == Fraction(percent) / 100 and is_double(target)
        reason = (
            f"{exact_sum('coefficient', xs)}, and the share is the sum of the first {index + 1} of them, "
            f"{float(target)}, so the share and each running sum are exact, and {product}"
        )
    else:
        assert running[index] - target > margin and (index == 0 or target - running[index - 1] > margin)
        reason = (
            "the running sums on either side of the share differ from it by more than the roundings of the "
            f"share and of the sums can amount to, so the bin is that of the definition, and {product}"
            if index
            else "the first coefficient is above the share by more than the rounding of the share can amount "
            f"to, so the bin is the first, and {product}"
        )
    return out.rational(
        "rolloff",
        series,
        f"rolloff {data(series)} {cast(spacing)} {cast(percent)}",
        "rolloff_cast _ _ _",
        frequency,
        0,
        reason,
        {"bin_spacing": spacing, "threshold": percent},
        name=name,
    )


def slope_record(out, series, doubles):
    """The record of `spectral_slope` on the spectrum, whose values are the
    fractions `doubles`. Returns the expected value."""
    half = len(doubles) // 2
    points = [(a, f) for a, f in zip(doubles[:half], doubles[half:]) if f >= 0]
    count = len(points)
    amplitudes = [a for a, f in points]
    offsets = [f - points[0][1] for a, f in points]
    total = sum(amplitudes)
    mean = total / count
    mean_offset = sum(offsets) / count
    deviations = [offset - mean_offset for offset in offsets]
    others = [a - mean for a in amplitudes]
    products = [d * e for d, e in zip(deviations, others)]
    squares = [d**2 for d in deviations]
    slope = sum(products) / sum(squares) / total
    means_are_exact = adds_exactly(amplitudes) and is_double(mean)
    before_the_division = (
        means_are_exact
        and adds_exactly(offsets)
        and all(map(is_double, [mean_offset, 1 / total, sum(products) / total] + deviations + others))
        and adds_exactly(products)
        and adds_exactly(squares)
    )
    if means_are_exact and not any(others):
        roundings = 0
        reason = (
            "the sum of the coefficients and their mean are exact, so the deviation of every coefficient from "
            "the mean is 0, and so are the sum of the products of the deviations and the slope"
        )
    elif before_the_division:
        roundings = 0 if is_double(slope) else 1
        reason = (
            "the offset of every frequency from the first, the sum and the mean of the offsets, the sum and the "
            "mean of the coefficients, every deviation from a mean, every product and every square of the "
            "deviations and their two sums, the reciprocal of the sum of the coefficients and its product with "
            "the sum of the products are doubles, so every operation before the division by the sum of the "
            "squared deviations is exact; " + ("the quotient is a double" if is_double(slope) else "that division")
        )
    else:
        _, of_products, of_squares = slope_roundings(points)
        roundings = math.ceil(of_products + of_squares) + count + 2
        reason = (
            "a deviation from a mean is a difference of rounded values, so the rounding of the sum of the "
            "products of the deviations is bounded term by term from the exact values, at "
            f"{rounded_up(of_products)} roundings of that sum, and that of the sum of the squared deviations "
            f"likewise, at {rounded_up(of_squares)}; the P - 1 additions of the coefficients of the P points, of "
            "one sign, in any order; the reciprocal of their sum, its product with the first sum and the "
            "division by the second"
        )
    return out.rational(
        "spectral_slope", series, f"spectralSlope {data(series)}", "spectralSlope_cast _", slope, roundings, reason
    )


def slope_roundings(points):
    """The slope of the line fitted to the points, each a coefficient and a
    frequency, and a bound on the rounding of the two sums the library
    divides, in roundings of each sum. The library takes each frequency as an
    offset from the first, the offsets and the coefficients are of one sign,
    and a deviation from a mean is a difference of rounded values: its
    rounding is that of the offset, of the mean and of the difference."""
    count = len(points)
    offsets = [f - points[0][1] for a, f in points]
    assert all(offset >= 0 for offset in offsets) and all(a >= 0 for a, f in points)
    mean_offset = sum(offsets) / count
    mean = sum(a for a, f in points) / count
    deviations = [offset - mean_offset for offset in offsets]
    others = [a - mean for a, f in points]
    products = [d * e for d, e in zip(deviations, others)]
    squares = [d**2 for d in deviations]
    # In units of one rounding: of a deviation of a frequency, and of a coefficient
    of_deviation = [abs(d) + offset + (count + 1) * mean_offset for d, offset in zip(deviations, offsets)]
    of_other = [abs(e) + count * mean for e in others]
    of_products = sum(
        abs(d) * oe + abs(e) * od + abs(d * e) for d, e, od, oe in zip(deviations, others, of_deviation, of_other)
    ) + (count - 1) * sum(abs(product) for product in products)
    of_squares = sum(2 * abs(d) * od + d**2 for d, od in zip(deviations, of_deviation)) + (count - 1) * sum(squares)
    slope = sum(products) / sum(squares) / sum(a for a, f in points)
    return slope, of_products / abs(sum(products)), of_squares / sum(squares)


def main():
    out = Certificates()

    harmonics = {}
    with out.varying("count_small"):
        for series, (prefix, cycle, repeats) in HARMONIC_SPECTRA.items():
            values = out.series(series, prefix, cycle, repeats)
            harmonics[series] = harmonic_records(out, series, values, HARMONIC_VARIATIONS[HARMONICS][1])
    varied = {}
    for series, (varies, features) in HARMONIC_VARIATIONS.items():
        with out.varying(varies):
            varied[series] = harmonic_records(out, series, out.shared(series, *SHARED[series]), features)
    # A power of two times every amplitude is exact in each sum and each
    # square, and it leaves every ratio as it was
    for series in (HARMONICS_UP, HARMONICS_DOWN):
        assert varied[series] == varied[HARMONICS], series

    short = out.series(SHORT, *SERIES[SHORT])
    long = out.series(LONG, *SERIES[LONG])
    # The percentage of the short series is that of the sum of its first
    # four coefficients, which the running sum then equals
    with out.varying("setting", "threshold"):
        rolloff_record(out, SHORT, short, 172.265625, 71.875)
    with out.varying("count_small"):
        rolloff_record(out, LONG, long, 24.0, DEFAULT_PERCENT)
    coefficients = {}
    at_default = {}
    for series, varies in COEFFICIENT_VARIATIONS.items():
        coefficients[series] = out.shared(series, *SHARED[series])
        spacing = SAMPLE_RATE / (2 * len(coefficients[series]))
        with out.varying(varies):
            at_default[series] = rolloff_record(out, series, coefficients[series], spacing, DEFAULT_PERCENT)
    for series in (SCALED_UP, SCALED_DOWN):
        assert at_default[series] == at_default[POSITIVE], series
    with out.varying("setting", "threshold"):
        for percent in (0.0, 100.0):
            rolloff_record(
                out,
                POSITIVE,
                coefficients[POSITIVE],
                SAMPLE_RATE / (2 * len(coefficients[POSITIVE])),
                percent,
                f"rolloff_{POSITIVE}_at_{int(percent)}_percent",
            )

    with out.varying("count_small"):
        for series, (prefix, cycle, repeats) in SPECTRA.items():
            slope_record(out, series, out.series(series, prefix, cycle, repeats))
    slopes = {}
    for series, varies in SLOPE_VARIATIONS.items():
        with out.varying(varies):
            slopes[series] = slope_record(out, series, out.shared(series, *SHARED[series]))
    for series in (SPECTRUM_UP, SPECTRUM_DOWN):
        assert slopes[series] == slopes[SPECTRUM], series

    out.store("spectral_shape", "SpectralShape", ["SpectralShape"], "the features of the shape of a spectrum")


if __name__ == "__main__":
    main()
