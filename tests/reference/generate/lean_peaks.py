# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes lists of coefficients, the peaks of each and of series that several
features share, and a theorem for every list of those values that Lean
checks.

usage: lean_peaks.py

The series of this script go to ../series, the values to
../values/lean_peaks.json and the theorems to
spec/XtractSpec/Records/Peaks.lean. A series is the coefficients of a
spectrum in the order of their bins. It is stored in decimal, as a prefix
and a cycle that follows it a number of times, and the results are those of
the doubles nearest its values, which is what the library is given: the
theorems state each double as a fraction. A theorem says of each expected
value of a record that it is the value of the feature's definition at its
place, or within half a unit in its last place of it. This script only
proposes the values; run `lake build` in spec to have them checked.

The peaks have a record at each series that lean_series.py writes at 1024
and 4096 values, at the default threshold: the record that varies nothing,
one of both signs, one at 4096 values, one at each level, one at a series of
one value repeated, which has no peak, and one at a series of one value, the
least count. The bin spacing of these keeps the frequencies of the 1024 bins
below 10, near the amplitudes, since one tolerance holds for both.

The first list of this script has twelve coefficients on which the library's
arithmetic is exact. Its first is its largest, which the threshold does not
count. It has a peak whose neighbours are equal, a peak equal to the limit
at a threshold of 25, a coefficient above both neighbours and below that
limit, and a peak whose neighbours differ. It has a record at that
threshold, one at a threshold of 0, where every coefficient above both
neighbours is a peak, and one at 100, where the peaks are the largest
coefficients. The second has 40 coefficients, a cycle of eight between 0.05
and 0.95, with a record at the default threshold and one at a threshold of
70, where one coefficient in each cycle is above both neighbours and below
the limit.

Each theorem is given the largest coefficient after the first and takes the
coefficients in one walk of the list, by `peakSpectrum_cast_walked`.
"""

import math
from fractions import Fraction

from certificates import DECIDE, EMPTY_FREQUENCY, ROUNDING, UNLIMITED, Carried, Certificates, cast, lean
from lean_series import CONSTANT, LARGE, ONE_VALUE, POSITIVE, SCALED_DOWN, SCALED_UP, SIGNED
from lean_series import SERIES as SHARED

SHORT = "twelve_coefficients_with_peaks"
LONG = "forty_coefficients_cycle"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["5", "2", "4", "2", "0.5", "1", "0.5", "0.75", "0.5", "1", "4", "3"], [], 0),
    LONG: ([], ["0.3", "0.8", "0.1", "0.5", "0.95", "0.2", "0.6", "0.05"], 5),
}
# The bin spacing of each list. That of the second keeps its frequencies near
# its amplitudes
SPACINGS = {SHORT: Fraction(172.265625), LONG: Fraction(0.025)}
# The threshold, in hundredths of the largest coefficient
DEFAULT_THRESHOLD = Fraction(10)
# The bin spacing of the series of lean_series.py
SPACING = Fraction(5, 512)
# What the record at a series of lean_series.py varies
VARIATIONS = {
    POSITIVE: "nothing",
    SIGNED: "sign",
    LARGE: "count_large",
    SCALED_UP: "level_up",
    SCALED_DOWN: "level_down",
}


def data(series):
    """The series as a list of real numbers in Lean."""
    return f"({series}.map (↑) : List ℝ)"


def peak_as_the_library(below, middle, above, spacing, n):
    """The amplitude and the frequency of a peak by the library's operations
    in its order."""
    half_below = Fraction(1, 2) * below
    half_above = Fraction(1, 2) * above
    offset = Fraction(1, 2) * (half_below - half_above) / (half_below - middle + half_above)
    return middle - Fraction(1, 4) * (below - above) * offset, spacing * (n + offset)


def peaks(out, series, xs, spacing, threshold, name=None):
    """Adds the record of the peaks of the list. Returns the count of the
    peaks, the count of the coefficients above both neighbours and below
    the limit, whether a peak is equal to the limit, and whether the
    library's arithmetic is exact."""
    n = len(xs)
    highest = max([Fraction(0)] + xs[1:])
    limit = threshold / 100 * highest
    # The library takes the limit by two rounded products with the double nearest 1/100
    in_doubles = Fraction(float(threshold) * (0.01 * float(highest)))
    if in_doubles != limit:
        assert all(abs(x - limit) > 4 * ROUNDING * limit for x in xs)

    amplitudes = [Fraction(0)] * n
    frequencies = [EMPTY_FREQUENCY] * n
    bounds = [Fraction(0)]
    count, below_the_limit, at_the_limit = 0, 0, False
    for index in range(1, n - 1):
        below, middle, above = xs[index - 1 : index + 2]
        if not (middle > below and middle > above):
            continue
        if middle < limit:
            below_the_limit += 1
            continue
        count += 1
        at_the_limit = at_the_limit or middle == limit
        offset = Fraction(1, 2) * (below - above) / (below - 2 * middle + above)
        amplitudes[index] = middle - Fraction(1, 4) * (below - above) * offset
        frequencies[index] = spacing * (index + offset)
        carried = peak_as_the_library(Carried(below), Carried(middle), Carried(above), Carried(spacing), index)
        assert [value.exact for value in carried] == [amplitudes[index], frequencies[index]]
        bounds += [value.bound for value in carried]
    largest = max(abs(value) for value in amplitudes + frequencies)
    roundings = math.ceil(max(bounds) / (ROUNDING * largest))
    exact = roundings == 0 and in_doubles == limit
    placed = (
        "the limit that the library's two products give is the limit of the definition"
        if in_doubles == limit
        else "no coefficient is within four roundings of the limit, so the library places every coefficient as "
        "the definition does"
    )
    if count == 0:
        moved = "no coefficient is a peak"
    elif roundings == 0:
        moved = "the exact result of each of the library's operations on a peak is a double"
    else:
        moved = (
            "the rounding of each of the library's operations on a peak, carried through its expressions from "
            f"the exact values, moves a result by at most {roundings} times the rounding of the largest result"
        )
    out.vector(
        "peak_spectrum",
        series,
        f"peakSpectrum {data(series)} {cast(spacing)} {cast(threshold)}",
        f"peakSpectrum_cast_walked _ _ _ (highest := ({lean(highest)} : ℚ)) {DECIDE} {DECIDE}",
        amplitudes + frequencies,
        roundings,
        f"{placed}; {moved}",
        {"bin_spacing": float(spacing), "threshold": float(threshold)},
        name,
        # The walk of more coefficients takes more steps than Lean allows a declaration by default
        limit=UNLIMITED if n > 1024 else "",
    )
    return count, below_the_limit, at_the_limit, exact


