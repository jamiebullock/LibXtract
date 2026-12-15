# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two spectra, moments of each, and a theorem for every one of those
values that Lean checks.

usage: lean_spectral_moments.py

The series go to ../series, the values to
../values/lean_spectral_moments.json and the theorems to
spec/XtractSpec/Records/SpectralMoments.lean. A series is a spectrum as the
library is given it: the amplitudes of its bins, then the frequencies of the
same bins. It is stored in decimal, and the moments are those of the doubles
nearest its values: the theorems state each double as a fraction. A theorem
says that an expected value is the value of the feature's definition, or
within half a unit in its last place of it. This script only proposes the
values; run `lake build` in spec to have them checked.

The first spectrum has seven bins at uneven frequencies, most of its
amplitude in the lowest and one amplitude of zero, and every value is a
multiple of 1/4, on which the library's arithmetic is exact. The second has
the 128 bins of a transform of 256 samples at 44100 Hz, from 0 Hz, with an
amplitude in bin k of 1 / (k + 1) cut to four decimal places.

Two spectra are at the top of the range of a double. The first is the first
spectrum with its amplitudes times 2^1021, which sum to 2^1024, and every
sum of the features is past the range; its moments are those of the first.
The second has three amplitudes that sum to 2^1024, at frequencies below 1,
and the sums of its moments are in the range while the sum of its
amplitudes is not.

