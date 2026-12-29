# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes three series, the coherence of the two frames of each and of
eight series of lean_series.py, and a theorem for every list of values that
Lean checks.

usage: lean_coherence.py

The series go to ../series, the values to ../values/lean_coherence.json and
../values/lean_coherence_large.json, and the theorems to the modules
Coherence and CoherenceLarge of spec/XtractSpec/Records, the second of which
has the record of 2048 values. Each series is stored in decimal, as a
prefix and a cycle that follows it a number of times, and the coherence is
that of the doubles nearest its values, which is what the library is given:
the theorems state each double as a fraction. A series is the first frame
and then the second. A theorem says of each expected value of a record that
it is within half a unit in its last place of the value of the feature's
definition at its place. This script only proposes the values; run
`lake build` in spec to have them checked.

At the default segment length of 256 the library takes two frames of at
least 384 values. `coherence` has the seeded series of lean_series.py: 1024
values, 1024 of both signs, 768, which is the least count, 896 and 2048, and
the first of them times and over 2^16, where the values are those of the
first by the level law. The first is also there over 2^1015, where the
square of every value is below the least double: the library takes each
frame times a power of two before its sums, so its values are those of the
first there too. It has three series of this script at other segment
lengths: two frames of three values with segments of 2, the least length,
two of 8 with segments of 4 and two of 32 with segments of 8. No values of a
series follow a pattern, so that every sum of squared magnitudes is above 0
and no bin has a coherence of 1.

The kernel places the bins of each segment by the split of Split.lean over
integers at a scale: the window is the integers either side of each of its
values, a value of a segment those either side of it less the mean of the
segment, and the transform is that of the values at the even places plus and
minus each power of e^{-2 pi i / L} times that of the values at the odd
places. The kernel takes longer over several transforms in one theorem than
over each in a theorem of its own, so this script writes the window of each
length, the powers of the root and the bins of each segment as lists of
integers, each with a theorem that the list is the one the kernel computes.
The theorem of a record takes those lists through the sums over the
segments, the quotient and the limit at 1. The script repeats that
arithmetic and asserts that it places every expected value and that the
lower bound of every sum of squared magnitudes is above 0.

