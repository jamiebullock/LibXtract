# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes spectra, the harmonic spectrum of each and of spectra that several
features share, and a theorem for every list of those values that Lean
checks.

usage: lean_harmonics.py

The series of this script go to ../series, the values to
../values/lean_harmonics.json and the theorems to
spec/XtractSpec/Records/Harmonics.lean. A series is the amplitudes of the
elements of a spectrum and then their frequencies. It is stored in decimal,
as a prefix and a cycle that follows it a number of times, and the results
are those of the doubles nearest its values, which is what the library is
given: the theorems state each double as a fraction. A theorem says of each
expected value of a record that it is the value of the feature's definition
at its place, or within half a unit in its last place of it. The elements
that the harmonics take and their amplitudes are fractions. The frequency
that a local maximum stands for has logarithms, and the script repeats the
arithmetic by which the kernel places it between two fractions. This script
only proposes the values; run `lake build` in spec to have them checked.

The feature has a record at each spectrum that lean_series.py writes: the
record that varies nothing, at 512 bins, one at 2048 bins, one at each
level, one at a flat spectrum, where no harmonic takes a local maximum, and
one at a single bin. Those at 512 and 2048 bins take a fundamental of 440,
which gives each harmonic several bins, and the default threshold.

The first spectrum of this script has eight elements 100 apart and a
fundamental of 200, on which the library's comparisons and its arithmetic of
the amplitudes are exact. Every other
element is half way between two harmonics. Its first harmonic takes a local
maximum, its second the element nearest it, and its third an element of no
amplitude. Its fourth does not lie among the elements. The second spectrum
has 20 elements and a fundamental that no element is a multiple of. Its
first harmonic has two local maxima within a threshold of 0.25 and takes the
larger, which is not the element nearest it, and its second has none. It has
a record at a threshold of 0 too, where every harmonic takes the element
nearest it, and one at a threshold of 1. The third spectrum
has seven elements and states each limit of a harmonic: at a threshold of
0.5, its first harmonic takes a local maximum that is 0.5 of the fundamental
from it, and its last has two elements equally near, of which the lower is
half the distance to the next from it.

A tolerance is the most that the library's own operations can move a result:
the amplitude of a local maximum by the rounding of each operation, and its
frequency by the logarithms, their differences, the quotient, its product
with the distance to the next element and the sum with the frequency of the
element, each carried with its bound. The library takes the logarithm from
the mathematics library, which the C standard gives no accuracy for. A call
is taken as within two units in the last place of the logarithm of its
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
    stated,
    stated_between,
)
from lean_series import FLAT_SPECTRUM, LARGE_SPECTRUM, ONE_BIN, SPECTRUM, SPECTRUM_DOWN, SPECTRUM_UP
from lean_series import SERIES as SHARED

SHORT = "eight_elements_100_apart"
LONG = "twenty_elements_in_decimal"
LIMITS = "seven_elements_at_the_limits_of_a_harmonic"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["0.5", "1", "4", "3", "2", "2", "0", "1"] + [str(100 * n) for n in range(8)], [], 0),
    LONG: (
        ["0.3", "0.8", "0.1", "0.5", "0.95", "0.2", "0.6", "0.05", "0.3", "0.8"]
        + ["0.1", "0.5", "0.95", "0.2", "0.6", "0.05", "0.3", "0.8", "0.1", "0.5"]
        + [f"{n * 5 / 100:.2f}" for n in range(20)],
        [],
        0,
    ),
    LIMITS: (["1", "3", "1", "2", "5", "1", "2"] + ["0", "100", "200", "300", "400", "550", "650"], [], 0),
}
# The fundamental of each spectrum of this script
FUNDAMENTALS = {SHORT: 200.0, LONG: 0.263, LIMITS: 200.0}
DEFAULT_THRESHOLD = 0.1
# The fundamental of the spectra of lean_series.py at 512 and 2048 bins, and
# what the record at each varies
FUNDAMENTAL = 440.0
VARIATIONS = {
    SPECTRUM: "nothing",
    LARGE_SPECTRUM: "count_large",
    SPECTRUM_UP: "level_up",
    SPECTRUM_DOWN: "level_down",
    FLAT_SPECTRUM: "constant",
}