Every feature also has a record on each spectrum of VARIATIONS, which
lean_series.py writes, and the record states what its spectrum varies.
`records_on` counts the tolerance of a record from the values of its
spectrum.
"""

import math
from decimal import Decimal
from fractions import Fraction

from certificates import Certificates, adds_exactly, cast, exact_sum, is_double, rounded_up, spread
from lean_series import (
    FLAT_SPECTRUM,
    LARGE_SPECTRUM,
    LEAST_AMPLITUDE,
    ONE_BIN,
    SMALL_DEVIATION,
    SMALL_MOMENTS,
    SPECTRUM,
    SPECTRUM_DOWN,
    SPECTRUM_UP,
)
from lean_series import SERIES as SHARED

UNEVEN = "uneven_spectrum_with_a_zero"
DECAYING = "decaying_spectrum_128_bins"
BIN_WIDTH = Decimal(44100) / 256
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    UNEVEN: (
        ["4", "2", "0", "1", "0.5", "0.25", "0.25"] + ["100", "250", "300", "450", "800", "1600", "3200"],
        [],
        0,
    ),
    DECAYING: (
        [str(Decimal(10000 // (k + 1)) / 10000) for k in range(128)] + [str(k * BIN_WIDTH) for k in range(128)],
        [],
        0,
    ),
}

TOP_OF_THE_RANGE = "uneven_spectrum_with_a_zero_times_2_1021"
TOTAL_PAST_THE_RANGE = "spectrum_whose_amplitudes_sum_past_the_range"
RANGE = {
    TOP_OF_THE_RANGE: (
        [repr(float(Fraction(a) * 2**1021)) for a in SERIES[UNEVEN][0][:7]] + SERIES[UNEVEN][0][7:],
        [],
        0,
    ),
    TOTAL_PAST_THE_RANGE: (
        [repr(float.fromhex(a)) for a in ("0x1p1023", "0x1p1022", "0x1p1022")] + ["0", "0.5", "0.75"],
        [],
        0,
    ),
}

# The spectra that every feature has a record on, and what each varies from
# the first, which has the typical count of bins
VARIATIONS = {
    SPECTRUM: "nothing",
    FLAT_SPECTRUM: "constant",
    SPECTRUM_UP: "level_up",
    SPECTRUM_DOWN: "level_down",
    LARGE_SPECTRUM: "count_large",
    ONE_BIN: "count_least",
    # The sum of the amplitudes, which has no result at 0
    LEAST_AMPLITUDE: "threshold",
    # The standard deviation, whose cube and fourth power are below the
    # least double
    SMALL_DEVIATION: "threshold",
}
# The spectra whose standard deviation is 0, for which the skewness and the
# kurtosis have no result: they are given a mean and a standard deviation
# that make every operation exact
NO_DEVIATION = (ONE_BIN, LEAST_AMPLITUDE)
GIVEN_MEAN = 99.0
GIVEN_DEVIATION = 1.0
LEAST_DEVIATION = float.fromhex("0x1p-1022")
SMALL_MOMENTS_DEVIATION = float.fromhex("0x1p-440")


def data(series):
    return f"({series}.map (↑) : List ℝ)"


def is_scaled_double(value):
    """Whether the fraction is a double times a power of two, as a quotient
    of two fractions of doubles is when it does not round."""
    odd = abs(value.numerator)
    while odd and odd % 2 == 0:
        odd //= 2
    return value.denominator & (value.denominator - 1) == 0 and odd < 2**53


def powers_are_doubles(values, highest):
    """Whether each power of each fraction up to the highest is a double,
    as every product in the repeated multiplication of the power then is."""
    return all(is_double(value**power) for value in values for power in range(1, highest + 1))


def records_on(out, series, doubles, deviations):
    """A record of every feature on the spectrum, whose values are the
    fractions `doubles`, each with the arguments that the features before
    it give. `deviations` holds the variances that have a record of the
    standard deviation, which takes no data. Returns the expected values by
    feature."""
    bins = len(doubles) // 2
    amplitudes = doubles[:bins]
    frequencies = doubles[bins:]
    # The bound on a sum holds for terms of one sign
    assert all(value >= 0 for value in doubles)
    total = sum(amplitudes)
    exact_total = adds_exactly(amplitudes)
    expected = {}

    products = [f * a for f, a in zip(frequencies, amplitudes)]
    centroid = sum(products) / total
    exact = all(map(is_double, products)) and adds_exactly(products) and exact_total and is_double(centroid)
    mean = out.rational(
        "spectral_centroid",
        series,
        f"spectralCentroid {data(series)}",
        "spectralCentroid_cast _",
        centroid,
        0 if exact else 2 * bins,
        "each product of a frequency and its amplitude is a double; "
        f"{exact_sum('product', products)}; {exact_sum('amplitude', amplitudes)}; the quotient is a double"
        if exact
        else "the product of a frequency and its amplitude in every term, and the M - 1 additions of "
        "those terms, which are of one sign, in any order; the M - 1 additions of the amplitudes, of one "
        "sign, in any order; the division",
    )
    expected["spectral_centroid"] = mean

    differences = [f - Fraction(mean) for f in frequencies]
    squares = [d**2 * a for d, a in zip(differences, amplitudes)]
    exact = (
        powers_are_doubles(differences, 2)
        and all(map(is_double, squares))
        and adds_exactly(squares)
        and exact_total
        and is_double(sum(squares) / total)
    )
    variance = out.rational(
        "spectral_variance",
        series,
        f"spectralVariance {data(series)} {cast(mean)}",
        "spectralVariance_cast _ _",
        sum(squares) / total,
        0 if exact else 2 * bins + 3,
        "each difference from the mean, each square and each product with an amplitude is a double; "
        f"{exact_sum('product', squares)}; {exact_sum('amplitude', amplitudes)}; the quotient is a double"
        if exact
        else "the difference from the mean, which its square counts twice, the square and the product "
        "with the amplitude, in every term; the M - 1 additions of those terms, which are of one sign, in "
        "any order; the M - 1 additions of the amplitudes, of one sign, in any order; the division",
        {"mean": mean},
    )
    expected["spectral_variance"] = variance

    if variance not in deviations:
        # The variance of the spectrum is near no threshold of the root
        with out.varying(None):
            deviations[variance] = out.root(
                "spectral_standard_deviation",
                series,
                f"spectralStandardDeviation {cast(variance)}",
                "rfl",
                Fraction(variance),
                1 if variance else 0,
                "the square root, which is correctly rounded" if variance else "the square root of 0 is 0",
                False,
                {"variance": variance},
            )
    deviation = deviations[variance]

    if series in NO_DEVIATION:
        assert deviation == 0
        mean, deviation = GIVEN_MEAN, GIVEN_DEVIATION
    expected.update(standardised(out, series, doubles, mean, deviation))
    return expected


def standardised(out, series, doubles, mean, deviation, name=None):
    """A record of the skewness and of the kurtosis of the spectrum about
    the mean and the standard deviation given. `name` follows the feature
    in the name of each theorem. Returns the expected values by feature."""
    bins = len(doubles) // 2
    amplitudes = doubles[:bins]
    differences = [f - Fraction(mean) for f in doubles[bins:]]
    total = sum(amplitudes)
    arguments = {"mean": mean, "standard_deviation": deviation}
    given = f"{cast(mean)} {cast(deviation)}"
    sigma = Fraction(deviation)
    expected = {}

    def exact_ratio(terms, power):
        return (
            powers_are_doubles(differences, power)
            and all(map(is_double, terms))
            and adds_exactly(terms)
            and adds_exactly(amplitudes)
            and all(is_scaled_double(sum(terms) / total / sigma**divisions) for divisions in range(power + 1))
            and is_double(sum(terms) / total / sigma**power)
        )

    exact_reason = (
        "each difference from the mean, each power of it and each product with an amplitude is a double; {}; {}; "
        "the quotient of the two sums, as fractions of doubles, does not round, nor does each quotient by the "
        "fraction of the standard deviation after it, and the result is a double"
    )

    # The terms of a skewness cancel, and a kurtosis subtracts 3 from a
    # ratio near it: a bound on the rounding is relative to what is summed
    # or to the ratio, which is larger than the result by the factor each
    # reason states. Terms that cancel to a sum of 0 have no such factor,
    # and their skewness has no record
    cubes = [d**3 * a for d, a in zip(differences, amplitudes)]
    value = sum(cubes) / (sigma**3 * total)
    if exact_ratio(cubes, 3):
        roundings, reason = 0, exact_reason.format(exact_sum("product", cubes), exact_sum("amplitude", amplitudes))
    elif sum(cubes) == 0:
        roundings = None
    else:
        factor = spread(cubes)
        roundings = math.ceil((bins + 5) * factor) + bins + 3
        reason = (
            "the difference from the mean, which the cube counts three times, the two multiplications of the "
            "cube and the product with the amplitude, in every term, and the M - 1 additions of those terms, in "
            f"any order, are M + 5 roundings of a sum of magnitudes that is {rounded_up(factor)} times the "
            "magnitude of the sum; the M - 1 additions of the amplitudes, of one sign, in any order; the "
            "division by their sum and the three divisions by the standard deviation, each of the fraction of "
            "a double, which a power of two then scales"
        )
    if roundings is not None:
        expected["spectral_skewness"] = out.rational(
            "spectral_skewness",
            series,
            f"spectralSkewness {data(series)} {given}",
            "spectralSkewness_cast _ _ _",
            value,
            roundings,
            reason,
            arguments,
            name=name and f"spectral_skewness_{name}",
        )

    fourths = [d**4 * a for d, a in zip(differences, amplitudes)]
    ratio = sum(fourths) / (sigma**4 * total)
    if exact_ratio(fourths, 4) and is_double(ratio - 3):
        roundings = 0
        reason = (
            exact_reason.format(exact_sum("product", fourths), exact_sum("amplitude", amplitudes))
            + ", and the difference of the last from 3"
        )
    else:
        factor = ratio / abs(ratio - 3)
        roundings = math.ceil((2 * bins + 11) * factor) + 1
        reason = (
            "the difference from the mean, which the fourth power counts four times, the three multiplications "
            "of the power and the product with the amplitude, in every term, the M - 1 additions of those terms, "
            "which are of one sign, in any order, the M - 1 additions of the amplitudes, of one sign, in any "
            "order, the division by their sum and the four divisions by the standard deviation, each of the "
            "fraction of a double, which a power of two then scales, are 2M + 11 "
            f"roundings of a ratio that is {rounded_up(factor)} times the magnitude of the result; the "
            "subtraction of 3"
        )
    expected["spectral_kurtosis"] = out.rational(
        "spectral_kurtosis",
        series,
        f"spectralKurtosis {data(series)} {given}",
        "spectralKurtosis_cast _ _ _",
        ratio - 3,
        roundings,
        reason,
        arguments,
        name=name and f"spectral_kurtosis_{name}",
    )
    return expected


def main():
    out = Certificates()
    deviations = {}
    small = {}
    with out.varying("count_small"):
        for series, (prefix, cycle, repeats) in SERIES.items():
            small[series] = records_on(out, series, out.series(series, prefix, cycle, repeats), deviations)
    with out.varying("threshold"):
        top = {
            series: records_on(out, series, out.series(series, prefix, cycle, repeats), deviations)
            for series, (prefix, cycle, repeats) in RANGE.items()
        }
    assert top[TOP_OF_THE_RANGE] == small[UNEVEN]

    varied = {}
    shared = {}
    for series, varies in VARIATIONS.items():
        shared[series] = out.shared(series, *SHARED[series])
        with out.varying(varies):
            varied[series] = records_on(out, series, shared[series], deviations)
    # A power of two times every amplitude is exact in each term and each
    # sum, and it leaves every moment as it was
    for series in (SPECTRUM_UP, SPECTRUM_DOWN):
        assert varied[series] == varied[SPECTRUM], series

    # The least standard deviation that an argument can state, about the
    # mean of the spectrum of one bin
    with out.varying("threshold"):
        least = standardised(
            out,
            ONE_BIN,
            shared[ONE_BIN],
            varied[ONE_BIN]["spectral_centroid"],
            LEAST_DEVIATION,
            f"{ONE_BIN}_at_the_least_standard_deviation",
        )
    assert least == {"spectral_skewness": 0.0, "spectral_kurtosis": -3.0}

    # A standard deviation whose powers are below the least double, as the
    # quotient of each sum and the sum of the amplitudes is
    with out.varying("threshold"):
        standardised(out, SMALL_MOMENTS, out.shared(SMALL_MOMENTS, *SHARED[SMALL_MOMENTS]), 0.0, SMALL_MOMENTS_DEVIATION)

    out.store("spectral_moments", "SpectralMoments", ["SpectralMoments"], "the spectral moments")


if __name__ == "__main__":
    main()
