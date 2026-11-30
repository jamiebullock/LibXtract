# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two lists of the energies of Bark bands, the loudness of each,
and a theorem for each that Lean checks.

usage: lean_loudness.py

The lists go to ../series, the values to ../values/lean_loudness.json and
the theorems to spec/XtractSpec/Records/Loudness.lean. A list is stored in
decimal, and the loudness is that of the doubles nearest its values, which
is what the library is given: the theorems state each double as a fraction.
This script only proposes the values; run `lake build` in spec to have them
checked.

The loudness is the sum of the energies above zero, each to the power of
0.23. The script places each power between two decimals of 30 places, and
the kernel compares the 100th powers of those with the 23rd power of the
energy, and their sums with the double that the script proposes.

The first list has nine energies, one of zero and one below zero, which add
nothing. The second has an energy for each of the 26 bands, from 2e-7 to
900.

A tolerance is the most that the library's own operations can move the
loudness: each call of `pow` and each addition, in the library's order, are
carried with their bounds. The exponent that the library passes is the
double nearest 0.23, which moves a power by its logarithm times the
difference. The library takes the power from the mathematics library, which
the C standard gives no accuracy for. A call is taken as within two units in
the last place of the power, which is above the largest known errors of
`pow` on the platforms the tests run on in Gladman, Innocente, Mather, Ozaki
and Zimmermann, "Accuracy of Mathematical Functions in Single, Double,
Double Extended, and Quadruple Precision" (hal-03141101, table 3): 0.523
units for GNU libc, 0.757 for Apple's library and 0.505 for Microsoft's.
Those are the largest errors a search found and no library promises a bound,
so the figure is an assumption that the tests on the three platforms check.
"""

import math
from decimal import ROUND_FLOOR, Decimal, localcontext
from fractions import Fraction

from certificates import DECIDE, ROUNDING, TWO_UNITS, Bounds, Carried, Certificates, cast, coarser, half_unit

NINE = "nine_band_energies_two_not_above_0"
FULL = "twenty_six_band_energies"
ENERGIES = {
    NINE: ["0.8", "2.5", "0", "0.03", "14", "-0.6", "1", "0.0007", "310"],
    FULL: ["0.0000002", "0.00003", "0.0045", "0.12", "3.7", "58", "900", "410", "96", "22.5", "7.25", "2.1", "0.64"]
    + ["0.19", "0.052", "0.017", "0.0061", "0.0023", "0.00088", "0.00031", "0.00012", "0.000047", "0.000019"]
    + ["0.0000073", "0.0000026", "0.00000094"],
}
EXPONENT = Fraction(23, 100)
PLACES = 30
POW = (
    "a call of pow is taken as within two units in the last place of the power, which is 4 roundings (an "
    "assumption: the largest known errors of pow in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
    "hal-03141101, are 0.523 units for GNU libc, 0.757 for Apple's library and 0.505 for Microsoft's, and no "
    "library promises a bound)"
)


def power_of(energy):
    """The energy, a double above 0, to the power of 0.23: the power to 60
    digits, the magnitude of the logarithm of the energy, rounded up, and
    the two decimals of 30 places that the power is between."""
    with localcontext() as context:
        context.prec = 70
        logarithm = (Decimal(energy.numerator) / Decimal(energy.denominator)).ln()
        power = (logarithm * Decimal(23) / Decimal(100)).exp()
        low = Fraction(int(power.scaleb(PLACES).to_integral_value(rounding=ROUND_FLOOR)), 10**PLACES)
    high = low + Fraction(1, 10**PLACES)
    assert 0 <= low and low**100 <= energy**23 <= high**100
    return Fraction(power), Fraction(abs(logarithm)) + Fraction(1, 10**40), (low, high)


def library_power(power, logarithm):
    """The library's pow(energy, 0.23): the exponent is the double nearest
    0.23, and the call is within two units in the last place."""
    shift = abs(Fraction(0.23) - EXPONENT) * logarithm
    assert shift < Fraction(1, 10**10)
    # |exp(t) - 1| is at most |t| (1 + 2|t|) for a t below 1
    moved = power * shift * (1 + Fraction(1, 10**9))
    return Carried(power, coarser(moved + TWO_UNITS * (power + moved) + Fraction(1, 10**50)))


def main():
    out = Certificates()
    for series, values in ENERGIES.items():
        xs = out.series(series, values, [], 0)
        assert 1 <= len(xs) <= 26
        assert (min(xs) < 0 and 0 in xs) == (series == NINE)
        above = [x for x in xs if x > 0]
        terms = [power_of(x) for x in above]
        bounds = [pair for _, _, pair in terms]
        value = sum((power for power, _, _ in terms), Fraction(0))
        expected = float(value)
        bound = half_unit(expected)
        low, high = Bounds.sum(bounds)
        assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
        # The library adds from the last energy, and its first addition is to 0
        total = None
        for power, logarithm, _ in reversed(terms):
            term = library_power(power, logarithm)
            total = term if total is None else total + term
        assert abs(total.exact - value) < Fraction(1, 10**40)
        roundings = math.ceil((total.bound + Fraction(1, 10**40)) / (ROUNDING * value))
        shift = max(abs(Fraction(0.23) - EXPONENT) * logarithm for _, logarithm, _ in terms) / ROUNDING
        listed = ",\n      ".join(Bounds.lean(pair) for pair in bounds)
        theorem = (
            f"|loudness ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
            f"  loudness_within\n"
            f"    (bounds := [{listed}])\n"
            f"    {DECIDE} {DECIDE}"
        )
        reason = (
            f"at most {roundings} times the rounding of the loudness: the library's expressions carried from the "
            f"{len(above)} energies above 0, through the call of pow for each and the {len(above) - 1} additions, "
            f"in the library's order; the exponent that the library passes is the double nearest 0.23, which moves "
            f"a power by at most {math.ceil(shift * 100) / 100} roundings; {POW}"
        )
        out.add("loudness", series, theorem, expected, True, None, roundings, reason, False)

    out.store("loudness", "Loudness", ["Loudness", "Interval"], "the loudness of the Bark bands of a spectrum")


if __name__ == "__main__":
    main()
