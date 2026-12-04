# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the smoothness of the spectra that RECORDS names, the
irregularity of two values of the smoothness, and a theorem for each that
Lean checks.

usage: lean_smoothness.py

The spectra go to ../series, the values to ../values/lean_smoothness.json
and the theorems to spec/XtractSpec/Records/Smoothness.lean. Each spectrum
is the amplitudes of its elements and then their frequencies, stored in
decimal, and its smoothness is that of the doubles nearest the amplitudes
of the elements that are not empty, which have a frequency of 0 or more.
The irregularity takes its argument and no data, and its value is that of
the double nearest the argument. That is what the library is given: the
theorems state each double as a fraction. This script only proposes the
values; run `lake build` in spec to have them checked.

The smoothness is 20 / 3 times the logarithm to base 10 of a product of
rationals, one for each amplitude but the first and the last. The script
states the product as a number from 1 to 2 times a power of 2, with the
number between two decimals of 30 places where it is longer, and proposes
the double nearest the smoothness. The kernel compares the product with the
two numbers, and the bounds that it computes for the smoothness from them
with the double: the script asserts that two fractions which those bounds
are between are within half a unit of the double. A record has one
logarithm, whatever the count of its partials.

RECORDS gives what each record varies. The harmonic spectra of
lean_series.py have 127 partials among 512 bins, the same with each
amplitude times a power of two up and down, 511 partials among 2048 bins,
and 127 equal partials, whose smoothness is 0. One has 5 partials at the
least amplitude above 0 and at 0, where the largest is just above the 0
that gives no result. The spectra of this script are these. The first has
5 partials among 8 elements: the first element is empty, and another empty
one has an amplitude left in it that is above every partial. The second
has 6 partials, of which one is 0 and one is below 2^-52 times the largest:
both count as that product. The third has 16, and the fourth has 3, the
least count with a result.

The tolerance of a smoothness is the most that the library's own operations
can move it: each level is carried from its value with the bound of its
call of log10 and of its product by 20, and each sum, quotient and
difference adds its rounding. The library takes the larger of a level and
the lowest level as it has rounded them. Where the bounds of the two leave
the comparison open, the larger of two numbers moves by no more than they
do.

The irregularity is a logarithm. The script proposes the double nearest it,
and the kernel compares the bounds that it computes for it with the double,
which the script asserts as it does for the smoothness. The first
smoothness is above 1 decibel, where the irregularity is above 0, and the
second is below 1 decibel, where it is below 0.

