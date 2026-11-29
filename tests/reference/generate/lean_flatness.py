# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the level in decibels of two values of the flatness of a spectrum,
the tonality of two values of that level, and a theorem for each that Lean
checks.

usage: lean_flatness.py

The values go to ../values/lean_flatness.json and the theorems to
spec/XtractSpec/Records/Flatness.lean. The feature takes its argument and no
data, and its value is that of the double nearest the argument, which is
what the library is given: the theorems state each double as a fraction. A
theorem says of the expected value of a record that it is the value of the
feature's definition, or within half a unit in its last place of it. This
script only proposes the values; run `lake build` in spec to have them
checked.

The first flatness in decibels is above -60 decibels and its quotient by
-60 is not a double. The second is below -60 decibels, where the result is
limited to 1.

The level of a flatness in decibels is a logarithm. The script proposes the
double nearest it and two decimals of 20 places that enclose it, LeanCert
proves that the level lies between the two, and the kernel compares them
with the double. The first flatness is 0.37. The second is 0, which the
feature takes as 2e-42: the level is then 10 log10(2) - 420, the form that
its theorem bounds.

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

from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import DECIDE, Certificates, cast, lean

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


def main():
    out = Certificates()

    for name, flatness in LEVEL_OF.items():
        given = Fraction(float(flatness))
        closing = f"(lo := {{lo}}) (hi := {{hi}}) (by push_cast; exact lower) (by push_cast; exact upper) {DECIDE}"
        if given == 0:
            # 10 log10(2 / 10^42) is 10 log10(2) - 420
            out.enclosed(
                "flatness_db",
                name,
                "flatnessDb 0",
                "10 * Real.log 2 * (Real.log 10)⁻¹ - 420",
                "flatnessDb_zero_within " + closing,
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
                f"10 * Real.log ({lean(given)}) * (Real.log 10)⁻¹",
                f"flatnessDb_within {DECIDE} " + closing,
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
