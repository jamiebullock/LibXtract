# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes three series, the Katz fractal dimension of each, and a theorem
for each that Lean checks.

usage: lean_fractal.py

The series go to ../series, the values to ../values/lean_fractal.json and
the theorems to spec/XtractSpec/Records/Fractal.lean. Each series is stored
in decimal, as a prefix and a cycle that follows it a number of times, and
a dimension is that of the doubles nearest its values, which is what the
library is given: the theorems state each double as a fraction. A theorem
says of the expected value of a record that it is the value of the
feature's definition, or within half a unit in its last place of it. This
script only proposes the values; run `lake build` in spec to have them
checked.

The Katz dimension is the logarithm of the count of the steps over the
logarithm of a rational, the diameter of the series over the mean length of
a step. The script proposes the double nearest the dimension and two
decimals of 20 places that enclose it, LeanCert proves that the logarithm
of the count is between the two decimals, each times the logarithm of the
rational, and the kernel compares the decimals with the double. The first
series has 16 values. The second only rises: its diameter is the length of
its path, and its dimension is 1. The third has 120 values.

The library gives a result where its rounded diameter is above its rounded
mean step, and the script asserts that the bounds of the two leave that
comparison as the exact one.

A tolerance is the most that the library's own operations can move the
result: each difference, sum and quotient, and each logarithm are carried
with their bounds. The library takes a logarithm from the mathematics
library, which the C standard gives no accuracy for. A call is taken as
within two units in the last place of the logarithm of its argument, which
is above every largest known error of `log10` in Gladman, Innocente, Mather,
Ozaki and Zimmermann, "Accuracy of Mathematical Functions in Single, Double,
Double Extended, and Quadruple Precision" (hal-03141101, table 3): 1.62
units for GNU libc, 0.514 for Apple's library and 0.633 for Microsoft's.
Those are the largest errors a search found and no library promises a
bound, so the figure is an assumption that the tests on the three platforms
check.
"""

import math
from decimal import ROUND_CEILING, ROUND_FLOOR, Decimal, localcontext
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    UNLIMITED,
    Carried,
    Certificates,
    cast,
    half_unit,
    lean,
    logarithm_of,
)

TURNS = "sixteen_values_with_a_level_step"
RISING = "eight_rising_values"
LONG = "tenths_with_turns_cycle_of_120"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    TURNS: (
        ["0.4", "1.3", "0.9", "0.9", "2.1", "1.6", "2.4", "3.2", "2.8", "1.1", "1.5", "0.2", "0.7", "1.9", "1.4"]
        + ["2.6"],
        [],
        0,
    ),
    RISING: (["-1.5", "-0.3", "0.1", "0.8", "2.2", "2.9", "4.1", "4.6"], [], 0),
    LONG: ([], ["0.3", "0.8", "1.4", "0.9", "0.2", "0.6", "1.7", "1.2", "1.1", "0.5", "0.7", "1.0"], 10),
}
PLACES = 20
LOG10 = (
    "a call of log10 is taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log10 in table 3 of Gladman, Innocente, Mather, Ozaki and "
    "Zimmermann, hal-03141101, are 1.62 units for GNU libc and below one unit for the libraries of Apple and "
    "Microsoft, and no library promises a bound)"
)


def enclosing(value):
    """The two decimals that have the value between them, the double
    nearest it and half a unit in its last place, which has the two within
    it."""
    place = Decimal(1).scaleb(-PLACES)
    lo = Fraction(value.quantize(place, rounding=ROUND_FLOOR))
    hi = Fraction(value.quantize(place, rounding=ROUND_CEILING))
    expected = float(value)
    bound = half_unit(expected)
    assert Fraction(expected) - bound <= lo and hi <= Fraction(expected) + bound
    return lo, hi, expected, bound


def quotient_of_logarithms(whole, rational):
    """The logarithm of the whole number over that of the fraction, to 60
    digits."""
    with localcontext() as context:
        context.prec = 60
        return Decimal(whole).ln() / (Decimal(rational.numerator) / Decimal(rational.denominator)).ln()


def comparisons(out, whole, rational, lo, hi):
    """The two steps in which LeanCert proves that the logarithm of the
    whole number is between the two decimals, each times the logarithm of
    the fraction."""
    tactic = out.leancert()
    return (
        f"  have lower : ({lean(lo)} : ℝ) * Real.log ({lean(rational)}) ≤ Real.log {whole} := by\n    {tactic}\n"
        f"  have upper : Real.log {whole} ≤ ({lean(hi)} : ℝ) * Real.log ({lean(rational)}) := by\n    {tactic}\n"
    )


def katz(out, series, xs):
    steps = len(xs) - 1
    exact_length = sum((abs(after - before) for before, after in zip(xs, xs[1:])), Fraction(0))
    exact_diameter = max(abs(x - xs[0]) for x in xs[1:])
    # The library's expressions, in its order
    length = Carried(0)
    diameter = Carried(0)
    for before, after in zip(xs, xs[1:]):
        length = length + abs(Carried(after) - before)
        step = abs(Carried(after) - xs[0])
        diameter = Carried(max(step.exact, diameter.exact), max(step.bound, diameter.bound))
    mean_step = length / steps
    assert (length.exact, diameter.exact) == (exact_length, exact_diameter)
    # The library gives a result where its diameter is above its mean step
    assert diameter.exact - diameter.bound > mean_step.exact + mean_step.bound
    rational = exact_diameter / (exact_length / steps)
    library = logarithm_of(steps, 10) / logarithm_of(diameter / mean_step, 10)
    call = f"katzFractalDimension ({series}.map (↑) : List ℝ)"
    feature = "katz_fractal_dimension"
    if rational == steps:
        assert series == RISING
        roundings = math.ceil(library.bound / ROUNDING)
        assert abs(library.exact - 1) < Fraction(1, 10**40)
        out.rational(
            feature,
            series,
            call,
            f"katzFractalDimension_eq_one (m := {steps}) {DECIDE} {DECIDE} {DECIDE}",
            Fraction(1),
            roundings,
            f"at most {roundings} times the rounding of the result, which the library limits to 1 from below: "
            f"its expressions carried from the values; {LOG10}",
        )
        return
    value = quotient_of_logarithms(steps, rational)
    lo, hi, expected, bound = enclosing(value)
    theorem = (
        f"|{call} - {cast(expected)}| ≤ {cast(bound)} := by\n"
        + comparisons(out, steps, rational, lo, hi)
        + f"  exact katzFractalDimension_within (m := {steps}) (r := {lean(rational)}) (lo := {lean(lo)}) "
        f"(hi := {lean(hi)}) {DECIDE} {DECIDE} {DECIDE} (by push_cast; exact lower) (by push_cast; exact upper) "
        f"{DECIDE}"
    )
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(expected)))
    reason = (
        f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
        f"values; {LOG10}"
    )
    out.add(feature, series, theorem, expected, True, None, roundings, reason, False, limit=UNLIMITED)


def main():
    out = Certificates()
    for series, (prefix, cycle, repeats) in SERIES.items():
        xs = out.series(series, prefix, cycle, repeats)
        katz(out, series, xs)
    out.store("fractal", "Fractal", ["Fractal"], "the Katz fractal dimension")


if __name__ == "__main__":
    main()
