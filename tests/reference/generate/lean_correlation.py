# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes pairs of frames, the correlation of some of them, the correlation
at every lag of two, the lag of the largest correlation of two, and a
theorem for every one of those values and lists of values that Lean checks.

usage: lean_correlation.py

The series of this script go to ../series, the values to
../values/lean_correlation.json and the theorems to
spec/XtractSpec/Records/Correlation.lean. A series is two frames, the first
and then the second. It is stored in decimal, as a prefix and a cycle that
follows it a number of times, and the correlation is that of the doubles
nearest its values, which is what the library is given: the theorems state
each double as a fraction. A theorem says that an expected value is within
half a unit in its last place of the value of the feature's definition. This
script only proposes the values; run `lake build` in spec to have them
checked.

The correlation has a record at each series that lean_series.py writes at
1024 and 4096 values, taken as two frames: the record that varies nothing,
one of both signs, one at 4096 values and one at each level. The series of
this script are short. The first pair has two frames of four multiples of
1/2 whose means are whole numbers, on which the library's sums are exact,
and a correlation above zero. The second has two frames of 500 values, a
cycle of eight that the second frame starts half way through, and a
correlation below zero. Two more have a record of each feature: two frames
of two values, the least count, whose correlation is -1, and the first pair
with its first frame at 2^-1022 times its level, where its first value is
the least positive normal double, which states the threshold of a level.

The correlation at every lag and the lag of the largest have a record at
each series that lean_series.py writes at 256 values: the record that varies
nothing, one of both signs, and one at each level, which the level law of
the feature gives from the first. The correlation at every lag has one at
the first pair as well, and one at a third pair, two frames of 20 of the
values of the second, whose result is nearly as long as its data.

