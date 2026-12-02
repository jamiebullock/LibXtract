# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes four spectra and the flatness of each, the level in decibels of two
values of the flatness, the tonality of two values of that level, and a
theorem for each that Lean checks.

usage: lean_flatness.py

The spectra go to ../series, the values to ../values/lean_flatness.json and
the theorems to spec/XtractSpec/Records/Flatness.lean. Each spectrum is
stored in decimal, as a prefix and a cycle that follows it a number of
times, and its flatness is that of the doubles nearest its values. The
other two features take an argument and no data, and the value of each is
that of the double nearest the argument. That is what the library is given:
the theorems state each double as a fraction. A theorem says of the
expected value of a record that it is the value of the feature's
definition, or within half a unit in its last place of it. This script only
proposes the values; run `lake build` in spec to have them checked.

The flatness is a geometric mean over an arithmetic mean. The script
proposes the double nearest it, and the kernel compares the product of the
coefficients with two powers of rationals. The first spectrum has 8
coefficients above and below 1. The second has 8 equal coefficients, whose
flatness is 1. The third has a coefficient of 0, whose flatness is 0, and
the fourth has 64 coefficients.

The library takes the geometric mean as the exponential of the mean of the
logarithms. Each logarithm is within its bound of the logarithm of its
coefficient, each addition rounds the sum by at most a rounding of the sum
of the magnitudes, and the exponential turns what its argument is moved by
into as large a part of its value. The tolerance counts that against the
mean magnitude of a logarithm, which the script bounds.

The first flatness in decibels is above -60 decibels and its quotient by
-60 is not a double. The second is below -60 decibels, where the result is
limited to 1.

The level of a flatness in decibels is a logarithm. The script proposes the
double nearest it, and the kernel compares the bounds that it computes for
the level with the double: the script asserts that two fractions which
those bounds are between are within half a unit of the double. The first
flatness is 0.37. The second is 0, which the feature takes as 2e-42.

