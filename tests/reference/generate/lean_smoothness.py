# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes three spectra and the smoothness of each, the irregularity of two
values of the smoothness, and a theorem for each that Lean checks.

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
the double nearest the smoothness and two decimals of 25 places that
enclose the natural logarithm of the product. The kernel compares the
product with the two numbers, LeanCert proves that the logarithms of those
lie between the two decimals, and the kernel divides the decimals by the
bounds of the logarithm of 10 and compares the quotients with the double.
The first spectrum has 5 partials among 8 elements: the first element is
empty, and another empty one has an amplitude left in it that is above
every partial. The second has 6 partials, of which one is 0 and one is
below 2^-52 times the largest: both count as that product. The third has
16.

The tolerance of a smoothness is the most that the library's own operations
can move it: each level is carried from its value with the bound of its
call of log10 and of its product by 20, and each sum, quotient and
difference adds its rounding. The library takes the larger of a level and
the lowest level as it has rounded them. Where the bounds of the two leave
the comparison open, the larger of two numbers moves by no more than they
do.

The irregularity is a logarithm. The script proposes the double nearest it
and two decimals of 20 places that enclose it, LeanCert proves that the
irregularity lies between the two, and the kernel compares them with the
double. The first smoothness is above 1 decibel, where the irregularity is
above 0, and the second is below 1 decibel, where it is below 0.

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
import re
from decimal import ROUND_CEILING, ROUND_FLOOR, Decimal, localcontext
from fractions import Fraction

from certificates import DECIDE, ROUNDING, SPEC, UNLIMITED, Carried, Certificates, cast, coarser, half_unit, lean

FIVE = "five_partials_among_eight_elements"
FLOORED = "six_partials_two_at_the_floor"
SIXTEEN = "sixteen_partials"
# The amplitudes of the elements of a spectrum, then their frequencies
SPECTRA = {
    FIVE: ["0", "0.8", "2.9", "9", "1.7", "0", "4.6", "3.5"] + ["-1", "110", "220", "-1", "330", "-1", "440", "550"],
    FLOORED: ["0.5", "0", "1.2", "0.7", "1e-17", "0.9"] + [str(100 * n) for n in range(1, 7)],
    SIXTEEN: ["1.4", "0.3", "2.2", "0.65"]
    + ["0.9", "1.8", "0.25", "3.1", "0.7", "1.15"] * 2
    + [str(100 * n) for n in range(1, 17)],
}
# The decimal places of the two numbers that have a product between them
PRODUCT_PLACES = 30
# The decimal places of the two decimals that enclose a logarithm
PLACES = 25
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


def constant(name):
    """The rational that spec/XtractSpec/Constants.lean defines under the
    name."""
    text = (SPEC / "XtractSpec" / "Constants.lean").read_text(encoding="utf-8")
    numerator, denominator = re.search(rf"def {name} : ℚ := (\d+) / (\d+)", text).groups()
    return Fraction(int(numerator), int(denominator))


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
    # The two rationals that have the logarithm of 10 between them
    ten_below, ten_above = constant("logTenBelow"), constant("logTenAbove")
    for series, values in SPECTRA.items():
        spectrum = out.series(series, values, [], 0)
        half = len(spectrum) // 2
        xs = [amplitude for amplitude, frequency in zip(spectrum[:half], spectrum[half:]) if frequency >= 0]
        # The first spectrum has an empty first element, and an amplitude above every partial in an empty one
        assert (spectrum[half] < 0 and max(spectrum[:half]) > max(xs)) == (series == FIVE)
        assert len(xs) >= 3 and max(xs) > 0
        product = turns(floored(xs))
        assert (sum(x < max(xs) / 2**52 for x in xs) == 2) == (series == FLOORED)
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

            def expression(number):
                return f"Real.log ({lean(number)}) + {power} * Real.log 2"

            assert ten_below < Fraction(Decimal(10).ln()) < ten_above
            logarithm = decimal(part).ln() + power * Decimal(2).ln()
            value = Decimal(20) / 3 * logarithm / Decimal(10).ln()
            carried = library_smoothness(xs)
            assert abs(decimal(carried.exact) - value) < Decimal(1).scaleb(-40)
            # The two steps bound the logarithms of the numbers either side of the product
            lo, hi, steps = out.between(expression(below), logarithm, expression(above), PLACES)
            assert lo <= Fraction(decimal(below).ln() + power * Decimal(2).ln())
            assert Fraction(decimal(above).ln() + power * Decimal(2).ln()) <= hi
        expected = float(value)
        bound = half_unit(expected)
        low, high = Fraction(20, 3) * lo / ten_above, Fraction(20, 3) * hi / ten_below
        assert lo >= 0 and Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
        theorem = (
            f"|smoothness ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} := by\n"
            + steps
            + f"  exact smoothness_within (below := {lean(below)}) (above := {lean(above)}) (e := {power}) "
            f"(lo := {lean(lo)}) (hi := {lean(hi)}) {DECIDE} {DECIDE} {DECIDE} (by push_cast; exact lower) "
            f"(by push_cast; exact upper) {DECIDE} {DECIDE}"
        )
        roundings = math.ceil(carried.bound / (ROUNDING * Fraction(expected)))
        reason = (
            f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
            f"levels, each of which is a call of log10 and a product by 20; {LOG10}"
        )
        out.add("smoothness", series, theorem, expected, True, None, roundings, reason, False, limit=UNLIMITED)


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
            f"Real.log ({lean(given)}) * (Real.log 10)⁻¹",
            f"irregularityK_within (lo := {{lo}}) (hi := {{hi}}) (by push_cast; exact lower) "
            f"(by push_cast; exact upper) {DECIDE}",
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
