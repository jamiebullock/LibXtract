# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes a list of the energies of Bark bands, the loudness and the
sharpness of it and of the lists of lean_series.py, and a theorem for each
value that Lean checks.

usage: lean_loudness.py

The list goes to ../series, the values to ../values/lean_loudness.json and
the theorems to spec/XtractSpec/Records/Loudness.lean. A list is stored in
decimal, and the features are those of the doubles nearest its values, which
is what the library is given: the theorems state each double as a fraction.
This script only proposes the values; run `lake build` in spec to have them
checked.

The features take at most 26 energies, one for each band that
`bark_coefficients` gives, which is their typical count, and count the first
24, the bands of the Bark scale. Each has a record at each list of 26 of
lean_series.py: the record that varies nothing, one of both signs, and one of
a constant. The
sharpness is that of the first list at any level, and has a record at that
list times a power of two up and down. Each has a record at the series of
one value, the least count.

The loudness is the sum of the energies above zero, each to the power of
0.23. The script places each power between two decimals of 30 places, and
the kernel compares the 100th powers of those with the 23rd power of the
energy, and their sums with the double that the script proposes. The
sharpness is 0.11 times the sum of the powers, each times the number of its
band and the weight of the band, over the sum of the powers. The weight of a
band from 15 is 0.066 times an exponential, which `Loudness.lean` has
between two rationals, and the kernel has the two rationals that those and
the decimals of the powers give the sharpness.

The list of this script has nine energies, one of zero and one below zero,
which add nothing, and no band with a weight that is an exponential.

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

from lean_series import BANDS, BANDS_DOWN, BANDS_UP, FLAT_BANDS, ONE_VALUE, SIGNED_BANDS
from lean_series import SERIES as SHARED

NINE = "nine_band_energies_two_not_above_0"
ENERGIES = ["0.8", "2.5", "0", "0.03", "14", "-0.6", "1", "0.0007", "310"]
# What a record at each list varies, and the features that have one
BOTH = ("loudness", "sharpness")
RECORDS = {
    BANDS: ("nothing", BOTH),
    SIGNED_BANDS: ("sign", BOTH),
    FLAT_BANDS: ("constant", BOTH),
    BANDS_UP: ("level_up", ("sharpness",)),
    BANDS_DOWN: ("level_down", ("sharpness",)),
    ONE_VALUE: ("count_least", BOTH),
    NINE: ("count_small", BOTH),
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
    "a call of exp likewise (the largest known errors of exp in the same table are 0.511 units, 0.521 and 1.50 "
    "for the same three libraries)"
)
# The band from which the weight is an exponential, and the places of the two
# decimals that Loudness.lean has each exponential between
WEIGHTED_FROM = 15
EXPONENTIAL_PLACES = 25
# The bands of the Bark scale, which are those the features count
COUNTED = 24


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


def records(out, series, xs, features):
    """Adds the records of the features at the list."""
    assert 1 <= len(xs) <= 26
    count = min(len(xs), COUNTED)
    among = f" among the first {COUNTED}" if len(xs) > COUNTED else ""
    terms = [power_of(x) if x > 0 else None for x in xs[:count]]
    above = [term for term in terms if term]
    bounds = [pair for _, _, pair in above]
    value = sum((power for power, _, _ in above), Fraction(0))
    # The library takes the bands from the first
    loudness = weighted = None
    for band in range(1, count + 1):
        if terms[band - 1] is None:
            continue
        power, logarithm, _ = terms[band - 1]
        term = library_power(power, logarithm)
        loudness = added(loudness, term)
        weighted = added(weighted, band * library_weight(band) * term)
    assert abs(loudness.exact - value) < Fraction(1, 10**40)
    shift = max(abs(Fraction(0.23) - EXPONENT) * logarithm for _, logarithm, _ in above) / ROUNDING
    exponent = (
        f"the exponent that the library passes is the double nearest 0.23, which moves a power by at most "
        f"{math.ceil(shift * 100) / 100} roundings"
    )
    additions = f"the {len(above) - 1} additions" if len(above) > 1 else "no addition"
    if "loudness" in features:
        expected = float(value)
        bound = half_unit(expected)
        low, high = Bounds.sum(bounds)
        assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
        roundings = math.ceil((loudness.bound + Fraction(1, 10**40)) / (ROUNDING * value))
        theorem = (
            f"|loudness ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
            f"  loudness_within\n"
            f"    (bounds := [{lean_pairs(bounds)}])\n"
            f"    {DECIDE} {DECIDE}"
        )
        reason = (
            f"at most {roundings} times the rounding of the loudness: the library's expressions carried from the "
            f"{len(above)} energies above 0{among}, through the call of pow for each and {additions}, "
            f"in the library's order; {exponent}; {POW}"
        )
        out.add("loudness", series, theorem, expected, True, None, roundings, reason, False)

    if "sharpness" in features:
        weighted_bands = count >= WEIGHTED_FROM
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
            f"    {DECIDE} {DECIDE} {DECIDE}"
        )
        weights = (
            "the weight of each band from 15, which is the product of 0.171 and the number of the band, the call of "
            "exp and the product by 0.066, "
            if weighted_bands
            else ""
        )
        constants = (
            "the other constants are the doubles nearest 0.171, 0.066 and 0.11"
            if weighted_bands
            else "the constant of 0.11 is the double nearest it"
        )
        reason = (
            f"at most {roundings} times the rounding of the sharpness: the library's expressions carried from the "
            f"{len(above)} energies above 0{among}, through the call of pow for each, {weights}the products of the number "
            f"of a band, its weight and its power, the two sums, in the library's order, the product by 0.11 and "
            f"the quotient; {exponent}, and {constants}; {POW}{'; ' + EXP if weighted_bands else ''}"
        )
        out.add("sharpness", series, theorem, expected, True, None, roundings, reason, False)


def main():
    out = Certificates()
    for series, (varies, features) in RECORDS.items():
        xs = out.series(series, ENERGIES, [], 0) if series == NINE else out.shared(series, *SHARED[series])
        assert (min(xs) < 0 < max(xs)) == (varies in ("sign", "count_small"))
        assert (len(set(xs)) == 1) == (varies in ("constant", "count_least"))
        assert (len(xs) == 26) == (varies not in ("count_least", "count_small"))
        assert series != NINE or 0 in xs
        with out.varying(varies):
            records(out, series, xs, features)

    out.store(
        "loudness",
        "Loudness",
        ["Loudness", "Interval"],
        "the loudness and the sharpness of the Bark bands of a spectrum",
    )


if __name__ == "__main__":
    main()