The last two are for the lag of the largest correlation alone. One has two
frames of eight whole numbers with a period of four, the second a quarter of
the period behind the first, so that the correlation is as large two lags
below zero as two above, and the library's arithmetic is exact up to the
division that every lag shares. The other has two frames of 52 values with a
period of seven, the second three values ahead of the first.
"""

import math
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    Carried,
    Certificates,
    cast,
    from_the_mean,
    half_unit,
    nearest_root,
    pairs,
    stated_signed_roots,
)

from lean_series import LARGE, POSITIVE, POSITIVE_256, SCALE, SCALED_DOWN, SCALED_DOWN_256, SCALED_UP
from lean_series import SCALED_UP_256, SIGNED, SIGNED_256
from lean_series import SERIES as SHARED

SHORT = "two_frames_of_4_with_whole_means"
LONG = "two_frames_of_500_for_correlation"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["1", "2", "3", "6"] + ["2.5", "0.5", "1", "4"], [], 0),
    LONG: ([], ["0.3", "0.8", "0.15", "0.55", "0.95", "0.2", "0.65", "0.05"], 125),
}
LEAST = "two_frames_of_2"
LEAST_LEVEL = "two_frames_of_4_with_the_first_at_the_least_normal_level"
# The series of the correlation alone. The first frame of the second is that
# of the first series of all at 2^-1022 times its level
PEARSON_ALONE = {
    LEAST: (["1", "2.5", "3", "0.5"], [], 0),
    LEAST_LEVEL: ([repr(math.ldexp(float(x), -1022)) for x in SERIES[SHORT][0][:4]] + SERIES[SHORT][0][4:], [], 0),
}
VARIES = {SHORT: "count_small", LONG: "count_small", LEAST: "count_least", LEAST_LEVEL: "threshold"}
# What the record of the correlation at a series of lean_series.py varies
VARIATIONS = {
    POSITIVE: "nothing",
    SIGNED: "sign",
    LARGE: "count_large",
    SCALED_UP: "level_up",
    SCALED_DOWN: "level_down",
}
# What the records of the correlation at every lag and of the lag of the
# largest vary at a series of lean_series.py of 256 values, and the level of
# those that are the first times a power of two
LAG_VARIATIONS = {POSITIVE_256: "nothing", SIGNED_256: "sign"}
LAG_LEVELS = {
    SCALED_UP_256: ("level_up", Fraction(2) ** SCALE),
    SCALED_DOWN_256: ("level_down", Fraction(1, 2**SCALE)),
}
TIED = "two_frames_of_8_with_equal_lags"
SEVENS = ["0.3", "0.8", "0.15", "0.55", "0.95", "0.2", "0.65"]
AHEAD = "two_frames_of_52_three_apart"
LAGS = {
    TIED: (["1", "3", "2", "0", "1", "3", "2", "0"] + ["2", "0", "1", "3", "2", "0", "1", "3"], [], 0),
    AHEAD: (SEVENS[1:], SEVENS, 14),
}
LAGGED = "two_frames_of_20_for_correlation"
LAGGED_SERIES = ([], SERIES[LONG][1], 5)


def scaled(differences):
    """The differences of a frame from its mean times the power of two that
    the library multiplies them by, and that power: the one that brings the
    largest difference into [0.5, 1), or 2^1021 where the largest is below
    2^-1022. The multiplication is exact."""
    largest = max(differences, key=lambda difference: abs(difference.exact))
    exponent = largest.exact.numerator.bit_length() - largest.exact.denominator.bit_length()
    while abs(largest.exact) >= Fraction(2) ** exponent:
        exponent += 1
    while abs(largest.exact) < Fraction(2) ** (exponent - 1):
        exponent -= 1
    # The library's largest difference, which is a rounded one, has the
    # exponent of the exact one
    assert abs(largest.exact) - largest.bound >= Fraction(2) ** (exponent - 1)
    assert all(abs(difference.exact) + difference.bound < Fraction(2) ** exponent for difference in differences)
    scale = Fraction(2) ** -max(exponent, -1021)
    return [Carried(difference.exact * scale, difference.bound * scale) for difference in differences], scale


def over(value, scale):
    """A sum of the library's over the power of two that its terms were
    multiplied by, which is the sum at the level of the frames."""
    return Carried(value.exact / scale, value.bound / scale)


def scales(first, second):
    """The product of the powers of two that the library multiplies the
    differences of the two frames by."""
    product = Fraction(1)
    for frame in (first, second):
        product *= scaled(from_the_mean(frame))[1]
    return product


def lagged_sums_as_the_library(first, second):
    """The sum of the products of the differences of two frames from their
    means at each lag, by the library's operations in its order, over the
    powers of two that the library multiplies the differences by."""

    count = len(first)
    of_first, scale_first = scaled(from_the_mean(first))
    of_second, scale_second = scaled(from_the_mean(second))
    sums = []
    for lag in range(-(count - 1), count):
        total = Carried(0)
        for n in range(max(0, -lag), min(count, count - lag)):
            total = total + of_first[n + lag] * of_second[n]
        sums.append(over(total, scale_first * scale_second))
    return sums


def sums_as_the_library(first, second):
    """The sum of the products of the differences of two frames from their
    means, and the sum of the squares of those of each, by the library's
    operations in its order, over the powers of two that the library
    multiplies the differences by."""

    def squares(differences):
        total = Carried(0)
        for difference in differences:
            total = total + difference * difference
        return total

    of_first, scale_first = scaled(from_the_mean(first))
    of_second, scale_second = scaled(from_the_mean(second))
    products = Carried(0)
    for a, b in zip(of_first, of_second):
        products = products + a * b
    return (
        over(products, scale_first * scale_second),
        over(squares(of_first), scale_first**2),
        over(squares(of_second), scale_second**2),
    )


def data(series):
    """The series as a list of real numbers in Lean."""
    return f"({series}.map (↑) : List ℝ)"


def pearson(out, series, xs):
    """Adds the record of the correlation of the two frames of the series,
    and returns the sum of the products of their differences from their
    means and whether the library's three sums are exact."""
    half = len(xs) // 2
    first, second = xs[:half], xs[half:]
    mean_first, mean_second = sum(first) / half, sum(second) / half
    products = sum((a - mean_first) * (b - mean_second) for a, b in zip(first, second))
    squares = [sum((a - mean_first) ** 2 for a in first), sum((b - mean_second) ** 2 for b in second)]
    carried = sums_as_the_library([Carried(x) for x in first], [Carried(x) for x in second])
    assert [value.exact for value in carried] == [products] + squares
    sign = 1 if products >= 0 else -1
    square = products**2 / (squares[0] * squares[1])
    expected = sign * nearest_root(square)
    # The quotient moves by what its sums move, and the square root of a sum by no more than the sum
    moved = [value.bound / abs(value.exact) for value in carried]
    of_sums = math.ceil(((1 + moved[0]) / ((1 - moved[1]) * (1 - moved[2])) - 1) / ROUNDING)
    # Two frames of two values have a correlation of 1 or -1, which the
    # library limits its quotient to. Any other is well inside that range
    whole = Fraction(expected) ** 2 == square
    assert whole == (half == 2) and (whole or abs(expected) < 0.99)
    theorem = (
        f"|pearsonCorrelation {data(series)} - {cast(expected)}| ≤ {cast(half_unit(expected))} :=\n"
        f"  pearsonCorrelation_within_of_rat {' '.join([DECIDE] * 7)}"
    )
    out.add(
        "pearson_correlation",
        series,
        theorem,
        expected,
        True,
        None,
        of_sums + 4,
        "the two square roots, their product and the division; each difference, each product and each "
        "addition of the library's on the way to its three sums is exact"
        if of_sums == 0
        else "the rounding of each of the library's operations on the way to its three sums, carried "
        f"through them from the exact values, moves the quotient by at most {of_sums} times its rounding; "
        "the two square roots, their product and the division",
        whole,
    )
    return products, of_sums == 0