The library takes the logarithm from the mathematics library, which the C
standard gives no accuracy for. A call is taken as within two units in the
last place of the logarithm of its argument, which is above every largest
known error of `log10` in Gladman, Innocente, Mather, Ozaki and Zimmermann,
"Accuracy of Mathematical Functions in Single, Double, Double Extended, and
Quadruple Precision" (hal-03141101, table 3): 1.62 units for GNU libc, 0.514
for Apple's library and 0.633 for Microsoft's. Those are the largest errors
a search found and no library promises a bound, so the figure is an
assumption that the tests on the three platforms check.
"""

import math
from decimal import ROUND_CEILING, ROUND_FLOOR, Decimal, localcontext
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    Bounds,
    Carried,
    Certificates,
    cast,
    coarser,
    half_unit,
    kernel_logarithm_ten,
    lean,
)
from lean_series import (
    FLAT_HARMONICS,
    HARMONICS,
    HARMONICS_DOWN,
    HARMONICS_UP,
    LARGE_HARMONICS,
    LEAST_HARMONICS,
)
from lean_series import SERIES as SHARED

FIVE = "five_partials_among_eight_elements"
FLOORED = "six_partials_two_at_the_floor"
SIXTEEN = "sixteen_partials"
THREE = "three_partials"
# The amplitudes of the elements of a spectrum, then their frequencies
SPECTRA = {
    FIVE: ["0", "0.8", "2.9", "9", "1.7", "0", "4.6", "3.5"] + ["-1", "110", "220", "-1", "330", "-1", "440", "550"],
    FLOORED: ["0.5", "0", "1.2", "0.7", "1e-17", "0.9"] + [str(100 * n) for n in range(1, 7)],
    SIXTEEN: ["1.4", "0.3", "2.2", "0.65"]
    + ["0.9", "1.8", "0.25", "3.1", "0.7", "1.15"] * 2
    + [str(100 * n) for n in range(1, 17)],
    THREE: ["0.6", "2.3", "1.1"] + ["100", "200", "300"],
}
# What each record of the smoothness varies, with its spectrum
RECORDS = [
    ("nothing", HARMONICS),
    ("constant", FLAT_HARMONICS),
    ("count_small", FIVE),
    ("count_small", FLOORED),
    ("count_small", SIXTEEN),
    ("count_least", THREE),
    ("count_large", LARGE_HARMONICS),
    ("threshold", LEAST_HARMONICS),
    ("level_up", HARMONICS_UP),
    ("level_down", HARMONICS_DOWN),
]
# The decimal places of the two numbers that have a product between them
PRODUCT_PLACES = 30
LOG10 = (
    "a call of log10 is taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log10 in table 3 of Gladman, Innocente, Mather, Ozaki and "
    "Zimmermann, hal-03141101, are 1.62 units for GNU libc and below one unit for the libraries of Apple and "
    "Microsoft, and no library promises a bound)"
)

# The name of a record and the smoothness in decibels it gives
SMOOTHNESS = {"smoothness_of_11_48_decibels": "11.48", "smoothness_of_0_3_decibels": "0.3"}


def decimal(value):
    return Decimal(value.numerator) / Decimal(value.denominator)


def floored(xs):
    """Each amplitude, and for one below 2^-52 times the largest, that
    product."""
    lowest = max(xs) / 2**52
    return [max(x, lowest) for x in xs]


def turns(bs):
    """The product, over each amplitude but the first and the last, of the
    larger of its square over the product of its neighbours and the
    inverse of that."""
    product = Fraction(1)
    for a, b, c in zip(bs, bs[1:], bs[2:]):
        product *= max(b**2 / (a * c), a * c / b**2)
    return product


def library_level(amplitude):
    """The library's 20.0 * log10(amplitude): the level to 50 digits, and
    the most that the call, taken as within two units in its last place,
    and the product move the library's value from it."""
    if amplitude == 1:
        return Carried(0)
    level = Fraction(20 * decimal(amplitude).log10())
    moved = ((1 + 4 * ROUNDING) * (1 + ROUNDING) - 1) * abs(level) + Fraction(1, 10**45)
    return Carried(level, coarser(moved))


def library_smoothness(xs):
    """The library's sum, carried from the levels."""
    lowest = library_level(max(xs)) + library_level(Fraction(2) ** -52)

    def level_no_lower(amplitude):
        if amplitude <= 0:
            return lowest
        level = library_level(amplitude)
        if level.exact - level.bound > lowest.exact + lowest.bound:
            return level
        if level.exact + level.bound < lowest.exact - lowest.bound:
            return lowest
        return Carried(max(level.exact, lowest.exact), max(level.bound, lowest.bound))

    levels = [level_no_lower(x) for x in xs]
    total = Carried(0)
    for previous, current, following in zip(levels, levels[1:], levels[2:]):
        total = total + abs(current - (previous + current + following) / 3)
    return total


def spectra(out):
    place = Decimal(1).scaleb(-PRODUCT_PLACES)
    for varies, series in RECORDS:
        with out.varying(varies):
            if series in SHARED:
                spectrum = out.shared(series, *SHARED[series])
            else:
                spectrum = out.series(series, SPECTRA[series], [], 0)
            smoothness(out, series, spectrum, place)


