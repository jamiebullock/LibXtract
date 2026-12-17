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

from certificates import ROUNDING, Carried, Certificates, added_in_any_order, adds_exactly, cast, coarser
from certificates import exact_sum, is_double, moved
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
# kurtosis have no result: they are given a standard deviation that makes
# every operation exact
NO_DEVIATION = (ONE_BIN, LEAST_AMPLITUDE)
GIVEN_DEVIATION = 1.0
LEAST_DEVIATION = float.fromhex("0x1p-1022")
SMALL_MOMENTS_DEVIATION = float.fromhex("0x1p-440")


def data(series):
    return f"({series}.map (↑) : List ℝ)"


def in_the_range(amplitudes):
    """The amplitudes as the library sums them. Where a sum of theirs is
    past the range of a double it divides each by the greatest power of two
    at or below the largest, which is exact, and its operations on the
    quotients round as its operations on the amplitudes do."""
    largest = max(amplitudes)
    if largest < Fraction(2) ** 1000:
        return amplitudes
    scale = Fraction(2) ** (math.frexp(float(largest))[1] - 1)
    assert all(amplitude == 0 or amplitude / scale >= Fraction(2) ** -1022 for amplitude in amplitudes)
    return [amplitude / scale for amplitude in amplitudes]


def first_part(amplitudes, frequencies):
    """The first part of the centroid as the library takes it, the quotient
    of the sum of the products of each frequency and its amplitude and the
    sum of the amplitudes, each added in an order that is the compiler's to
    choose, and whether it is one double in every order: it is where no
    operation rounds, and where each product is a double and neither sum
    has more than two terms that are not 0, which add in one way."""
    products = [frequency * amplitude for frequency, amplitude in zip(frequencies, amplitudes)]
    quotient = added_in_any_order(
        [Carried(frequency) * amplitude for frequency, amplitude in zip(frequencies, amplitudes)]
    ) / added_in_any_order([Carried(amplitude) for amplitude in amplitudes])
    if quotient.bound == 0:
        return quotient, True
    if all(map(is_double, products)) and max(len(list(filter(None, terms))) for terms in (products, amplitudes)) <= 2:
        return Carried(Fraction(sum(map(float, products)) / sum(map(float, amplitudes)))), True
    return quotient, False


def from_the_centroid(amplitudes, frequencies):
    """The difference of each frequency from the centroid as the library
    takes it: the frequency less the first part of the centroid, less the
    second, which is the sum of the products of each amplitude and the
    difference of its frequency from the first part, over the sum of the
    amplitudes. The second part is exactly the centroid less the first,
    whatever double the first is, so the rounding of the first moves no
    difference: a difference is moved by its own subtractions and by the
    operations of the second part."""
    total = added_in_any_order([Carried(amplitude) for amplitude in amplitudes])
    first, known = first_part(amplitudes, frequencies)
    if known:
        distances = [Carried(frequency) - first for frequency in frequencies]
        rest = added_in_any_order([distance * amplitude for distance, amplitude in zip(distances, amplitudes)]) / total
        return [distance - rest for distance in distances]
    # The first part is a double within the bound of the centroid, and each
    # operation of the second part rounds a value no larger than the same
    # operation on these magnitudes gives
    centroid = first.exact
    spans = [abs(frequency - centroid) + first.bound for frequency in frequencies]
    of_sum = added_in_any_order([Carried(span, ROUNDING * span) * amplitude for span, amplitude in zip(spans, amplitudes)])
    of_rest = (of_sum.bound + first.bound * total.bound) / (total.exact - total.bound)
    # The quotient rounds in proportion to its size, or by 2 to the power
    # -1075 where it is below the least normal double
    of_rest += ROUNDING * (first.bound + of_rest) + Fraction(2) ** -1075
    return [
        Carried(frequency - centroid, coarser(ROUNDING * span + of_rest + ROUNDING * (span + ROUNDING * span + of_rest)))
        for frequency, span in zip(frequencies, spans)
    ]


def moment_sums(doubles, power):
    """The sum of the products of each amplitude and the power of the
    difference of its frequency from the centroid, and the sum of the
    amplitudes, as the library takes them: the power by repeated
    multiplication, and each sum in an order that is the compiler's to
    choose."""
    bins = len(doubles) // 2
    amplitudes = in_the_range(doubles[:bins])
    terms = []
    for distance, amplitude in zip(from_the_centroid(amplitudes, doubles[bins:]), amplitudes):
        term = distance
        for _ in range(power - 1):
            term = term * distance
        terms.append(term * amplitude)
    return added_in_any_order(terms), added_in_any_order([Carried(amplitude) for amplitude in amplitudes])


def fraction_of(value):
    """The power of two that the value is a fraction from one half to 1
    times."""
    exponent = value.numerator.bit_length() - value.denominator.bit_length()
    return exponent + (abs(value) >= Fraction(2) ** exponent)


def times_two_to(carried, exponent):
    """The value times a power of two, which rounds nothing where the
    product is a normal double."""
    scaled = Carried(carried.exact * Fraction(2) ** exponent, carried.bound * Fraction(2) ** exponent)
    assert scaled.exact == 0 or Fraction(2) ** -1022 <= abs(scaled.exact) - scaled.bound
    return scaled


