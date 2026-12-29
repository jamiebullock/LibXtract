# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes three series, the Welch spectrum of each and of nine series of
lean_series.py, and a theorem for every list of values that Lean checks.

usage: lean_welch.py

The series go to ../series, the values to ../values/lean_welch.json and
../values/lean_welch_large.json, and the theorems to the modules Welch and
WelchLarge of spec/XtractSpec/Records, the second of which has the record of
2048 values. Each series is stored in decimal, as a prefix and a cycle that
follows it a number of times, and the spectrum is that of the doubles
nearest its values, which is what the library is given: the theorems state
each double as a fraction. A theorem says of each expected value of a record
that it is within half a unit in its last place of the value of the
feature's definition at its place. This script only proposes the values;
run `lake build` in spec to have them checked.

At the default segment length of 256 `welch_spectrum` has the seeded series
of lean_series.py: 1024 values, 1024 of both signs, 1024 equal values, 400,
of which the last 16 are in no segment, 256, which is the least count, and
2048, and the first of them times and over 2^16, where each is computed as
the others are. It has three series of this script at other segment lengths:
five values with segments of 2, the least length, ten with segments of 4 and
thirty-two with segments of 8. No values of those follow a pattern, so that
no density but those of the equal values is 0.

The sample rate of a record is a power of two times its segment length,
which makes every frequency a double: the largest that keeps every frequency
below the largest density, so that one tolerance serves both. A record at
another level has the rate of the first times the level, and the densities
of the first times the square of the level, so the frequencies of the one
over 2^16 are above its densities, and its tolerance is stated as that part
of its largest frequency. The record of the equal values has the rate of the
first.

The kernel places the bins of each segment as lean_coherence.py describes,
with the window of each length, the powers of the root and the bins of each
segment as lists of integers, each with a theorem that the list is the one
the kernel computes. The theorem of a record takes those lists through the
sum over the segments and the quotient by the count of the segments times
the sum of the squares of the window. The script repeats that arithmetic and
asserts that it places every expected value.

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
    Bounds,
    Certificates,
    cast,
    decimal_pi,
    fixed_product,
    is_double,
    pairs,
    transform_bounds,
)
from lean_coherence import (
    LIMIT,
    Tables,
    complex_list,
    fixed_bins,
    fixed_sum,
    fixed_total,
    fixed_windowed,
    segment_starts,
)
from lean_fourier import REASON, sine_and_cosine, stated_bounds, tolerance_of
from lean_series import (
    CONSTANT,
    POSITIVE,
    POSITIVE_256,
    POSITIVE_400,
    POSITIVE_2048,
    SCALE,
    SCALED_DOWN,
    SCALED_UP,
    SIGNED,
)
from lean_series import SERIES as SHARED
from lean_spectra import against_the_coefficients, spacing_under

LEAST_SEGMENTS = "five_values_for_welch_spectrum"
SHORT_SEGMENTS = "ten_values_for_welch_spectrum"
LONG_SEGMENTS = "thirty_two_values_for_welch_spectrum"
# The default of the setting
SEGMENT = 256
# A series of this script and its segment length
SERIES = {
    LEAST_SEGMENTS: (["0.5", "-1.2", "0.8", "1.6", "-0.4"], 2),
    SHORT_SEGMENTS: (["0.7", "-0.6", "1.1", "0.2", "-1.3", "0.4", "0.9", "-0.8", "1.5", "-0.1"], 4),
    LONG_SEGMENTS: ([f"{((n * 73 + 19) % 41 - 20) / 10:.1f}" for n in range(32)], 8),
}
# What each record at the default segment length with a rate of its own varies
DEFAULTS = {POSITIVE: "nothing", SIGNED: "sign", POSITIVE_400: "count_small", POSITIVE_256: "count_least"}
# What a record at the first series times a level varies, and the level
LEVELS = {
    SCALED_UP: ("level_up", Fraction(2) ** SCALE),
    SCALED_DOWN: ("level_down", Fraction(1, 2**SCALE)),
}