def frames(xs):
    """The two frames of a series."""
    half = len(xs) // 2
    return xs[:half], xs[half:]


def lagged_products(first, second):
    """The sum of the products of the differences of two frames from their
    means at each lag."""
    half = len(first)
    mean_first, mean_second = sum(first) / half, sum(second) / half
    return [
        sum((first[n + lag] - mean_first) * (second[n] - mean_second) for n in range(max(0, -lag), min(half, half - lag)))
        for lag in range(-(half - 1), half)
    ]


def correlations(out, series, xs, named=False):
    """Adds the record of the correlation of the two frames of the series
    at every lag, and returns whether the library's sums are exact. `named`
    gives the list of the theorem a name, for the records at a level of
    this one."""
    first, second = frames(xs)
    half = len(first)
    mean_first, mean_second = sum(first) / half, sum(second) / half
    squares = [sum((a - mean_first) ** 2 for a in first), sum((b - mean_second) ** 2 for b in second)]
    products = lagged_products(first, second)
    carried = lagged_sums_as_the_library([Carried(x) for x in first], [Carried(x) for x in second])
    assert [value.exact for value in carried] == products
    signed = [(1 if value >= 0 else -1, value**2 / (squares[0] * squares[1])) for value in products]
    expected, bounds = stated_signed_roots(signed)
    largest = max(abs(value) for value in expected)
    # Two frames of two values have a correlation of 1 or -1 at a lag of
    # zero, which the library limits its quotient to. Any other is well
    # inside that range, and the correlations have both signs
    assert min(expected) < 0 < max(expected) and (largest == 1) == (half == 2) and (half == 2 or largest < 0.99)
    _, spread_first, spread_second = sums_as_the_library([Carried(x) for x in first], [Carried(x) for x in second])
    assert [spread_first.exact, spread_second.exact] == squares
    # A quotient moves by what its sum moves over the divisor, and by what the two sums under the
    # square roots move, each root by no more than its sum
    gain = 1 / ((1 - spread_first.bound / squares[0]) * (1 - spread_second.bound / squares[1]))
    # The library's divisor is of the sums of its scaled differences
    scale = scales(first, second)
    divisor = Fraction(nearest_root(squares[0] * squares[1] * scale**2)) / scale * (1 - 2 * ROUNDING)
    of_sums = math.ceil(
        max(
            gain * value.bound / divisor + abs(Fraction(correlation)) * (gain - 1)
            for value, correlation in zip(carried, expected)
        )
        / (ROUNDING * Fraction(largest))
    )
    out.each(
        "normalised_cross_correlation",
        series,
        f"normalisedCrossCorrelation {data(series)}",
        f"normalisedCrossCorrelation_within {' '.join([DECIDE] * 4)}",
        (expected, bounds),
        of_sums + 4,
        "the two square roots, their product and the division; each difference, each product and each addition "
        "of the library's on the way to its sums is exact"
        if of_sums == 0
        else "the rounding of each of the library's operations on the way to its sums, carried through "
        f"them from the exact values, moves a quotient by at most {of_sums} times the rounding of the "
        "largest; the two square roots, their product and the division",
        None,
        None,
        False,
        named,
    )
    return of_sums == 0


def lag_of_the_largest(out, series, xs):
    """Adds the record of the lag of the largest correlation of the two
    frames of the series, and returns the whole lag that the search finds
    and whether another lag has a correlation as large."""
    first, second = frames(xs)
    half = len(first)
    products = lagged_products(first, second)
    # The search of the library: outward from a lag of zero, the lag below zero first
    best = half - 1
    for distance in range(1, half):
        for index in (half - 1 - distance, half - 1 + distance):
            if products[index] > products[best]:
                best = index
    lag = best - (half - 1)
    carried = lagged_sums_as_the_library([Carried(x) for x in first], [Carried(x) for x in second])
    others = [value for index, value in enumerate(products) if index != best]
    tied = products[best] in others
    if tied:
        # As large at the opposite lag, and every sum is exact, so the library's quotients are equal too
        assert lag < 0 and products[half - 1 - lag] == products[best]
        assert all(value.bound == 0 for value in carried)
        found = (
            "the correlation is as large at the opposite lag, and each sum of the library's is exact, so its "
            "two quotients are equal and it keeps the lag below zero as the definition does"
        )
    else:
        # Larger than at any other lag by far more than the rounding of the library's sums
        assert all(products[best] - value > Fraction(1, 1000) * products[best] for value in others)
        found = (
            "the sum of the products at the whole lag is above the sum at any other by more than a thousandth "
            "of itself, which is far more than the rounding of the library's sums"
        )
    value, roundings = Fraction(lag), 0
    if 0 < best < len(products) - 1:
        # The divisor that every quotient shares leaves the vertex where it is, so each is
        # taken here as its sum over the largest, rounded once by the library's division
        below, middle, above = (
            Carried(
                carried[index].exact / products[best],
                (carried[index].bound + ROUNDING * (abs(carried[index].exact) + carried[index].bound)) / products[best],
            )
            for index in (best - 1, best, best + 1)
        )
        below, above = below - middle, above - middle
        moved = Carried(lag) + Fraction(1, 2) * (below - above) / (below + above)
        value = moved.exact
        roundings = math.ceil(moved.bound / (ROUNDING * abs(value)))
        found += (
            "; the rounding of the three quotients and of each operation on the way to the vertex of their "
            f"parabola, carried through them from the exact values, moves the lag by at most {roundings} times "
            "its rounding"
        )
    else:
        found += "; the lag is the lowest, which has no neighbour below it and is a whole number"
    out.rational(
        "cross_correlation_lag",
        series,
        f"crossCorrelationLag {data(series)}",
        f"crossCorrelationLag_eq_of_rat {best} {' '.join([DECIDE] * 4)}",
        value,
        roundings,
        found,
    )
    return lag, tied


