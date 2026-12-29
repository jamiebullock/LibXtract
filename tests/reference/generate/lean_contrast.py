# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the spectra of the records of `spectral_contrast` and of
`spectral_valleys`, the contrast and the valley of the bands of each, and a
theorem for each that Lean checks.

usage: lean_contrast.py

The spectra of this script go to ../series, the values to
../values/lean_contrast.json and the theorems to
spec/XtractSpec/Records/Contrast.lean. A spectrum is the coefficients of
its bins and then their frequencies, stored in decimal, and the contrasts
and the valleys are those of the doubles nearest its values, which is what
the library is given: the theorems state each double as a fraction. This script only
proposes the values; run `lake build` in spec to have them checked.

The contrast of a band is the logarithm of a rational: the mean of the
largest coefficients of the band over the mean of the smallest. The kernel
has the two sums of each band in one pass over its coefficients, from two of
them that the script names and the kernel checks by counting. The script writes a
theorem for the logarithm of each ratio, which the kernel places between
two decimals of 25 places, and the kernel compares those with the double
that the script proposes. A ratio that several records have has one
theorem. The valley of a band is the logarithm of the mean of its smallest
coefficients, which the kernel has from the first of the two coefficients,
with a theorem for the logarithm of each mean.

Every record of the contrasts has a record of the valleys with the same
spectrum and arguments, and what is said below of one is so of the other,
except where the contrasts are 0: the valleys are not.

Five records are at spectra of lean_series.py with the default five bands
from 200 Hz and fraction of 0.02: 512 seeded bins, 2048, 512 equal bins,
whose contrasts are 0, and the first spectrum times and over 65536, whose
ratios are those of the first.

Two spectra of this script have records with the default arguments as
well. One has 24 bins 150 Hz apart after an empty first element, which is
in no band, and a band of one bin, whose contrast is 0. The other has 16
bins, two to the octave from 200 Hz to 12800 Hz with two below and two
above.

A record with one argument off its default states which. The count of the
bands is 2 at a spectrum of 12 bins 100 Hz apart, where a bin on an edge is
in the band above it, and 1 and 7 at the 16 bins. The edge is 100 Hz and
400 Hz at the 16 bins, and the least double above 0 that is not subnormal
at a spectrum of 11 bins with two in each band from that edge. The fraction
is 0, 0.35 and 1 at the 24 bins: 0 averages one coefficient at each end as
the default does there, 0.35 averages up to four, and 1 averages every
coefficient of a band at both ends, for a contrast of 0.

Two records state a threshold of a result. One spectrum has one bin in
each of the default bands, each at the lower end of its band. The other
has a band whose smallest coefficient is the least double above 0 that is
not subnormal, with the other coefficient of the band small enough that the
library's quotient of the two is a double.

The library puts a bin in a band by comparing its frequency with the ends
of the band, which are doubles, and the comparisons are exact. It takes the
count of the coefficients it averages from a rounded product and sum, and
the script asserts that the count is the one of the definition.

