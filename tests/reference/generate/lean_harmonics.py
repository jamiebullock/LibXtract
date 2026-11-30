# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two spectra, the harmonic spectrum of each, and a theorem for
every list of those values that Lean checks.

usage: lean_harmonics.py

The series go to ../series, the values to ../values/lean_harmonics.json and
the theorems to spec/XtractSpec/Records/Harmonics.lean. A series is the
amplitudes of the elements of a spectrum and then their frequencies. It is
stored in decimal, as a prefix and a cycle that follows it a number of
times, and the results are those of the doubles nearest its values, which is
what the library is given: the theorems state each double as a fraction. A
theorem says of each expected value of a record that it is the value of the
feature's definition at its place, or within half a unit in its last place
of it. This script only proposes the values; run `lake build` in spec to
have them checked.

The first spectrum has eight elements 100 apart and a fundamental of 200,
on which the library's arithmetic is exact. Every other element is half way
between two harmonics. Its first harmonic takes a local maximum, its second
the element nearest it, and its third an element of no amplitude. Its
fourth does not lie among the elements. The second spectrum has 20 elements
and a fundamental that no element is a multiple of. Its first harmonic has
two local maxima within the threshold and takes the larger, which is not
the element nearest it, and its second has none.
"""

import math
from fractions import Fraction

from certificates import EMPTY_FREQUENCY, ROUNDING, Carried, Certificates, cast

SHORT = "eight_elements_100_apart"
LONG = "twenty_elements_in_decimal"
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
}
# The fundamental and the threshold
SETTINGS = {SHORT: (200.0, 0.2), LONG: (0.263, 0.25)}
# The smallest normal double, which the library gives for an amplitude of zero
LEAST = Fraction(1, 2**1022)


def nearest_whole(ratio):
    """The whole number nearest the ratio, the higher of two equally near."""
    return math.floor(Fraction(ratio) + Fraction(1, 2))


class Spectrum:
    """The choices and the values of the harmonic spectrum, by the library's
    operations in its order on numbers of the type of the amplitudes."""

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
        self.maxima = maxima or [n for n in range(1, self.count - 1) if a[n] > a[n - 1] and a[n] > a[n + 1]]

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

    def frequency(self, n, negative):
        """The frequency the element stands for, where `negative` says
        whether the offset of its vertex is below zero."""
        f = self.frequencies
        if not self.is_maximum(n):
            return f[n]
        return f[n] + self.offset(n) * (f[n] - f[n - 1] if negative else f[n + 1] - f[n])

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


def main():
    out = Certificates()

    def data(series):
        return f"({series}.map (↑) : List ℝ)"

    for series, (prefix, cycle, repeats) in SERIES.items():
        xs = out.series(series, prefix, cycle, repeats)
        half = len(xs) // 2
        fundamental, threshold = (Fraction(setting) for setting in SETTINGS[series])
        exact = series == SHORT
        in_fractions = Spectrum(xs[:half], xs[half:], Fraction(1, 2), Fraction(1, 4))
        in_doubles = Spectrum([float(x) for x in xs[:half]], [float(x) for x in xs[half:]], 0.5, 0.25)
        numbers, elements, compared = in_fractions.chosen(fundamental, threshold)
        as_the_library = in_doubles.chosen(float(fundamental), float(threshold))
        assert as_the_library[:2] == (numbers, elements)
        if exact:
            # Every value that the library compares is the exact one
            assert all(
                Fraction(a) == c and Fraction(b) == d
                for (a, b), (c, d) in zip(as_the_library[2], compared)
            )
            ratios = [frequency / fundamental for frequency in xs[half:]]
            assert all(Fraction(float(ratio)) == ratio for ratio in ratios)
        else:
            # No two values that the library compares are within eight roundings of each other
            assert all(abs(a - b) > 8 * ROUNDING * max(abs(a), abs(b)) for a, b in compared)
            ratios = [frequency / fundamental + Fraction(1, 2) for frequency in xs[half:]]
            assert all(abs(ratio - round(ratio)) > 8 * ROUNDING * ratio for ratio in ratios)

        carried = Spectrum(
            [Carried(x) for x in xs[:half]],
            [Carried(x) for x in xs[half:]],
            Fraction(1, 2),
            Fraction(1, 4),
            in_fractions.maxima,
        )
        amplitudes = [Fraction(0)] * half
        frequencies = [EMPTY_FREQUENCY] * half
        bounds = [Fraction(0)]
        for n in elements:
            negative = in_fractions.is_maximum(n) and in_fractions.offset(n) < 0
            amplitude = in_fractions.amplitude(n)
            amplitudes[n] = amplitude if amplitude != 0 else LEAST
            frequencies[n] = in_fractions.frequency(n, negative)
            if in_fractions.is_maximum(n):
                values = (carried.amplitude(n), carried.frequency(n, negative))
                assert (values[0].exact, values[1].exact) == (amplitude, frequencies[n])
                bounds += [value.bound for value in values]
        maxima = [n for n in elements if in_fractions.is_maximum(n)]
        # A harmonic takes a local maximum, and another an element that is not one
        assert maxima and len(maxima) < len(elements) and numbers[-1] > len(elements)
        # Two local maxima are compared for a harmonic of the second spectrum
        assert exact or in_fractions.contests
        assert not exact or LEAST in amplitudes
        largest = max(abs(value) for value in amplitudes + frequencies)
        roundings = math.ceil(max(bounds) / (ROUNDING * largest))
        assert exact == (roundings == 0)
        out.vector(
            "harmonic_spectrum",
            series,
            f"harmonicSpectrum {data(series)} {cast(fundamental)} {cast(threshold)} {cast(LEAST)}",
            "harmonicSpectrum_cast _ _ _ _",
            amplitudes + frequencies,
            roundings,
            "every value that the library compares is the exact one, and the exact result of each of its "
            "operations on a local maximum is a double"
            if exact
            else "no two values that the library compares are within eight roundings of each other, so it "
            "chooses as the definition does; the rounding of each of its operations on a local maximum, "
            f"carried through its expressions from the exact values, moves a result by at most {roundings} "
            "times the rounding of the largest result",
            {"fundamental": float(fundamental), "threshold": float(threshold)},
        )

    out.store("harmonics", "Harmonics", ["Harmonics"], "the harmonics of a spectrum")


if __name__ == "__main__":
    main()