def exact_densities(xs, segment):
    """The density of each bin to 70 digits, or the fraction 0 for a series
    of equal values, every segment of which less its mean is zeros."""
    if len(set(xs)) == 1:
        return [Fraction(0)] * (segment // 2)
    starts = segment_starts(len(xs), segment)
    with localcontext() as context:
        context.prec = 80
        pi = decimal_pi()
        tables = [sine_and_cosine(2 * pi * k / segment) for k in range(segment)]
        window = [Decimal(1) / 2 - tables[n][1] / 2 for n in range(segment)]
        divisor = len(starts) * sum(w**2 for w in window)

        def windowed(start):
            values = xs[start : start + segment]
            mean = sum(values) / len(values)
            return [Decimal((x - mean).numerator) / Decimal((x - mean).denominator) * w for x, w in zip(values, window)]

        segments = [windowed(start) for start in starts]
        result = []
        for k in range(segment // 2):
            power = Decimal(0)
            for values in segments:
                real = sum(w * tables[k * n % segment][1] for n, w in enumerate(values))
                imaginary = sum(w * tables[k * n % segment][0] for n, w in enumerate(values))
                power += real**2 + imaginary**2
            result.append(power / divisor)
    return result


def exact_spectrum(values, segment):
    """The Welch spectrum of the doubles at a sample rate of 1: each density
    to 70 digits, then each frequency."""
    densities = exact_densities([Fraction(float(value)) for value in values], segment)
    return densities + [Decimal(k) / Decimal(segment) for k in range(segment // 2)]


def fixed_rationals(bounds):
    """`FixedBounds.toRat` of spec/XtractSpec/Fixed.lean."""
    return Fraction(bounds[0], 2**FIXED_BITS), Fraction(bounds[1], 2**FIXED_BITS)


def fixed_densities(window, tables):
    """`fixedDensityBounds` of spec/XtractSpec/Welch.lean at each bin: the
    two rationals either side of its density, from the bins of each segment,
    after asserting that the lower bound of the divisor is above 0."""
    squares = fixed_total([fixed_product(w, w) for w in window])
    divisor = Bounds.mul(Bounds.exactly(len(tables)), fixed_rationals(squares))
    assert divisor[0] > 0
    return [
        Bounds.div(
            fixed_rationals(
                fixed_total([fixed_sum(fixed_product(a, a), fixed_product(b, b)) for a, b in (bins[k] for bins in tables)])
            ),
            divisor,
        )
        for k in range(len(window) // 2)
    ]


def record(out, tables, series, xs, segment, longest, rate=None):
    """The record of the Welch spectrum of a series, with a list of the bins
    of each segment and a theorem that the kernel computes it. Returns the
    sample rate, which is `rate` where that is given and otherwise the one
    that keeps every frequency below the largest density."""
    power = segment.bit_length() - 1
    assert segment >= 2 and segment == 2**power and len(xs) >= segment
    window, turns, window_name, turns_name = tables.of(out, segment)
    starts = segment_starts(len(xs), segment)
    out.states_bins = True
    bins, names = [], []
    for start in starts:
        table = fixed_bins(turns, fixed_windowed(xs, window, start))
        name = f"welch_spectrum_{series}_bins_at_{start}"
        out.blocks.append(f"def {name} : List ComplexFixed :=\n  {complex_list(table)}\n")
        out.blocks.append(
            f"{LIMIT}theorem {name}_hold :\n"
            f"    fixedBins {power} (fixedWindowed {series} (fixedHann {segment}) {segment} {start}) = {name} :=\n"
            f"  fixedBins_eq_of_tables (by decide) {window_name}_holds {turns_name}_hold {DECIDE}\n"
        )
        bins.append(table)
        names.append(name)
    exact = exact_densities(xs, segment)
    densities, density_bounds = stated_bounds(exact, fixed_densities(window, bins))
    if rate is None:
        rate = spacing_under(Fraction(max(densities)), segment // 2) * segment
    frequencies = [k * rate / segment for k in range(segment // 2)]
    # The quotient of the rate by the segment length and its product with a bin number are doubles
    assert is_double(rate) and all(is_double(frequency) for frequency in frequencies)
    expected = densities + [float(frequency) for frequency in frequencies]
    half = segment // 2
    computed = transform_bounds("welch_spectrum", xs, longest, segment, float(rate))
    # The library's division and product give each frequency itself
    assert [library for library, _ in computed[half:]] == frequencies
    if any(densities):
        roundings = tolerance_of(computed[:half], exact, densities)
    else:
        # No density is above 0, and the bound is a part of the largest frequency
        at_frequencies = [(frequency, Fraction(0)) for frequency in frequencies]
        roundings = tolerance_of(computed[:half] + at_frequencies, exact + frequencies, expected)
    holding = "".join(f"(.cons {name}_hold " for name in names) + ".nil" + ")" * len(names)
    out.add(
        "welch_spectrum",
        series,
        f"EachWithin (welchSpectrum ({series}.map (↑) : List ℝ) {segment} {cast(rate)})\n"
        f"    ({pairs(densities, density_bounds)} ++\n    {pairs(frequencies, [Fraction(0)] * len(frequencies))}) :=\n"
        f"  fixedWelch_within_of_bins (p := {power}) (starts := {starts})\n"
        f"    (tables := [{', '.join(names)}])\n"
        f"    (by decide) (by decide) {DECIDE} {DECIDE} {window_name}_holds\n    {holding}\n"
        f"    {DECIDE} {DECIDE} {DECIDE}",
        expected,
        True,
        {"segment_length": segment, "sample_rate": float(rate)},
        roundings,
        REASON.format(
            roundings=roundings,
            operations="the window, the sum of its squares, the mean of each segment, the transform of each, the "
            "sum over the segments and the quotient, and each product of a bin number and the quotient of the "
            "sample rate by the segment length is a double",
            longest=longest,
        ),
        not any(density_bounds),
        None,
        LIMIT,
    )
    if 0 < max(densities) < max(frequencies):
        against_the_coefficients(out.records[-1], half)
    return rate


def main():
    out, large = Certificates(), Certificates()
    tables = Tables("welch_spectrum")
    doubles = {series: out.series(series, values, [], 0) for series, (values, _) in SERIES.items()}
    shared = {series: out.shared(series, *SHARED[series]) for series in list(DEFAULTS) + list(LEVELS) + [CONSTANT]}
    # Every result is at most as long as its series, so the test makes its context for the longest of a values file
    longest = max(len(xs) for xs in list(doubles.values()) + list(shared.values()))
    rates = {}
    for series, varies in DEFAULTS.items():
        xs = shared[series]
        assert (min(xs) < 0 < max(xs)) == (varies == "sign")
        with out.varying(varies):
            rates[series] = record(out, tables, series, xs, SEGMENT, longest)
    with out.varying("constant"):
        record(out, tables, CONSTANT, shared[CONSTANT], SEGMENT, longest, rates[POSITIVE])
    for series, (varies, level) in LEVELS.items():
        assert shared[series] == [level * x for x in shared[POSITIVE]]
        with out.varying(varies):
            record(out, tables, series, shared[series], SEGMENT, longest, rates[POSITIVE] * level)
    for series, (_, segment) in SERIES.items():
        with out.varying("setting", "segment_length"):
            record(out, tables, series, doubles[series], segment, longest)
    xs = large.shared(POSITIVE_2048, *SHARED[POSITIVE_2048])
    with large.varying("count_large"):
        record(large, tables, POSITIVE_2048, xs, SEGMENT, len(xs))
    out.store("welch", "Welch", ["Welch"], "the Welch estimate of a power spectral density")
    large.store(
        "welch_large",
        "WelchLarge",
        ["Welch", "Records.Welch"],
        "the Welch estimate of a power spectral density at a large count of values",
        script="welch",
    )


if __name__ == "__main__":
    main()
