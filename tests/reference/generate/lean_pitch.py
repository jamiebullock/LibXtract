# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes series, the fundamental frequency of each and of series that
several features share, the pitch of three frequencies, and a theorem for
each of those values that Lean checks.

usage: lean_pitch.py

The series of this script go to ../series, the values to
../values/lean_pitch.json and the theorems to
spec/XtractSpec/Records/Pitch.lean. Each series is stored in decimal, as a
prefix and a cycle that follows it a number of times, and the frequency is
that of the doubles nearest its values, which is what the library is given:
the theorems state each double as a fraction. A theorem says of the expected
value of a record that it is within half a unit in its last place of the
value of the feature's definition. This script only proposes the values; run
`lake build` in spec to have them checked.

The fundamental frequency has a record at each series that lean_series.py
writes at 1024 and 4096 values: the record that varies nothing, one of both
signs, one at 4096 values and one at each level. A series of one value
repeated has no result, and nor has a series of fewer than six values.

The first series of this script has sixteen whole numbers with a largest
magnitude of 10 and a period of five, with three values changed. Three
values are beyond 0.8 of the largest magnitude and three within 0.3 of it.
The sum of the distances at a lag of 4 is the first below the sum at a lag
of 1, and the sum at a lag of 5 is lower still, so the result is the first
such lag and not the lag of the smallest sum. The second series has ten
values and then eleven others ninety times, 1000 values in all, and its lag
is 11. The third has six values, the least count with a result, and states
the threshold of one: its sum at a lag of 2 is one unit in its last place
below its sum at a lag of 1, which is 4.5. Two of its values are 0.3 of
the largest magnitude, which the clipping takes to zero.

