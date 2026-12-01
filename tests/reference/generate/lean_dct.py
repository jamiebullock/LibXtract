# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two series, their cosine transforms, and a theorem for every list
of those values that Lean checks.

usage: lean_dct.py

The series go to ../series, the values to ../values/lean_dct.json and the
theorems to spec/XtractSpec/Records/Dct.lean. Each series is stored in
decimal, and the transform is that of the doubles nearest its values, which
is what the library is given: the theorems state each double as a fraction.
A theorem says of each expected value of a record that it is within half a
unit in its last place of the value of the feature's definition at its
place. This script only proposes the values; run `lake build` in spec to
have them checked.

The first series has eight multiples of 1/4 of both signs and the second 16
values of two places of both signs, so that no coefficient of either is 0.
For each part j of a turn of four times the count, the script writes a
theorem that places the cosine of 2 pi j / (4 N) between two decimals of 35
places, which the kernel compares with its Taylor enclosure, and the kernel
carries those through the sum of each coefficient. The script repeats that
arithmetic and asserts that it places every expected value. The first series
has a record with the table that xtract_init_dct builds and one without, and
the second a record with the table.

The tolerance carries the library's expressions from the exact values: each
angle by the rounding of M_PI and of its three operations, each call of cos
as within two units in the last place of the cosine of its rounded angle (an
assumption: the largest known errors of cos in table 3 of Gladman,
Innocente, Mather, Ozaki and Zimmermann, hal-03141101, are below one unit,
and no library promises a bound), then the products and the sum in the
library's order.
"""

import math
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import DECIDE, ROUNDING, TWO_UNITS, Bounds, Carried, Certificates, coarser, decimal_pi, pairs
from lean_fourier import stated_bounds, turn_tables

EIGHT = "eight_quarters_for_the_cosine_transform"
SIXTEEN = "sixteen_hundredths_for_the_cosine_transform"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    EIGHT: (["1.5", "-0.75", "2.25", "0.5", "-1.25", "1", "-2", "0.25"], [], 0),
    SIXTEEN: ([f"{((n * 23 + 5) % 41 - 20) / 10:.1f}" for n in range(16)], [], 0),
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


def cosine_theorems(out, count, cosines):
    """A theorem for the cosine of each part of a turn of the count, and the
    list of their proofs."""
    names = []
    for j, bounds in enumerate(cosines):
        name = f"dct_cosine_of_{count}_{j}"
        out.blocks.append(
            f"theorem {name} :\n"
            f"    Between (Real.cos (2 * Real.pi * ({j} : ℕ) / ({count} : ℕ))) {Bounds.lean(bounds)} :=\n"
            f"  between_cos_turn {DECIDE}\n"
        )
        names.append(name)
    return " ".join(f"(.cons {name}" for name in names) + " .nil" + ")" * len(names)


def main():
    out = Certificates()
    for series, (prefix, cycle, repeats) in SERIES.items():
        xs = out.series(series, prefix, cycle, repeats)
        count = len(xs)
        turns = 4 * count
        cosines = exact_cosines(turns)
        table, _ = turn_tables(turns)
        proof = cosine_theorems(out, turns, table)

        exact = [sum(x * cosines[k * (2 * n + 1) % turns] for n, x in enumerate(xs)) for k in range(count)]
        bounds = [
            Bounds.sum([Bounds.mul(Bounds.exactly(x), table[k * (2 * n + 1) % turns]) for n, x in enumerate(xs)])
            for k in range(count)
        ]
        expected, errors = stated_bounds(exact, bounds)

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
            "Mather, Ozaki and Zimmermann, hal-03141101, are below one unit, and no library promises a bound)"
        )
        theorem = (
            f"EachWithin (dct ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} :=\n"
            f"  dct_within (count := {count}) rfl\n    {proof}\n    {DECIDE}"
        )
        objects = [{"table": {"length": count}}] + ([None] if series == EIGHT else [])
        for arguments in objects:
            name = f"dct_{series}" if arguments else f"dct_without_a_table_{series}"
            out.add("dct", series, theorem, expected, True, arguments, roundings, reason, not any(errors), name)

    out.store("dct", "Dct", ["Dct"], "the cosine transform")


if __name__ == "__main__":
    main()
