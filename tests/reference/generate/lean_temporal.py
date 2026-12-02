# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two series, features of the shape of each over time, and a theorem
for every one of those values that Lean checks.

usage: lean_temporal.py

The series go to ../series, the values to ../values/lean_temporal.json and
the theorems to spec/XtractSpec/Records/Temporal.lean. Each series is stored
in decimal, as a prefix and a cycle that follows it a number of times, and
the features are those of the doubles nearest its values, which is what the
library is given: the theorems state each double as a fraction. A theorem
says that an expected value is the value of the feature's definition, or
within half a unit in its last place of it. This script only proposes the
values; run `lake build` in spec to have them checked.

The first series has nine values that rise and fall. Its largest value is
there twice and so is its smallest, every value is a multiple of 1/4 and
they sum to 16, on which the library's arithmetic is exact. The second
repeats eight values between 0.1 and 0.9, 1000 values in all, with the
largest and the smallest twice in each eight.

`peak` has two series of its own, which end at their largest value. The
first has six multiples of 1/4, its largest value is there twice, and its
mean and the threshold of its record sum to that value. The second repeats
eight values between 0.1 and 0.95, 1000 values in all.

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
    lean,
    logarithm_of,
    rounded_up,
)

SHORT = "rise_and_fall_with_ties"
LONG = "tenths_with_ties_cycle"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["1", "0.25", "2", "4", "4", "2", "0.25", "1.5", "1"], [], 0),
    LONG: ([], ["0.3", "0.1", "0.7", "0.9", "0.9", "0.2", "0.1", "0.6"], 125),
}


# A series that ends at its largest value, and the threshold of its record
PEAKS = {
    "quarters_ending_at_a_tied_peak": ((["1", "0.25", "3", "0.5", "2", "3"], [], 0), 1.375),
    "tenths_cycle_ending_at_its_peak": (([], ["0.3", "0.2", "0.7", "0.1", "0.6", "0.4", "0.5", "0.95"], 125), 0.25),
}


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