LOG = (
    "a call of log is taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
    "hal-03141101, are 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 for Microsoft's, and no "
    "library promises a bound)"
)


def nearest_whole(ratio):
    """The whole number nearest the ratio, the higher of two equally near."""
    return math.floor(Fraction(ratio) + Fraction(1, 2))


class Spectrum:
    """The choices and the amplitudes of the harmonic spectrum, by the
    library's operations in its order on numbers of the type of the
    amplitudes."""

    def __init__(self, amplitudes, frequencies, half, quarter, maxima=None):
        """`maxima` gives the indices of the local maxima for numbers that
        have no order."""
        self.amplitudes = amplitudes
        self.frequencies = frequencies
        self.half = half
        self.quarter = quarter
        self.count = len(amplitudes)
        a = amplitudes
        # The count of the times that two local maxima are compared for a harmonic
        self.contests = 0
        if maxima is None:
            maxima = [n for n in range(1, self.count - 1) if a[n] > a[n - 1] and a[n] > a[n + 1]]
        self.maxima = maxima

    def is_maximum(self, n):
        return n in self.maxima

    def offset(self, n):
        a = self.amplitudes
        half_below = self.half * a[n - 1]
        half_above = self.half * a[n + 1]
        return self.half * (half_below - half_above) / (half_below - a[n] + half_above)

    def amplitude(self, n):
        a = self.amplitudes
        if not self.is_maximum(n):
            return a[n]
        return a[n] - self.quarter * (a[n - 1] - a[n + 1]) * self.offset(n)

    def chosen(self, fundamental, threshold):
        """The element that each harmonic takes, and every pair of values
        that a comparison on the way tells apart."""
        f = self.frequencies
        numbers = [nearest_whole(frequency / fundamental) for frequency in f]
        compared = []
        elements = []
        for h in range(1, numbers[-1] + 1):
            members = [n for n in range(self.count) if numbers[n] == h]
            # The library gives no result when a harmonic has no element
            assert members
            distances = {n: abs(f[n] - h * fundamental) for n in members}
            nearest = min(members, key=lambda n: distances[n])
            compared += [(distances[nearest], distances[n]) for n in members if n != nearest]
            if (h * fundamental < f[nearest] and nearest > 0) or nearest + 1 == self.count:
                spacing = f[nearest] - f[nearest - 1]
            else:
                spacing = f[nearest + 1] - f[nearest]
            compared.append((distances[nearest], spacing / 2))
            if distances[nearest] > spacing / 2:
                # Only the last harmonic may lie outside the elements
                assert h == numbers[-1]
                continue
            compared += [(abs(h - f[n] / fundamental), threshold) for n in members]
            peaks = [n for n in members if abs(h - f[n] / fundamental) <= threshold and self.is_maximum(n)]
            best = peaks[0] if peaks else nearest
            for n in peaks[1:]:
                self.contests += 1
                compared.append((self.amplitude(n), self.amplitude(best)))
                if self.amplitude(n) > self.amplitude(best):
                    best = n
            elements.append(best)
        return numbers, elements, compared


def data(series):
    return f"({series}.map (↑) : List ℝ)"


def towards_bounds(offset, below, above):
    """`towardsBounds` of spec/XtractSpec/Harmonics.lean: two fractions
    that an offset times the distance on its side is between, where the
    offset is between the two given."""
    if offset[1] < 0:
        return Bounds.mul(offset, Bounds.exactly(below))
    if offset[0] >= 0:
        return Bounds.mul(offset, Bounds.exactly(above))
    lower = Bounds.mul((offset[0], Fraction(0)), Bounds.exactly(below))
    upper = Bounds.mul((Fraction(0), offset[1]), Bounds.exactly(above))
    return (min(lower[0], upper[0]), max(lower[1], upper[1]))


