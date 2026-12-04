# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes six series, the spectrum of two and of seven of lean_series.py,
the coherence of two and the fallback fundamental frequency of two, and a
theorem for every value or list of values that Lean checks.

usage: lean_fourier.py

The series go to ../series, the values to ../values/lean_fourier.json and
the theorems to spec/XtractSpec/Records/Fourier.lean. Each series is stored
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

For each count that `coherence` or `failsafe_f0` reads, the script writes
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

`failsafe_f0` has two series of 32 values of two places. The first is a
sine of period 24.6 with its third harmonic and a small sine of period
32/10.4, rounded: f0 finds no period, and the magnitudes have local maxima at
bins 1, 4 and 11, the last below 1/10 of the largest, so the result is the
frequency of the vertex at bin 1. The script asserts that the library's
rounded sums of f0 compare as the exact ones do, places each magnitude
between two decimals of 40 places whose squares are on either side of the
bounds of its square, and asserts that those bounds decide every peak. The
second is a sine of period 5.3, rounded, on which f0 has a result, and the
tolerance is the one that lean_pitch.py derives for f0.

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
    POSITIVE,
    POSITIVE_256,
    SCALE,
    SCALED_DOWN_256,
    SCALED_UP_256,
    SIGNED_256,
    TWO_VALUES,
)
from lean_series import SERIES as SHARED

SHORT = "eight_quarters_for_the_transform"
FRAMES = "two_frames_of_eight_for_coherence"
LONG_FRAMES = "two_frames_of_thirty_two_for_coherence"
LONG = "thirty_two_hundredths_for_the_transform"
FAILSAFE_SPECTRAL = "thirty_two_hundredths_of_period_24_6"
FAILSAFE_PERIOD = "thirty_two_hundredths_of_period_5_3"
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
# The series of failsafe_f0, and the sample rate of each
FAILSAFE = {
    FAILSAFE_SPECTRAL: (
        ["0.27", "0.67", "0.88", "0.97", "0.92", "0.72", "0.61", "0.61"]
        + ["0.59", "0.6", "0.53", "0.23", "-0.16", "-0.51", "-0.85", "-0.99"]
        + ["-0.9", "-0.79", "-0.67", "-0.56", "-0.6", "-0.64", "-0.52", "-0.33"]
        + ["-0.01", "0.45", "0.78", "0.92", "0.97", "0.85", "0.65", "0.61"],
        8000,
    ),
    FAILSAFE_PERIOD: (
        ["0", "0.82", "0.73", "-0.27", "-0.85", "-0.32", "0.62", "0.79"]
        + ["-0.07", "-0.88", "-0.53", "0.43", "0.89", "0.16", "-0.75", "-0.71"]
        + ["0.24", "0.88", "0.35", "-0.6", "-0.8", "0.04", "0.86", "0.55"]
        + ["-0.4", "-0.88", "-0.19", "0.73", "0.72", "-0.21", "-0.88", "-0.37"],
        44100,
    ),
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


def spectrum_bounds(xs, cosines, sines):
    """The bounds of each value that the kernel computes from the tables, as
    `between_binReal` and `between_binImaginary` of Fourier.lean have
    them."""
    n = len(xs)

    def turn_sum(table, m):
        return Bounds.sum([Bounds.mul(Bounds.exactly(x), table[m * i % n]) for i, x in enumerate(xs)])

    scale = Bounds.exactly(Fraction(1, n))
    return [Bounds.mul(turn_sum(cosines, m), scale) for m in range(n // 2)] + [
        Bounds.neg(Bounds.mul(turn_sum(sines, m), scale)) for m in range(n // 2)
    ]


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
    return min(frequencies), peaks, local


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


def failsafe_bounds(xs, sample_rate, cosines, sines):
    """The bounds of the magnitudes and of the lowest frequency of a peak
    that the kernel computes, as `powerBounds`, `limitBounds`, `boundPeaks`
    and `lowestPeakBounds` of Failsafe.lean have them, after asserting that
    the bounds decide every peak, as `PeaksDecided` has them."""
    n = len(xs)
    m = n // 2
    bins = spectrum_bounds(xs, cosines, sines)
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
    out = Certificates()
    doubles = {}
    for series, (prefix, cycle, repeats) in SERIES.items():
        doubles[series] = out.series(series, prefix, cycle, repeats)
    for series, (values, _) in COHERENCE.items():
        doubles[series] = out.series(series, values, [], 0)
    for series, (values, _) in FAILSAFE.items():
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

    for series, (_, sample_rate) in FAILSAFE.items():
        xs = doubles[series]
        n = len(xs)
        c = max(abs(x) for x in xs)
        lag, carried = f0_as_the_library(xs, sample_rate)
        call = f"failsafeF0 ({series}.map (↑) : List ℝ) {cast(sample_rate)}"
        arguments = {"sample_rate": sample_rate}
        if series == FAILSAFE_PERIOD:
            assert lag is not None
            frequency = carried.exact
            roundings = math.ceil(carried.bound / (ROUNDING * frequency))
            out.rational(
                "failsafe_f0",
                series,
                call,
                f"failsafeF0_of_f0 (c := {lean(c)}) _ {DECIDE} {DECIDE} {DECIDE}",
                frequency,
                roundings,
                "f0 has a result, which is the result: the library rounds the products of the largest magnitude by "
                "0.8 and by 0.3, and each of its differences, sums and quotients; the rounding of each of its "
                f"operations, carried through them from the exact values, moves the result by at most {roundings} "
                "times its rounding",
                arguments,
            )
            continue
        assert lag is None and n >= 2 and n & (n - 1) == 0
        cosines, sines, cosine_proofs, sine_proofs = tables(n)
        exact, peaks, local = failsafe_spectral(xs, sample_rate)
        roots, bound_peaks, frequency_bounds = failsafe_bounds(xs, sample_rate, cosines, sines)
        # Two peaks, the lowest the first, and a local maximum below 1/10 of the largest
        assert bound_peaks == peaks and len(peaks) == 2 and len(local) == 3
        [expected], [error] = stated_bounds([exact], [frequency_bounds])
        computed = transform_bounds("failsafe_f0", xs, longest, sample_rate)
        roundings = tolerance_of(computed, [exact], [expected])
        theorem = (
            f"|{call} - {cast(expected)}| ≤ {cast(error)} :=\n"
            f"  failsafeF0_spectral_within (c := {lean(c)}) (count := {n})\n"
            f"    (roots := {'[' + ', '.join(Bounds.lean(pair) for pair in roots) + ']'})\n"
            f"    {DECIDE} {DECIDE} {DECIDE} {DECIDE}\n    {cosine_proofs}\n    {sine_proofs}\n"
            f"    {DECIDE} {DECIDE} {DECIDE}"
        )
        out.add(
            "failsafe_f0",
            series,
            theorem,
            expected,
            True,
            arguments,
            roundings,
            REASON.format(
                roundings=roundings,
                operations="the transform, the magnitudes, the comparisons that find the peaks and the vertex of "
                "each, after the comparisons of f0, which finds no period",
                longest=longest,
            ),
            error == 0,
        )

    out.store(
        "fourier",
        "Fourier",
        ["Failsafe", "Fourier", "Interval", "Split"],
        "the spectrum, the coherence and the fallback fundamental frequency of a series",
    )


if __name__ == "__main__":
    main()
