# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two lists of the energies of Bark bands, the loudness and the
sharpness of each, and a theorem for each value that Lean checks.

usage: lean_loudness.py

The lists go to ../series, the values to ../values/lean_loudness.json and
the theorems to spec/XtractSpec/Records/Loudness.lean. A list is stored in
decimal, and the features are those of the doubles nearest its values, which
is what the library is given: the theorems state each double as a fraction.
This script only proposes the values; run `lake build` in spec to have them
checked.

The loudness is the sum of the energies above zero, each to the power of
0.23. The script places each power between two decimals of 30 places, and
the kernel compares the 100th powers of those with the 23rd power of the
energy, and their sums with the double that the script proposes. The
sharpness is 0.11 times the sum of the powers, each times the number of its
band and the weight of the band, over the sum of the powers. The weight of a
band from 15 is 0.066 times an exponential, which `Loudness.lean` has
between two rationals, and the kernel has the two rationals that those and
the decimals of the powers give the sharpness.

The first list has nine energies, one of zero and one below zero, which add
nothing. The second has an energy for each of the 26 bands, from 2e-7 to
900, and so every weight.

A tolerance is the most that the library's own operations can move a value:
each call of `pow` and of `exp` and each operation, in the library's order,
are carried with their bounds. The constants that the library passes are the
doubles nearest 0.23, 0.171, 0.066 and 0.11, and the bounds include their
distances from those. The library takes the power and the exponential from
the mathematics library, which the C standard gives no accuracy for. A call
is taken as within two units in the last place of its value, which is above
the largest known errors of `pow` and `exp` on the platforms the tests run
on in Gladman, Innocente, Mather, Ozaki and Zimmermann, "Accuracy of
Mathematical Functions in Single, Double, Double Extended, and Quadruple
Precision" (hal-03141101, table 3): for `pow` 0.523 units for GNU libc,
0.757 for Apple's library and 0.505 for Microsoft's, and for `exp` 0.511,
0.521 and 1.50. Those are the largest errors a search found and no library
promises a bound, so the figure is an assumption that the tests on the three
platforms check.
"""

import math
from decimal import ROUND_FLOOR, Decimal, localcontext
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    TWO_UNITS,
    Bounds,
    Carried,
    Certificates,
    cast,
    coarser,
    constant,
    half_unit,
)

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
EXP = (
    "a call of exp likewise (the largest known errors of exp in the same table are 0.511 units, 0.521 and 1.50)"
)
# The band from which the weight is an exponential, and the places of the two
# decimals that Loudness.lean has each exponential between
WEIGHTED_FROM = 15
EXPONENTIAL_PLACES = 25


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


def exponential_of(argument):
    """The library's exponential of a carried value: the exponential of the
    exact value to 60 digits, and the most that the library's is from that.
    The bound of the argument moves the exponential by as large a part of
    its value, and the call is within two units in the last place."""
    assert argument.bound < Fraction(1, 10**6)
    with localcontext() as context:
        context.prec = 70
        value = Fraction((Decimal(argument.exact.numerator) / Decimal(argument.exact.denominator)).exp())
    # |exp(t) - 1| is at most |t| (1 + 2|t|) for a t below 1
    moved = value * argument.bound * (1 + Fraction(1, 10**5))
    return Carried(value, coarser(moved + TWO_UNITS * (value + moved) + Fraction(1, 10**50)))


def weight_bounds(band):
    """The two rationals that the number of the band times its weight is
    between, as `bandWeightBounds` of Loudness.lean has them."""
    if band < WEIGHTED_FROM:
        return Bounds.exactly(band)
    with localcontext() as context:
        context.prec = 70
        exponential = (Decimal(171) / Decimal(1000) * band).exp()
        low = Fraction(
            int(exponential.scaleb(EXPONENTIAL_PLACES).to_integral_value(rounding=ROUND_FLOOR)),
            10**EXPONENTIAL_PLACES,
        )
    return Bounds.mul(Bounds.exactly(band * Fraction(33, 500)), (low, low + Fraction(1, 10**EXPONENTIAL_PLACES)))


def library_weight(band):
    """The library's weight of the band."""
    if band < WEIGHTED_FROM:
        return Carried(1)
    return constant("0.066") * exponential_of(constant("0.171") * band)