def main():
    out = Certificates()

    for series, varies in VARIATIONS.items():
        xs = out.shared(series, *SHARED[series])
        with out.varying(varies):
            count, below_the_limit, _, exact = peaks(out, series, xs, SPACING, DEFAULT_THRESHOLD)
            assert count >= len(xs) // 8 and not exact and (min(xs) < 0) == (series == SIGNED)
            # A coefficient above both neighbours is seldom below a tenth of the largest
            assert (below_the_limit > 0) == (series in (SIGNED, LARGE))
    for series, varies in ((CONSTANT, "constant"), (ONE_VALUE, "count_least")):
        with out.varying(varies):
            count, _, _, _ = peaks(out, series, out.shared(series, *SHARED[series]), SPACING, DEFAULT_THRESHOLD)
        assert count == 0

    doubles = {series: out.series(series, *of) for series, of in SERIES.items()}

    def at(series, threshold):
        """Adds the record of a list of this script at a threshold."""
        name = f"peak_spectrum_{series}_at_{threshold}"
        return peaks(out, series, doubles[series], SPACINGS[series], Fraction(threshold), name)

    assert doubles[SHORT][0] > max(doubles[SHORT][1:])
    with out.varying("threshold"):
        at_the_limit = at(SHORT, 25)
    with out.varying("setting", "threshold"):
        at_the_least, at_the_greatest = at(SHORT, 0), at(SHORT, 100)
    assert at_the_limit == (3, 1, True, True)
    assert (at_the_least, at_the_greatest) == ((4, 0, False, True), (2, 2, True, True))
    with out.varying("count_small"):
        count, below_the_limit, _, exact = at(LONG, 10)
        assert count >= 3 and below_the_limit == 0 and not exact
    with out.varying("setting", "threshold"):
        count, below_the_limit, _, exact = at(LONG, 70)
        assert count >= 3 and below_the_limit > 0 and not exact

    out.store("peaks", "Peaks", ["Peaks"], "the peaks of a spectrum")


if __name__ == "__main__":
    main()