def harmonics(out, series, xs, fundamental, threshold, name=None):
    """Adds the record of the harmonic spectrum of the spectrum. Returns the
    harmonic number of the last element, the elements that the harmonics
    take, those of them that are local maxima, the count of the times that
    two local maxima are compared, and whether the library's comparisons
    and its arithmetic of the amplitudes are exact."""
    half = len(xs) // 2
    fundamental, threshold = Fraction(fundamental), Fraction(threshold)
    in_fractions = Spectrum(xs[:half], xs[half:], Fraction(1, 2), Fraction(1, 4))
    in_doubles = Spectrum([float(x) for x in xs[:half]], [float(x) for x in xs[half:]], 0.5, 0.25)
    numbers, elements, compared = in_fractions.chosen(fundamental, threshold)
    as_the_library = in_doubles.chosen(float(fundamental), float(threshold))
    assert as_the_library[:2] == (numbers, elements)
    ratios = [frequency / fundamental for frequency in xs[half:]]
    # Whether every value that the library compares is the exact one
    compares_exactly = all(
        Fraction(a) == c and Fraction(b) == d for (a, b), (c, d) in zip(as_the_library[2], compared)
    ) and all(Fraction(float(ratio)) == ratio for ratio in ratios)
    if not compares_exactly:
        # No two values that the library compares are within eight roundings of each other
        assert all(abs(a - b) > 8 * ROUNDING * max(abs(a), abs(b)) for a, b in compared)
        halves = [ratio + Fraction(1, 2) for ratio in ratios]
        assert all(abs(ratio - round(ratio)) > 8 * ROUNDING * ratio for ratio in halves)

    carried = Spectrum(
        [Carried(x) for x in xs[:half]],
        [Carried(x) for x in xs[half:]],
        Fraction(1, 2),
        Fraction(1, 4),
        in_fractions.maxima,
    )
    a, f = xs[:half], xs[half:]
    largest = max([Fraction(0)] + a)
    lowest = LEAST_SHARE * largest
    amplitudes = [Fraction(0)] * half
    frequencies = [Bounds.exactly(EMPTY_FREQUENCY)] * half
    of_amplitudes, of_frequencies = [Fraction(0)], [Fraction(0)]
    for n in elements:
        amplitudes[n] = in_fractions.amplitude(n)
        frequencies[n] = Bounds.exactly(f[n])
        if not in_fractions.is_maximum(n):
            continue
        value = carried.amplitude(n)
        assert value.exact == amplitudes[n]
        of_amplitudes.append(value.bound)
        # The two fractions of the kernel, as `Element.standsBounds` of Harmonics.lean has them
        offset = log_offset_bounds_of(max(a[n - 1], lowest), max(a[n], lowest), max(a[n + 1], lowest))
        frequencies[n] = Bounds.add(Bounds.exactly(f[n]), towards_bounds(offset, f[n] - f[n - 1], f[n + 1] - f[n]))
        library = log_offset_as_the_library(a[n - 1], a[n], a[n + 1], largest)
        # The library takes the side of the vertex by the sign of its offset, which is 0 or clear of 0
        if offset == Bounds.exactly(0):
            assert library.exact == 0 and library.bound == 0
        else:
            assert offset[0] * offset[1] > 0 and abs(library.exact) > library.bound
        spacing = Carried(f[n]) - Carried(f[n - 1]) if library.exact < 0 else Carried(f[n + 1]) - Carried(f[n])
        value = Carried(f[n]) + library * spacing
        middle = sum(frequencies[n]) / 2
        assert abs(value.exact - middle) < Fraction(1, 10**20) * middle
        of_frequencies.append(value.bound + Fraction(1, 10**20) * middle)
    maxima = [n for n in elements if in_fractions.is_maximum(n)]
    expected = [a + b for a, b in zip(stated(amplitudes), stated_between(frequencies))]
    greatest = max(abs(value) for value in expected[0])
    roundings = math.ceil(max(of_amplitudes + of_frequencies) / (ROUNDING * greatest))
    if compares_exactly:
        chooses = "every value that the library compares is the exact one, and "
    else:
        chooses = (
            "no two values that the library compares are within eight roundings of each other, so it chooses as "
            "the definition does; "
        )
    if not maxima:
        moved = "no harmonic takes a local maximum, so every result is a value of the spectrum"
    elif roundings == 0:
        moved = "the exact result of each of its operations on a local maximum is a double"
    else:
        moved = (
            "the rounding of each of its operations on a local maximum, carried through its expressions from the "
            f"exact values, moves a result by at most {roundings} times the rounding of the largest result; {LOG}"
        )
    out.each(
        "harmonic_spectrum",
        series,
        f"harmonicSpectrum {data(series)} {cast(fundamental)} {cast(threshold)}",
        f"eachWithin_of_between\n    (harmonicSpectrum_between _ _ _ {DECIDE} (largest := ({lean(largest)} : ℚ)) "
        f"{DECIDE} {DECIDE})\n    {DECIDE}",
        expected,
        roundings,
        chooses + moved,
        {"fundamental": float(fundamental), "threshold": float(threshold)},
        name,
        False,
        False,
        limit=UNLIMITED if half > 512 else "",
    )
    return numbers[-1], elements, maxima, in_fractions.contests, compares_exactly and max(of_amplitudes) == 0


