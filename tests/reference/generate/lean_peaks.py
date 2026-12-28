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
place, or within half a unit in its last place of it. The amplitude of a
peak is a fraction. Its frequency has logarithms, and the script repeats the
arithmetic by which the kernel places it between two fractions. This script
only proposes the values; run `lake build` in spec to have them checked.

The peaks have a record at each series that lean_series.py writes at 1024
and 4096 values, at the default threshold: the record that varies nothing,
one of both signs, one at 4096 values, one at each level, one at a series of
one value repeated, which has no peak, and one at a series of one value, the
least count. The bin spacing of these keeps the frequencies of the 1024 bins
below 10, near the amplitudes, since one tolerance holds for both.

The first list of this script has twelve coefficients on which the library's
arithmetic of the limit and the amplitudes is exact. Its first is its
largest, which the threshold does not count and the least coefficient that
counts is a share of. It has a peak whose neighbours are equal, whose
frequency is that of its bin, a peak equal to the limit
at a threshold of 25, a coefficient above both neighbours and below that
limit, and a peak whose neighbours differ. It has a record at that
threshold, one at a threshold of 0, where every coefficient above both
neighbours is a peak, and one at 100, where the peaks are the largest
coefficients. The second has 40 coefficients, a cycle of eight between 0.05
and 0.95, with a record at the default threshold and one at a threshold of
70, where one coefficient in each cycle is above both neighbours and below
the limit. The third has eleven coefficients about the least that counts,
2^-52 of the largest, at a threshold of 0: a peak whose lower neighbour is
below it, a peak that is below it with both neighbours, whose frequency is
that of its bin, and a peak of 0 between coefficients below 0. The fourth
has five coefficients, none above 0, where the least that counts is 0 and
the peak of 0 has the frequency of its bin.

Each theorem is given the largest coefficient after the first and the
largest of all, and takes the coefficients in one walk of the list, by
`peakSpectrum_between`. The kernel keeps what it has computed until a
theorem is checked, so the frequencies of a series of lean_series.py are
placed in parts of 256 bins, each with a theorem of its own, and the theorem
of the record is about the parts, by `peakSpectrum_within_of_parts`.

A tolerance is the most that the library's own operations can move a result:
the amplitude of a peak by the rounding of each operation, and its frequency
by the logarithms, their differences, the quotient and the product with the
bin spacing, each carried with its bound. The library takes the logarithm
from the mathematics library, which the C standard gives no accuracy for. A
call is taken as within two units in the last place of the logarithm of its
argument, which is above the largest known errors of `log` on the platforms
the tests run on in Gladman, Innocente, Mather, Ozaki and Zimmermann,
"Accuracy of Mathematical Functions in Single, Double, Double Extended, and
Quadruple Precision" (hal-03141101, table 3): 0.520 units for GNU libc,
0.508 for Apple's library and 0.577 for Microsoft's. Those are the largest
errors a search found and no library promises a bound, so the figure is an
assumption that the tests on the three platforms check.
"""

import math
from fractions import Fraction

from certificates import (
    DECIDE,
    EMPTY_FREQUENCY,
    LEAST_SHARE,
    ROUNDING,
    UNLIMITED,
    Bounds,
    Carried,
    Certificates,
    cast,
    lean,
    log_offset_as_the_library,
    log_offset_bounds_of,
    pairs,
    stated,
    stated_between,
)
from lean_series import CONSTANT, LARGE, ONE_VALUE, POSITIVE, SCALED_DOWN, SCALED_UP, SIGNED
from lean_series import SERIES as SHARED

SHORT = "twelve_coefficients_with_peaks"
LONG = "forty_coefficients_cycle"
LEAST = "eleven_coefficients_about_the_least_counted"
NONE_ABOVE = "five_coefficients_none_above_zero"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["5", "2", "4", "2", "0.5", "1", "0.5", "0.75", "0.5", "1", "4", "3"], [], 0),
    LONG: ([], ["0.3", "0.8", "0.1", "0.5", "0.95", "0.2", "0.6", "0.05"], 5),
    LEAST: (["1", "1e-20", "0.25", "0.125", "1e-17", "3e-17", "2e-17", "0", "-1", "0", "-2"], [], 0),
    NONE_ABOVE: (["-1", "-3", "0", "-2", "-1"], [], 0),
}
# The bin spacing of each list. That of the second keeps its frequencies near
# its amplitudes
SPACINGS = {SHORT: Fraction(172.265625), LONG: Fraction(0.025), LEAST: Fraction(1), NONE_ABOVE: Fraction(1)}
# The threshold, in hundredths of the largest coefficient
DEFAULT_THRESHOLD = Fraction(10)
# The bin spacing of the series of lean_series.py
SPACING = Fraction(5, 512)
# The most bins whose frequencies one theorem places
PART = 256
# What the record at a series of lean_series.py varies
VARIATIONS = {
    POSITIVE: "nothing",
    SIGNED: "sign",
    LARGE: "count_large",
    SCALED_UP: "level_up",
    SCALED_DOWN: "level_down",
}


LOG = (
    "a call of log is taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
    "hal-03141101, are 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 for Microsoft's, and no "
    "library promises a bound)"
)


def data(series):
    """The series as a list of real numbers in Lean."""
    return f"({series}.map (↑) : List ℝ)"


def amplitude_as_the_library(below, middle, above):
    """The amplitude of a peak by the library's operations in its order."""
    half_below = Fraction(1, 2) * below
    half_above = Fraction(1, 2) * above
    offset = Fraction(1, 2) * (half_below - half_above) / (half_below - middle + half_above)
    return middle - Fraction(1, 4) * (below - above) * offset


