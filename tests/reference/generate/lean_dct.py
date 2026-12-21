# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the records of the cosine transform, with two series of their
own, and a theorem for every list of values that Lean checks.

usage: lean_dct.py

The series go to ../series, the values to ../values/lean_dct.json and the
theorems to spec/XtractSpec/Records/Dct.lean. Each series is stored in
decimal, and the transform is that of the doubles nearest its values, which
is what the library is given: the theorems state each double as a fraction.
A theorem says of each expected value of a record that it is within half a
unit in its last place of the value of the feature's definition at its
place. This script only proposes the values; run `lake build` in spec to
have them checked.

The first series of this script has eight multiples of 1/4 of both signs
and the second 16 values of two places of both signs, so that no
coefficient of either is 0. The script writes the two rationals either side
of the cosine of each part j of a turn of four times the count, the angle
2 pi j / (4 N), as Turns.lean defines them, with a theorem that the list is
the one the kernel computes, and the kernel carries those through the sum
of each coefficient. The first series has a record with the table that
xtract_init_dct builds and one without, and the second a record with the
table.

The series of lean_series.py have 1, 256 and 1024 values, and the kernel
places their coefficients by the split of Dct.lean: one transform of the
values at the even places and then those at the odd places from the last,
and a product for each coefficient. The series of 256 values at two other
levels have the values of the first by the level law, and the constant
series has the count times its value and then zeros. The script repeats the
kernel's arithmetic and asserts that it places every expected value.

