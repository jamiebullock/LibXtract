# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes seven series, the spectrum of two and of seven of lean_series.py,
the coherence of two and the fallback fundamental frequency of three and of
five of lean_series.py, and a theorem for every value or list of values that
Lean checks.

usage: lean_fourier.py

The series go to ../series, the values of `failsafe_f0` to
../values/lean_failsafe.json and the others to ../values/lean_fourier.json.
The theorems go to the modules Failsafe and Fourier of
spec/XtractSpec/Records. Each series is stored
in decimal, as a prefix and a cycle that follows it a number of times, and
the spectrum is that of the doubles nearest its values, which is what the
library is given: the theorems state each double as a fraction. A theorem
says of each expected value of a record that it is the value of the
feature's definition at its place, or within half a unit in its last place
of it. This script only proposes the values; run `lake build` in spec to
have them checked.

The library takes a power of two of at least 2 values. The first series has
eight multiples of 1/4 of both signs and the second 32 values of two places
of both signs, with no repeating pattern, so that no bin of either is 0 but
the imaginary part of bin 0. `spectrum` has those two, two values, the
seeded series of 256 values and of 1024, the first of them of both signs,
and that of 256 times and over 2^16, whose values follow from the first by
the level law. The kernel places each value by the split of Split.lean over
integers at a scale: the transform of the values at the even places plus
and minus each power of e^{-2 pi i / N} times that of the values at the odd
places. The script repeats that arithmetic and asserts that it places every
expected value. A constant series of 256 values has its value for the real
part of bin 0 and 0 elsewhere, by a theorem about every count.

For each count that `coherence` reads, the script writes
the two rationals either side of the cosine and of the sine of each part k
of a turn, the angle 2 pi k / N, as Turns.lean defines them, with a theorem
that the lists are the ones the kernel computes, and the kernel carries
those through the sum of each bin. Two more theorems state an entry of the
tables of 256 parts, which the kernel compares with its own.

`coherence` has two frames of 8 values with segments of 4, and two of 32
with segments of 8, whose values follow no pattern, so that every sum of
squared magnitudes is above 0 and no bin has a coherence of 1. The window
and the transform of each segment take the tables of its length, and the
kernel carries their bounds through the sums, the quotient and the limit at
1. The script repeats that arithmetic too and asserts that the lower bound
of every sum of squared magnitudes is above 0.

`failsafe_f0` has the waves of lean_series.py, on which f0 finds no period:
256 values plus 2, that series times and over 2^16, 256 values of both
signs, and 1024 values. The magnitudes of each have local maxima at bins 1
and 4 and many below 1/10 of the largest after bin 0. Bin 1 of the series
plus 2 is below bin 0, so its result is the frequency of the vertex at bin
4, and the result of the others is the one at bin 1. The kernel places the
real and the imaginary part of each bin by the split, as for `spectrum`. The
script asserts that the library's rounded sums of f0 compare as the exact
ones do, and for a wave it states the clipped values as natural numbers
less a shift, over a scale, which the kernel searches for a period. It
places each magnitude between two decimals of 40 places whose
squares are on either side of the bounds of its square, and asserts that
those bounds decide every peak. It has three series of 32 values of two
places as well. The first is a sine of period 24.6 with its third harmonic
and a small sine of period 32/10.4, rounded, with local maxima at bins 1, 4
and 11, the last below 1/10 of the largest. The second is a sine of period
5.3, rounded, on which f0 has a result, and the tolerance is the one that
lean_pitch.py derives for f0. The third states a threshold: its one local
maximum, at bin 11, is 0.1002 of the largest magnitude after bin 0, and is
the peak that gives the result.

