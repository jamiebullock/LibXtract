# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes series, features of the shape of each over time, and a theorem for
every one of those values that Lean checks.

usage: lean_temporal.py

The series go to ../series, the values to ../values/lean_temporal.json and
the theorems to spec/XtractSpec/Records/Temporal.lean. Each series is stored
in decimal, as a prefix and a cycle that follows it a number of times, and
the features are those of the doubles nearest its values, which is what the
library is given: the theorems state each double as a fraction. A theorem
says that an expected value is the value of the feature's definition, or
within half a unit in its last place of it. This script only proposes the
values; run `lake build` in spec to have them checked.

Every feature but `decay_rate` has records at the series of lean_series.py:
seeded series of 1024 values of one sign and of both, 1024 equal values, a
seeded series of 4096 values, the first series times and over 65536, and the
least count of values it takes. It has records at two series of this script
as well. The first has nine values that rise and fall. Its largest value is
there twice and so is its smallest, every value is a multiple of 1/4 and
they sum to 16, on which the library's arithmetic is exact. The second
repeats eight values between 0.1 and 0.9, 1000 values in all, with the
largest and the smallest twice in each eight.

A feature that has no result where a sum or the largest value is not above 0
has a record where that is the least double above 0. `temporal_centroid`,
`attack_time` and `decay_time` take two zeros and then the least normal
double. `peak_asymmetry` takes 2 to the power -537 and then 0: the square of
its first value is the least double above 0. The least count of
`temporal_centroid` is of two values that sum above 0.

`time_reversal_asymmetry` has a lag of 1 in every record but that of the
1000 values, which has a lag of 3. `attack_time` and `decay_time` have the
default fractions of the largest value in the records of the series of
lean_series.py, and the first of those series again at each fraction's least
value, 0, at its greatest, 1, and at one between them. Their records of the
nine values have fractions whose products with the largest value are values
of the series, so a value is at each threshold. The script asserts of every
record that the library places each value against a fraction of the largest
value as the definition does: the product is a double, or no value is within
two roundings of it.

`peak` has a result only where the last value is the largest, so its records
take the series of lean_series.py that end at their largest value, with the
default threshold of 0. It has two series of its own that end so. The first
has six multiples of 1/4, its largest value is there twice, and its mean and
the threshold of its record sum to that value. The second repeats eight
values between 0.1 and 0.95, 1000 values in all, and has records with the
default threshold, a threshold above it and one below.