The tolerance carries the library's expressions from the exact values: each
angle by the rounding of M_PI and of its three operations, each call of cos
as within two units in the last place of the cosine of its rounded angle (an
assumption: the largest known errors of cos in table 3 of Gladman,
Innocente, Mather, Ozaki and Zimmermann, hal-03141101, are below one unit
for GNU libc, Apple's library and Microsoft's, and no library promises a
bound), then the products and the sum in the library's order.
"""

import functools
import math
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    TWO_UNITS,
    UNLIMITED,
    Bounds,
    Carried,
    Certificates,
    coarser,
    decimal_pi,
    fixed_dct_bounds,
    lean,
    pairs,
    recursion_limit,
)
from lean_fourier import stated_bounds
from lean_series import (
    CONSTANT_256,
    ONE_VALUE,
    POSITIVE,
    POSITIVE_256,
    SCALE,
    SCALED_DOWN_256,
    SCALED_UP_256,
    SIGNED_256,
)
from lean_series import SERIES as SHARED

EIGHT = "eight_quarters_for_the_cosine_transform"
SIXTEEN = "sixteen_hundredths_for_the_cosine_transform"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    EIGHT: (["1.5", "-0.75", "2.25", "0.5", "-1.25", "1", "-2", "0.25"], [], 0),
    SIXTEEN: ([f"{((n * 23 + 5) % 41 - 20) / 10:.1f}" for n in range(16)], [], 0),
}
# What each record that the split places varies
SPLIT = {
    POSITIVE_256: "nothing",
    SIGNED_256: "sign",
    ONE_VALUE: "count_least",
    POSITIVE: "count_large",
}
# What a record at the first series times a level varies, and the level
LEVELS = {
    SCALED_UP_256: ("level_up", Fraction(2) ** SCALE),
    SCALED_DOWN_256: ("level_down", Fraction(1, 2**SCALE)),
}
# Above pi, for a bound on an angle
PI_ABOVE = Fraction(355, 113)


def library_cosine(k, n, count, cosines):
    """The library's cos(M_PI * k * (n + 0.5) / count): the angle moved by the
    rounding of M_PI and of its two products and its quotient, and the
    cosine by no more than its angle, then the call within two units of its
    value. An angle of 0 is exact, and so is its cosine."""
    if k == 0:
        return Carried(1)
    exact = cosines[k * (2 * n + 1) % (4 * count)]
    moved = PI_ABOVE * k * (n + Fraction(1, 2)) / count * ((1 + ROUNDING) ** 4 - 1)
    return Carried(exact, coarser(moved + TWO_UNITS * (abs(exact) + moved) + Fraction(1, 10**60)))


@functools.cache
def exact_cosines(count):
    """The cosine of each part j of a turn of `count`, to 70 digits."""
    with localcontext() as context:
        context.prec = 80
        pi = decimal_pi()
        values = []
        for j in range(count):
            angle = 2 * pi * j / count
            # The cosine by its Taylor series, from an angle below a turn
            term, cosine, power = Decimal(1), Decimal(1), 0
            while abs(term) > Decimal(10) ** -75:
                term = -term * angle * angle / ((power + 1) * (power + 2))
                cosine += term
                power += 2
            values.append(Fraction(cosine))
    return values


def roundings_of(xs, cosines, exact, expected):
    """The roundings of the largest expected value that the library's
    coefficients are within, and the reason: its sums carried from the
    exact values, which are within 10 to the power -55 of `exact`."""
    count = len(xs)
    computed = []
    for k in range(count):
        total = Carried(0)
        for n, x in enumerate(xs):
            total = total + Carried(x) * library_cosine(k, n, count, cosines)
        computed.append(total)
    # The exact values to 70 digits are within 10 to the power -60 of the true ones
    assert all(abs(c.exact - value) <= Fraction(1, 10**55) for c, value in zip(computed, exact))
    largest = Fraction(max(abs(d) for d in expected))
    roundings = math.ceil(max(c.bound + Fraction(1, 10**55) for c in computed) / (ROUNDING * largest))
    reason = (
        f"at most {roundings} times the rounding of the largest coefficient: the library's expressions "
        "carried from the exact values, each angle moved by the rounding of M_PI and of its three "
        "operations, and each call of cos taken as within two units in the last place of the cosine of its "
        "rounded angle (an assumption: the largest known errors of cos in table 3 of Gladman, Innocente, "
        "Mather, Ozaki and Zimmermann, hal-03141101, are below one unit for GNU libc, Apple's library and "
        "Microsoft's, and no library promises a bound)"
    )
    return roundings, reason


def with_table(length):
    return {"table": {"built_by": "init_dct", "parameters": {"length": length}}}


def main():
    out = Certificates()
    for series, (prefix, cycle, repeats) in SERIES.items():
        xs = out.series(series, prefix, cycle, repeats)
        count = len(xs)
        turns = 4 * count
        cosines = exact_cosines(turns)
        table, proof = out.turn("dct", turns, sines=False)[::2]

        exact = [sum(x * cosines[k * (2 * n + 1) % turns] for n, x in enumerate(xs)) for k in range(count)]
        bounds = [
            Bounds.sum([Bounds.mul(Bounds.exactly(x), table[k * (2 * n + 1) % turns]) for n, x in enumerate(xs)])
            for k in range(count)
        ]
        expected, errors = stated_bounds(exact, bounds)
        roundings, reason = roundings_of(xs, cosines, exact, expected)
        theorem = (
            f"EachWithin (dct ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} :=\n"
            f"  dct_within (count := {count}) rfl\n    {proof}\n    {DECIDE}"
        )
        objects = [with_table(count)] + ([None] if series == EIGHT else [])
        for arguments in objects:
            name = f"dct_{series}" if arguments else f"dct_without_a_table_{series}"
            with out.varying("count_small"):
                out.add("dct", series, theorem, expected, True, arguments, roundings, reason, not any(errors), name)

    def dct(series):
        return f"dct ({series}.map (↑) : List ℝ)"

    for series, varies in SPLIT.items():
        xs = out.shared(series, *SHARED[series])
        count = len(xs)
        cosines = exact_cosines(4 * count)
        exact = [sum(x * cosines[k * (2 * n + 1) % (4 * count)] for n, x in enumerate(xs)) for k in range(count)]
        stated = stated_bounds(exact, fixed_dct_bounds(xs))
        roundings, reason = roundings_of(xs, cosines, exact, stated[0])
        with out.varying(varies):
            out.each(
                "dct",
                series,
                dct(series),
                f"fixedDct_within (q := {count.bit_length() - 1}) {DECIDE} {DECIDE}",
                stated,
                roundings,
                reason,
                with_table(count),
                None,
                False,
                series == POSITIVE_256,
                # From 1024 values the kernel's recursion through the lists is deeper than the default allows
                UNLIMITED + (recursion_limit(64 * count) if count >= 1024 else ""),
            )
    for series, (varies, level) in LEVELS.items():
        out.shared(series, *SHARED[series])
        with out.varying(varies):
            out.level(
                "dct", series, dct(series), "dct_level", f"dct_{POSITIVE_256}", level, arguments=with_table(256)
            )
    # The first coefficient of a constant series is the count times its value, and each other one is 0
    xs = out.shared(CONSTANT_256, *SHARED[CONSTANT_256])
    count = len(xs)
    assert set(xs) == {xs[0]}
    values = [count * xs[0]] + [Fraction(0)] * (count - 1)
    roundings, reason = roundings_of(xs, exact_cosines(4 * count), values, [float(value) for value in values])
    with out.varying("constant"):
        out.vector(
            "dct",
            CONSTANT_256,
            dct(CONSTANT_256),
            f"dct_constant (count := {count - 1}) (c := {lean(xs[0])}) {DECIDE}",
            values,
            roundings,
            reason,
            with_table(count),
        )

    out.store("dct", "Dct", ["Dct"], "the cosine transform")


if __name__ == "__main__":
    main()
