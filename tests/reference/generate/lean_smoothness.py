# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the irregularity of two values of the smoothness of a spectrum,
and a theorem for each that Lean checks.

usage: lean_smoothness.py

The values go to ../values/lean_smoothness.json and the theorems to
spec/XtractSpec/Records/Smoothness.lean. The feature takes its argument and
no data, and its value is that of the double nearest the argument, which is
what the library is given: the theorems state each double as a fraction. The
irregularity is a logarithm. The script proposes the double nearest it and
two decimals of 20 places that enclose it, LeanCert proves that the
irregularity lies between the two, and the kernel compares them with the
double. This script only proposes the values; run `lake build` in spec to
have them checked.

The first smoothness is above 1 decibel, where the irregularity is above 0,
and the second is below 1 decibel, where it is below 0.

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

# The name of a record and the smoothness in decibels it gives
SMOOTHNESS = {"smoothness_of_11_48_decibels": "11.48", "smoothness_of_0_3_decibels": "0.3"}


def main():
    out = Certificates()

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

    out.store("smoothness", "Smoothness", ["Smoothness"], "the irregularity of a spectrum from its smoothness")


if __name__ == "__main__":
    main()