`decay_rate` has an envelope of its own, of 12 values that rise to a peak
and fall, with one value that rises again above the threshold after one
below it. Its two records have a sample rate of 8 with a threshold of a
quarter of the largest value, and a sample rate of 44100 with the default
threshold of 0.4. The decay rate is the sum of the logarithm of each value
it keeps times a rational weight. The script writes a theorem for each
logarithm, which the kernel places between two decimals of 25 places, and
the kernel computes the weights, carries the decimals through the products
and the sum, and compares the result with the double that the script
proposes. The script asserts that no value is within two roundings of the
threshold, so that the library keeps the values that the definition keeps.
The tolerance is the most that the library's own operations can move the
result, each carried with its bound. A call of `log` is taken as within two
units in the last place of the logarithm of its argument, which is above
every largest known error of `log` in Gladman, Innocente, Mather, Ozaki and
Zimmermann, "Accuracy of Mathematical Functions in Single, Double, Double
Extended, and Quadruple Precision" (hal-03141101, table 3): 0.520 units for
GNU libc, 0.508 for Apple's library and 0.577 for Microsoft's. Those are
the largest errors a search found and no library promises a bound, so the
figure is an assumption that the tests on the three platforms check.
"""

import math
import sys
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    Bounds,
    Carried,
    Certificates,
    cast,
    half_unit,
    is_double,
    lean,
    logarithm_of,
    rounded_up,
)
from lean_series import (
    CONSTANT,
    LARGE,
    LARGE_PEAKED,
    ONE_VALUE,
    PEAKED,
    PEAKED_DOWN,
    PEAKED_UP,
    POSITIVE,
    SCALED_DOWN,
    SCALED_UP,
    SIGNED,
    SIGNED_PEAKED,
    TWO_VALUES,
)
from lean_series import SERIES as SHARED

SHORT = "rise_and_fall_with_ties"
LONG = "tenths_with_ties_cycle"
RISING = "two_values_rising"
LEAST = "two_zeros_then_the_least_value"
LEAST_SQUARE = "the_least_value_with_a_square_then_zero"
TIED_PEAK = "quarters_ending_at_a_tied_peak"
CYCLE_PEAK = "tenths_cycle_ending_at_its_peak"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["1", "0.25", "2", "4", "4", "2", "0.25", "1.5", "1"], [], 0),
    LONG: ([], ["0.3", "0.1", "0.7", "0.9", "0.9", "0.2", "0.1", "0.6"], 125),
    RISING: (["0.5", "1.5"], [], 0),
    LEAST: (["0", "0", repr(sys.float_info.min)], [], 0),
    LEAST_SQUARE: ([repr(float.fromhex("0x1p-537")), "0"], [], 0),
    TIED_PEAK: (["1", "0.25", "3", "0.5", "2", "3"], [], 0),
    CYCLE_PEAK: ([], ["0.3", "0.2", "0.7", "0.1", "0.6", "0.4", "0.5", "0.95"], 125),
}
SAMPLE_RATE = 44100.0
# What a record varies and its series, for each feature without a setting
PLAIN = {
    "temporal_centroid": [
        ("nothing", POSITIVE),
        ("sign", SIGNED),
        ("constant", CONSTANT),
        ("count_small", SHORT),
        ("count_small", LONG),
        ("count_least", RISING),
        ("count_large", LARGE),
        ("level_up", SCALED_UP),
        ("level_down", SCALED_DOWN),
        ("threshold", LEAST),
    ],
    "max_position": [
        ("nothing", POSITIVE),
        ("sign", SIGNED),
        ("constant", CONSTANT),
        ("count_small", SHORT),
        ("count_small", LONG),
        ("count_least", TWO_VALUES),
        ("count_large", LARGE),
        ("level_up", SCALED_UP),
        ("level_down", SCALED_DOWN),
    ],
    "peak_asymmetry": [
        ("nothing", POSITIVE),
        ("sign", SIGNED),
        ("constant", CONSTANT),
        ("count_small", SHORT),
        ("count_small", LONG),
        ("count_least", ONE_VALUE),
        ("count_large", LARGE),
        ("level_up", SCALED_UP),
        ("level_down", SCALED_DOWN),
        ("threshold", LEAST_SQUARE),
    ],
}
PLAIN["min_position"] = PLAIN["max_position"]
# What a record of `time_reversal_asymmetry` varies, its series and its lag
REVERSALS = [
    ("nothing", POSITIVE, 1),
    ("sign", SIGNED, 1),
    ("constant", CONSTANT, 1),
    ("count_small", SHORT, 1),
    ("count_least", TWO_VALUES, 1),
    ("count_large", LARGE, 1),
    ("level_up", SCALED_UP, 1),
    ("level_down", SCALED_DOWN, 1),
    ("setting", LONG, 3),
]
# What a record of `attack_time` varies, its series, its sample rate and its two fractions
ATTACKS = [
    ("nothing", POSITIVE, SAMPLE_RATE, 0.2, 0.9),
    ("sign", SIGNED, SAMPLE_RATE, 0.2, 0.9),
    ("constant", CONSTANT, SAMPLE_RATE, 0.2, 0.9),
    ("count_small", LONG, SAMPLE_RATE, 0.2, 0.9),
    ("count_least", ONE_VALUE, SAMPLE_RATE, 0.2, 0.9),
    ("count_large", LARGE, SAMPLE_RATE, 0.2, 0.9),
    ("level_up", SCALED_UP, SAMPLE_RATE, 0.2, 0.9),
    ("level_down", SCALED_DOWN, SAMPLE_RATE, 0.2, 0.9),
    ("threshold", SHORT, 16.0, 0.25, 1.0),
    ("threshold", LEAST, SAMPLE_RATE, 0.2, 0.9),
    ("start", POSITIVE, SAMPLE_RATE, 0.0, 0.9),
    ("start", POSITIVE, SAMPLE_RATE, 0.5, 0.9),
    ("start", POSITIVE, SAMPLE_RATE, 1.0, 0.9),
    ("stop", POSITIVE, SAMPLE_RATE, 0.2, 0.0),
    ("stop", POSITIVE, SAMPLE_RATE, 0.2, 0.5),
    ("stop", POSITIVE, SAMPLE_RATE, 0.2, 1.0),
]
# What a record of `decay_time` varies, its series, its sample rate and its fraction
DECAY_TIMES = [
    ("nothing", POSITIVE, SAMPLE_RATE, 0.4),
    ("sign", SIGNED, SAMPLE_RATE, 0.4),
    ("constant", CONSTANT, SAMPLE_RATE, 0.4),
    ("count_small", LONG, SAMPLE_RATE, 0.4),
    ("count_least", ONE_VALUE, SAMPLE_RATE, 0.4),
    ("count_large", LARGE, SAMPLE_RATE, 0.4),
    ("level_up", SCALED_UP, SAMPLE_RATE, 0.4),
    ("level_down", SCALED_DOWN, SAMPLE_RATE, 0.4),
    ("threshold", SHORT, 16.0, 0.5),
    ("threshold", LEAST, SAMPLE_RATE, 0.4),
    ("setting", POSITIVE, SAMPLE_RATE, 0.0),
    ("setting", POSITIVE, SAMPLE_RATE, 0.7),
    ("setting", POSITIVE, SAMPLE_RATE, 1.0),
]
# What a record of `peak` varies, its series, which ends at its largest value, and its threshold
PEAKS = [
    ("nothing", PEAKED, 0.0),
    ("sign", SIGNED_PEAKED, 0.0),
    ("constant", CONSTANT, 0.0),
    ("count_small", CYCLE_PEAK, 0.0),
    ("count_least", ONE_VALUE, 0.0),
    ("count_large", LARGE_PEAKED, 0.0),
    ("level_up", PEAKED_UP, 0.0),
    ("level_down", PEAKED_DOWN, 0.0),
    ("threshold", TIED_PEAK, 1.375),
    ("setting", CYCLE_PEAK, 0.25),
    ("setting", CYCLE_PEAK, -0.25),
]


# An envelope that rises to its largest value and falls, and the sample rate
# and the threshold of each of its records
ENVELOPE = "envelope_of_12_with_a_bump"
ENVELOPE_VALUES = ["0.2", "0.9", "2.5", "2.0", "1.6", "0.6", "1.3", "1.1", "0.85", "0.7", "0.5", "0.2"]
DECAYS = {"at_8_hz": ("8", "0.25"), "at_44100_hz": ("44100", "0.4")}


def clear_of(threshold, values):
    """Whether no value is within two roundings of the threshold, so that
    the product the library compares with places every value as the exact
    threshold does."""
    return all(abs(value - threshold) > 2 * ROUNDING * threshold for value in values)


def decay_rates(out):
    xs = out.series(ENVELOPE, ENVELOPE_VALUES, [], 0)
    largest = max(xs)
    peak = xs.index(largest)
    logarithms = {}
    for name, (rate, fraction) in DECAYS.items():
        rate, fraction = Fraction(float(rate)), Fraction(float(fraction))
        floor = fraction * largest
        assert clear_of(floor, xs)
        kept = [(Fraction(n) / rate, xs[n]) for n in range(peak, len(xs)) if xs[n] > floor]
        # A value above the threshold after one below it is kept
        assert len(kept) >= 2 and any(xs[n] <= floor < xs[n + 1] for n in range(peak, len(xs) - 1))
        mean_time = sum((time for time, _ in kept), Fraction(0)) / len(kept)
        spread = sum(((time - mean_time) ** 2 for time, _ in kept), Fraction(0))
        terms = [((time - mean_time) / spread, x) for time, x in kept]
        proofs, bounds = [], []
        for _, x in terms:
            # The logarithm of a value is the same in both records
            if x not in logarithms:
                logarithms[x] = out.logarithm(f"decay_rate_logarithm_{len(logarithms)}", x)
            proof, pair = logarithms[x]
            proofs.append(proof)
            bounds.append(pair)
        low, high = Bounds.sum(Bounds.mul(Bounds.exactly(weight), pair) for (weight, _), pair in zip(terms, bounds))
        with localcontext() as context:
            context.prec = 60
            value = sum(
                Decimal(weight.numerator) / Decimal(weight.denominator) * (Decimal(x.numerator) / Decimal(x.denominator)).ln()
                for weight, x in terms
            )
        expected = float(value)
        bound = half_unit(expected)
        assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
        # The library's expressions, in its order
        mean_time = mean_log = Carried(0)
        for n in range(peak, len(xs)):
            if xs[n] > floor:
                mean_time = mean_time + Carried(n) / rate
                mean_log = mean_log + logarithm_of(xs[n])
        mean_time = mean_time / len(kept)
        mean_log = mean_log / len(kept)
        covariance = variance = Carried(0)
        for n in range(peak, len(xs)):
            if xs[n] > floor:
                offset = Carried(n) / rate - mean_time
                covariance = covariance + offset * (logarithm_of(xs[n]) - mean_log)
                variance = variance + offset * offset
        library = covariance / variance
        assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
        roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * abs(Fraction(expected))))
        gathered = " ".join(f"(.cons {proof}" for proof in proofs) + " .nil" + ")" * len(proofs)
        listed = ", ".join(f"({lean(weight)}, {lean(x)})" for weight, x in terms)
        theorem = (
            f"|decayRate ({ENVELOPE}.map (↑) : List ℝ) {cast(rate)} {cast(fraction)} - {cast(expected)}| ≤ "
            f"{cast(bound)} :=\n"
            f"  decayRate_within\n"
            f"    (terms := [{listed}])\n"
            f"    (bounds := [{', '.join(Bounds.lean(pair) for pair in bounds)}])\n"
            f"    {DECIDE}\n    {gathered}\n    {DECIDE}"
        )
        reason = (
            f"at most {roundings} times the rounding of the result: no value is within two roundings of the "
            f"threshold, so the library keeps the values that the definition keeps, and its expressions are "
            f"carried from them through each quotient, sum, difference, product and logarithm; a call of log is "
            f"taken as within two units in the last place of the logarithm, which is 4 roundings (an assumption: "
            f"the largest known errors of log in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
            f"hal-03141101, are 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 for Microsoft's, "
            f"and no library promises a bound)"
        )
        out.add(
            "decay_rate",
            ENVELOPE,
            theorem,
            expected,
            True,
            {"sample_rate": float(rate), "threshold": float(fraction)},
            roundings,
            reason,
            False,
            name=f"decay_rate_{name}_{ENVELOPE}",
        )


def data(series):
    return f"({series}.map (↑) : List ℝ)"


def quarters(xs):
    """Whether every value is a multiple of 1/4."""
    return all((4 * value).denominator == 1 for value in xs)


def placed(fraction, largest, xs):
    """Whether the library places every value against the fraction of the
    largest as the definition does: the product is a double, or no value is
    within two roundings of it."""
    threshold = Fraction(fraction) * largest
    return float(fraction) * float(largest) == threshold or clear_of(threshold, xs)


def temporal_centroid(out, series, xs):
    n = len(xs)
    moment = sum(index * x for index, x in enumerate(xs))
    centroid = moment / ((n - 1) * sum(xs))
    # The library's expressions, in its order
    weight = carried = Carried(0)
    for index, x in enumerate(xs):
        weight = weight + x
        carried = carried + Carried(index) * x
    assert weight.exact - weight.bound > 0
    library = carried / weight / (n - 1)
    assert library.exact == centroid
    roundings = 0 if library.bound == 0 else math.ceil(library.bound / (ROUNDING * abs(centroid)))
    assert library.bound > 0 or is_double(centroid)
    out.rational(
        "temporal_centroid",
        series,
        f"temporalCentroid {data(series)}",
        "temporalCentroid_cast _",
        centroid,
        roundings,
        "each product of a value and its index, each addition of those products and of the values, in the "
        "library's order, and each of the two divisions gives a double"
        if roundings == 0
        else f"at most {roundings} times the rounding of the result: the library's expressions carried from "
        "the values, each with its bound, through the product of every value and its index, the additions of "
        "those products and of the values in its order, the division by the sum and the division by N - 1",
    )


def position(out, feature, series, xs):
    definition, extreme = {"max_position": ("maxPosition", max), "min_position": ("minPosition", min)}[feature]
    n = len(xs)
    index = xs.index(extreme(xs))
    place = Fraction(index, n - 1)
    exact = is_double(place)
    # The index is found by comparing, so only its division can round
    out.rational(
        feature,
        series,
        f"{definition} {data(series)}",
        f"{definition}_eq_of_rat (k := {index}) (q := {lean(xs[index])}) {DECIDE} {DECIDE} {DECIDE}",
        place,
        0 if exact else 1,
        "the index is a whole number, and its division by N - 1 gives the quotient itself, which is a double"
        if exact
        else "the division of the index, a whole number, by N - 1",
    )


def peak_asymmetry(out, series, xs):
    n = len(xs)
    peak = xs.index(max(xs))
    # The library's expressions, in its order
    before = after = Carried(0)
    for x in xs[: peak + 1]:
        before = before + Carried(x) * x
    for x in xs[peak:]:
        after = after + Carried(x) * x
    assert before.exact - before.bound > 0
    library = after / before
    ratio = sum(x**2 for x in xs[peak:]) / sum(x**2 for x in xs[: peak + 1])
    assert library.exact == ratio
    exact = before.bound == 0 and after.bound == 0
    out.rational(
        "peak_asymmetry",
        series,
        f"peakAsymmetry {data(series)}",
        f"peakAsymmetry_eq_of_rat (k := {peak}) (q := {lean(xs[peak])}) {DECIDE} {DECIDE} {DECIDE}",
        ratio,
        (0 if is_double(ratio) else 1) if exact else n + 2,
        ("the division gives a double" if is_double(ratio) else "the division")
        + "; each square and each addition, in the library's order, gives a double"
        if exact
        else "the square of every value; the additions of the squares from the peak on, one fewer than those "
        "squares, in any order, and of the squares up to the peak likewise; the division",
    )


def time_reversal_asymmetry(out, series, xs, lag):
    n = len(xs)
    terms = [b * a * (b - a) for a, b in zip(xs, xs[lag:])]
    asymmetry = sum(terms) / (n - lag)
    # The library's expressions, in its order: a pair of equal values adds nothing
    total = Carried(0)
    for a, b in zip(xs, xs[lag:]):
        if b != a:
            total = total + Carried(b) * a * (Carried(b) - a)
    library = total / (n - lag)
    assert library.exact == asymmetry
    exact = library.bound == 0
    assert exact or asymmetry != 0
    # The terms have both signs: a bound on the rounding of their sum is
    # relative to the sum of their magnitudes, which is larger than the
    # result by the factor the reason states
    factor = Fraction(0) if exact else sum(abs(term) for term in terms) / abs(sum(terms))
    roundings = 0 if exact else math.ceil(library.bound / (ROUNDING * abs(asymmetry)))
    out.rational(
        "time_reversal_asymmetry",
        series,
        f"timeReversalAsymmetry {data(series)} {lag}",
        "timeReversalAsymmetry_cast _ _",
        asymmetry,
        roundings,
        "each difference, each product and each addition, in the library's order, and the division by the count "
        "of the pairs gives a double"
        if exact
        else f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
        "values, each with its bound, through the difference of the two values of a pair, their product, the "
        "product of the two results, the additions of the terms in its order and the division by the count of "
        f"the pairs; the magnitudes of the terms sum to {rounded_up(factor)} times the magnitude of their sum",
        {"lag": lag},
    )


def attack_time(out, series, xs, rate, start, stop, name):
    n = len(xs)
    largest = max(xs)
    low, high = Fraction(start) * largest, Fraction(stop) * largest
    assert largest > 0 and placed(start, largest, xs) and placed(stop, largest, xs)
    first = next(index for index in range(n) if xs[index] >= low)
    count = next(index for index in range(first, n) if xs[index] >= high) - first
    attack = Fraction(count) / Fraction(rate)
    exact = is_double(attack)
    out.rational(
        "attack_time",
        series,
        f"attackTime {data(series)} {cast(rate)} {cast(start)} {cast(stop)}",
        "attackTime_cast _ _ _ _",
        attack,
        0 if exact else 1,
        "the library places every value against the two fractions of the largest value as the definition does: "
        "each product is a double, or no value is within two roundings of it; the division of the count by the "
        "sample rate" + (" gives the quotient itself, which is a double" if exact else ""),
        {"sample_rate": rate, "start": start, "stop": stop},
        name=name,
    )


def decay_time(out, series, xs, rate, fraction, name):
    n = len(xs)
    largest = max(xs)
    peak = xs.index(largest)
    floor = Fraction(fraction) * largest
    assert largest > 0 and placed(fraction, largest, xs)
    fallen = next((index for index in range(peak, n) if xs[index] <= floor), n - 1) - peak
    decay = Fraction(fallen) / Fraction(rate)
    exact = is_double(decay)
    out.rational(
        "decay_time",
        series,
        f"decayTime {data(series)} {cast(rate)} {cast(fraction)}",
        "decayTime_cast _ _ _",
        decay,
        0 if exact else 1,
        "the library places every value against the fraction of the largest value as the definition does: the "
        "product is a double, or no value is within two roundings of it; the division of the count by the sample "
        "rate" + (" gives the quotient itself, which is a double" if exact else ""),
        {"sample_rate": rate, "threshold": fraction},
        name=name,
    )


def peak(out, series, xs, threshold, name):
    n = len(xs)
    last = xs[-1]
    level = sum(xs) / n + Fraction(threshold)
    assert last == max(xs) and last >= level
    exact = last == level
    if exact:
        # The sum, the mean and its sum with the threshold are doubles
        assert quarters(xs) and is_double(sum(xs) / n) and is_double(level)
    else:
        assert last - level > (n + 2) * ROUNDING * (sum(abs(x) for x in xs) / n + abs(Fraction(threshold)))
    out.member(
        "peak",
        series,
        f"peak {data(series)} {cast(threshold)}",
        f"peak_eq_of_rat {DECIDE} {DECIDE} {DECIDE}",
        last,
        "the result is the last value; every value is a multiple of 1/4 and their mean is a double, as is "
        "its sum with the threshold, which is the last value, so the library compares as the definition does"
        if exact
        else "the result is the last value, which is above the mean and the threshold by more than the "
        "rounding of the N - 1 additions of the values, the division and the addition of the threshold, so "
        "the library compares as the definition does",
        {"threshold": threshold},
        name=name,
    )


def main():
    out = Certificates()
    doubles = {}

    def values(series):
        if series not in doubles:
            own = series in SERIES
            doubles[series] = out.series(series, *SERIES[series]) if own else out.shared(series, *SHARED[series])
        return doubles[series]

    def named(feature, series, seen, suffix):
        """The name of the theorem where the feature has a record of the
        series already."""
        name = f"{feature}_{series}{suffix}" if (feature, series) in seen else None
        seen.add((feature, series))
        return name

    def decimal(fraction):
        return repr(fraction).replace(".", "_").replace("-", "minus_")

    for series in (SHORT, LONG):
        values(series)
    assert quarters(doubles[SHORT])
    for feature in ("temporal_centroid", "max_position", "min_position", "peak_asymmetry"):
        for varies, series in PLAIN[feature]:
            with out.varying(varies):
                if feature == "temporal_centroid":
                    temporal_centroid(out, series, values(series))
                elif feature == "peak_asymmetry":
                    peak_asymmetry(out, series, values(series))
                else:
                    position(out, feature, series, values(series))
    for varies, series, lag in REVERSALS:
        with out.varying(varies, "lag" if varies == "setting" else None):
            time_reversal_asymmetry(out, series, values(series), lag)
    seen = set()
    for varies, series, rate, start, stop in ATTACKS:
        setting = varies if varies in ("start", "stop") else None
        suffix = f"_at_{setting}_{decimal({'start': start, 'stop': stop}[setting])}" if setting else ""
        with out.varying("setting" if setting else varies, setting):
            attack_time(out, series, values(series), rate, start, stop, named("attack_time", series, seen, suffix))
    for varies, series, rate, fraction in DECAY_TIMES:
        suffix = f"_at_threshold_{decimal(fraction)}"
        with out.varying(varies, "threshold" if varies == "setting" else None):
            decay_time(out, series, values(series), rate, fraction, named("decay_time", series, seen, suffix))
    for varies, series, threshold in PEAKS:
        suffix = f"_at_threshold_{decimal(threshold)}"
        with out.varying(varies, "threshold" if varies == "setting" else None):
            peak(out, series, values(series), threshold, named("peak", series, seen, suffix))

    decay_rates(out)
    out.store("temporal", "Temporal", ["Temporal", "Interval"], "the features of the shape of a series over time")


if __name__ == "__main__":
    main()
