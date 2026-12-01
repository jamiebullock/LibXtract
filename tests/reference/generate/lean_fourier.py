# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes four series, the spectrum of two and the coherence of two, and a
theorem for every list of those values that Lean checks.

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
the imaginary part of bin 0. For each part k of a turn of a count, the
script writes a theorem that places the cosine and one that places the sine
of 2 pi k / N between two decimals of 35 places, which the kernel compares
with their Taylor enclosures, and the kernel carries those through the sum
of each bin. The script repeats that arithmetic and asserts that it places
every expected value.

`coherence` has two frames of 8 values with segments of 4, and two of 32
with segments of 8, whose values follow no pattern, so that every sum of
squared magnitudes is above 0 and no bin has a coherence of 1. The window
and the transform of each segment take the tables of its length, and the
kernel carries their bounds through the sums, the quotient and the limit at
1. The script repeats that arithmetic too and asserts that the lower bound
of every sum of squared magnitudes is above 0.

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
    Bounds,
    Certificates,
    decimal_pi,
    half_unit,
    pairs,
    transform_bounds,
)

SHORT = "eight_quarters_for_the_transform"
FRAMES = "two_frames_of_eight_for_coherence"
LONG_FRAMES = "two_frames_of_thirty_two_for_coherence"
LONG = "thirty_two_hundredths_for_the_transform"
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
# The decimal places of the two rationals that a cosine or a sine of a part
# of a turn is between, and how far beyond the value each is at least: the
# Taylor enclosure over the angles that the bounds of π give is narrower
TURN_PLACES = 35
TURN_MARGIN = Fraction(1, 10**38)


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


def turn_tables(count):
    """The two decimals that the cosine and the sine of each part k of a turn
    of `count` are between: the values themselves where k is 0."""
    cosines, sines = [Bounds.exactly(1)], [Bounds.exactly(0)]
    with localcontext() as context:
        context.prec = 80
        pi = decimal_pi()
        place = Decimal(1).scaleb(-TURN_PLACES)
        for k in range(1, count):
            sine, cosine = sine_and_cosine(2 * pi * k / count)
            margin = Decimal(TURN_MARGIN.numerator) / Decimal(TURN_MARGIN.denominator)
            for value, table in ((cosine, cosines), (sine, sines)):
                low = Fraction((value - margin).quantize(place, rounding=ROUND_FLOOR))
                high = Fraction((value + margin).quantize(place, rounding=ROUND_CEILING))
                table.append((low, high))
    return cosines, sines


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
    """The bounds of each value that the kernel computes, as `spectrumBounds`
    of Fourier.lean has them."""
    n = len(xs)

    def turn_sum(table, m):
        return Bounds.sum([Bounds.mul(Bounds.exactly(x), table[m * i % n]) for i, x in enumerate(xs)])

    scale = Bounds.exactly(Fraction(1, n))
    return [Bounds.mul(turn_sum(cosines, m), scale) for m in range(n // 2)] + [
        Bounds.neg(Bounds.mul(turn_sum(sines, m), scale)) for m in range(n // 2)
    ]


def table_theorems(out, count, cosines, sines):
    """A theorem for the cosine and one for the sine of each part of a turn
    of the count, and the two lists of their proofs."""
    proofs = {"cosine": [], "sine": []}
    for kind, table, function, lemma in (
        ("cosine", cosines, "Real.cos", "between_cos_turn"),
        ("sine", sines, "Real.sin", "between_sin_turn"),
    ):
        for k, bounds in enumerate(table):
            name = f"turn_of_{count}_{kind}_{k}"
            out.blocks.append(
                f"theorem {name} :\n"
                f"    Between ({function} (2 * Real.pi * ({k} : ℕ) / ({count} : ℕ))) {Bounds.lean(bounds)} :=\n"
                f"  {lemma} {DECIDE}\n"
            )
            proofs[kind].append(name)
    return [" ".join(f"(.cons {name}" for name in proofs[kind]) + " .nil" + ")" * len(proofs[kind]) for kind in proofs]


class Tables:
    """The tables of the cosines and the sines of the parts of a turn of
    each count, and the theorems for them, written once a count."""

    def __init__(self, out):
        self.out = out
        self.tables = {}

    def __call__(self, count):
        if count not in self.tables:
            cosines, sines = turn_tables(count)
            self.tables[count] = (cosines, sines, *table_theorems(self.out, count, cosines, sines))
        return self.tables[count]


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
    # The values to 70 digits are within 10 to the power -60 of the exact ones, and 0 is exact
    assert all(
        abs(library - Fraction(value)) + (Fraction(1, 10**60) if value else 0) <= bound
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
    # Every result is at most as long as its series, so the test makes its context for the longest
    longest = max(len(xs) for xs in doubles.values())
    tables = Tables(out)

    for series in SERIES:
        xs = doubles[series]
        n = len(xs)
        assert n >= 2 and n & (n - 1) == 0
        cosines, sines, cosine_proofs, sine_proofs = tables(n)
        exact = exact_spectrum(xs)
        expected, errors = stated_bounds(exact, spectrum_bounds(xs, cosines, sines))
        roundings = tolerance_of(transform_bounds("spectrum", xs, longest), exact, expected)
        theorem = (
            f"EachWithin (spectrum ({series}.map (↑) : List ℝ))\n"
            f"    {pairs(expected, errors)} :=\n"
            f"  spectrum_within (count := {n}) {DECIDE}\n    {cosine_proofs}\n    {sine_proofs}\n    {DECIDE}"
        )
        out.add(
            "spectrum",
            series,
            theorem,
            expected,
            True,
            None,
            roundings,
            REASON.format(roundings=roundings, operations="the transform and the scaling by 1/N", longest=longest),
            not any(errors),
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

    out.store("fourier", "Fourier", ["Fourier", "Interval", "Trigonometry"], "the spectrum and the coherence of a series")


if __name__ == "__main__":
    main()