def lag_at_a_level(out, series, level):
    """Adds the record of the lag of the largest correlation at a series
    that is the first of 256 values times `level`, a power of two: by the
    level law of the feature it is the lag of that series, and the library
    scales every difference by a power of two, so it rounds as it does
    there."""
    rewrite = "map_cast_times" if level > 1 else "map_cast_over"
    base = f"cross_correlation_lag_{POSITIVE_256}"
    of = next(record for record in out.records if record["call"].endswith(f".{base}"))
    (lag,) = of["expected"]
    name = f"cross_correlation_lag_{series}"
    out.blocks.append(
        f"theorem {name} :\n    |crossCorrelationLag {data(series)} - {cast(lag)}| ≤ {cast(half_unit(lag))} :=\n"
        f"  by rw [{series}, {rewrite}, crossCorrelationLag_level _ (by norm_num)]; exact {base}\n"
    )
    out.record("cross_correlation_lag", series, name, of["expected"], True, None, of["tolerance"])


def main():
    out = Certificates()

    for series, varies in VARIATIONS.items():
        with out.varying(varies):
            pearson(out, series, out.shared(series, *SHARED[series]))
    for series, (prefix, cycle, repeats) in {**SERIES, **PEARSON_ALONE}.items():
        with out.varying(VARIES[series]):
            products, sums_are_exact = pearson(out, series, out.series(series, prefix, cycle, repeats))
        assert sums_are_exact == (series != LONG) and (products > 0) == (series in (SHORT, LEAST_LEVEL))

    doubles = {LAGGED: out.series(LAGGED, *LAGGED_SERIES)}
    doubles.update({series: out.series(series, *of) for series, of in LAGS.items()})
    for series in (SHORT, LEAST, LEAST_LEVEL):
        prefix, cycle, repeats = {**SERIES, **PEARSON_ALONE}[series]
        doubles[series] = [Fraction(float(value)) for value in prefix + cycle * repeats]

    for series, varies in LAG_VARIATIONS.items():
        xs = out.shared(series, *SHARED[series])
        with out.varying(varies):
            exact = correlations(out, series, xs, named=series == POSITIVE_256)
            lag, tied = lag_of_the_largest(out, series, xs)
            assert not exact and lag != 0 and not tied
    for series, (varies, level) in LAG_LEVELS.items():
        out.shared(series, *SHARED[series])
        with out.varying(varies):
            out.level(
                "normalised_cross_correlation",
                series,
                f"normalisedCrossCorrelation {data(series)}",
                "normalisedCrossCorrelation_level _ (by norm_num)",
                f"normalised_cross_correlation_{POSITIVE_256}",
                level,
                0,
            )
            lag_at_a_level(out, series, level)
    with out.varying("count_least"):
        exact = correlations(out, LEAST, doubles[LEAST])
        lag = lag_of_the_largest(out, LEAST, doubles[LEAST])
    assert exact and lag == (-1, True)
    with out.varying("count_small"):
        exact = correlations(out, SHORT, doubles[SHORT]), correlations(out, LAGGED, doubles[LAGGED])
        lags = lag_of_the_largest(out, TIED, doubles[TIED]), lag_of_the_largest(out, AHEAD, doubles[AHEAD])
    assert exact == (True, False) and lags == ((-2, True), (3, False))
    with out.varying("threshold"):
        exact = correlations(out, LEAST_LEVEL, doubles[LEAST_LEVEL])
        lag = lag_of_the_largest(out, LEAST_LEVEL, doubles[LEAST_LEVEL])
    assert exact and lag == (0, False)

    out.store("correlation", "Correlation", ["Correlation"], "the correlation of two frames")


if __name__ == "__main__":
    main()