The pitch is a whole number of cents, and takes a frequency as its argument
and no data. The first frequency is 1000 Hz. The second is within half a
cent below the frequency of 0 cents, the least pitch, and its pitch is 0.
The third is within half a cent above the frequency of 12700 cents, the
greatest, and its pitch is 12700.
"""

import math
from fractions import Fraction

from certificates import DECIDE, ROUNDING, Carried, Certificates, cast, lean
from lean_series import LARGE, POSITIVE, SCALED_DOWN, SCALED_UP, SIGNED
from lean_series import SERIES as SHARED

SHORT = "sixteen_whole_numbers_of_period_5"
LONG = "tenths_of_period_11_cycle"
LEAST = "six_values_with_sums_one_unit_apart"
# A series is a prefix, then a cycle taken a number of times, and with it
# the sample rate
SERIES = {
    SHORT: ((["6", "-5", "-10", "-4", "2", "6", "-5", "-9", "-4", "2", "5", "-5", "-9", "-4", "2", "6"], [], 0), 8000),
    LONG: (
        (
            ["0.3", "-0.2", "0.5", "0.1", "0.7", "-0.4", "0.2", "0.6", "-0.1", "0.4"],
            ["0.1", "0.55", "0.9", "0.65", "0.3", "-0.2", "-0.7", "-0.95", "-0.6", "-0.25", "0.05"],
            90,
        ),
        44100,
    ),
    LEAST: ((["3", "4.5", "3", "4.5", repr(math.nextafter(7.5, 0.0)), "10"], [], 0), 8000),
}
# The sample rate of the series of lean_series.py, and what the record at
# each varies
SAMPLE_RATE = 44100
VARIATIONS = {
    POSITIVE: "nothing",
    SIGNED: "sign",
    LARGE: "count_large",
    SCALED_UP: "level_up",
    SCALED_DOWN: "level_down",
}
PEAK, CENTRE = Fraction(4, 5), Fraction(3, 10)
# The name of a record of the pitch and the frequency it gives
FREQUENCY = {
    "of_1000_hertz": "1000",
    "within_half_a_cent_below_0_cents": "8.175",
    "within_half_a_cent_above_12700_cents": "12546",
}
# The least and the greatest pitch that the library gives
LEAST_PITCH, GREATEST_PITCH = 0, 12700
# The power of a frequency over 440 that a cent multiplies by 4
CENT_POWER = 2400


def clipped(xs):
    """Each value limited to 0.8 of the largest magnitude and then moved
    towards zero by 0.3 of it."""
    c = max(abs(x) for x in xs)
    limited = [min(max(x, -PEAK * c), PEAK * c) for x in xs]
    return [((y > 0) - (y < 0)) * max(abs(y) - CENTRE * c, 0) for y in limited]


def half_difference(zs, lag):
    return sum((abs(a - b) for a, b in zip(zs[: len(zs) // 2], zs[lag:])), Fraction(0))


def clipped_as_the_library(xs):
    """The clipped values by the library's operations: the products of the
    largest magnitude by the doubles nearest 0.8 and 0.3 are rounded, and a
    value is compared with those products."""
    c = max(abs(x) for x in xs)
    peak_double, centre_double = Fraction(0.8 * float(c)), Fraction(0.3 * float(c))
    peak = Carried(PEAK * c, abs(peak_double - PEAK * c))
    centre = Carried(CENTRE * c, abs(centre_double - CENTRE * c))
    zs = []
    for x in xs:
        # The rounded products place every value as the exact ones do
        assert (x > peak_double) == (x > peak.exact) and (x < -peak_double) == (x < -peak.exact)
        if x > peak_double:
            y, y_double = peak, peak_double
        elif x < -peak_double:
            y, y_double = -peak, -peak_double
        else:
            y, y_double = Carried(x), x
        assert (y_double > centre_double) == (y.exact > centre.exact)
        assert (y_double < -centre_double) == (y.exact < -centre.exact)
        if y_double > centre_double:
            zs.append(y - centre)
        elif y_double < -centre_double:
            zs.append(y + centre)
        else:
            zs.append(Carried(0))
    return zs


def half_difference_as_the_library(zs, lag):
    total = Carried(0)
    for a, b in zip(zs[: len(zs) // 2], zs[lag:]):
        total = total + abs(a - b)
    return total


def pow_of_two(exponent):
    return Fraction(2) ** exponent


def midicent(out, name, given, cents, counts):
    """Adds the record of the pitch of a frequency."""
    out.add(
        "midicent",
        name,
        f"midicent {cast(given)} = {cast(cents)} :=\n  midicent_eq_of_rat (q := {CENT_POWER}) {counts} rfl "
        + " ".join([DECIDE] * 5),
        float(cents),
        False,
        {"frequency": given},
        0,
        "the result is a whole number of cents; the sum that the library rounds to it is within 0.4 of it, "
        "and logarithms that are right to six digits move that sum by less than 0.1",
        True,
    )


def fundamental(out, series, xs, sample_rate):
    """Adds the record of the fundamental frequency of the series. Returns
    the largest magnitude, the clipped values, the lag, the sums at each lag
    up to it, and whether the library's sums are exact."""
    half = len(xs) // 2
    c = max(abs(x) for x in xs)
    zs = clipped(xs)
    at_one = half_difference(zs, 1)
    sums = {}
    for lag in range(2, half):
        sums[lag] = half_difference(zs, lag)
        if sums[lag] < at_one:
            break
    assert sums[lag] < at_one
    frequency = sample_rate / (lag + sums[lag] / at_one)

    carried = clipped_as_the_library(xs)
    assert [z.exact for z in carried] == zs
    carried_at_one = half_difference_as_the_library(carried, 1)
    for other in range(2, lag + 1):
        # The rounded sums compare as the exact ones do
        compared = half_difference_as_the_library(carried, other)
        assert compared.exact == sums[other]
        assert abs(compared.exact - at_one) > compared.bound + carried_at_one.bound
    result = Carried(sample_rate) / (lag + compared / carried_at_one)
    assert result.exact == frequency
    roundings = math.ceil(result.bound / (ROUNDING * frequency))
    exact = carried_at_one.bound == 0 and compared.bound == 0
    out.rational(
        "f0",
        series,
        f"f0 ({series}.map (↑) : List ℝ) {cast(sample_rate)}",
        f"f0_eq_of_rat (c := {lean(c)}) _ (by decide +kernel) (by decide +kernel)",
        frequency,
        roundings,
        "the largest magnitude is 10, its products by 0.8 and 0.3 are the doubles 8 and 3, and every difference "
        "and every sum is a double; the quotient of the two sums, the addition of the lag and the division move "
        f"the result by at most {roundings} times its rounding"
        if exact
        else "the library rounds the products of the largest magnitude by 0.8 and by 0.3, and each of its "
        "differences, sums and quotients; the rounding of each of its operations, carried through them from "
        f"the exact values, moves the result by at most {roundings} times its rounding",
        {"sample_rate": sample_rate},
    )
    return c, zs, lag, at_one, sums, exact