def standardised_as_the_library(doubles, deviation, power):
    """The sum of the moment over the sum of the amplitudes and over
    `power` factors of the standard deviation, as the library takes it:
    each of the three as a fraction from one half to 1, and the quotient of
    the fractions times their powers of two together."""
    moment, total = moment_sums(doubles, power)
    if moment.exact == 0:
        return moment
    sigma = Fraction(deviation)
    exponents = [fraction_of(value) for value in (moment.exact, total.exact, sigma)]
    quotient = times_two_to(moment, -exponents[0]) / times_two_to(total, -exponents[1])
    for _ in range(power):
        quotient = quotient / (sigma / Fraction(2) ** exponents[2])
    return times_two_to(quotient, exponents[0] - exponents[1] - power * exponents[2])


CENTROID_EXACT = "the two parts of the centroid and each difference of a frequency from them are doubles"
CENTROID_ROUNDED = "the two parts of the centroid and the two subtractions of each difference of a frequency from them"
SUMS_ROUNDED = "the M - 1 additions of those terms and of the amplitudes, in any order"
BY_THE_DEVIATION = (
    "the division by the sum of the amplitudes and the {} divisions by the standard deviation, each of the fraction "
    "of a double, which a power of two then scales"
)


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
    expected["spectral_centroid"] = out.rational(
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

    squares, carried_total = moment_sums(doubles, 2)
    carried = squares / carried_total
    assert carried.exact == sum((f - centroid) ** 2 * a for f, a in zip(frequencies, amplitudes)) / total
    variance = out.rational(
        "spectral_variance",
        series,
        f"spectralVariance {data(series)}",
        "spectralVariance_cast _",
        carried.exact,
        *moved(
            carried,
            f"{CENTROID_EXACT}, as each square and each product with an amplitude is; the products and the "
            "amplitudes add without rounding in any order; the quotient is a double",
            f"{CENTROID_ROUNDED}, the square and the product with the amplitude in every term, {SUMS_ROUNDED}, "
            "and the division",
        ),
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
        deviation = GIVEN_DEVIATION
    expected.update(standardised(out, series, doubles, deviation))
    return expected


def standardised(out, series, doubles, deviation, name=None):
    """A record of the skewness and of the kurtosis of the spectrum at the
    standard deviation given. `name` follows the feature in the name of
    each theorem. Returns the expected values by feature."""
    arguments = {"standard_deviation": deviation}
    expected = {}
    exact_reason = (
        f"{CENTROID_EXACT}, as each power of a difference and each product with an amplitude is; the products and "
        "the amplitudes add without rounding in any order; the quotient of the two sums, as fractions of doubles, "
        "does not round, nor does each quotient by the fraction of the standard deviation after it, and the result "
        "is a double"
    )

    # The terms of a skewness cancel. Terms that cancel to a sum of 0 that
    # the library rounds have no bound that is relative to the skewness, and
    # no record
    carried = standardised_as_the_library(doubles, deviation, 3)
    if carried.exact != 0 or carried.bound == 0:
        expected["spectral_skewness"] = out.rational(
            "spectral_skewness",
            series,
            f"spectralSkewness {data(series)} {cast(deviation)}",
            "spectralSkewness_cast _ _",
            carried.exact,
            *moved(
                carried,
                exact_reason,
                f"{CENTROID_ROUNDED}, the two multiplications of the cube and the product with the amplitude in "
                f"every term, {SUMS_ROUNDED}, and {BY_THE_DEVIATION.format('three')}",
            ),
            arguments,
            name=name and f"spectral_skewness_{name}",
        )

    carried = standardised_as_the_library(doubles, deviation, 4) - 3
    expected["spectral_kurtosis"] = out.rational(
        "spectral_kurtosis",
        series,
        f"spectralKurtosis {data(series)} {cast(deviation)}",
        "spectralKurtosis_cast _ _",
        carried.exact,
        *moved(
            carried,
            exact_reason + ", as its difference from 3 is",
            f"{CENTROID_ROUNDED}, the three multiplications of the fourth power and the product with the amplitude "
            f"in every term, {SUMS_ROUNDED}, {BY_THE_DEVIATION.format('four')}, and the subtraction of 3",
        ),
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

    # The least standard deviation that an argument can state, with the
    # spectrum of one bin
    with out.varying("threshold"):
        least = standardised(
            out, ONE_BIN, shared[ONE_BIN], LEAST_DEVIATION, f"{ONE_BIN}_at_the_least_standard_deviation"
        )
    assert least == {"spectral_skewness": 0.0, "spectral_kurtosis": -3.0}

    # A standard deviation whose powers are below the least double, as the
    # quotient of each sum and the sum of the amplitudes is
    with out.varying("threshold"):
        standardised(out, SMALL_MOMENTS, out.shared(SMALL_MOMENTS, *SHARED[SMALL_MOMENTS]), SMALL_MOMENTS_DEVIATION)

    out.store("spectral_moments", "SpectralMoments", ["SpectralMoments"], "the spectral moments")


if __name__ == "__main__":
    main()