def main():
    out = Certificates()
    doubles = {}
    for series, (prefix, cycle, repeats) in SERIES.items():
        doubles[series] = out.series(series, prefix, cycle, repeats)
        # The bound on a sum holds for terms of one sign
        assert all(value > 0 for value in doubles[series])

    def data(series):
        return f"({series}.map (↑) : List ℝ)"

    assert all((4 * value).denominator == 1 for value in doubles[SHORT])
    for series in SERIES:
        xs = doubles[series]
        n = len(xs)
        exact = series == SHORT
        moment = sum(index * x for index, x in enumerate(xs))
        centroid = moment / ((n - 1) * sum(xs))
        if exact:
            # Each of the two divisions has a quotient that is a double
            assert Fraction(float(moment / sum(xs))) == moment / sum(xs)
            assert Fraction(float(centroid)) == centroid
        out.rational(
            "temporal_centroid",
            series,
            f"temporalCentroid {data(series)}",
            "temporalCentroid_cast _",
            centroid,
            0 if exact else 2 * n + 1,
            "every value is a multiple of 1/4, so each product with an index and each addition is exact, and each "
            "of the two divisions gives the quotient itself, which is a double"
            if exact
            else "the product of a value and its index in every term, and the N - 1 additions of those terms, "
            "which are of one sign, in any order; the N - 1 additions of the values, of one sign, in any order; "
            "the division by their sum; the division by N - 1",
        )

        # The index is found by comparing, so only its division can round
        for feature, definition, extreme in (("max_position", "maxPosition", max), ("min_position", "minPosition", min)):
            index = xs.index(extreme(xs))
            position = Fraction(index, n - 1)
            assert index > 0 and (not exact or Fraction(float(position)) == position)
            out.rational(
                feature,
                series,
                f"{definition} {data(series)}",
                f"{definition}_eq_of_rat (k := {index}) (q := {lean(xs[index])}) {DECIDE} {DECIDE} {DECIDE}",
                position,
                0 if exact else 1,
                "the index is a whole number, and its division by N - 1 gives the quotient itself, which is a double"
                if exact
                else "the division of the index, a whole number, by N - 1",
            )

        peak = xs.index(max(xs))
        after = sum(x**2 for x in xs[peak:])
        before = sum(x**2 for x in xs[: peak + 1])
        out.rational(
            "peak_asymmetry",
            series,
            f"peakAsymmetry {data(series)}",
            f"peakAsymmetry_eq_of_rat (k := {peak}) (q := {lean(xs[peak])}) {DECIDE} {DECIDE} {DECIDE}",
            after / before,
            1 if exact else n + 2,
            "the division; every value is a multiple of 1/4, so each square and each addition is exact"
            if exact
            else "the square of every value; the additions of the squares from the peak on, one fewer than those "
            "squares, in any order, and of the squares up to the peak likewise; the division",
        )

        # The terms have both signs: a bound on the rounding of their sum is
        # relative to the sum of their magnitudes, which is larger than the
        # result by the factor the reason states
        lag = 1 if exact else 3
        terms = [b * a * (b - a) for a, b in zip(xs, xs[lag:])]
        asymmetry = sum(terms) / (n - lag)
        factor = sum(abs(term) for term in terms) / abs(sum(terms))
        if exact:
            # Multiples of 1/64 whose magnitudes sum to less than 2^53 of them
            assert 64 * sum(abs(term) for term in terms) < 2**53 and Fraction(float(asymmetry)) == asymmetry
        out.rational(
            "time_reversal_asymmetry",
            series,
            f"timeReversalAsymmetry {data(series)} {lag}",
            "timeReversalAsymmetry_cast _ _",
            asymmetry,
            0 if exact else math.ceil((n - lag + 2) * factor) + 1,
            "every value is a multiple of 1/4, so each difference, each product and each addition, in any order, "
            "is exact, and the division by N - 1 gives the quotient itself, which is a double"
            if exact
            else "the difference of the two values, their product and the product of the two results, in every "
            "term, and the additions of the N - 3 terms, in any order, are N - 1 roundings of a sum of magnitudes "
            f"that is {rounded_up(factor)} times the magnitude of the sum; the division by N - 3",
            {"lag": lag},
        )

        # A fraction of the largest value that is a value of the short
        # series: reaching a threshold includes equalling it
        rate, start, stop = (16.0, 0.25, 1.0) if exact else (44100.0, 0.2, 0.9)
        largest = max(xs)
        low, high = Fraction(start) * largest, Fraction(stop) * largest
        if exact:
            assert Fraction(float(low)) == low and Fraction(float(high)) == high and low in xs
        else:
            assert clear_of(low, xs) and clear_of(high, xs)
        first = next(index for index in range(n) if xs[index] >= low)
        count = next(index for index in range(first, n) if xs[index] >= high) - first
        attack = Fraction(count) / Fraction(rate)
        assert count > 0 and (not exact or Fraction(float(attack)) == attack)
        out.rational(
            "attack_time",
            series,
            f"attackTime {data(series)} {cast(rate)} {cast(start)} {cast(stop)}",
            "attackTime_cast _ _ _ _",
            attack,
            0 if exact else 1,
            "each fraction of the largest value is a double, so the library compares with the thresholds of the "
            "definition, and the division of the count by the sample rate gives the quotient itself, which is a "
            "double"
            if exact
            else "no value is within two roundings of a threshold, so the library places every value as the "
            "definition does; the division of the count by the sample rate",
            {"sample_rate": rate, "start": start, "stop": stop},
        )

        # A fraction of the largest value that is a value of the short
        # series: falling to a threshold includes equalling it
        fraction = 0.5 if exact else 0.4
        floor = Fraction(fraction) * largest
        if exact:
            assert Fraction(float(floor)) == floor and floor in xs[peak:]
        else:
            assert clear_of(floor, xs)
        fallen = next((index for index in range(peak, n) if xs[index] <= floor), n - 1) - peak
        decay = Fraction(fallen) / Fraction(rate)
        assert 0 < fallen < n - 1 - peak and (not exact or Fraction(float(decay)) == decay)
        out.rational(
            "decay_time",
            series,
            f"decayTime {data(series)} {cast(rate)} {cast(fraction)}",
            "decayTime_cast _ _ _",
            decay,
            0 if exact else 1,
            "the fraction of the largest value is a double, so the library compares with the threshold of the "
            "definition, and the division of the count by the sample rate gives the quotient itself, which is a "
            "double"
            if exact
            else "no value is within two roundings of the threshold, so the library places every value as the "
            "definition does; the division of the count by the sample rate",
            {"sample_rate": rate, "threshold": fraction},
        )

    for series, ((prefix, cycle, repeats), threshold) in PEAKS.items():
        xs = out.series(series, prefix, cycle, repeats)
        n = len(xs)
        last = xs[-1]
        level = sum(xs) / n + Fraction(threshold)
        assert last == max(xs) and last >= level
        exact = last == level
        if exact:
            # The sum, the mean and its sum with the threshold are doubles
            assert all((4 * value).denominator == 1 for value in xs)
            assert Fraction(float(sum(xs) / n)) == sum(xs) / n and Fraction(float(level)) == level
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
        )

    decay_rates(out)
    out.store("temporal", "Temporal", ["Temporal", "Interval"], "the features of the shape of a series over time")


if __name__ == "__main__":
    main()
