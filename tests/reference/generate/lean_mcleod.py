# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes five series, the periodicity, the signal confidence and the McLeod
fundamental frequency of each and of four series of lean_series.py, and a
theorem for every value that Lean checks.

usage: lean_mcleod.py

The series go to ../series, the values to ../values/lean_mcleod.json and the
theorems to spec/XtractSpec/Records/McLeod.lean. Each series is stored in
decimal, as a prefix and a cycle that follows it a number of times, and the
features are those of the doubles nearest its values, which is what the
library is given: the theorems state each double as a fraction. A theorem
says of each expected value of a record that it is the value of the
feature's definition, or within half a unit in its last place of it. This
script only proposes the values; run `lake build` in spec to have them
checked.

The first series has 48 values of two places, a sum of two sines of
periods 7.3 and 14.6 rounded: its NSDF has three key maxima, and the first
and the third are below 4/5 of the highest. The second has 48 values of two
places, a sine of period 9.3 and a weaker one of period 18.6 rounded: its
first key maximum is at least 4/5 of the highest and below it, so that the
signal confidence is not the periodicity. The third repeats 1, 0, -1, 0
eight times: every product at an odd lag has a factor 0, so the NSDF is 0
there by the floor, and each run is one lag. The fourth has 41 values of one
place, a sum of two sines of periods 10.7 and 10.7/3 rounded: its last run
is still rising at the lag before the last and has no key maximum. The fifth
has 1000, then -1, 5 and -1, then four zeros: beside the 1000 the NSDF at a
lag is close to the value at that place over 500, so lag 2 is its only key
maximum, with a height just above the 1/100 below which the signal
confidence and the fundamental frequency have no result.

The series of lean_series.py are a tone of 1024 values, which is the record
of each feature that varies nothing, that tone times a power of two up and
down, and the tone at 4096 values. A series of one sign has no record: its
NSDF is above zero at every lag, so no run starts and no feature has a
result. At those lengths Lean takes the NSDF in whole numbers, each double a
whole number over one power of two: the sums of the products at every lag
are the digits of one product of two integers, and the sums of the squares
are differences of the sums of the squares from each place. `nsdf_whole`
here is the same arithmetic, and the script asserts that it gives the NSDF
of the definition at every series of up to 1024 values.

