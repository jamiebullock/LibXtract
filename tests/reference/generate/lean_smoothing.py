# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes series, each of them and of the series that several features share
smoothed by a weighted recursion, and a theorem for every list of those
values that Lean checks.

usage: lean_smoothing.py

The series of this script go to ../series, the values to
../values/lean_smoothing.json and ../values/lean_smoothing_large.json, and
the theorems to spec/XtractSpec/Records/Smoothing.lean and
SmoothingLarge.lean. Each series is stored in decimal, as a prefix and a
cycle that follows it a number of times, and the results are those of the
doubles nearest its values, which is what the library is given: the theorems
state each double as a fraction. A theorem says of each expected value of a
record that it is the value of the feature's definition at its place, or
within half a unit in its last place of it. This script only proposes the
values; run `lake build` in spec to have them checked.

Every feature has a record at each series that lean_series.py writes for
data of any sign, with its default weight or gain: the record that varies
nothing, one at 4096 values, one of both signs, one of a constant, which
gives its one expected value with its count, one at each level, which gives
the power of two that the expected values of the first record are each
times, and one at a series of one value, the least count. A result of the
recursion at 4096 doubles has a denominator of more than 200000 bits. This
script keeps each value as a whole number over a power of two, and a theorem
at one of those series takes the values of the definition from the recursion
in whole numbers.