The library takes each logarithm and exponential from the mathematics
library, which the C standard gives no accuracy for. A call is taken as
within two units in the last place of the function's value at its argument,
which is above every largest known error of `log10`, `log` and `exp` in
Gladman, Innocente, Mather, Ozaki and Zimmermann, "Accuracy of Mathematical
Functions in Single, Double, Double Extended, and Quadruple Precision"
(hal-03141101, table 3): for `log10` 1.62 units for GNU libc, 0.514 for
Apple's library and 0.633 for Microsoft's, for `log` 0.577 at most, and for
`exp` 0.511, 0.521 and 1.50. Those are the largest errors a search found and
no library promises a bound, so the figure is an assumption that the tests
on the three platforms check.
"""

import math
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import DECIDE, Bounds, Certificates, cast, half_unit, kernel_logarithm_ten

MIXED = "eight_coefficients_about_1"
EQUAL = "eight_equal_coefficients"
EMPTY = "eight_coefficients_one_of_0"
LONG = "coefficients_cycle_of_64"
# A spectrum is a prefix, then a cycle taken a number of times
SPECTRA = {
    MIXED: (["0.4", "1.9", "0.75", "3.2", "0.15", "1.1", "2.6", "0.9"], [], 0),
    EQUAL: ([], ["0.3"], 8),
    EMPTY: (["0.4", "1.9", "0.75", "0", "0.15", "1.1", "2.6", "0.9"], [], 0),
    LONG: (
        ["2.4", "0.35", "1.6", "0.08"],
        ["0.7", "1.3", "0.25", "0.9", "2.1", "0.45", "1.05", "0.6", "0.15", "1.8", "0.55", "0.3"],
        5,
    ),
}
PAPER = "table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, hal-03141101"

# The name of a record and the flatness it gives
LEVEL_OF = {"flatness_of_0_37": "0.37", "flatness_of_0": "0"}
LOG10 = (
    "the call of log10, taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log10 in table 3 of Gladman, Innocente, Mather, Ozaki and "
    "Zimmermann, hal-03141101, are 1.62 units for GNU libc and below one unit for the libraries of Apple and "
    "Microsoft, and no library promises a bound); the product by 10"
)

# The name of a record and the flatness in decibels it gives
FLATNESS = {"above_minus_60_decibels": "-7.3", "below_minus_60_decibels": "-75"}


def level_of(flatness):
    """Ten times the logarithm to base 10 of the fraction, to 60 digits."""
    with localcontext() as context:
        context.prec = 60
        return 10 * (Decimal(flatness.numerator) / Decimal(flatness.denominator)).log10()


def decibel_bounds(flatness):
    """Two fractions that have between them the two that the kernel
    computes for the level of a fraction above 0, as `decibelBounds` of
    Flatness.lean has them."""
    return Bounds.mul(Bounds.exactly(10), kernel_logarithm_ten((flatness, flatness)))


def flatness_of(xs):
    """The geometric mean of the fractions over their arithmetic mean, to
    60 digits, and an upper bound on the mean magnitude of their natural
    logarithms."""
    with localcontext() as context:
        context.prec = 60
        logarithms = [(Decimal(x.numerator) / Decimal(x.denominator)).ln() for x in xs]
        mean = sum(xs, Fraction(0)) / len(xs)
        geometric = (sum(logarithms) / len(xs)).exp()
        magnitude = sum(abs(logarithm) for logarithm in logarithms) / len(xs)
        return geometric / (Decimal(mean.numerator) / Decimal(mean.denominator)), magnitude


def spectra(out):
    for series, (prefix, cycle, repeats) in SPECTRA.items():
        xs = out.series(series, prefix, cycle, repeats)
        n = len(xs)
        call = f"flatness ({series}.map (↑) : List ℝ)"
        if any(x <= 0 for x in xs):
            assert series == EMPTY
            out.rational(
                "flatness",
                series,
                call,
                f"flatness_eq_zero_of_rat {DECIDE}",
                Fraction(0),
                0,
                "a coefficient is 0, for which the library gives 0 without arithmetic",
            )
            continue
        value, magnitude = flatness_of(xs)
        mean = sum(xs, Fraction(0)) / n
        product = math.prod(xs)
        # The logarithms: n calls, n - 1 additions and the division by the count, against
        # the mean magnitude of a logarithm, which the exponential takes to its value. Then
        # the call of exp, the n - 1 additions of the coefficients, the division by the
        # count and the quotient.
        moved = math.ceil((n + 4) * magnitude)
        roundings = moved + 4 + n + 1
        reason = (
            f"each call of log and of exp is taken as within two units in the last place of its value, which is "
            f"4 roundings (an assumption: the largest known errors in {PAPER}, are 0.577 units for log and 1.50 "
            f"for exp, and no library promises a bound); the {n} logarithms, their {n - 1} additions and the "
            f"division by the count move the mean logarithm by at most {n + 4} roundings of the mean magnitude "
            f"of a logarithm, which is below {math.ceil(magnitude * 100) / 100}, and the exponential by as large "
            f"a part of its value, {moved} roundings; the call of exp; the {n - 1} additions of the coefficients "
            f"and the division by the count; the quotient"
        )
        if len(set(xs)) == 1:
            assert series == EQUAL and mean**n == product
            out.rational(
                "flatness",
                series,
                call,
                f"flatness_eq_of_rat (d := 1) {DECIDE} {DECIDE} {DECIDE} {DECIDE}",
                Fraction(1),
                roundings,
                reason + ", limited to 1",
            )
            continue
        expected = float(value)
        bound = half_unit(expected)
        low, high = Fraction(expected) - bound, Fraction(expected) + bound
        assert low >= 0 and (low * mean) ** n <= product <= (high * mean) ** n
        theorem = (
            f"|{call} - {cast(expected)}| ≤ {cast(bound)} :=\n"
            f"  flatness_within_of_rat {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}"
        )
        out.add("flatness", series, theorem, expected, True, None, roundings, reason, False)


def main():
    out = Certificates()
    spectra(out)

    for name, flatness in LEVEL_OF.items():
        given = Fraction(float(flatness))
        if given == 0:
            # 10 log10(2 / 10^42) is 10 log10(2) - 420
            out.enclosed(
                "flatness_db",
                name,
                "flatnessDb 0",
                f"flatnessDb_zero_within {DECIDE}",
                decibel_bounds(Fraction(2, 10**42)),
                level_of(Fraction(2)) - 420,
                6,
                "the double nearest 2e-42, which moves the logarithm by less than one rounding; " + LOG10,
                {"flatness": 0.0},
                takes_data=False,
            )
        else:
            out.enclosed(
                "flatness_db",
                name,
                f"flatnessDb {cast(given)}",
                f"flatnessDb_within {DECIDE} {DECIDE}",
                decibel_bounds(given),
                level_of(given),
                5,
                LOG10,
                {"flatness": float(given)},
                takes_data=False,
            )

    for name, decibels in FLATNESS.items():
        given = float(decibels)
        quotient = Fraction(given) / -60
        limited = quotient > 1
        assert limited == (name == "below_minus_60_decibels")
        assert limited or Fraction(float(quotient)) != quotient
        out.rational(
            "tonality",
            name,
            f"tonality {cast(given)}",
            "tonality_cast _",
            min(quotient, Fraction(1)),
            0 if limited else 1,
            "the quotient of -75 by -60 is the double 1.25, and the result is the limit" if limited else "the division",
            {"flatness_db": given},
            takes_data=False,
        )

    out.store("flatness", "Flatness", ["Flatness"], "the flatness in decibels and the tonality of a spectrum")


if __name__ == "__main__":
    main()