def main():
    out = Certificates()

    for series, varies in VARIATIONS.items():
        xs = out.shared(series, *SHARED[series])
        with out.varying(varies):
            top, elements, maxima, contests, exact = harmonics(out, series, xs, FUNDAMENTAL, DEFAULT_THRESHOLD)
        # Every harmonic takes an element
        assert top == len(elements) == 50 and not exact
        if series == FLAT_SPECTRUM:
            assert not maxima
        else:
            # Two local maxima are compared for a harmonic
            assert maxima and contests
            # A harmonic of a spectrum of 512 bins takes an element that is not a local maximum
            assert (len(maxima) < len(elements)) == (series != LARGE_SPECTRUM)
    with out.varying("count_least"):
        xs = out.shared(ONE_BIN, *SHARED[ONE_BIN])
        of_one_bin = harmonics(out, ONE_BIN, xs, xs[1], DEFAULT_THRESHOLD)
        assert of_one_bin == (1, [0], [], 0, True)

    doubles = {series: out.series(series, *of) for series, of in SERIES.items()}

    def at(series, threshold, name=None):
        """Adds the record of a spectrum of this script at a threshold."""
        return harmonics(out, series, doubles[series], FUNDAMENTALS[series], threshold, name)

    with out.varying("count_small"):
        top, elements, maxima, contests, exact = at(SHORT, DEFAULT_THRESHOLD)
        # A harmonic takes a local maximum, another an element that is not one, and one an element of no
        # amplitude; the last does not lie among the elements
        assert maxima and len(maxima) < len(elements) and top > len(elements) and exact
        assert any(doubles[SHORT][n] == 0 for n in elements)
    with out.varying("setting", "threshold"):
        top, elements, maxima, contests, exact = at(LONG, 0.25)
        assert maxima and len(maxima) < len(elements) and top > len(elements) and contests and not exact
        within = elements
        top, elements, maxima, contests, exact = at(LONG, 0, f"harmonic_spectrum_{LONG}_at_a_threshold_of_0")
        # No local maximum is within the threshold, and every harmonic takes the element nearest it
        assert elements != within and not maxima and not contests
        top, elements, maxima, contests, exact = at(LONG, 1, f"harmonic_spectrum_{LONG}_at_a_threshold_of_1")
        # Every harmonic takes a local maximum
        assert elements != within and maxima == elements and contests
    with out.varying("threshold"):
        xs = doubles[LIMITS]
        half = len(xs) // 2
        fundamental, threshold = Fraction(FUNDAMENTALS[LIMITS]), Fraction(1, 2)
        top, elements, maxima, contests, exact = at(LIMITS, threshold)
        assert (top, elements, maxima) == (3, [1, 4, 5], [1, 4])
        frequencies = xs[half:]
        # The first harmonic takes a local maximum at the threshold from it, where the element nearest it is another
        assert abs(1 - frequencies[1] / fundamental) == threshold and frequencies[2] == fundamental
        # The elements of the last harmonic are equally near it, and the lower is half the distance to the next from it
        assert top * fundamental - frequencies[5] == frequencies[6] - top * fundamental
        assert top * fundamental - frequencies[5] == (frequencies[6] - frequencies[5]) / 2

    out.store("harmonics", "Harmonics", ["Harmonics"], "the harmonics of a spectrum")


if __name__ == "__main__":
    main()
