# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two spectra, the contrast of the bands of each, and a theorem for
each that Lean checks.

usage: lean_contrast.py

The spectra go to ../series, the values to ../values/lean_contrast.json and
the theorems to spec/XtractSpec/Records/Contrast.lean. A spectrum is the
coefficients of its bins and then their frequencies, stored in decimal, and
the contrasts are those of the doubles nearest its values, which is what the
library is given: the theorems state each double as a fraction. This script
only proposes the values; run `lake build` in spec to have them checked.

The contrast of a band is the logarithm of a rational: the mean of the
largest coefficients of the band over the mean of the smallest. The kernel
sorts the coefficients of each band and has the ratio. The script writes a
theorem for the logarithm of each ratio, which the kernel places between
two decimals of 25 places, and the kernel compares those with the double
that the script proposes.

The first spectrum has 12 bins 100 Hz apart, for two bands from an edge of
200 Hz and a fraction of 0.3: a bin on an edge is in the band above it, and
the last band averages two coefficients at each end. The second has 24 bins
150 Hz apart after an empty first element, for the default five bands from
200 Hz and fraction of 0.02: the empty element is in no band, and the band
of one bin has a contrast of 0.

The library puts a bin in a band by comparing its frequency with the ends
of the band, which are doubles, and the comparisons are exact. It takes the
count of the coefficients it averages from a rounded product and sum, and
the script asserts that the count is the one of the definition.

A tolerance is the most that the library's own operations can move a
contrast: the sums of the coefficients averaged, the two means, their
quotient and its logarithm are carried with their bounds. The library takes
the logarithm from the mathematics library, which the C standard gives no
accuracy for. A call is taken as within two units in the last place of the
logarithm of its argument, which is above every largest known error of `log`
in Gladman, Innocente, Mather, Ozaki and Zimmermann, "Accuracy of
Mathematical Functions in Single, Double, Double Extended, and Quadruple
Precision" (hal-03141101, table 3): 0.520 units for GNU libc, 0.508 for
Apple's library and 0.577 for Microsoft's. Those are the largest errors a
search found and no library promises a bound, so the figure is an assumption
that the tests on the three platforms check.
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
)

TWELVE = "twelve_bins_100_hz_apart"
EMPTY_FIRST = "twenty_four_bins_after_an_empty_element"
SPECTRA = {
    TWELVE: ["0.9", "0.4", "1.6", "0.7", "2.5", "0.3", "1.1", "0.6", "3.2", "0.8", "1.9", "0.5"]
    + [str(100 * bin) for bin in range(12)],
    EMPTY_FIRST: ["0", "0.7", "1.3", "2.1", "0.4", "1.8", "0.9", "3.3", "0.6", "1.2", "2.7", "0.5", "1.5"]
    + ["0.8", "2.2", "0.35", "1.05", "2.9", "0.65", "1.45", "0.95", "3.6", "0.55", "1.75", "2.4"]
    + ["-1"]
    + [str(150 * bin) for bin in range(24)],
}
# The count of the bands above the first, the edge and the fraction
SETTINGS = {TWELVE: (2, "200", "0.3"), EMPTY_FIRST: (5, "200", "0.02")}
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


def main():
    out = Certificates()
    for series, values in SPECTRA.items():
        xs = out.series(series, values, [], 0)
        half = len(xs) // 2
        bands, edge, fraction = SETTINGS[series]
        edge, fraction = Fraction(float(edge)), Fraction(float(fraction))
        assert (xs[half] == EMPTY_FREQUENCY) == (series == EMPTY_FIRST)
        members = [band_coefficients(xs, bands, edge, j) for j in range(bands + 1)]
        # Every bin that is not empty is in one band
        assert sum(len(band) for band in members) == sum(f >= 0 for f in xs[half:])
        assert any(f in (edge, 2 * edge) for f in xs[half:]) == (series == TWELVE)
        terms, ratios, moved = [], [], []
        named = {}
        for j, band in enumerate(members):
            assert band and min(band) > 0
            averaged = averaged_count(fraction, len(band))
            ordered = sorted(band)
            valley = sum(ordered[:averaged], Fraction(0)) / averaged
            peak = sum(ordered[len(band) - averaged :], Fraction(0)) / averaged
            ratio = peak / valley
            ratios.append(ratio)
            if ratio not in named:
                named[ratio] = out.logarithm(f"spectral_contrast_ratio_{len(named)}_{series}", ratio)
            proof, (low, high) = named[ratio]
            # The library's expressions, in its order
            valley_sum = peak_sum = Carried(0)
            for value in ordered[:averaged]:
                valley_sum = valley_sum + value
            for value in ordered[len(band) - averaged :]:
                peak_sum = peak_sum + value
            library = logarithm_of((peak_sum / averaged) / (valley_sum / averaged))
            if ratio == 1:
                expected, bound = 0.0, Fraction(0)
                moved.append(Fraction(0))
            else:
                with localcontext() as context:
                    context.prec = 60
                    value = (Decimal(ratio.numerator) / Decimal(ratio.denominator)).ln()
                expected = float(value)
                bound = half_unit(expected)
                assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
                moved.append(library.bound + Fraction(1, 10**40))
            assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
            terms.append((proof, expected, bound))
        assert any(len(band) == 1 for band in members) == (series == EMPTY_FIRST)
        assert any(averaged_count(fraction, len(band)) > 1 for band in members) == (series == TWELVE)
        expected = [d for _, d, _ in terms]
        bounds = [bound for _, _, bound in terms]
        largest = max(abs(value) for value in expected)
        roundings = math.ceil(max(moved) / (ROUNDING * Fraction(largest)))
        gathered = " ".join(f"(.cons {proof}" for proof, _, _ in terms) + " .nil" + ")" * len(terms)
        listed = ", ".join(f"({lean(ratio)} : ℚ)" for ratio in ratios)
        theorem = (
            f"EachWithin (spectralContrast ({series}.map (↑) : List ℝ) {bands} {cast(edge)} {cast(fraction)})\n"
            f"    {pairs(expected, bounds)} :=\n"
            f"  spectralContrast_within\n"
            f"    (ratios := [{listed}])\n"
            f"    {DECIDE}\n    {gathered}\n    {DECIDE}"
        )
        reason = (
            f"at most {roundings} times the rounding of the largest contrast: the library's expressions carried "
            f"from the coefficients of each band, through the two sums, the two means, their quotient and its "
            f"logarithm; {LOG}"
        )
        arguments = {"bands": float(bands), "lower_edge": float(edge), "fraction": float(fraction)}
        out.add("spectral_contrast", series, theorem, expected, True, arguments, roundings, reason, False, limit=UNLIMITED)

    out.store("contrast", "Contrast", ["Contrast", "Interval"], "the contrast of a spectrum")


if __name__ == "__main__":
    main()