def added(total, term):
    """The library's sum with one more term. Its first addition is to 0 and
    an addition of 0 rounds nothing."""
    if term.exact == 0 and term.bound == 0:
        return total
    return term if total is None else total + term


def lean_pairs(bounds):
    return ",\n      ".join(Bounds.lean(pair) for pair in bounds)


def main():
    out = Certificates()
    for series, values in ENERGIES.items():
        xs = out.series(series, values, [], 0)
        count = len(xs)
        assert 1 <= count <= 26
        assert (min(xs) < 0 and 0 in xs) == (series == NINE)
        assert (count >= WEIGHTED_FROM) == (series == FULL)
        terms = [power_of(x) if x > 0 else None for x in xs]
        above = [term for term in terms if term]
        bounds = [pair for _, _, pair in above]
        value = sum((power for power, _, _ in above), Fraction(0))
        expected = float(value)
        bound = half_unit(expected)
        low, high = Bounds.sum(bounds)
        assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
        # The library takes the bands from the last
        loudness = weighted = None
        for band in range(count, 0, -1):
            if terms[band - 1] is None:
                continue
            power, logarithm, _ = terms[band - 1]
            term = library_power(power, logarithm)
            loudness = added(loudness, term)
            weighted = added(weighted, band * library_weight(band) * term)
        assert abs(loudness.exact - value) < Fraction(1, 10**40)
        roundings = math.ceil((loudness.bound + Fraction(1, 10**40)) / (ROUNDING * value))
        shift = max(abs(Fraction(0.23) - EXPONENT) * logarithm for _, logarithm, _ in above) / ROUNDING
        exponent = (
            f"the exponent that the library passes is the double nearest 0.23, which moves a power by at most "
            f"{math.ceil(shift * 100) / 100} roundings"
        )
        theorem = (
            f"|loudness ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
            f"  loudness_within\n"
            f"    (bounds := [{lean_pairs(bounds)}])\n"
            f"    {DECIDE} {DECIDE}"
        )
        reason = (
            f"at most {roundings} times the rounding of the loudness: the library's expressions carried from the "
            f"{len(above)} energies above 0, through the call of pow for each and the {len(above) - 1} additions, "
            f"in the library's order; {exponent}; {POW}"
        )
        out.add("loudness", series, theorem, expected, True, None, roundings, reason, False)

        powers = [term[2] if term else Bounds.exactly(0) for term in terms]
        products = [Bounds.mul(weight_bounds(band), pair) for band, pair in enumerate(powers, start=1)]
        low, high = Bounds.div(Bounds.mul(Bounds.exactly(Fraction(11, 100)), Bounds.sum(products)), Bounds.sum(powers))
        library = constant("0.11") * weighted / loudness
        expected = float((low + high) / 2)
        bound = half_unit(expected)
        assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
        assert abs(library.exact - (low + high) / 2) < Fraction(1, 10**20)
        roundings = math.ceil((library.bound + Fraction(1, 10**20)) / (ROUNDING * low))
        theorem = (
            f"|sharpness ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
            f"  sharpness_within\n"
            f"    (powers := [{lean_pairs(powers)}])\n"
            f"    {DECIDE} {DECIDE} {DECIDE} {DECIDE}"
        )
        weights = (
            "the weight of each band from 15, which is the product of 0.171 and the number of the band, the call of "
            "exp and the product by 0.066, "
            if count >= WEIGHTED_FROM
            else ""
        )
        reason = (
            f"at most {roundings} times the rounding of the sharpness: the library's expressions carried from the "
            f"{len(above)} energies above 0, through the call of pow for each, {weights}the products of the number "
            f"of a band, its weight and its power, the two sums, in the library's order, the product by 0.11 and "
            f"the quotient; {exponent}, and "
            f"{'the other constants are the doubles nearest 0.171, 0.066 and 0.11' if count >= WEIGHTED_FROM else 'the constant of 0.11 is the double nearest it'}"
            f"; {POW}"
            f"{'; ' + EXP if count >= WEIGHTED_FROM else ''}"
        )
        out.add("sharpness", series, theorem, expected, True, None, roundings, reason, False)

    out.store(
        "loudness",
        "Loudness",
        ["Loudness", "Interval"],
        "the loudness and the sharpness of the Bark bands of a spectrum",
    )


if __name__ == "__main__":
    main()