The first series of this script has nine multiples of 1/4 of both signs with
a zero. It is smoothed with a weight or a gain of 1/4, on which the
library's arithmetic is exact, of 0, the least, and of 1, the greatest. The
second repeats eight values between 0.05 and 0.9 five times, and is smoothed
with the default weight, with a gain of 0.3 and with the default gain.
"""

import math
from fractions import Fraction

from certificates import DECIDE, ROUNDING, UNLIMITED, Certificates, Dyadic, cast, coarser, rounded_up
from lean_series import CONSTANT, LARGE, ONE_VALUE, POSITIVE, SCALE, SCALED_DOWN, SCALED_UP, SIGNED
from lean_series import SERIES as SHARED

SHORT = "quarters_to_smooth"
LONG = "tenths_to_smooth_cycle"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["2", "-1", "0", "3.5", "1", "-2.5", "4", "0.5", "1.5"], [], 0),
    LONG: ([], ["0.6", "0.1", "0.9", "0.3", "0.05", "0.7", "0.2", "0.8"], 5),
}
DEFAULT_WEIGHT = 0.1
DEFAULT_GAIN = 0.5
# What a record at a series of lean_series.py varies, with the default
# weight or gain
VARIATIONS = {
    POSITIVE: "nothing",
    SIGNED: "sign",
    CONSTANT: "constant",
    LARGE: "count_large",
    ONE_VALUE: "count_least",
}
LEVELS = {SCALED_UP: ("level_up", Fraction(2**SCALE)), SCALED_DOWN: ("level_down", Fraction(1, 2**SCALE))}
# The definition of each feature in spec/XtractSpec/Smoothing.lean, its level
# law, the power of the level that its values are times, and its argument
FEATURES = {
    "ewma_average": ("ewmaAverage", "ewmaAverage_level", 1, "weight"),
    "ewma_variance": ("ewmaVariance", "ewmaVariance_level", 2, "weight"),
    "smoothed": ("smoothed", "smoothed_level", 1, "gain"),
}


def all_doubles(values):
    return all(Fraction(float(value)) == value for value in values)


def call(feature, series, setting):
    return f"{FEATURES[feature][0]} ({series}.map (↑) : List ℝ) {cast(setting)}"


def against_largest(errors, values):
    """The most of the errors, in roundings of the largest magnitude among
    the values, which is what the tolerance of a record is relative to, or
    zero where no value is moved."""
    if max(errors) == 0:
        return Fraction(0)
    return max(errors) / (ROUNDING * max(abs(value) for value in values).fraction())


def rounding(exact, moved):
    """The most that the rounding of an operation moves its result, which
    is `exact` at the exact operands and within `moved` of it at the
    library's: nothing where the operands are exact and the result is a
    double, and otherwise in proportion to the largest result."""
    if moved == 0 and Fraction(float(exact)) == exact:
        return Fraction(0)
    return ROUNDING * (exact.above() + moved)


def state(out, feature, series, xs, setting, values, roundings, reason, name, form):
    """Adds the record of a feature at a series. The theorem of a record at
    a series of lean_series.py takes the values from the recursion in whole
    numbers, at doubles that are each a whole number over the power of two
    it names, and that of a record at a series of this script from the
    definition over ℚ. The recursion at more than 1024 values takes more
    steps than Lean allows a declaration by default."""
    definition, _, _, argument = FEATURES[feature]
    record = (feature, series, call(feature, series, setting.fraction()))
    rest = (values, roundings, reason, {argument: float(setting)}, name)
    if series in SHARED:
        lemma = f"{definition}_cast_whole _ _ (2 ^ {max(x.power for x in xs)}) {DECIDE}"
        out.wholes(*record, lemma, *rest, limit=UNLIMITED if len(xs) > 1024 else "", **form)
    else:
        out.vector(*record, f"{definition}_cast _ _", *rest, **form)


def averages_of(xs, weight):
    """The averages of the recursion and the most that the library's is
    from each. A step rounds the difference from the average before it,
    its product with the weight and the sum, and carries what the average
    before it is moved by with the factor 1 - weight."""
    by_weight, kept = abs(weight.fraction()), abs(1 - weight.fraction())
    averages = [xs[0]]
    errors = [Fraction(0)]
    for x in xs[1:]:
        difference = x - averages[-1]
        product = weight * difference
        average = averages[-1] + product
        of_difference = rounding(difference, errors[-1])
        of_product = rounding(product, by_weight * (errors[-1] + of_difference))
        moved = kept * errors[-1] + by_weight * of_difference + of_product
        errors.append(coarser(moved + rounding(average, moved)))
        averages.append(average)
    return averages, errors


def compensated_averages_of(xs, weight):
    """The averages of the recursion as the variance takes them, the most
    that the library's is from each, and the most that each difference
    from the one before is moved by. The library keeps the average as a
    double and the rounding it lost. A step rounds the value less the
    first part, and that less the second, each at the size of the
    difference, and the product with the weight. The sum of the first part
    and that product is split again without loss, and the second part's
    update, and its split from the first part where that is not exact,
    lose a rounding of the second part, which is itself at most a rounding
    of the average."""
    by_weight, kept = abs(weight.fraction()), abs(1 - weight.fraction())
    averages = [xs[0]]
    errors = [Fraction(0)]
    difference_errors = [Fraction(0)]
    low = Fraction(0)
    for x in xs[1:]:
        before, error = averages[-1], errors[-1]
        difference = x - before
        product = weight * difference
        average = before + product
        first_less = rounding(difference, error + low)
        both_less = rounding(difference, error + first_less)
        of_difference = error + first_less + both_less
        of_product = rounding(product, by_weight * of_difference)
        lost = rounding(average, error + low + by_weight * of_difference + of_product)
        updated = low + lost
        of_update = ROUNDING * updated
        of_split = 4 * ROUNDING * (updated + of_update)
        moved = kept * error + by_weight * (first_less + both_less) + of_product + of_update + of_split
        errors.append(coarser(moved))
        difference_errors.append(coarser(of_difference))
        low = coarser(min(updated + of_update, ROUNDING * (average.above() + errors[-1] + updated + of_update)))
        averages.append(average)
    return averages, errors, difference_errors


def average(out, series, xs, weight, name=None, **form):
    """Adds the record of the weighted average of the series."""
    averages, errors = averages_of(xs, weight)
    exact = all_doubles(averages) and all_doubles(weight * (x - before) for x, before in zip(xs[1:], averages))
    bound = Fraction(0) if exact else against_largest(errors, averages)
    reason = (
        "every difference, every product and every average is a double, so each operation is exact"
        if exact
        else "a step rounds the difference from the average before it, the product with the weight and the "
        "sum, and carries the rounding of the average before it with the factor 1 - w; the bound that this "
        f"gives from the exact values is at most {rounded_up(bound)} roundings of the largest result"
    )
    state(out, "ewma_average", series, xs, weight, averages, math.ceil(bound), reason, name, form)
    return exact


def variance(out, series, xs, weight, name=None, **form):
    """Adds the record of the weighted variance of the series. The variance
    takes the difference from the average, kept as two doubles, with what
    it is moved by, and carries its own rounding with the factor
    1 - weight."""
    averages, _, difference_errors = compensated_averages_of(xs, weight)
    by_weight, kept = abs(weight.fraction()), abs(1 - weight.fraction())
    of_kept = rounding(1 - weight, Fraction(0))
    spreads = [Dyadic(0)]
    spread_errors = [Fraction(0)]
    for x, before, of_difference in zip(xs[1:], averages, difference_errors[1:]):
        difference = x - before
        product = weight * difference
        term = product * difference
        total = spreads[-1] + term
        spread = (1 - weight) * total
        moved = by_weight * of_difference
        of_product = moved + rounding(product, moved)
        moved = product.above() * of_difference + difference.above() * of_product + of_product * of_difference
        of_term = moved + rounding(term, moved)
        moved = spread_errors[-1] + of_term
        of_total = moved + rounding(total, moved)
        moved = kept * of_total + total.above() * of_kept + of_kept * of_total
        spread_errors.append(coarser(moved + rounding(spread, moved)))
        spreads.append(spread)

    def operands():
        """Every operand of a step. One less the weight is taken at a
        step, which a series of one value has none of."""
        if len(xs) > 1:
            yield 1 - weight
        for x, before, spread in zip(xs[1:], averages, spreads):
            difference = x - before
            yield difference
            yield weight * difference
            yield weight * difference * difference
            yield spread + weight * difference * difference

    exact = all_doubles(averages) and all_doubles(spreads) and all_doubles(operands())
    bound = Fraction(0) if exact else against_largest(spread_errors, spreads)
    if exact:
        reason = (
            "every difference, every product, every sum and every variance is a double, so each operation is exact"
        )
    elif bound == 0:
        reason = "every difference from the average is zero, so every result is a product with zero"
    else:
        reason = (
            "a step rounds the two subtractions of the average, kept as a double and the rounding it lost, "
            "and its update, the two products of the square of the difference with the weight, the sum, one "
            "less the weight and the last product, and "
            "carries the rounding of the variance before it with the factor 1 - w; the bound that this gives "
            f"from the exact values is at most {rounded_up(bound)} roundings of the largest result"
        )
    state(out, "ewma_variance", series, xs, weight, spreads, math.ceil(bound), reason, name, form)
    return exact


def smooth(out, series, xs, gain, name=None, **form):
    """Adds the record of the series smoothed. The first pass rounds the two
    products, one less the gain and the sum; the second takes the rounding
    of the first with the factor of the gain and carries its own with the
    factor 1 - gain."""
    by_gain, kept = abs(gain.fraction()), abs(1 - gain.fraction())
    of_kept = rounding(1 - gain, Fraction(0))
    mixed = [gain * x + (1 - gain) * y for x, y in zip(xs, xs[1:])] + [xs[-1]]
    mixed_errors = []
    for x, y, u in zip(xs, xs[1:], mixed):
        moved = y.above() * of_kept
        moved = rounding(gain * x, Fraction(0)) + moved + rounding((1 - gain) * y, moved)
        mixed_errors.append(coarser(moved + rounding(u, moved)))
    mixed_errors.append(Fraction(0))
    results = [mixed[0]]
    result_errors = [mixed_errors[0]]
    for u, error in zip(mixed[1:], mixed_errors[1:]):
        before, of_before = results[-1], result_errors[-1]
        result = gain * u + (1 - gain) * before
        of_first = by_gain * error
        of_first += rounding(gain * u, of_first)
        of_second = kept * of_before + before.above() * of_kept + of_kept * of_before
        of_second += rounding((1 - gain) * before, of_second)
        moved = of_first + of_second
        result_errors.append(coarser(moved + rounding(result, moved)))
        results.append(result)

    def operands():
        """Every operand of the two passes. One less the gain is taken at
        a step, which a series of one value has none of."""
        if len(xs) > 1:
            yield 1 - gain
        yield from mixed
        for u, before in zip(mixed[1:], results):
            yield gain * u
            yield (1 - gain) * before
        for x in xs:
            yield gain * x
        for y in xs[1:]:
            yield (1 - gain) * y

    exact = all_doubles(results) and all_doubles(operands())
    bound = Fraction(0) if exact else against_largest(result_errors, results)
    reason = (
        "every product and every sum of the two passes is a double, so each operation is exact"
        if exact
        else "each pass rounds two products, one less the gain and a sum for every value; the second takes "
        "the rounding of the first with the factor of the gain and carries its own with the factor 1 - g; "
        f"the bound that this gives from the exact values is at most {rounded_up(bound)} roundings of the "
        "largest result"
    )
    state(out, "smoothed", series, xs, gain, results, math.ceil(bound), reason, name, form)
    return exact


RECORDS = {"ewma_average": average, "ewma_variance": variance, "smoothed": smooth}
DEFAULTS = {"weight": DEFAULT_WEIGHT, "gain": DEFAULT_GAIN}


def main():
    out, large = Certificates(), Certificates()
    doubles = {series: [Dyadic.of(x) for x in out.series(series, *of)] for series, of in SERIES.items()}

    for feature, (_, law, power, setting) in FEATURES.items():
        record = RECORDS[feature]
        default = Dyadic.of(Fraction(DEFAULTS[setting]))
        for series, varies in VARIATIONS.items():
            into = large if series == LARGE else out
            xs = [Dyadic.of(x) for x in into.shared(series, *SHARED[series])]
            with into.varying(varies):
                exact = record(into, series, xs, default, repeated=series == CONSTANT, named=series == POSITIVE)
            # The seeded values round and a series of one value has nothing to round. One less the default
            # weight is rounded, which a variance of zero is not moved by
            assert exact == (series in (CONSTANT, ONE_VALUE) and (feature, series) != ("ewma_variance", CONSTANT))
        for series, (varies, level) in LEVELS.items():
            out.shared(series, *SHARED[series])
            with out.varying(varies):
                out.level(
                    feature,
                    series,
                    call(feature, series, default.fraction()),
                    law,
                    f"{feature}_{POSITIVE}",
                    level,
                    power,
                    {setting: float(default)},
                )
        with out.varying("count_small"):
            name = f"smoothed_{LONG}_at_the_default_gain" if feature == "smoothed" else None
            exact = record(out, LONG, doubles[LONG], default, name)
            assert not exact
        with out.varying("setting", setting):
            exact = record(out, SHORT, doubles[SHORT], Dyadic.of(Fraction(1, 4)))
            assert exact
            for value in (0, 1):
                name = f"{feature}_{SHORT}_at_a_{setting}_of_{value}"
                exact = record(out, SHORT, doubles[SHORT], Dyadic(value), name)
                assert exact
            if feature == "smoothed":
                exact = record(out, LONG, doubles[LONG], Dyadic.of(Fraction(0.3)))
                assert not exact

    out.store("smoothing", "Smoothing", ["Smoothing"], "the features that smooth a series by a weighted recursion")
    large.store(
        "smoothing_large",
        "SmoothingLarge",
        ["Smoothing"],
        "the features that smooth a series by a weighted recursion at a large count of values",
        script="smoothing",
    )


if __name__ == "__main__":
    main()
