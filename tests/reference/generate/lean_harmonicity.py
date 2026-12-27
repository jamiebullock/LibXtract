# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes sets of spectral peaks, the inharmonicity of each of them and of
each of the spectra that several features share against a fundamental, and
a theorem for every one of those values that Lean checks.

usage: lean_harmonicity.py

The series of this script go to ../series, the values to
../values/lean_harmonicity.json and the theorems to
spec/XtractSpec/Records/Harmonicity.lean. A series is a set of peaks as the
library is given it: their amplitudes, then the frequencies of the same
peaks. It is stored in decimal, and the inharmonicity is that of the doubles
nearest its values: the theorems state each double as a fraction. A theorem
says that an expected value is the value of the feature's definition, or
within half a unit in its last place of it. This script only proposes the
values; run `lake build` in spec to have them checked.

The feature has a record at each spectrum that lean_series.py writes, whose
every bin is a peak: the record that varies nothing, at 512 bins, one at
2048 bins, one at each level, one at a flat spectrum and one at a single
bin. Those at 512 and 2048 bins take a fundamental of 440, which the first
bins are below half of and which gives each harmonic several peaks.

The first set of this script has eight elements against a fundamental of
100 Hz: a peak below half the fundamental, one with an amplitude of zero, an
empty element, a peak half way between two harmonics and one on a harmonic.
Every value is a multiple of 1/4, so the library's sums are exact. The
second has 100 partials of a fundamental of 110 Hz, partial k at
110 k + 0.37 k^2 Hz with an amplitude of 1 / k cut to four decimal places.
The third has eight elements in the order of their frequencies against a
fundamental of 100 Hz: two pairs of peaks at one harmonic each, the larger
first in one pair and second in the other, a peak half way between two
harmonics, and an empty element with a coefficient left in it. The fourth
states the threshold of a partial: a peak at half a fundamental of 100 Hz,
which is a partial, and one at the double next below it, which is not. The
fifth has two peaks that are equally large at one harmonic of a fundamental
of 100 Hz, of which the inharmonicity takes the nearer.
"""

import math
from decimal import Decimal
from fractions import Fraction

from certificates import ROUNDING, Certificates, cast, rounded_up
from lean_series import FLAT_SPECTRUM, LARGE_SPECTRUM, ONE_BIN, SPECTRUM, SPECTRUM_DOWN, SPECTRUM_UP
from lean_series import SERIES as SHARED

SHORT = "peaks_about_100_hz"
LONG = "stretched_partials_of_110_hz"
PAIRED = "peaks_two_to_a_harmonic"
HALF = "peaks_either_side_of_half_the_fundamental"
EQUAL = "peaks_equally_large_at_a_harmonic"
FUNDAMENTALS = {SHORT: 100.0, LONG: 110.0, PAIRED: 100.0, HALF: 100.0, EQUAL: 100.0}
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (
        ["1", "0.5", "0", "0", "2", "0.5", "1", "0.25"] + ["30", "100", "150", "-1", "210", "250", "290", "410"],
        [],
        0,
    ),
    LONG: (
        [str(Decimal(10000 // k) / 10000) for k in range(1, 101)]
        + [str(110 * k + Decimal("0.37") * k * k) for k in range(1, 101)],
        [],
        0,
    ),
    PAIRED: (
        ["1", "0.5", "2", "1", "8", "0.5", "0.25", "4"] + ["30", "100", "190", "210", "-1", "250", "290", "310"],
        [],
        0,
    ),
    HALF: (["1", "2", "1"] + [repr(math.nextafter(50.0, 0.0)), "50", "210"], [], 0),
    EQUAL: (["1", "2", "2", "1"] + ["100", "190", "205", "300"], [], 0),
}
# The fundamental of the spectra of lean_series.py at 512 and 2048 bins and
# of the single bin, and what the record at each varies
FUNDAMENTAL = 440.0
OF_ONE_BIN = 80.0
VARIATIONS = {
    SPECTRUM: "nothing",
    LARGE_SPECTRUM: "count_large",
    SPECTRUM_UP: "level_up",
    SPECTRUM_DOWN: "level_down",
    FLAT_SPECTRUM: "constant",
}


def data(series):
    return f"({series}.map (↑) : List ℝ)"


def inharmonicity(out, series, xs, fundamental):
    """Adds the record of the inharmonicity of the peaks. Returns the
    partials, each an amplitude, a frequency and a harmonic number, the
    partial that each harmonic takes, and whether the library's sums are
    exact."""
    peaks = len(xs) // 2
    fundamental = Fraction(fundamental)
    # The library is given frequencies that do not fall
    sounding = [f for f in xs[peaks:] if f >= 0]
    assert sounding == sorted(sounding)
    partials = []
    for a, f in zip(xs[:peaks], xs[peaks:]):
        number = math.floor(f / fundamental + Fraction(1, 2))
        # The library passes over a frequency below half the fundamental, and
        # finds the harmonic of any other from a remainder, which is exact
        assert (float(f) < 0.5 * float(fundamental)) == (number < 1)
        if number < 1:
            continue
        partials.append((a, f, number))
    taken = {}
    for a, f, number in partials:
        if a == 0:
            continue
        distance = abs(f - number * fundamental)
        if number not in taken or (a**2, -distance) > (taken[number][0] ** 2, -taken[number][3]):
            taken[number] = (a, f, number, distance)
    harmonics = [(a, f, number) for a, f, number, distance in taken.values()]
    count = len(harmonics)
    distances = sum(distance * a**2 for a, f, number, distance in taken.values())
    squares = sum(a**2 for a, f, number in harmonics)
    value = 2 * distances / (fundamental * squares)
    # Multiples of 1/4 against a whole fundamental, whose sum is below 2^53 sixteenths
    exact = (
        all((4 * a).denominator == 1 and (4 * f).denominator == 1 for a, f, number in partials)
        and fundamental.denominator == 1
        and 16 * distances < 2**53
    )
    if exact:
        roundings = 1
        reason = (
            "the division; the amplitude and the frequency of every partial is a multiple of 1/4 and the "
            "fundamental is a whole number, so each product, each difference and each addition before it is exact"
        )
    else:
        roundings = 2 * count + 4
        reason = (
            "the distance of a partial from its harmonic is a remainder, which is exact; the square of the "
            "amplitude and its product with the distance, in every term, and the H - 1 additions of the terms "
            "of the H harmonics, in any order; the H - 1 additions of the squares, in any order; the product "
            "of the fundamental and that sum; the division"
        )
    out.rational(
        "spectral_inharmonicity",
        series,
        f"spectralInharmonicity {data(series)} {cast(fundamental)}",
        "spectralInharmonicity_cast _ _",
        value,
        roundings,
        reason,
        {"fundamental": float(fundamental)},
    )
    return partials, harmonics, exact


def main():
    out = Certificates()

    for series, varies in VARIATIONS.items():
        xs = out.shared(series, *SHARED[series])
        bins = len(xs) // 2
        with out.varying(varies):
            partials, taken, exact = inharmonicity(out, series, xs, FUNDAMENTAL)
        # The first bins are below half the fundamental, and a harmonic has several peaks
        assert 0 < bins - len(partials) < bins // 64 and not exact
        assert len(taken) == len({number for a, f, number in partials}) < len(partials) // 2
    with out.varying("count_least"):
        xs = out.shared(ONE_BIN, *SHARED[ONE_BIN])
        partials, taken, exact = inharmonicity(out, ONE_BIN, xs, OF_ONE_BIN)
        # The bin is a quarter of the fundamental above the first harmonic, and is not at it
        assert len(partials) == 1 and exact and xs[1] == Fraction(5, 4) * Fraction(OF_ONE_BIN)

    doubles = {series: out.series(series, *of) for series, of in SERIES.items()}
    with out.varying("count_small"):
        xs = doubles[SHORT]
        partials, taken, exact = inharmonicity(out, SHORT, xs, FUNDAMENTALS[SHORT])
        # An empty element and a peak below half the fundamental are not
        # partials, and a frequency is half way between two harmonics
        assert any(x < 0 for x in xs) and len(partials) == len(xs) // 2 - 2 and exact
        assert any(2 * f / Fraction(FUNDAMENTALS[SHORT]) % 2 == 1 for a, f, number in partials)
        # The peak half way goes to the upper harmonic, which takes a larger peak
        assert [(f, number) for a, f, number in taken] == [(100, 1), (210, 2), (290, 3), (410, 4)]
        xs = doubles[LONG]
        partials, taken, exact = inharmonicity(out, LONG, xs, FUNDAMENTALS[LONG])
        assert len(partials) == len(xs) // 2 == len(taken) and not exact
        partials, taken, exact = inharmonicity(out, PAIRED, doubles[PAIRED], FUNDAMENTALS[PAIRED])
        # A harmonic takes the larger of its peaks, which is the first of two and the last of three
        assert [(f, number) for a, f, number in taken] == [(100, 1), (190, 2), (310, 3)] and exact
        partials, taken, exact = inharmonicity(out, EQUAL, doubles[EQUAL], FUNDAMENTALS[EQUAL])
        # The second harmonic has two peaks that are equally large, and takes the nearer, which is the higher
        assert taken == [(1, 100, 1), (2, 205, 2), (1, 300, 3)] and exact
    with out.varying("threshold"):
        xs = doubles[HALF]
        fundamental = Fraction(FUNDAMENTALS[HALF])
        partials, taken, exact = inharmonicity(out, HALF, xs, fundamental)
        # The peak at half the fundamental is a partial of the first harmonic, and the one below it is not
        assert [(f, number) for a, f, number in partials] == [(fundamental / 2, 1), (xs[5], 2)] and exact
        assert Fraction(math.nextafter(float(fundamental / 2), 0.0)) == xs[3]

    out.store("harmonicity", "Harmonicity", ["Harmonicity"], "the inharmonicity of spectral peaks")


if __name__ == "__main__":
    main()