A tolerance is the most that the library's own operations can move a
contrast or a valley: the sums of the coefficients averaged, the two means,
their quotient and each logarithm are carried with their bounds. Where the
coefficients averaged at the two ends of every band are the same, in the
same order, the library has one mean twice, a quotient of 1 and a logarithm
of 0, and the tolerance is 0. The library takes the logarithm from the
mathematics library, which the C standard gives no accuracy for. A call is
taken as within two units in the last place of the logarithm of its
argument, which is above the largest known errors of `log` on the platforms
the tests run on in Gladman, Innocente, Mather, Ozaki and Zimmermann,
"Accuracy of Mathematical Functions in Single, Double, Double Extended, and
Quadruple Precision" (hal-03141101, table 3): 0.520 units for GNU libc,
0.508 for Apple's library and 0.577 for Microsoft's. Those are the largest
errors a search found and no library promises a bound, so the figure is an
assumption that the tests on the three platforms check.
"""

import math
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import (
    DECIDE,
    EMPTY_FREQUENCY,
    ROUNDING,
    UNLIMITED,
    Carried,
    Certificates,
    cast,
    half_unit,
    lean,
    logarithm_of,
    pairs,
    recursion_limit,
)
from lean_series import FLAT_SPECTRUM, LARGE_SPECTRUM, SPECTRUM, SPECTRUM_DOWN, SPECTRUM_UP
from lean_series import SERIES as SHARED

TWELVE = "twelve_bins_100_hz_apart"
EMPTY_FIRST = "twenty_four_bins_after_an_empty_element"
OCTAVES = "sixteen_bins_two_to_the_octave"
LEAST_EDGE = "eleven_bins_two_to_the_octave_from_the_least_edge"
ONE_EACH = "six_bins_one_in_each_band"
LEAST_VALLEY = "twelve_bins_one_of_the_least_coefficient"
# The least double above 0 that is not subnormal, and a coefficient whose quotient by it is a double
LEAST_NORMAL = float.fromhex("0x1p-1022")
SMALL = float.fromhex("0x1p-80")
SPECTRA = {
    TWELVE: ["0.9", "0.4", "1.6", "0.7", "2.5", "0.3", "1.1", "0.6", "3.2", "0.8", "1.9", "0.5"]
    + [str(100 * bin) for bin in range(12)],
    EMPTY_FIRST: ["0", "0.7", "1.3", "2.1", "0.4", "1.8", "0.9", "3.3", "0.6", "1.2", "2.7", "0.5", "1.5"]
    + ["0.8", "2.2", "0.35", "1.05", "2.9", "0.65", "1.45", "0.95", "3.6", "0.55", "1.75", "2.4"]
    + ["-1"]
    + [str(150 * bin) for bin in range(24)],
    OCTAVES: ["1.4", "0.6", "2.3", "0.85", "0.45", "1.7", "3.1", "0.75", "1.15", "2.6", "0.35", "0.95"]
    + ["2.05", "1.25", "0.55", "1.9"]
    + ["0", "150", "250", "350", "500", "700", "900", "1300", "1700", "2500", "3300", "5000"]
    + ["6600", "10000", "13000", "20000"],
    LEAST_EDGE: ["0.8", "1.9", "0.45", "1.3", "2.2", "0.7", "1.05", "0.6", "2.8", "0.9", "0.25"]
    + ["0"]
    + [repr(part * LEAST_NORMAL * 2**octave) for octave in range(5) for part in (1.0, 1.5)],
    ONE_EACH: ["1.3", "0.45", "2.7", "0.9", "1.85", "0.6"] + ["0", "200", "400", "800", "1600", "3200"],
    LEAST_VALLEY: ["1.2", "0.5", "0.9", "2.4", repr(SMALL), repr(LEAST_NORMAL), "1.7", "0.65", "0.3", "1.1"]
    + ["2.15", "0.8"]
    + ["0", "100", "200", "300", "400", "600", "800", "1200", "1600", "2400", "3200", "4800"],
}
# The default arguments: the count of the bands above the first, the edge and the fraction
DEFAULTS = (5, "200", "0.02")
# What each record with the default arguments varies, with its spectrum
RECORDS = [
    ("nothing", SPECTRUM),
    ("constant", FLAT_SPECTRUM),
    ("count_small", EMPTY_FIRST),
    ("count_small", OCTAVES),
    ("count_large", LARGE_SPECTRUM),
    ("level_up", SPECTRUM_UP),
    ("level_down", SPECTRUM_DOWN),
    ("threshold", ONE_EACH),
    ("threshold", LEAST_VALLEY),
]
# The records with one argument off its default: the name of the argument, the spectrum, the arguments, and
# what the name of the theorem ends with where the spectrum has another record
SETTINGS = [
    ("bands", TWELVE, (2, "200", "0.02"), None),
    ("bands", OCTAVES, (1, "200", "0.02"), "in_two_bands"),
    ("bands", OCTAVES, (7, "200", "0.02"), "in_eight_bands"),
    ("lower_edge", OCTAVES, (5, "100", "0.02"), "from_100_hz"),
    ("lower_edge", OCTAVES, (5, "400", "0.02"), "from_400_hz"),
    ("lower_edge", LEAST_EDGE, (5, repr(LEAST_NORMAL), "0.02"), None),
    ("fraction", EMPTY_FIRST, (5, "200", "0"), "at_a_fraction_of_0"),
    ("fraction", EMPTY_FIRST, (5, "200", "0.35"), "at_a_fraction_of_0_35"),
    ("fraction", EMPTY_FIRST, (5, "200", "1"), "at_a_fraction_of_1"),
]
LOG = (
    "a call of log is taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
    "hal-03141101, are 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 for Microsoft's, and no "
    "library promises a bound)"
)


def band_coefficients(xs, bands, edge, j):
    """The coefficients of the bins of the band `j`, in the order of the
    bins."""
    half = len(xs) // 2
    lower = Fraction(0) if j == 0 else edge * 2 ** (j - 1)
    upper = edge * 2**j
    return [a for a, f in zip(xs[:half], xs[half:]) if lower <= f and (j == bands or f < upper)]


def averaged_count(fraction, count):
    """The count of the coefficients averaged at each end of a band."""
    averaged = max(1, math.floor(fraction * count + Fraction(1, 2)))
    # The library truncates its rounded product and sum to the same count
    assert max(1, int(float(fraction) * count + 0.5)) == averaged
    assert abs(fraction * count + Fraction(1, 2) - round(fraction * count + Fraction(1, 2))) > Fraction(1, 1000)
    return averaged


def record(out, named, series, xs, arguments=DEFAULTS, suffix=None):
    """Adds the record of the contrasts of the spectrum, and returns the
    coefficients of each band and the count averaged at each end of it.
    `named` has the proof and the bounds of the logarithm of each ratio that
    has a theorem."""
    half = len(xs) // 2
    bands = arguments[0]
    edge, fraction = Fraction(float(arguments[1])), Fraction(float(arguments[2]))
    members = [band_coefficients(xs, bands, edge, j) for j in range(bands + 1)]
    # Every bin that is not empty is in one band
    assert sum(len(band) for band in members) == sum(f >= 0 for f in xs[half:])
    terms, ratios, marks, moved, counts = [], [], [], [], []
    for band in members:
        assert band and min(band) > 0
        averaged = averaged_count(fraction, len(band))
        counts.append(averaged)
        ordered = sorted(band)
        smallest, largest = ordered[:averaged], ordered[len(band) - averaged :]
        ratio = (sum(largest, Fraction(0)) / averaged) / (sum(smallest, Fraction(0)) / averaged)
        ratios.append(ratio)
        # The largest of the smallest averaged, and the largest of those that are not among the largest
        # averaged, as `contrastRatioAt` of Contrast.lean takes them
        marks.append((ordered[averaged - 1], ordered[max(len(band) - averaged - 1, 0)]))
        if ratio not in named:
            named[ratio] = out.logarithm(f"spectral_contrast_ratio_{len(named)}", ratio)
        proof, (low, high) = named[ratio]
        if ratio == 1:
            # The library adds the same doubles in the same order for both means
            assert smallest == largest
            expected, bound = 0.0, Fraction(0)
            moved.append(Fraction(0))
        else:
            # The library's expressions, in its order
            valley_sum = peak_sum = Carried(0)
            for value in smallest:
                valley_sum = valley_sum + value
            for value in largest:
                peak_sum = peak_sum + value
            library = logarithm_of((peak_sum / averaged) / (valley_sum / averaged))
            # The library's quotient of the two means is below the largest double
            assert ratio < Fraction(2) ** 1023
            with localcontext() as context:
                context.prec = 60
                value = (Decimal(ratio.numerator) / Decimal(ratio.denominator)).ln()
            expected = float(value)
            bound = half_unit(expected)
            assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
            moved.append(library.bound + Fraction(1, 10**40))
        assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
        terms.append((proof, expected, bound))
    expected = [d for _, d, _ in terms]
    bounds = [bound for _, _, bound in terms]
    largest = max(abs(value) for value in expected)
    gathered = " ".join(f"(.cons {proof}" for proof, _, _ in terms) + " .nil" + ")" * len(terms)
    listed = ", ".join(f"({lean(ratio)} : ℚ)" for ratio in ratios)
    marked = ", ".join(f"({lean(v)}, {lean(w)})" for v, w in marks)
    theorem = (
        f"EachWithin (spectralContrast ({series}.map (↑) : List ℝ) {bands} {cast(edge)} {cast(fraction)})\n"
        f"    {pairs(expected, bounds)} :=\n"
        f"  spectralContrast_within_at\n"
        f"    (marks := [{marked}])\n"
        f"    (ratios := [{listed}])\n"
        f"    {DECIDE}\n    {DECIDE}\n    {gathered}\n    {DECIDE}"
    )
    if largest == 0:
        roundings = 0
        reason = (
            "the coefficients averaged at the two ends of each band are the same, so the library has one mean "
            "twice, a quotient of 1 and a logarithm of 0"
        )
    else:
        roundings = math.ceil(max(moved) / (ROUNDING * Fraction(largest)))
        reason = (
            f"at most {roundings} times the rounding of the largest contrast: the library's expressions carried "
            f"from the coefficients of each band, through the two sums, the two means, their quotient and its "
            f"logarithm; {LOG}"
        )
    out.add(
        "spectral_contrast",
        series,
        theorem,
        expected,
        True,
        {"bands": float(bands), "lower_edge": float(edge), "fraction": float(fraction)},
        roundings,
        reason,
        not any(bounds),
        f"spectral_contrast_{series}_{suffix}" if suffix else None,
        UNLIMITED + recursion_limit(len(xs)),
    )
    return members, counts


def valleys_record(out, means, series, xs, arguments=DEFAULTS, suffix=None):
    """Adds the record of the valleys of the spectrum. `means` has the proof
    and the bounds of the logarithm of each mean that has a theorem."""
    bands = arguments[0]
    edge, fraction = Fraction(float(arguments[1])), Fraction(float(arguments[2]))
    terms, listed, marks, moved = [], [], [], []
    for j in range(bands + 1):
        ordered = sorted(band_coefficients(xs, bands, edge, j))
        averaged = averaged_count(fraction, len(ordered))
        smallest = ordered[:averaged]
        mean = sum(smallest, Fraction(0)) / averaged
        assert mean > 0
        listed.append(mean)
        # The largest of the smallest averaged, as `valleyMeanAt` of Contrast.lean takes it
        marks.append(ordered[averaged - 1])
        if mean not in means:
            means[mean] = out.logarithm(f"spectral_valleys_mean_{len(means)}", mean)
        proof, (low, high) = means[mean]
        # The library's expressions, in its order
        valley_sum = Carried(0)
        for value in smallest:
            valley_sum = valley_sum + value
        library = logarithm_of(valley_sum / averaged)
        with localcontext() as context:
            context.prec = 60
            value = (Decimal(mean.numerator) / Decimal(mean.denominator)).ln()
        expected = float(value)
        bound = half_unit(expected)
        assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
        moved.append(library.bound + Fraction(1, 10**40))
        assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
        terms.append((proof, expected, bound))
    expected = [d for _, d, _ in terms]
    bounds = [bound for _, _, bound in terms]
    largest = max(abs(value) for value in expected)
    gathered = " ".join(f"(.cons {proof}" for proof, _, _ in terms) + " .nil" + ")" * len(terms)
    theorem = (
        f"EachWithin (spectralValleys ({series}.map (↑) : List ℝ) {bands} {cast(edge)} {cast(fraction)})\n"
        f"    {pairs(expected, bounds)} :=\n"
        f"  spectralValleys_within_at\n"
        f"    (marks := [{', '.join(lean(mark) for mark in marks)}])\n"
        f"    (means := [{', '.join(f'({lean(mean)} : ℚ)' for mean in listed)}])\n"
        f"    {DECIDE}\n    {DECIDE}\n    {gathered}\n    {DECIDE}"
    )
    roundings = math.ceil(max(moved) / (ROUNDING * Fraction(largest)))
    reason = (
        f"at most {roundings} times the rounding of the largest valley: the library's expressions carried from "
        f"the smallest coefficients of each band, through their sum, their mean and its logarithm; {LOG}"
    )
    out.add(
        "spectral_valleys",
        series,
        theorem,
        expected,
        True,
        {"bands": float(bands), "lower_edge": float(edge), "fraction": float(fraction)},
        roundings,
        reason,
        False,
        f"spectral_valleys_{series}_{suffix}" if suffix else None,
        UNLIMITED + recursion_limit(len(xs)),
    )


def main():
    out = Certificates()
    named = {}
    means = {}

    spectra = {}

    def values(series):
        if series in SHARED and series not in spectra:
            spectra[series] = out.shared(series, *SHARED[series])
        if series not in spectra:
            spectra[series] = out.series(series, SPECTRA[series], [], 0)
        return spectra[series]

    of = {}
    for varies, series in RECORDS:
        xs = values(series)
        half = len(xs) // 2
        assert (xs[half] == EMPTY_FREQUENCY) == (series == EMPTY_FIRST)
        before = len(named)
        with out.varying(varies):
            of[series] = record(out, named, series, xs)
            valleys_record(out, means, series, xs)
        members, counts = of[series]
        if varies in ("level_up", "level_down"):
            # The ratios are those of the first spectrum, which have their theorems
            assert len(named) == before
        if varies in ("nothing", "count_large"):
            assert counts[-1] > 1 and all(len(band) > 1 for band in members)
    assert all(len(set(band)) == 1 for band in of[FLAT_SPECTRUM][0])
    assert any(len(band) == 1 for band in of[EMPTY_FIRST][0])
    assert all(len(band) == 2 for band in of[OCTAVES][0][:5]) and len(of[OCTAVES][0][5]) == 6
    assert all(len(band) == 1 for band in of[ONE_EACH][0])
    # Each bin is at the lower end of its band
    assert values(ONE_EACH)[6:] == [0] + [200 * 2**j for j in range(5)]
    # The smallest coefficient of one band is the least double that is not subnormal, and the quotient of
    # the other coefficient of the band by it is a power of two that is a double
    assert [min(band) for band in of[LEAST_VALLEY][0]].count(Fraction(LEAST_NORMAL)) == 1
    assert Fraction(SMALL) / Fraction(LEAST_NORMAL) == Fraction(2) ** 942

    for setting, series, arguments, suffix in SETTINGS:
        xs = values(series)
        with out.varying("setting", setting):
            members, counts = record(out, named, series, xs, arguments, suffix)
            valleys_record(out, means, series, xs, arguments, suffix)
        half = len(xs) // 2
        edge = Fraction(float(arguments[1]))
        if series == TWELVE:
            # A bin on an edge is in the band above it
            assert edge in xs[half:] and 2 * edge in xs[half:]
            assert [len(band) for band in members] == [2, 2, 8]
        if setting == "bands" and series == OCTAVES:
            assert len(members) == arguments[0] + 1 and members != of[OCTAVES][0]
        if setting == "lower_edge":
            assert all(len(band) >= 1 for band in members) and members != of[OCTAVES][0]
        if series == LEAST_EDGE:
            assert edge == Fraction(LEAST_NORMAL) and [len(band) for band in members] == [1, 2, 2, 2, 2, 2]
        if setting == "fraction":
            fraction = Fraction(float(arguments[2]))
            sizes = [len(band) for band in members]
            assert members == of[EMPTY_FIRST][0]
            assert fraction != 0 or counts == [1] * 6 == of[EMPTY_FIRST][1]
            assert fraction != 1 or counts == sizes
            assert fraction in (0, 1) or (max(counts) == 4 and counts != of[EMPTY_FIRST][1])

    out.store("contrast", "Contrast", ["Contrast", "Interval"], "the contrast and the valleys of a spectrum")


if __name__ == "__main__":
    main()