def peaks(out, series, xs, spacing, threshold, name=None):
    """Adds the record of the peaks of the list. Returns the count of the
    peaks, the count of the coefficients above both neighbours and below
    the limit, whether a peak is equal to the limit, whether the library's
    arithmetic of the limit and the amplitudes is exact, and the peaks whose
    frequency is that of their bin."""
    n = len(xs)
    highest = max([Fraction(0)] + xs[1:])
    largest = max([Fraction(0)] + xs)
    lowest = LEAST_SHARE * largest
    limit = threshold / 100 * highest
    # The library takes the limit by two rounded products with the double nearest 1/100
    in_doubles = Fraction(float(threshold) * (0.01 * float(highest)))
    if in_doubles != limit:
        assert all(abs(x - limit) > 4 * ROUNDING * limit for x in xs)

    amplitudes = [Fraction(0)] * n
    frequencies = [Bounds.exactly(EMPTY_FREQUENCY)] * n
    of_amplitudes, of_frequencies = [Fraction(0)], [Fraction(0)]
    count, below_the_limit, at_the_limit, on_the_bin = 0, 0, False, []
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
        carried = amplitude_as_the_library(Carried(below), Carried(middle), Carried(above))
        assert carried.exact == amplitudes[index]
        of_amplitudes.append(carried.bound)
        # The two fractions of the kernel, as `frequencyBoundsIn` of Peaks.lean has them
        between = log_offset_bounds_of(max(below, lowest), max(middle, lowest), max(above, lowest))
        frequencies[index] = Bounds.mul(Bounds.exactly(spacing), Bounds.add(Bounds.exactly(index), between))
        if between == Bounds.exactly(0):
            on_the_bin.append(index)
        carried = Carried(spacing) * (index + log_offset_as_the_library(below, middle, above, largest))
        middle_of = sum(frequencies[index]) / 2
        assert abs(carried.exact - middle_of) < Fraction(1, 10**20) * middle_of
        of_frequencies.append(carried.bound + Fraction(1, 10**20) * middle_of)
    expected = [a + b for a, b in zip(stated(amplitudes), stated_between(frequencies))]
    greatest = max(abs(value) for value in expected[0])
    roundings = math.ceil(max(of_amplitudes + of_frequencies) / (ROUNDING * greatest)) if greatest else 0
    exact = max(of_amplitudes) == 0 and in_doubles == limit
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
            f"the exact values, moves a result by at most {roundings} times the rounding of the largest result; "
            f"{LOG}"
        )
    call = f"peakSpectrum {data(series)} {cast(spacing)} {cast(threshold)}"
    given = f"(highest := ({lean(highest)} : ℚ)) (largest := ({lean(largest)} : ℚ))"
    arguments = {"bin_spacing": float(spacing), "threshold": float(threshold)}
    if n <= PART:
        out.each(
            "peak_spectrum",
            series,
            call,
            f"eachWithin_of_between\n    (peakSpectrum_between _ _ _ {given}\n"
            f"      {DECIDE} {DECIDE} {DECIDE} {DECIDE})\n    {DECIDE}",
            expected,
            roundings,
            f"{placed}; {moved}",
            arguments,
            name,
            False,
            False,
        )
        return count, below_the_limit, at_the_limit, exact, on_the_bin

    # The theorem of the record is that of the amplitudes, then of each part of the frequencies in turn
    name = name or f"peak_spectrum_{series}"
    # The walk of more coefficients takes more steps than Lean allows a declaration by default
    limit = (UNLIMITED if n > 1024 else "") + out.limits.get(series, "")
    limit_of = f"(({lean(threshold)} : ℚ) / 100 * ({lean(highest)}))"
    out.blocks.append(
        f"{out.limits.get(series, '')}def {name}_amplitudes : List (ℚ × ℚ) :=\n  {pairs(*stated(amplitudes))}\n"
    )
    out.blocks.append(
        f"{limit}theorem {name}_amplitudes_within :\n    BoundsWithin (Bounds.exactly 0 :: triplesFrom\n"
        f"      (fun n run => Bounds.exactly (amplitudeIn {limit_of} n run)) 1 {n - 1} {series})\n"
        f"    {name}_amplitudes :=\n  by decide +kernel\n"
    )
    walk = f"(frequencyBoundsIn ({lean(spacing)}) {limit_of} (1 / 2 ^ 52 * ({lean(largest)})))"
    of_frequencies = stated_between(frequencies)
    whole, parts, counts = out.parts(
        name,
        series,
        "BoundsWithin",
        lambda skipped, count: f"triplesPart {walk} 1 {skipped} {count} {series}",
        (of_frequencies[0][1:], of_frequencies[1][1:]),
        PART,
    )
    total = " + (".join(str(count) for count in counts[:-1]) + f" + {counts[-1]}" + ")" * (len(counts) - 2)
    first = pairs(of_frequencies[0][:1], of_frequencies[1][:1])
    theorem = (
        f"EachWithin ({call})\n    ({name}_amplitudes ++\n      ({first} ++\n      {whole})) :=\n"
        f"  peakSpectrum_within_of_parts _ _ _ {given}\n"
        f"    {DECIDE} {DECIDE} {DECIDE} {DECIDE} (count := {n - 1}) {DECIDE}\n"
        f"    {name}_amplitudes_within (by\n"
        f"    rw [show ({n - 1} : ℕ) = {total} from by decide +kernel,\n"
        f"      {', '.join(['triplesPart_add'] * (len(counts) - 1))}]\n"
        f"    exact boundsWithin_append {DECIDE}\n      {parts})"
    )
    out.add(
        "peak_spectrum",
        series,
        theorem,
        expected[0],
        True,
        arguments,
        roundings,
        f"{placed}; {moved}",
        not any(expected[1]),
        name,
        limit,
    )
    return count, below_the_limit, at_the_limit, exact, on_the_bin