The library computes the NSDF by its transform, whose cosines are no
rationals. Its tolerance is the bound that transform_bound.cpp carries
through the library's own operations, with the tables of the transform of a
context made for the longest series here, as the test makes it, and the
script asserts that the values the tool computes are within that bound of
the exact ones. The tool stops where a bound leaves a comparison undecided:
of the NSDF with the floor, with zero and between lags, and of a height
with 1/100 and with 4/5 of the highest. Each call of `cos`, `sin` and
`atan` that makes the tables is taken as within two units in the last place
of its value, which is above the largest known errors of the three on the
platforms the tests run on in Gladman, Innocente, Mather, Ozaki and
Zimmermann, "Accuracy of Mathematical Functions in Single, Double, Double
Extended, and Quadruple Precision" (hal-03141101, table 3): below one unit
for GNU libc, Apple's library and Microsoft's. Those are the largest errors
a search found and no library promises a bound, so the figure is an
assumption that the tests on the three platforms check.
"""

import math
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    Certificates,
    cast,
    half_base_bits,
    lag_sums,
    transform_bounds,
    whole_numbers,
)
from lean_series import LARGE_TONE, TONE, TONE_DOWN, TONE_UP
from lean_series import SERIES as SHARED

SUBHARMONIC = "forty_eight_hundredths_of_periods_7_3_and_14_6"
FIRST_NOT_HIGHEST = "forty_eight_hundredths_of_periods_9_3_and_18_6"
FLOOR = "ones_and_zeros_of_period_4"
CUT = "forty_one_tenths_of_period_10_7"
THRESHOLD = "one_key_maximum_just_above_a_hundredth"
# A series is a prefix, then a cycle taken a number of times, and the sample
# rate of its fundamental frequency
SERIES = {
    SUBHARMONIC: (
        (
            [
                "0.23", "0.97", "1.26", "0.97", "0.3", "-0.31", "-0.53", "-0.34", "0.01", "0.15", "-0.09", "-0.58",
                "-0.95", "-0.86", "-0.26", "0.56", "1.16", "1.21", "0.72", "0.03", "-0.46", "-0.5", "-0.2", "0.11",
                "0.1", "-0.27", "-0.76", "-0.98", "-0.67", "0.07", "0.85", "1.25", "1.07", "0.45", "-0.21", "-0.53",
                "-0.4", "-0.05", "0.15", "-0.01", "-0.48", "-0.9", "-0.92", "-0.41", "0.4", "1.08", "1.25", "0.85",
            ],
            [],
            0,
        ),
        48000,
    ),
    FIRST_NOT_HIGHEST: (
        (
            [
                "0.19", "0.88", "1.27", "1.19", "0.69", "-0.03", "-0.67", "-0.98", "-0.85", "-0.37", "0.21",
                "0.63", "0.67", "0.32", "-0.26", "-0.8", "-1.04", "-0.83", "-0.25", "0.49", "1.09", "1.3", "1.04",
                "0.41", "-0.31", "-0.84", "-0.98", "-0.69", "-0.13", "0.41", "0.69", "0.57", "0.1", "-0.5",
                "-0.94", "-1.01", "-0.64", "0.04", "0.76", "1.23", "1.25", "0.82", "0.12", "-0.56", "-0.95",
                "-0.91", "-0.48", "0.1",
            ],
            [],
            0,
        ),
        22050,
    ),
    FLOOR: (([], ["1", "0", "-1", "0"], 8), 8000),
    CUT: (
        (
            [
                "0.1", "0.7", "0.7", "0.8", "0.8", "0.2", "-0.5", "-0.7", "-0.7", "-0.9", "-0.5", "0.3", "0.7",
                "0.7", "0.8", "0.7", "-0.1", "-0.6", "-0.7", "-0.8", "-0.8", "-0.3", "0.5", "0.7", "0.7", "0.9",
                "0.5", "-0.3", "-0.7", "-0.7", "-0.8", "-0.7", "0", "0.6", "0.7", "0.8", "0.9", "0.3", "-0.5",
                "-0.7", "-0.7",
            ],
            [],
            0,
        ),
        44100,
    ),
    THRESHOLD: ((["1000", "-1", "5", "-1"], ["0"], 4), 44100),
}
# The series of lean_series.py, what the record at each varies, and the sample
# rate of its fundamental frequency
GRID = {
    TONE: ("nothing", 44100),
    TONE_UP: ("level_up", 44100),
    TONE_DOWN: ("level_down", 44100),
    LARGE_TONE: ("count_large", 44100),
}
EPSILON = Fraction(1, 2**52)


def nsdf(xs):
    """The NSDF at each lag from 0 to the last, as the definition gives it."""
    n = len(xs)
    floor = 4 * n * EPSILON * sum(x * x for x in xs)
    values = []
    for lag in range(min(n // 2 + 1, n - 1) + 1):
        pairs = list(zip(xs, xs[lag:]))
        product = sum(a * b for a, b in pairs)
        squares = sum(a * a + b * b for a, b in pairs)
        values.append(2 * product / squares if squares > 0 and abs(product) > floor else Fraction(0))
    return values


def nsdf_whole(xs):
    """The NSDF at each lag from 0 to the last, as `nsdfWhole` of
    spec/XtractSpec/McLeod.lean gives it."""
    n = len(xs)
    _, wholes = whole_numbers(xs)
    squares_from = [0]
    for whole in reversed(wholes):
        squares_from.append(whole * whole + squares_from[-1])
    squares_from.reverse()
    total = squares_from[0]
    values = []
    for lag, product in enumerate(lag_sums(wholes)[: min(n // 2 + 1, n - 1) + 1]):
        squares = squares_from[lag] + (total - squares_from[n - lag])
        kept = squares > 0 and 4 * n * total < 2**52 * abs(product)
        values.append(Fraction(2 * product, squares) if kept else Fraction(0))
    return values


def at(ns, lag):
    return ns[lag] if 0 <= lag < len(ns) else Fraction(0)


def run_from(ns, start):
    lags = []
    for lag in range(start, len(ns) - 1):
        if at(ns, lag) <= 0:
            break
        lags.append(lag)
    return lags


def largest_of_run(ns, start):
    run = run_from(ns, start)
    peak = run[0]
    for lag in run[1:]:
        if at(ns, peak) < at(ns, lag):
            peak = lag
    return peak


def cut_off(ns, peak):
    return peak + 2 == len(ns) and at(ns, peak) < at(ns, peak + 1)


def run_starts(ns):
    return [s for s in range(1, len(ns) - 1) if at(ns, s) > 0 and at(ns, s - 1) <= 0]


def key_maxima(ns):
    peaks = [largest_of_run(ns, start) for start in run_starts(ns)]
    return [peak for peak in peaks if not cut_off(ns, peak)]


def curvature(ns, lag):
    return at(ns, lag - 1) - 2 * at(ns, lag) + at(ns, lag + 1)


def peak_height(ns, lag):
    if curvature(ns, lag) == 0:
        return at(ns, lag)
    return min(at(ns, lag) - (at(ns, lag - 1) - at(ns, lag + 1)) ** 2 / (8 * curvature(ns, lag)), Fraction(1))


def peak_offset(ns, lag):
    if curvature(ns, lag) == 0:
        return Fraction(0)
    return (at(ns, lag - 1) - at(ns, lag + 1)) / (2 * curvature(ns, lag))


def highest_key_height(ns):
    highest = Fraction(0)
    for lag in key_maxima(ns):
        highest = max(highest, peak_height(ns, lag))
    return highest


def pitch_lag(ns):
    if highest_key_height(ns) < Fraction(1, 100):
        return None
    return next(lag for lag in key_maxima(ns) if Fraction(4, 5) * highest_key_height(ns) <= peak_height(ns, lag))


def main():
    out = Certificates()
    doubles = {}
    for series, ((prefix, cycle, repeats), _) in SERIES.items():
        doubles[series] = out.series(series, prefix, cycle, repeats)
    for series in GRID:
        doubles[series] = out.shared(series, *SHARED[series])
    longest = max(len(xs) for xs in doubles.values())
    rates = {series: sample_rate for series, (_, sample_rate) in SERIES.items()}
    rates.update({series: sample_rate for series, (_, sample_rate) in GRID.items()})
    varies = {series: "count_small" for series in SERIES}
    varies.update({series: varied for series, (varied, _) in GRID.items()})
    # The features that have no result below the threshold of the fifth series
    thresholded = ["signal_confidence", "mcleod_f0"]

    for series, sample_rate in rates.items():
        xs = doubles[series]
        ns = nsdf_whole(xs)
        assert len(xs) > 1024 or ns == nsdf(xs)
        keys = key_maxima(ns)
        lag = pitch_lag(ns)
        heights = [peak_height(ns, key) for key in keys]
        # A key maximum's parabola opens downwards, so its height is above 0
        assert keys and all(curvature(ns, key) < 0 and height > 0 for key, height in zip(keys, heights))
        if series == SUBHARMONIC:
            assert len(keys) == 3 and lag == keys[1] and max(heights) == heights[1]
            assert all(height < Fraction(4, 5) * heights[1] for height in [heights[0], heights[2]])
        elif series == FIRST_NOT_HIGHEST:
            assert len(keys) == 2 and lag == keys[0] and heights[0] < heights[1]
            assert heights[0] >= Fraction(4, 5) * heights[1]
        elif series == FLOOR:
            products = [sum(a * b for a, b in zip(xs, xs[odd:])) for odd in range(1, len(ns), 2)]
            assert all(product == 0 for product in products) and all(ns[odd] == 0 for odd in range(1, len(ns), 2))
            assert keys == list(range(4, len(ns) - 1, 4)) and lag == 4
        elif series == THRESHOLD:
            assert len(keys) == 1 and Fraction(1, 100) <= heights[0] < Fraction(1001, 100000)
        elif series == CUT:
            starts = run_starts(ns)
            assert len(xs) % 2 == 1 and len(starts) == len(keys) + 1
            assert cut_off(ns, largest_of_run(ns, starts[-1]))
        else:
            # A key maximum a period, the first of them taken and below the highest
            assert min(xs) < 0 < max(xs) and len(keys) == len(xs) // 93 and lag == keys[0]
            assert heights[0] < max(heights)

        values = {
            "periodicity": highest_key_height(ns),
            "signal_confidence": peak_height(ns, lag),
            "mcleod_f0": sample_rate / (lag + peak_offset(ns, lag)),
        }
        lemmas = {
            "periodicity": "periodicity_cast _",
            "signal_confidence": "signalConfidence_cast _",
            "mcleod_f0": "mcleodF0_cast _ _",
        }
        if series in GRID:
            power, wholes = whole_numbers(xs)
            bits, half_bits = half_base_bits(wholes)
            # The lists are packed and the NSDF is read by halves of this depth
            depth = (len(xs) - 1).bit_length()
            given = f"_ (2 ^ {power}) {depth}"
            closing = f"(H := 2 ^ {half_bits}) (M := 2 ^ {bits}) (by norm_num) " + " ".join([DECIDE] * 5)
            lemmas = {
                "periodicity": f"periodicity_cast_whole {given} {closing}",
                "signal_confidence": f"signalConfidence_cast_whole {given} {closing}",
                "mcleod_f0": f"mcleodF0_cast_whole {given} _ {closing}",
            }
        calls = {
            "periodicity": (f"periodicity ({series}.map (↑) : List ℝ)", None),
            "signal_confidence": (f"signalConfidence ({series}.map (↑) : List ℝ)", None),
            "mcleod_f0": (f"mcleodF0 ({series}.map (↑) : List ℝ) {cast(sample_rate)}", {"sample_rate": sample_rate}),
        }
        for feature, (call, arguments) in calls.items():
            lemma = lemmas[feature]
            exact = values[feature]
            computed = transform_bounds(feature, xs, longest, sample_rate if feature == "mcleod_f0" else None)
            assert len(computed) == 1
            value, bound = computed[0]
            assert abs(value - exact) <= bound
            roundings = math.ceil(bound / (ROUNDING * abs(exact)))
            reason = (
                f"at most {roundings} times the rounding of the result: the most that the library's operations can "
                f"move it, which tests/reference/generate/transform_bound.cpp carries through them, the series "
                f"scaled by a power of two, its transform padded to a power of two by Ooura's file compiled on a "
                f"type that carries each value with a bound, the squares, the cosine transform, the sums of squares, "
                f"the NSDF and the parabola, with the tables of a context made for {longest} values, and with every "
                f"comparison of the NSDF and of the heights decided by those bounds on the side the definition "
                f"takes; each call of cos, sin and atan that makes the tables is taken as within two units in the "
                f"last place of its value (an assumption: the largest known errors of the three in table 3 of "
                f"Gladman, Innocente, Mather, Ozaki and Zimmermann, hal-03141101, are below one unit for GNU libc, "
                f"Apple's library and Microsoft's, and no library promises a bound)"
            )
            varied = "threshold" if series == THRESHOLD and feature in thresholded else varies[series]
            with out.varying(varied):
                out.rational(feature, series, call, lemma, exact, roundings, reason, arguments)

    out.store("mcleod", "McLeod", ["McLeod"], "the period of a series by its normalised square difference")


if __name__ == "__main__":
    main()
