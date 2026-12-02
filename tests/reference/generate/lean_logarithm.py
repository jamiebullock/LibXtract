# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two series, the logarithm of one more than each value times a
factor, and theorems for them that Lean checks.

usage: lean_logarithm.py

The series go to ../series, the values to ../values/lean_logarithm.json and
the theorems to spec/XtractSpec/Records/Logarithm.lean. Each series is
stored in decimal, and the logarithms are those of the doubles nearest its
values and nearest the factor, which is what the library is given: the
theorems state each double as a fraction. A logarithm is no rational. For
each value the script proposes the double nearest its logarithm, and the
kernel compares the bounds that it computes for the logarithm with the
double: the script asserts that two fractions which those bounds are between
are within half a unit of the double. One theorem a record then states every
expected value with half a unit in its last place. This script only proposes the values; run `lake build` in spec
to have them checked.

The first series starts at 0, whose result is 0, and has a record for a
factor of 1, where no product is rounded, and one for a factor of 20. The
second has three large values and a factor of 1e200: two of the products
overflow, where the library adds the logarithms of the factor and of the
value, and the third is below the largest double. A theorem of that record
bounds the logarithm of the product, which the logarithm of one more is
above by less than 1e-300.

The library takes its logarithms from the mathematics library, which the C
standard gives no accuracy for. A call is taken as within two units in the
last place of the function's value at its argument, which is above every
largest known error of `log1p` and of `log` in Gladman, Innocente, Mather,
Ozaki and Zimmermann, "Accuracy of Mathematical Functions in Single, Double,
Double Extended, and Quadruple Precision" (hal-03141101, table 3): for
`log1p` 0.899 units for GNU libc, 0.667 for Apple's library and 1.44 for
Microsoft's, and for `log` below 0.6 units for the three. Those are the
largest errors a search found and no library promises a bound, so the figure
is an assumption that the tests on the three platforms check.
"""

import math
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import DECIDE, Bounds, Certificates, cast, kernel_logarithm, lean

SMALL = "four_values_from_zero"
LARGE = "three_large_values"
SERIES = {SMALL: ["0", "0.5", "1.9", "3.25"], LARGE: ["3e150", "1e200", "4e107"]}
# The factors that each series has a record for
FACTORS = {SMALL: ["1", "20"], LARGE: ["1e200"]}

PAPER = "table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, hal-03141101"
LOG1P = (
    "the call of log1p, taken as within two units in the last place of its value, which is 4 roundings (an "
    f"assumption: the largest known errors of log1p in {PAPER}, are 0.899 units for GNU libc, 0.667 for Apple's "
    "library and 1.44 for Microsoft's, and no library promises a bound)"
)


def logarithm(value):
    """The natural logarithm of the fraction, to 60 digits."""
    with localcontext() as context:
        context.prec = 60
        return (Decimal(value.numerator) / Decimal(value.denominator)).ln()


def by_power_of_two(product):
    """The fraction as one from 1 to 2 and the power of 2 it is times."""
    power = product.numerator.bit_length() - product.denominator.bit_length()
    if Fraction(2) ** power > product:
        power -= 1
    part = product / Fraction(2) ** power
    assert power >= 0 and 1 <= part < 2
    return part, power


def main():
    out = Certificates()

    for series, values in SERIES.items():
        xs = out.series(series, values, [], 0)
        for decimal in FACTORS[series]:
            factor = Fraction(float(decimal))
            name = f"log_factor_of_{decimal}_{series}"
            overflows = [math.isinf(float(factor) * float(x)) for x in xs]
            assert any(overflows) == (series == LARGE)
            terms = []
            for place, x in enumerate(xs):
                product = factor * x
                call = f"Real.log (1 + {cast(factor)} * {cast(x)})"
                if product == 0:
                    terms.append(("(compressed_zero_within _)", 0.0, Fraction(0)))
                elif series == SMALL:
                    one_more = 1 + product
                    expected, bound = out.term(
                        f"{name}_{place}",
                        call,
                        f"compressed_term_within (q := {lean(one_more)}) {DECIDE} {DECIDE} {DECIDE}",
                        kernel_logarithm(one_more),
                        logarithm(one_more),
                    )
                    terms.append((f"{name}_{place}", expected, bound))
                else:
                    # Where the product overflows the library adds two logarithms, which
                    # the bound on their sum takes to be above 0
                    assert factor > 1 and x > 1
                    part, power = by_power_of_two(product)
                    expected, bound = out.term(
                        f"{name}_{place}",
                        call,
                        f"compressed_large_within (m := {lean(part)}) (e := {power}) {DECIDE} {DECIDE} {DECIDE}",
                        # As `scaledLogBounds` of Logarithm.lean has them
                        Bounds.add(
                            kernel_logarithm(part), Bounds.mul(Bounds.exactly(power), kernel_logarithm(Fraction(2)))
                        ),
                        logarithm(product),
                        above=1 / product,
                    )
                    assert 1 / product < Fraction(1, 10**300)
                    terms.append((f"{name}_{place}", expected, bound))
            if series == LARGE:
                assert overflows == [True, True, False]
                roundings = 5
                reason = (
                    "each call of log and of log1p is taken as within two units in the last place of its value, "
                    f"which is 4 roundings (an assumption: the largest known errors in {PAPER}, are 1.44 units for "
                    "log1p and 0.577 for log, and no library promises a bound); where the product by the factor "
                    "overflows, the calls of log for the factor and for the value, whose logarithms are above 0, "
                    "and their sum, which the logarithm of one more than the product is above by less than 1e-300; "
                    "where it does not, the product, which moves the logarithm by less than one rounding, and the "
                    "call of log1p"
                )
            else:
                rounded = any(Fraction(float(factor * x)) != factor * x for x in xs)
                assert rounded == (decimal == "20")
                roundings = 4 + rounded
                if rounded:
                    reason = "the product by the factor, which moves the logarithm by less than one rounding; " + LOG1P
                else:
                    reason = "no product by the factor is rounded; " + LOG1P
            out.gathered(
                "log",
                series,
                f"compressed {cast(factor)} ({series}.map (↑) : List ℝ)",
                "compressed_eachWithin",
                terms,
                roundings,
                reason,
                {"lambda": float(factor)},
                name=name,
            )

    out.store("logarithm", "Logarithm", ["Logarithm"], "the logarithm of each value of a series")


if __name__ == "__main__":
    main()