The tolerance is the bound that transform_bound.cpp carries through the
library's own operations, with the tables of the transform of a context
made for the longest series here, as the test makes it, and the script
asserts that the values the tool computes are within that bound of the
exact ones. Each call of `cos`, `sin` and `atan` that makes the tables is
taken as within two units in the last place of its value, which is above
every largest known error of the three in Gladman, Innocente, Mather, Ozaki
and Zimmermann, "Accuracy of Mathematical Functions in Single, Double,
Double Extended, and Quadruple Precision" (hal-03141101, table 3): below one
unit for GNU libc, Apple's library and Microsoft's. Those are the largest
errors a search found and no library promises a bound, so the figure is an
assumption that the tests on the three platforms check.
"""

import math
from decimal import ROUND_CEILING, ROUND_FLOOR, Decimal, localcontext
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    UNLIMITED,
    Bounds,
    Carried,
    Certificates,
    cast,
    decimal_pi,
    fixed_spectrum_bounds,
    half_unit,
    lean,
    pairs,
    recursion_limit,
    transform_bounds,
    turn_tables,
)
from lean_pitch import clipped, clipped_as_the_library, half_difference, half_difference_as_the_library
from lean_series import (
    CONSTANT_256,
    LARGE_WAVE,
    POSITIVE,
    POSITIVE_256,
    SCALE,
    SCALED_DOWN_256,
    SCALED_UP_256,
    SIGNED_256,
    SIGNED_WAVE,
    TWO_VALUES,
    WAVE,
    WAVE_DOWN,
    WAVE_UP,
)
from lean_series import SERIES as SHARED

SHORT = "eight_quarters_for_the_transform"
FRAMES = "two_frames_of_eight_for_coherence"
LONG_FRAMES = "two_frames_of_thirty_two_for_coherence"
LONG = "thirty_two_hundredths_for_the_transform"
FAILSAFE_SPECTRAL = "thirty_two_hundredths_of_period_24_6"
FAILSAFE_PERIOD = "thirty_two_hundredths_of_period_5_3"
FAILSAFE_LIMIT = "thirty_two_hundredths_with_a_peak_at_a_tenth_of_the_largest"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["0.5", "1.25", "-0.75", "2", "0", "-1.5", "0.25", "1"], [], 0),
    LONG: (
        ["0.37", "-1.12", "0.85", "0.06", "-0.48", "1.73", "-0.91", "0.24"]
        + ["1.05", "-0.33", "-1.67", "0.58", "0.19", "-0.76", "1.41", "-0.02"]
        + ["-0.64", "0.93", "-1.28", "0.11", "0.77", "-0.45", "1.36", "-1.89"]
        + ["0.52", "0.29", "-0.17", "1.94", "-0.83", "0.68", "-1.53", "0.41"],
        [],
        0,
    ),
}
# What each record of spectrum that the split places varies
SPECTRA = {
    POSITIVE_256: "nothing",
    SIGNED_256: "sign",
    TWO_VALUES: "count_least",
    SHORT: "count_small",
    LONG: "count_small",
    POSITIVE: "count_large",
}
# What a record of spectrum at the first series times a level varies, and the level
LEVELS = {
    SCALED_UP_256: ("level_up", Fraction(2) ** SCALE),
    SCALED_DOWN_256: ("level_down", Fraction(1, 2**SCALE)),
}
# The series of failsafe_f0 that this script writes
FAILSAFE_SERIES = {
    FAILSAFE_SPECTRAL: ["0.27", "0.67", "0.88", "0.97", "0.92", "0.72", "0.61", "0.61"]
    + ["0.59", "0.6", "0.53", "0.23", "-0.16", "-0.51", "-0.85", "-0.99"]
    + ["-0.9", "-0.79", "-0.67", "-0.56", "-0.6", "-0.64", "-0.52", "-0.33"]
    + ["-0.01", "0.45", "0.78", "0.92", "0.97", "0.85", "0.65", "0.61"],
    FAILSAFE_PERIOD: ["0", "0.82", "0.73", "-0.27", "-0.85", "-0.32", "0.62", "0.79"]
    + ["-0.07", "-0.88", "-0.53", "0.43", "0.89", "0.16", "-0.75", "-0.71"]
    + ["0.24", "0.88", "0.35", "-0.6", "-0.8", "0.04", "0.86", "0.55"]
    + ["-0.4", "-0.88", "-0.19", "0.73", "0.72", "-0.21", "-0.88", "-0.37"],
    FAILSAFE_LIMIT: ["2.28", "2.59", "2.57", "2.78", "2.99", "2.82", "2.83", "2.89"]
    + ["2.57", "2.4", "2.36", "1.96", "1.72", "1.69", "1.35", "1.16"]
    + ["1.25", "1.08", "1.02", "1.29", "1.32", "1.38", "1.78", "1.93"]
    + ["2.03", "2.45", "2.6", "2.61", "2.9", "2.94", "2.78", "2.89"],
}
# What each record of failsafe_f0 varies, its series and its sample rate
FAILSAFE = [
    ("nothing", WAVE, 44100),
    ("sign", SIGNED_WAVE, 44100),
    ("count_small", FAILSAFE_SPECTRAL, 8000),
    ("count_small", FAILSAFE_PERIOD, 44100),
    ("count_large", LARGE_WAVE, 44100),
    ("level_up", WAVE_UP, 44100),
    ("level_down", WAVE_DOWN, 44100),
    ("threshold", FAILSAFE_LIMIT, 44100),
]
# The series that each of two is a power of two times
FAILSAFE_LEVELS = {WAVE_UP: WAVE, WAVE_DOWN: WAVE}
# The bins that are peaks of the magnitudes of each series on which f0 finds no period
FAILSAFE_PEAKS = {
    WAVE: [4],
    SIGNED_WAVE: [1, 4],
    FAILSAFE_SPECTRAL: [1, 4],
    LARGE_WAVE: [1, 4],
    WAVE_UP: [4],
    WAVE_DOWN: [4],
    FAILSAFE_LIMIT: [11],
}
# The places of the two decimals that a magnitude is between
ROOT_PLACES = 40
# The series of coherence: the first frame, then the second, and the segment length of each
COHERENCE = {
    FRAMES: (
        ["0.5", "-1.2", "0.8", "1.6", "-0.4", "0.9", "-1.5", "0.3"]
        + ["0.7", "-0.6", "1.1", "0.2", "-1.3", "0.4", "0.9", "-0.8"],
        4,
    ),
    LONG_FRAMES: (
        [f"{((n * 73 + 19) % 41 - 20) / 10:.1f}" for n in range(32)]
        + [f"{((n * 29 + 7) % 37 - 18) / 10:.1f}" for n in range(32)],
        8,
    ),
}
# The count of the table of which the script writes one entry of each kind for
# the kernel to compare with its own, and the part of the turn
TABLE_TEST = (256, 251)


def sine_and_cosine(angle):
    """The sine and the cosine of a decimal to the precision of the context,
    by their Taylor series."""
    term, sine, power = angle, angle, 1
    while abs(term) > Decimal(10) ** -75:
        term = -term * angle * angle / ((power + 1) * (power + 2))
        sine += term
        power += 2
    term, cosine, power = Decimal(1), Decimal(1), 0
    while abs(term) > Decimal(10) ** -75:
        term = -term * angle * angle / ((power + 1) * (power + 2))
        cosine += term
        power += 2
    return sine, cosine


def exact_spectrum(xs):
    """The real part of each bin, then the imaginary part of each, to 70
    digits."""
    n = len(xs)
    with localcontext() as context:
        context.prec = 80
        pi = decimal_pi()
        tables = [sine_and_cosine(2 * pi * k / n) for k in range(n)]
        values = [Decimal(x.numerator) / Decimal(x.denominator) for x in xs]
        real = [sum(x * tables[m * i % n][1] for i, x in enumerate(values)) / n for m in range(n // 2)]
        imaginary = [-sum(x * tables[m * i % n][0] for i, x in enumerate(values)) / n for m in range(n // 2)]
    return real + imaginary


def table_test(out):
    """A theorem that an entry of the kernel's table of cosines, and one of
    its table of sines, is the pair that this script has there."""
    count, k = TABLE_TEST
    for kind, table in zip(("Cosines", "Sines"), turn_tables(count)):
        out.blocks.append(
            UNLIMITED + recursion_limit(8 * count) + f"theorem turn{kind}_{count}_at_{k} :\n"
            f"    (turn{kind} {count}).getD {k} (0, 0) = {Bounds.lean(table[k])} :=\n  by decide +kernel\n"
        )


def stated_bounds(exact, bounds):
    """The double nearest each value and the most it is from it, checked
    against the bounds that the kernel computes."""
    expected, errors = [], []
    for value, (low, high) in zip(exact, bounds):
        d = float(value)
        if low == high and Fraction(d) == low:
            # Every term is exact, as for bin 0 of the spectrum, and so is the double
            error = Fraction(0)
        elif low == high:
            error = half_unit(d)
        else:
            # A value of 0 could be placed only by bounds of no width
            assert abs(Fraction(value)) > Fraction(1, 10**20)
            error = half_unit(d)
        assert Fraction(d) - error <= low and high <= Fraction(d) + error
        expected.append(d)
        errors.append(error)
    return expected, errors


def tolerance_of(computed, exact, expected):
    """The roundings of the largest expected value that the largest bound of
    the tool is, after asserting that every value the tool computes is within
    its bound of the exact one."""
    assert len(computed) == len(exact)
    # The values to 70 digits are within 10 to the power -60 of the exact ones, and a fraction is exact, as is 0
    assert all(
        abs(library - Fraction(value)) + (0 if isinstance(value, Fraction) or not value else Fraction(1, 10**60))
        <= bound
        for (library, bound), value in zip(computed, exact)
    )
    largest = Fraction(max(abs(d) for d in expected))
    return math.ceil(max(bound for _, bound in computed) / (ROUNDING * largest))


def exact_coherence(xs, segment):
    """The coherence of each bin to 70 digits."""
    half = len(xs) // 2
    starts = [i * (segment // 2) for i in range(2 * (half - segment) // segment + 1)]
    with localcontext() as context:
        context.prec = 80
        pi = decimal_pi()
        tables = [sine_and_cosine(2 * pi * k / segment) for k in range(segment)]
        window = [Decimal(1) / 2 - tables[n][1] / 2 for n in range(segment)]

        def decimal(value):
            return Decimal(value.numerator) / Decimal(value.denominator)

        def bin_of(frame, start, k):
            values = frame[start : start + segment]
            mean = sum(values) / len(values)
            windowed = [decimal(x - mean) * window[n] for n, x in enumerate(values)]
            real = sum(w * tables[k * n % segment][1] for n, w in enumerate(windowed))
            imaginary = -sum(w * tables[k * n % segment][0] for n, w in enumerate(windowed))
            return real, imaginary

        result = []
        for k in range(segment // 2):
            pairs = [(bin_of(xs, s, k), bin_of(xs[half:], s, k)) for s in starts]
            first = sum(a[0] ** 2 + a[1] ** 2 for a, _ in pairs)
            second = sum(b[0] ** 2 + b[1] ** 2 for _, b in pairs)
            real = sum(a[0] * b[0] + a[1] * b[1] for a, b in pairs)
            imaginary = sum(a[1] * b[0] - a[0] * b[1] for a, b in pairs)
            assert first > 0 and second > 0
            result.append(min(Decimal(1), (real**2 + imaginary**2) / (first * second)))
    return result


def coherence_bounds(xs, segment, cosines, sines):
    """The bounds of each value that the kernel computes, as
    `coherenceBounds` of Fourier.lean has them, after asserting that the
    lower bounds of the sums of squared magnitudes are above 0, as
    `PowersAbove` has them."""
    half = len(xs) // 2
    starts = [i * (segment // 2) for i in range(2 * (half - segment) // segment + 1)]
    hann = [
        Bounds.sub(Bounds.exactly(Fraction(1, 2)), Bounds.mul(Bounds.exactly(Fraction(1, 2)), cosines[n]))
        for n in range(segment)
    ]

    def windowed(frame, start):
        values = frame[start : start + segment]
        mean = sum(values) / len(values)
        return [Bounds.mul(Bounds.exactly(x - mean), hann[n]) for n, x in enumerate(values)]

    def bin_of(values, k):
        real = Bounds.sum([Bounds.mul(b, cosines[k * n % segment]) for n, b in enumerate(values)])
        imaginary = Bounds.neg(Bounds.sum([Bounds.mul(b, sines[k * n % segment]) for n, b in enumerate(values)]))
        return real, imaginary

    result = []
    for k in range(segment // 2):
        pairs = [(bin_of(windowed(xs, s), k), bin_of(windowed(xs[half:], s), k)) for s in starts]
        first = Bounds.sum([Bounds.add(Bounds.mul(a[0], a[0]), Bounds.mul(a[1], a[1])) for a, _ in pairs])
        second = Bounds.sum([Bounds.add(Bounds.mul(b[0], b[0]), Bounds.mul(b[1], b[1])) for _, b in pairs])
        real = Bounds.sum([Bounds.add(Bounds.mul(a[0], b[0]), Bounds.mul(a[1], b[1])) for a, b in pairs])
        imaginary = Bounds.sum([Bounds.sub(Bounds.mul(a[1], b[0]), Bounds.mul(a[0], b[1])) for a, b in pairs])
        product = Bounds.mul(first, second)
        assert first[0] > 0 and second[0] > 0 and product[0] > 0
        ratio = Bounds.div(Bounds.add(Bounds.mul(real, real), Bounds.mul(imaginary, imaginary)), product)
        result.append((min(Fraction(1), ratio[0]), min(Fraction(1), ratio[1])))
    return result


def f0_as_the_library(xs, sample_rate):
    """The lag that f0 finds, or None, and its result as the library
    computes it, after asserting that the rounded sums compare with the sum
    at a lag of 1 as the exact ones do."""
    zs = clipped(xs)
    carried = clipped_as_the_library(xs)
    assert [z.exact for z in carried] == zs
    at_one = half_difference(zs, 1)
    carried_at_one = half_difference_as_the_library(carried, 1)
    for lag in range(2, len(zs) // 2):
        compared = half_difference_as_the_library(carried, lag)
        assert compared.exact == half_difference(zs, lag)
        assert abs(compared.exact - at_one) > compared.bound + carried_at_one.bound
        if compared.exact < at_one:
            return lag, Carried(sample_rate) / (lag + compared / carried_at_one)
    return None, None


def lag_search(xs):
    """The clipped values as natural numbers less a shift, over a scale, with
    the sum of their distances at a lag of 1, which the sum at no other lag
    is below: what `firstLagBelow_eq_none_of_nat` of Pitch.lean takes."""
    zs = clipped(xs)
    scale = math.lcm(*(z.denominator for z in zs))
    whole = [int(z * scale) for z in zs]
    shift = max(0, -min(whole))
    ws = [w + shift for w in whole]
    half = len(ws) // 2
    at_one = sum(abs(a - b) for a, b in zip(ws[:half], ws[1:]))
    assert all(sum(abs(a - b) for a, b in zip(ws[:half], ws[lag:])) >= at_one for lag in range(2, half))
    return ws, shift, scale, at_one


def decimal_of(value):
    return Decimal(value.numerator) / Decimal(value.denominator)


def failsafe_spectral(xs, sample_rate):
    """The lowest frequency of a peak of the magnitudes of the spectrum to 70
    digits, after asserting that every comparison of magnitudes is clear of
    equality."""
    n = len(xs)
    m = n // 2
    with localcontext() as context:
        context.prec = 80
        spectrum = exact_spectrum(xs)
        magnitudes = [(spectrum[k] ** 2 + spectrum[m + k] ** 2).sqrt() for k in range(m)]
        limit = Decimal(1) / 10 * max(magnitudes[1:])
        margin = Decimal(10) ** -50
        peaks = []
        for k in range(1, m - 1):
            assert abs(magnitudes[k] - limit) > margin
            assert abs(magnitudes[k] - magnitudes[k - 1]) > margin and abs(magnitudes[k] - magnitudes[k + 1]) > margin
            if magnitudes[k] >= limit and magnitudes[k] > magnitudes[k - 1] and magnitudes[k] > magnitudes[k + 1]:
                peaks.append(k)
        frequencies = [
            decimal_of(Fraction(sample_rate, n))
            * (
                k
                + (magnitudes[k - 1] - magnitudes[k + 1])
                / (2 * (magnitudes[k - 1] - 2 * magnitudes[k] + magnitudes[k + 1]))
            )
            for k in peaks
        ]
        local = [k for k in range(1, m - 1) if magnitudes[k] > magnitudes[k - 1] and magnitudes[k] > magnitudes[k + 1]]
        part = magnitudes[peaks[0]] / max(magnitudes[1:])
    return min(frequencies), peaks, local, Fraction(part)


def root_bounds(square):
    """Two decimals of ROOT_PLACES places, at or above 0, whose squares are on
    either side of the bounds of a square: the lower one is 0 where the lower
    bound of the square is not above 0."""
    place = Decimal(1).scaleb(-ROOT_PLACES)
    with localcontext() as context:
        context.prec = 90
        low = Fraction(0)
        if square[0] > 0:
            low = Fraction(decimal_of(square[0]).sqrt().quantize(place, rounding=ROUND_FLOOR))
            while low**2 > square[0]:
                low -= Fraction(place)
        high = Fraction(decimal_of(square[1]).sqrt().quantize(place, rounding=ROUND_CEILING))
        while high**2 < square[1]:
            high += Fraction(place)
    assert low >= 0 and (low == 0 or low**2 <= square[0]) and high >= 0 and square[1] <= high**2
    return low, high


def highest(values):
    return max(values) if values else Fraction(0)


def lowest_of(values):
    return min(values) if values else Fraction(0)


def failsafe_bounds(xs, sample_rate):
    """The bounds of the magnitudes and of the lowest frequency of a peak
    that the kernel computes, as `powerBounds`, `limitBounds`, `boundPeaks`
    and `lowestPeakBounds` of Failsafe.lean have them, after asserting that
    the bounds decide every peak, as `PeaksDecided` has them."""
    n = len(xs)
    m = n // 2
    bins = fixed_spectrum_bounds(xs)
    roots = [root_bounds(Bounds.add(Bounds.mul(bins[k], bins[k]), Bounds.mul(bins[m + k], bins[m + k]))) for k in range(m)]

    def at(k):
        return roots[k] if 0 <= k < m else (Fraction(0), Fraction(0))

    rest = roots[1:]
    limit = (
        Fraction(10, 100) * max(Fraction(0), highest([low for low, _ in rest])),
        Fraction(10, 100) * max(Fraction(0), highest([high for _, high in rest])),
    )
    peaks = []
    for k in range(m):
        sure = 1 <= k and k + 1 < m and limit[1] <= at(k)[0] and at(k - 1)[1] < at(k)[0] and at(k + 1)[1] < at(k)[0]
        none = not (1 <= k and k + 1 < m) or at(k)[1] < limit[0] or at(k)[1] <= at(k - 1)[0] or at(k)[1] <= at(k + 1)[0]
        assert sure or none
        if sure:
            peaks.append(k)
    spacing = Bounds.exactly(Fraction(sample_rate, n))
    frequencies = []
    for k in peaks:
        curvature = Bounds.add(Bounds.sub(at(k - 1), Bounds.mul(Bounds.exactly(2), at(k))), at(k + 1))
        offset = Bounds.mul(Bounds.exactly(Fraction(1, 2)), Bounds.div(Bounds.sub(at(k + 1), at(k - 1)), Bounds.neg(curvature)))
        frequencies.append(Bounds.mul(spacing, Bounds.add(Bounds.exactly(k), offset)))
    return roots, peaks, (lowest_of([low for low, _ in frequencies]), lowest_of([high for _, high in frequencies]))


REASON = (
    "at most {roundings} times the rounding of the largest value: the most that the library's operations can "
    "move a value, which tests/reference/generate/transform_bound.cpp carries through them, {operations}, by "
    "Ooura's file compiled on a type that carries each value with a bound, with the tables of a context made "
    "for {longest} values; each call of cos, sin and atan that makes the tables or the window is taken as within "
    "two units in the last place of its value (an assumption: the largest known errors of the three in table 3 "
    "of Gladman, Innocente, Mather, Ozaki and Zimmermann, hal-03141101, are below one unit, and no library "
    "promises a bound)"
)


def main():
    out, failsafes = Certificates(), Certificates()
    doubles = {}
    for series, (prefix, cycle, repeats) in SERIES.items():
        doubles[series] = out.series(series, prefix, cycle, repeats)
    for series, (values, _) in COHERENCE.items():
        doubles[series] = out.series(series, values, [], 0)
    for series in list(SPECTRA) + [CONSTANT_256]:
        if series in SHARED:
            doubles[series] = out.shared(series, *SHARED[series])
    # Every result is at most as long as its series, so the test makes its context for the longest
    longest = max(len(xs) for xs in doubles.values())
    table_test(out)

    def tables(count):
        return out.turn("turn", count)


    def spectrum(series):
        return f"spectrum ({series}.map (↑) : List ℝ)"

    def reason(roundings):
        return REASON.format(roundings=roundings, operations="the transform and the scaling by 1/N", longest=longest)

    for series, varies in SPECTRA.items():
        xs = doubles[series]
        n = len(xs)
        exact = exact_spectrum(xs)
        stated = stated_bounds(exact, fixed_spectrum_bounds(xs))
        roundings = tolerance_of(transform_bounds("spectrum", xs, longest), exact, stated[0])
        proof = f"fixedSpectrum_within (q := {n.bit_length() - 2}) {DECIDE} {DECIDE}"
        with out.varying(varies):
            out.each(
                "spectrum",
                series,
                spectrum(series),
                proof,
                stated,
                roundings,
                reason(roundings),
                None,
                None,
                False,
                series == POSITIVE_256,
                # From 1024 values the kernel's recursion through the lists is deeper than the default allows
                UNLIMITED + (recursion_limit(64 * n) if n >= 1024 else ""),
            )
    for series, (varies, level) in LEVELS.items():
        out.shared(series, *SHARED[series])
        with out.varying(varies):
            out.level("spectrum", series, spectrum(series), "spectrum_level", f"spectrum_{POSITIVE_256}", level)
    # Every value of a constant series is in the real part of bin 0
    xs = doubles[CONSTANT_256]
    values = [xs[0]] + [Fraction(0)] * (len(xs) - 1)
    assert set(xs) == {xs[0]}
    roundings = tolerance_of(transform_bounds("spectrum", xs, longest), values, [float(value) for value in values])
    with out.varying("constant"):
        out.vector(
            "spectrum",
            CONSTANT_256,
            spectrum(CONSTANT_256),
            f"spectrum_constant (N := {len(xs)}) (c := {lean(xs[0])}) {DECIDE} {DECIDE}",
            values,
            roundings,
            reason(roundings),
        )

    for series, (_, segment) in COHERENCE.items():
        xs = doubles[series]
        assert segment >= 2 and segment & (segment - 1) == 0 and len(xs) // 3 >= segment
        cosines, sines, cosine_proofs, sine_proofs = tables(segment)
        exact = exact_coherence(xs, segment)
        expected, errors = stated_bounds(exact, coherence_bounds(xs, segment, cosines, sines))
        assert all(value < 1 for value in exact)
        roundings = tolerance_of(transform_bounds("coherence", xs, longest, segment), exact, expected)
        theorem = (
            f"EachWithin (coherence ({series}.map (↑) : List ℝ) {segment})\n"
            f"    {pairs(expected, errors)} :=\n"
            f"  coherence_within\n    {cosine_proofs}\n    {sine_proofs}\n    {DECIDE} {DECIDE} {DECIDE}"
        )
        out.add(
            "coherence",
            series,
            theorem,
            expected,
            True,
            {"segment_length": segment},
            roundings,
            REASON.format(
                roundings=roundings,
                operations="the window, the mean of each segment, the transform of each, the sums over the "
                "segments, the square roots, the quotients and the squares",
                longest=longest,
            ),
            not any(errors),
        )

    out.store(
        "fourier",
        "Fourier",
        ["Fourier", "Interval", "Split"],
        "the spectrum and the coherence of a series",
    )

    failsafe_doubles = {
        series: failsafes.series(series, FAILSAFE_SERIES[series], [], 0)
        if series in FAILSAFE_SERIES
        else failsafes.shared(series, *SHARED[series])
        for _, series, _ in FAILSAFE
    }
    # The test makes the context of each file of values for its longest series
    longest = max(len(xs) for xs in failsafe_doubles.values())
    stated = {}
    for varies, series, sample_rate in FAILSAFE:
        xs = failsafe_doubles[series]
        n = len(xs)
        c = max(abs(x) for x in xs)
        lag, carried = f0_as_the_library(xs, sample_rate)
        call = f"failsafeF0 ({series}.map (↑) : List ℝ) {cast(sample_rate)}"
        arguments = {"sample_rate": sample_rate}
        if series == FAILSAFE_PERIOD:
            assert lag is not None
            frequency = carried.exact
            roundings = math.ceil(carried.bound / (ROUNDING * frequency))
            with failsafes.varying(varies):
                failsafes.rational(
                    "failsafe_f0",
                    series,
                    call,
                    f"failsafeF0_of_f0 (c := {lean(c)}) _ {DECIDE} {DECIDE} {DECIDE}",
                    frequency,
                    roundings,
                    "f0 has a result, which is the result: the library rounds the products of the largest magnitude "
                    "by 0.8 and by 0.3, and each of its differences, sums and quotients; the rounding of each of "
                    "its operations, carried through them from the exact values, moves the result by at most "
                    f"{roundings} times its rounding",
                    arguments,
                )
            continue
        assert lag is None and n >= 2 and n & (n - 1) == 0
        exact, peaks, local, part = failsafe_spectral(xs, sample_rate)
        assert peaks == FAILSAFE_PEAKS[series] and len(local) > len(peaks) or series == FAILSAFE_LIMIT
        if series == FAILSAFE_LIMIT:
            # Its one local maximum is a peak by less than a hundredth of the limit
            assert peaks == local == FAILSAFE_PEAKS[series] and Fraction(1, 10) < part < Fraction(101, 1000)
        if series in FAILSAFE_LEVELS:
            # By the level law the value is that of the first series, whose record states the double
            of = FAILSAFE_LEVELS[series]
            expected, error = stated[of]
            assert abs(Fraction(exact) - Fraction(expected)) <= error + Fraction(1, 10**60)
            rewrite = "map_cast_times" if c > max(abs(x) for x in failsafe_doubles[of]) else "map_cast_over"
            theorem = (
                f"|{call} - {cast(expected)}| ≤ {cast(error)} :=\n"
                f"  by\n"
                f"    rw [{series}, {rewrite}, failsafeF0_level _ _ (by norm_num)]\n"
                f"    exact failsafe_f0_{of}"
            )
            limit = ""
        else:
            roots, bound_peaks, frequency_bounds = failsafe_bounds(xs, sample_rate)
            assert bound_peaks == peaks
            [expected], [error] = stated_bounds([exact], [frequency_bounds])
            stated[series] = (expected, error)
            missing = DECIDE
            if n >= 256:
                # The kernel searches the lags of this many values over natural numbers
                ws, shift, scale, at_one = lag_search(xs)
                missing = (
                    f"(firstLagBelow_eq_none_of_nat (ws := [{', '.join(str(w) for w in ws)}])\n"
                    f"      (shift := {shift}) (scale := {scale}) (atOne := {at_one})\n"
                    f"      {DECIDE} {DECIDE} {DECIDE} {DECIDE})"
                )
            theorem = (
                f"|{call} - {cast(expected)}| ≤ {cast(error)} :=\n"
                f"  failsafeF0_spectral_within (c := {lean(c)}) (q := {n.bit_length() - 2})\n"
                f"    (roots := {'[' + ', '.join(Bounds.lean(pair) for pair in roots) + ']'})\n"
                f"    {DECIDE} {DECIDE}\n    {missing}\n    {DECIDE}\n"
                f"    {DECIDE} {DECIDE} {DECIDE}"
            )
            # From 1024 values the kernel's recursion through the lists is deeper than the default allows
            limit = UNLIMITED + (recursion_limit(64 * n) if n >= 1024 else "")
        computed = transform_bounds("failsafe_f0", xs, longest, sample_rate)
        roundings = tolerance_of(computed, [exact], [expected])
        with failsafes.varying(varies):
            failsafes.add(
                "failsafe_f0",
                series,
                theorem,
                expected,
                True,
                arguments,
                roundings,
                REASON.format(
                    roundings=roundings,
                    operations="the transform, the magnitudes, the comparisons that find the peaks and the vertex "
                    "of each, after the comparisons of f0, which finds no period",
                    longest=longest,
                ),
                error == 0,
                limit=limit,
            )
    failsafes.store(
        "failsafe",
        "Failsafe",
        ["Failsafe"],
        "the fundamental frequency of a series, with a spectral fallback",
        script="fourier",
    )


if __name__ == "__main__":
    main()