def main():
    out = Certificates()

    for series, varies in VARIATIONS.items():
        xs = out.shared(series, *SHARED[series])
        with out.varying(varies):
            count, below_the_limit, _, exact, _ = peaks(out, series, xs, SPACING, DEFAULT_THRESHOLD)
            assert count >= len(xs) // 8 and not exact and (min(xs) < 0) == (series == SIGNED)
            # A coefficient above both neighbours is seldom below a tenth of the largest
            assert (below_the_limit > 0) == (series in (SIGNED, LARGE))
    for series, varies in ((CONSTANT, "constant"), (ONE_VALUE, "count_least")):
        with out.varying(varies):
            count, _, _, _, _ = peaks(out, series, out.shared(series, *SHARED[series]), SPACING, DEFAULT_THRESHOLD)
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
    # The peaks at bins 2 and 5 have equal neighbours, and the peak at bin 7 is below the limit at 25
    assert at_the_limit == (3, 1, True, True, [2, 5])
    assert (at_the_least, at_the_greatest) == ((4, 0, False, True, [2, 5, 7]), (2, 2, True, True, [2]))
    with out.varying("count_small"):
        count, below_the_limit, _, exact, _ = at(LONG, 10)
        assert count >= 3 and below_the_limit == 0 and not exact
    with out.varying("setting", "threshold"):
        count, below_the_limit, _, exact, _ = at(LONG, 70)
        assert count >= 3 and below_the_limit > 0 and not exact
    with out.varying("threshold"):
        xs = doubles[LEAST]
        lowest = LEAST_SHARE * max(xs)
        count, _, _, _, on_the_bin = at(LEAST, 0)
        # The peak at bin 2 has a lower neighbour below the least that counts and an upper one above it; the
        # peak at bin 5 and both its neighbours, which differ, are below it; the peak at bin 9 is 0
        assert (count, on_the_bin) == (3, [5, 9]) and 0 < xs[1] < lowest < xs[3] < xs[2]
        assert 0 < xs[4] < xs[6] < xs[5] < lowest and xs[9] == 0 and max(xs[8], xs[10]) < 0
        xs = doubles[NONE_ABOVE]
        count, _, _, _, on_the_bin = at(NONE_ABOVE, 0)
        assert (count, on_the_bin) == (1, [2]) and max(xs) == 0 and xs[1] != xs[3]

    out.store("peaks", "Peaks", ["Peaks"], "the peaks of a spectrum")


if __name__ == "__main__":
    main()