def smoothness(out, series, spectrum, place):
    """Adds the record of the smoothness of the spectrum. `place` is the
    last decimal place of the two numbers that a long product is between."""
    half = len(spectrum) // 2
    xs = [amplitude for amplitude, frequency in zip(spectrum[:half], spectrum[half:]) if frequency >= 0]
    # The first spectrum has an empty first element, and an amplitude above every partial in an empty one
    assert (spectrum[half] < 0 and max(spectrum[:half]) > max(xs)) == (series == FIVE)
    assert len(xs) >= 3 and max(xs) > 0
    assert (len(xs) == 3) == (series == THREE)
    product = turns(floored(xs))
    assert (sum(x < max(xs) / 2**52 for x in xs) == 2) == (series in (FLOORED, LEAST_HARMONICS))
    if product == 1:
        level = 20.0 * math.log10(float(xs[0]))
        assert series == FLAT_HARMONICS and len(set(xs)) == 1 and (level + level + level) / 3.0 == level
        out.rational(
            "smoothness",
            series,
            f"smoothness ({series}.map (↑) : List ℝ)",
            f"smoothness_eq_zero {DECIDE} {DECIDE}",
            Fraction(0),
            0,
            "the levels are one double, and the third of the sum of three of it is that double, so each "
            "difference is 0",
        )
        return
    power = product.numerator.bit_length() - product.denominator.bit_length()
    if Fraction(2) ** power > product:
        power -= 1
    part = product / Fraction(2) ** power
    assert power >= 0 and 1 <= part < 2
    with localcontext() as context:
        context.prec = 60
        below = Fraction(decimal(part).quantize(place, rounding=ROUND_FLOOR))
        above = Fraction(decimal(part).quantize(place, rounding=ROUND_CEILING))
        if Fraction(decimal(part)) == part and decimal(part) == decimal(part).quantize(place):
            below = above = part
        assert below <= part <= above
        logarithm = decimal(part).ln() + power * Decimal(2).ln()
        value = Decimal(20) / 3 * logarithm / Decimal(10).ln()
        carried = library_smoothness(xs)
        assert abs(decimal(carried.exact) - value) < Decimal(1).scaleb(-40)
    expected = float(value)
    bound = half_unit(expected)
    scale = Fraction(2) ** power
    # As `smoothnessBounds` of Smoothness.lean has them
    low, high = Bounds.mul(
        Bounds.exactly(Fraction(20, 3)), kernel_logarithm_ten((below * scale, above * scale))
    )
    assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
    theorem = (
        f"|smoothness ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  smoothness_within (below := {lean(below)} * 2 ^ {power}) (above := {lean(above)} * 2 ^ {power}) "
        f"{DECIDE} {DECIDE} {DECIDE} {DECIDE}"
    )
    roundings = math.ceil(carried.bound / (ROUNDING * Fraction(expected)))
    reason = (
        f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
        f"levels, each of which is a call of log10 and a product by 20; {LOG10}"
    )
    out.add("smoothness", series, theorem, expected, True, None, roundings, reason, False)


def main():
    out = Certificates()
    spectra(out)

    for name, decibels in SMOOTHNESS.items():
        given = Fraction(float(decibels))
        with localcontext() as context:
            context.prec = 60
            irregularity = (Decimal(given.numerator) / Decimal(given.denominator)).log10()
        assert (irregularity > 0) == (name == "smoothness_of_11_48_decibels")
        out.enclosed(
            "irregularity_k",
            name,
            f"irregularityK {cast(given)}",
            f"irregularityK_within {DECIDE} {DECIDE}",
            kernel_logarithm_ten((given, given)),
            irregularity,
            4,
            "the call of log10, taken as within two units in the last place of the logarithm, which is 4 "
            "roundings (an assumption: the largest known errors of log10 in table 3 of Gladman, Innocente, "
            "Mather, Ozaki and Zimmermann, hal-03141101, are 1.62 units for GNU libc and below one unit for the "
            "libraries of Apple and Microsoft, and no library promises a bound)",
            {"smoothness": float(given)},
            takes_data=False,
        )

    out.store("smoothness", "Smoothness", ["Smoothness"], "the smoothness of a spectrum and its irregularity")


if __name__ == "__main__":
    main()