def main():
    out = Certificates()

    for series, varies in VARIATIONS.items():
        xs = out.shared(series, *SHARED[series])
        with out.varying(varies):
            c, zs, lag, _, sums, exact = fundamental(out, series, xs, SAMPLE_RATE)
        # Values beyond the limit, values that become zero, and a sum at the lag that is not zero
        assert sum(1 for x in xs if abs(x) > PEAK * c) > 2 and sum(1 for z in zs if z == 0) > 2
        assert sums[lag] > 0 and not exact and (min(xs) < 0) == (series == SIGNED)

    doubles = {series: out.series(series, *of) for series, (of, _) in SERIES.items()}
    for series in (SHORT, LONG):
        xs = doubles[series]
        with out.varying("count_small"):
            c, zs, lag, _, sums, exact = fundamental(out, series, xs, SERIES[series][1])
        assert sum(1 for x in xs if abs(x) > PEAK * c) > 2 and sum(1 for z in zs if z == 0) > 2 and sums[lag] > 0
        assert exact == (series == SHORT)
        if series == SHORT:
            # A later lag has a smaller sum, and the lag is not the period
            assert c == 10 and lag == 4 and half_difference(zs, 5) < sums[4]
    xs = doubles[LEAST]
    with out.varying("threshold"):
        c, zs, lag, at_one, sums, exact = fundamental(out, LEAST, xs, SERIES[LEAST][1])
    # No double is between the two sums, and a value at 0.3 of the largest magnitude becomes zero
    assert c == 10 and lag == 2 and at_one == Fraction(9, 2) and exact
    assert Fraction(math.nextafter(float(at_one), 0.0)) == sums[2] and xs[0] == CENTRE * c and zs[0] == 0

    for name, hertz in FREQUENCY.items():
        given = float(hertz)
        ratio = Fraction(given) / 440
        cents = round(6900 + 1200 * math.log2(ratio))
        doublings = 2 * (cents - 6900)
        # The pitch is within 0.4 of the whole number of cents: the power
        # 12000 of the ratio is between the powers of 2 that 0.4 either side
        # of it gives
        assert pow_of_two(5 * doublings - 4) < ratio ** (5 * CENT_POWER) < pow_of_two(5 * doublings + 4)
        # Logarithms that are right to six digits move the sum that the
        # library rounds by less than the 0.1 that is left
        assert 2 * 1200 * abs(math.log2(ratio)) / 10**6 < Fraction(9, 100)
        below_least = cents == LEAST_PITCH and ratio**CENT_POWER < pow_of_two(doublings)
        above_greatest = cents == GREATEST_PITCH and ratio**CENT_POWER > pow_of_two(doublings)
        assert (name == "within_half_a_cent_below_0_cents") == below_least
        assert (name == "within_half_a_cent_above_12700_cents") == above_greatest
        # Each power of 2 as doublings on one side of a comparison or the other
        upper, lower = doublings + 1, doublings - 1
        counts = f"(a := {max(-upper, 0)}) (b := {max(upper, 0)}) (c := {max(-lower, 0)}) (d := {max(lower, 0)})"
        with out.varying("threshold" if below_least or above_greatest else None):
            midicent(out, name, given, cents, counts)

    out.store("pitch", "Pitch", ["Pitch"], "the fundamental frequency of a series and the pitch of a frequency")


if __name__ == "__main__":
    main()