The tolerance is the bound that transform_bound.cpp carries through the
library's own operations, with the tables of the transform of a context
made for the longest series of the values file, as the test makes it, and
the script asserts that the values the tool computes are within that bound
of the exact ones. Each call of `cos` that makes the window or the tables
is taken as within two units in the last place of its value, as
lean_fourier.py says of its own.
"""

from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import (
    DECIDE,
    FIXED_BITS,
    UNLIMITED,
    Certificates,
    decimal_pi,
    fixed_bounds,
    fixed_product,
    fixed_transform,
    fixed_turns,
    transform_bounds,
)
from lean_fourier import REASON, sine_and_cosine, stated_bounds, tolerance_of
from lean_series import (
    LEAST_LEVEL,
    LEAST_SCALE,
    POSITIVE,
    POSITIVE_768,
    POSITIVE_896,
    POSITIVE_2048,
    SCALE,
    SCALED_DOWN,
    SCALED_UP,
    SIGNED,
)
from lean_series import SERIES as SHARED

LEAST_FRAMES = "two_frames_of_three_for_coherence"
FRAMES = "two_frames_of_eight_for_coherence"
LONG_FRAMES = "two_frames_of_thirty_two_for_coherence"
# The default of the setting
SEGMENT = 256
# A series of this script, the first frame and then the second, and its segment length
SERIES = {
    LEAST_FRAMES: (["0.5", "-1.2", "0.8"] + ["0.7", "1.1", "-0.6"], 2),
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
# What each record at the default segment length varies
DEFAULTS = {POSITIVE: "nothing", SIGNED: "sign", POSITIVE_896: "count_small", POSITIVE_768: "count_least"}
# What a record at the first series times a level varies, and the level
LEVELS = {
    SCALED_UP: ("level_up", Fraction(2) ** SCALE),
    SCALED_DOWN: ("level_down", Fraction(1, 2**SCALE)),
    LEAST_LEVEL: ("level_down", Fraction(1, 2**LEAST_SCALE)),
}
# The options of a theorem in which the kernel computes the bins of a segment or reads their lists
LIMIT = UNLIMITED + "set_option maxRecDepth 1000000 in\n"


def segment_starts(half, segment):
    """`segmentStarts` of Fourier.lean: the starts of the segments of a
    frame of `half` values, half a segment apart."""
    return [i * (segment // 2) for i in range(2 * (half - segment) // segment + 1)]


def exact_coherence(xs, segment):
    """The coherence of each bin to 70 digits."""
    half = len(xs) // 2
    starts = segment_starts(half, segment)
    with localcontext() as context:
        context.prec = 80
        pi = decimal_pi()
        tables = [sine_and_cosine(2 * pi * k / segment) for k in range(segment)]
        window = [Decimal(1) / 2 - tables[n][1] / 2 for n in range(segment)]

        def decimal(value):
            return Decimal(value.numerator) / Decimal(value.denominator)

        def windowed(frame, start):
            values = frame[start : start + segment]
            mean = sum(values) / len(values)
            return [decimal(x - mean) * window[n] for n, x in enumerate(values)]

        def bin_of(values, k):
            real = sum(w * tables[k * n % segment][1] for n, w in enumerate(values))
            imaginary = -sum(w * tables[k * n % segment][0] for n, w in enumerate(values))
            return real, imaginary

        segments = [(windowed(xs, s), windowed(xs[half:], s)) for s in starts]
        result = []
        for k in range(segment // 2):
            pairs = [(bin_of(first, k), bin_of(second, k)) for first, second in segments]
            first = sum(a[0] ** 2 + a[1] ** 2 for a, _ in pairs)
            second = sum(b[0] ** 2 + b[1] ** 2 for _, b in pairs)
            real = sum(a[0] * b[0] + a[1] * b[1] for a, b in pairs)
            imaginary = sum(a[1] * b[0] - a[0] * b[1] for a, b in pairs)
            assert first > 0 and second > 0
            result.append(min(Decimal(1), (real**2 + imaginary**2) / (first * second)))
    return result


def fixed_sum(a, b):
    """`FixedBounds.add` of spec/XtractSpec/Fixed.lean."""
    return a[0] + b[0], a[1] + b[1]


def fixed_difference(a, b):
    """`FixedBounds.sub` of spec/XtractSpec/Fixed.lean."""
    return a[0] - b[1], a[1] - b[0]


def fixed_total(bounds):
    """`FixedBounds.sum` of spec/XtractSpec/Fixed.lean."""
    return sum(b[0] for b in bounds), sum(b[1] for b in bounds)


def fixed_window(segment):
    """`fixedHann` of spec/XtractSpec/Split.lean: the integers either side
    of each value of the window at the scale, from those of the cosines."""
    half = fixed_bounds((Fraction(1, 2), Fraction(1, 2)))
    return [fixed_difference(half, fixed_product(half, turn[0])) for turn in fixed_turns(segment, segment)]


def fixed_windowed(frame, window, start):
    """`fixedWindowed` of spec/XtractSpec/Split.lean: the integers either
    side of each value of a segment less the mean of the segment, times
    those of the window."""
    values = frame[start : start + len(window)]
    mean = sum(values) / len(values)
    return [fixed_product(fixed_bounds((x - mean, x - mean)), w) for x, w in zip(values, window)]


def fixed_bins(turns, values):
    """`fixedBinsWith` of spec/XtractSpec/Split.lean: the bins below half
    the count of the transform of the values."""
    return fixed_transform(turns, [(value, (0, 0)) for value in values])[: len(values) // 2]


def fixed_pair_coherence(pairs):
    """`fixedPairCoherenceBounds` of spec/XtractSpec/Split.lean: the two
    rationals either side of the coherence of a bin, from the bins of each
    segment of the first frame and of the second, after asserting what
    `FixedPowersAbove` states of the sums of squared magnitudes."""
    first = fixed_total([fixed_sum(fixed_product(a[0], a[0]), fixed_product(a[1], a[1])) for a, _ in pairs])
    second = fixed_total([fixed_sum(fixed_product(b[0], b[0]), fixed_product(b[1], b[1])) for _, b in pairs])
    real = fixed_total([fixed_sum(fixed_product(a[0], b[0]), fixed_product(a[1], b[1])) for a, b in pairs])
    imaginary = fixed_total([fixed_difference(fixed_product(a[1], b[0]), fixed_product(a[0], b[1])) for a, b in pairs])
    product = fixed_product(first, second)
    assert first[0] > 0 and second[0] > 0 and product[0] > 0
    scale = 2**FIXED_BITS
    square = fixed_sum(fixed_product(real, real), fixed_product(imaginary, imaginary))
    # `Bounds.div` of Interval.lean: the least and the greatest of the four products by the reciprocals
    reciprocals = Fraction(scale, product[1]), Fraction(scale, product[0])
    products = [Fraction(a, scale) * b for a in square for b in reciprocals]
    return min(Fraction(1), min(products)), min(Fraction(1), max(products))


def complex_list(table):
    """A list of complex bounds as Lean writes it, every integer with its type."""
    return (
        "["
        + ",\n    ".join(f"((({a} : ℤ), ({b} : ℤ)), (({c} : ℤ), ({d} : ℤ)))" for (a, b), (c, d) in table)
        + "]"
    )


class Tables:
    """The window and the powers of the root of each segment length of a
    feature, each written once, in the module of the first record that takes
    it."""

    def __init__(self, feature="coherence"):
        self.feature = feature
        self.written = {}

    def of(self, out, segment):
        if segment not in self.written:
            window, turns = fixed_window(segment), fixed_turns(segment, segment // 2)
            name = f"{self.feature}_fixed_window_of_{segment}"
            powers = f"{self.feature}_fixed_half_turns_of_{segment}"
            rows = ",\n    ".join(f"(({below} : ℤ), ({above} : ℤ))" for below, above in window)
            out.blocks.append(f"def {name} : List FixedBounds :=\n  [{rows}]\n")
            out.blocks.append(f"{LIMIT}theorem {name}_holds :\n    fixedHann {segment} = {name} :=\n  by decide +kernel\n")
            out.blocks.append(f"def {powers} : List ComplexFixed :=\n  {complex_list(turns)}\n")
            out.blocks.append(
                f"{LIMIT}theorem {powers}_hold :\n    fixedHalfTurns {segment.bit_length() - 1} = {powers} :=\n"
                "  by decide +kernel\n"
            )
            self.written[segment] = window, turns, name, powers
        return self.written[segment]


def record(out, tables, series, xs, segment, longest, named=False):
    """The record of the coherence of the two frames of a series, with a
    list of the bins of each segment of each frame and a theorem that the
    kernel computes it."""
    power = segment.bit_length() - 1
    half = len(xs) // 2
    assert segment >= 2 and segment == 2**power and len(xs) % 2 == 0 and len(xs) // 3 >= segment
    window, turns, window_name, turns_name = tables.of(out, segment)
    starts = segment_starts(half, segment)
    out.states_bins = True
    bins, names = ([], []), ([], [])
    for frame, (which, data) in enumerate((("first", series), ("second", f"({series}.drop ({series}.length / 2))"))):
        values = xs[:half] if frame == 0 else xs[half:]
        for start in starts:
            table = fixed_bins(turns, fixed_windowed(values, window, start))
            name = f"coherence_{series}_{which}_bins_at_{start}"
            out.blocks.append(f"def {name} : List ComplexFixed :=\n  {complex_list(table)}\n")
            out.blocks.append(
                f"{LIMIT}theorem {name}_hold :\n"
                f"    fixedBins {power} (fixedWindowed {data} (fixedHann {segment}) {segment} {start}) = {name} :=\n"
                f"  fixedBins_eq_of_tables (by decide) {window_name}_holds {turns_name}_hold {DECIDE}\n"
            )
            bins[frame].append(table)
            names[frame].append(name)
    bounds = [
        fixed_pair_coherence([(first[k], second[k]) for first, second in zip(*bins)]) for k in range(segment // 2)
    ]
    exact = exact_coherence(xs, segment)
    assert all(value < 1 for value in exact)
    stated = stated_bounds(exact, bounds)
    roundings = tolerance_of(transform_bounds("coherence", xs, longest, segment), exact, stated[0])

    def holding(listed):
        return "".join(f"(.cons {name}_hold " for name in listed) + ".nil" + ")" * len(listed)

    proof = (
        f"fixedCoherence_within_of_bins (p := {power}) (starts := {starts})\n"
        f"    (first := [{', '.join(names[0])}])\n    (second := [{', '.join(names[1])}])\n"
        f"    (by decide) (by decide) {DECIDE} {DECIDE}\n    {holding(names[0])}\n    {holding(names[1])}\n"
        f"    {DECIDE} {DECIDE}"
    )
    out.each(
        "coherence",
        series,
        f"coherence ({series}.map (↑) : List ℝ) {segment}",
        proof,
        stated,
        roundings,
        REASON.format(
            roundings=roundings,
            operations="the window, the mean of each segment, the transform of each, the sums over the "
            "segments, the square roots, the quotients and the squares",
            longest=longest,
        ),
        {"segment_length": segment},
        None,
        False,
        named,
        LIMIT,
    )


def main():
    out, large = Certificates(), Certificates()
    tables = Tables()
    doubles = {series: out.series(series, values, [], 0) for series, (values, _) in SERIES.items()}
    shared = {series: out.shared(series, *SHARED[series]) for series in DEFAULTS}
    # Every result is shorter than its series, so the test makes its context for the longest of a values file
    longest = max(len(xs) for xs in list(doubles.values()) + list(shared.values()))
    for series, varies in DEFAULTS.items():
        xs = shared[series]
        assert (min(xs) < 0 < max(xs)) == (varies == "sign")
        with out.varying(varies):
            record(out, tables, series, xs, SEGMENT, longest, series == POSITIVE)
    for series, (varies, level) in LEVELS.items():
        scaled = out.shared(series, *SHARED[series])
        assert len(scaled) <= longest
        with out.varying(varies):
            out.level(
                "coherence",
                series,
                f"coherence ({series}.map (↑) : List ℝ) {SEGMENT}",
                "coherence_level _ _ (by norm_num)",
                f"coherence_{POSITIVE}",
                level,
                0,
                {"segment_length": SEGMENT},
            )
    for series, (_, segment) in SERIES.items():
        with out.varying("setting", "segment_length"):
            record(out, tables, series, doubles[series], segment, longest)
    xs = large.shared(POSITIVE_2048, *SHARED[POSITIVE_2048])
    with large.varying("count_large"):
        record(large, tables, POSITIVE_2048, xs, SEGMENT, len(xs))
    out.store("coherence", "Coherence", ["Split"], "the coherence of two series")
    large.store(
        "coherence_large",
        "CoherenceLarge",
        ["Split", "Records.Coherence"],
        "the coherence of two series at a large count of values",
        script="coherence",
    )


if __name__ == "__main__":
    main()
