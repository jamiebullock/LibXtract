# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the tonality of two values of the flatness of a spectrum in
decibels, and a theorem for each that Lean checks.

usage: lean_flatness.py

The values go to ../values/lean_flatness.json and the theorems to
spec/XtractSpec/Records/Flatness.lean. The feature takes its argument and no
data, and its value is that of the double nearest the argument, which is
what the library is given: the theorems state each double as a fraction. A
theorem says of the expected value of a record that it is the value of the
feature's definition, or within half a unit in its last place of it. This
script only proposes the values; run `lake build` in spec to have them
checked.

The first flatness is above -60 decibels and its quotient by -60 is not a
double. The second is below -60 decibels, where the result is limited to 1.
"""

from fractions import Fraction

from certificates import Certificates, cast

# The name of a record and the flatness in decibels it gives
FLATNESS = {"above_minus_60_decibels": "-7.3", "below_minus_60_decibels": "-75"}


def main():
    out = Certificates()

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

    out.store("flatness", "Flatness", ["Flatness"], "the tonality of a spectrum")


if __name__ == "__main__":
    main()
