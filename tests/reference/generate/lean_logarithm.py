# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the logarithm of one more than each value of the series that
RECORDS names times a factor, and theorems for them that Lean checks.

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
expected value with half a unit in its last place, and a value that a
factor has in several places has one theorem. This script only proposes the
values; run `lake build` in spec to have them checked.

RECORDS gives what each record varies. The seeded series of lean_series.py
are 64 values, 256 values, 64 equal values and one value. The first series
of this script starts at 0, whose result is 0, and has a record for a
factor of 1, where no product is rounded, and one for a factor of 20. The
second has three values from 1 and the least factor, DBL_MIN, where each
product is a double far below 1 that is not subnormal: its logarithm is
between the product over one more than it and the product. The third has
three large values and a factor of 1e200: two of the products overflow,
where the library adds the logarithms of the factor and of the value, and
the third is below the largest double. A theorem of that record bounds the
logarithm of the product, which the logarithm of one more is above by less
than 1e-300.

The library takes its logarithms from the mathematics library, which the C
standard gives no accuracy for. A call is taken as within two units in the
last place of the function's value at its argument, which is above the
largest known errors of `log1p` and of `log` on the platforms the tests run
on in Gladman, Innocente, Mather, Ozaki and Zimmermann, "Accuracy of
Mathematical Functions in Single, Double, Double Extended, and Quadruple
Precision" (hal-03141101, table 3): for `log1p` 0.899 units for GNU libc,
0.667 for Apple's library and 1.44 for Microsoft's, and for `log` below 0.6
units for the three. Those are the largest errors a search found and no
library promises a bound, so the figure is an assumption that the tests on
the three platforms check.
"""

import math
import sys
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import DECIDE, UNLIMITED, Bounds, Certificates, cast, kernel_logarithm, lean
from lean_series import CONSTANT_64, ONE_VALUE, POSITIVE_64, POSITIVE_256
from lean_series import SERIES as SHARED

SMALL = "four_values_from_zero"
LARGE = "three_large_values"
FROM_ONE = "three_values_from_one"
SERIES = {SMALL: ["0", "0.5", "1.9", "3.25"], FROM_ONE: ["1", "1.9", "3.25"], LARGE: ["3e150", "1e200", "4e107"]}
LEAST_FACTOR = repr(float.fromhex("0x1p-1022"))
# What each record varies, with its series, its factor, and the name of the
# factor in the name of its theorem
RECORDS = [
    ("nothing", POSITIVE_64, "1", "1"),
    ("constant", CONSTANT_64, "1", "1"),
    ("count_small", SMALL, "1", "1"),
    ("count_least", ONE_VALUE, "1", "1"),
    ("count_large", POSITIVE_256, "1", "1"),
    ("setting", SMALL, "20", "20"),
    ("setting", FROM_ONE, LEAST_FACTOR, "the_least"),
    ("setting", LARGE, "1e200", "1e200"),
]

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
    # The theorem of a value under a factor, with its double and its bound
    proved = {}

    for varies, series, decimal, factor_name in RECORDS:
        if series in SHARED:
            xs = out.shared(series, *SHARED[series])
        elif series in out.series_files:
            xs = [Fraction(float(value)) for value in SERIES[series]]
        else:
            xs = out.series(series, SERIES[series], [], 0)
        factor = Fraction(float(decimal))
        name = f"log_factor_of_{factor_name}_{series}"
        overflows = [math.isinf(float(factor) * float(x)) for x in xs]
        assert any(overflows) == (series == LARGE)
        terms = []
        for place, x in enumerate(xs):
            product = factor * x
            call = f"Real.log (1 + {cast(factor)} * {cast(x)})"
            if product == 0:
                terms.append(("(compressed_zero_within _)", 0.0, Fraction(0)))
            elif (factor, x) in proved:
                terms.append(proved[factor, x])
            elif decimal == LEAST_FACTOR:
                # The product is a double, and the logarithm is below it by less than its square
                assert Fraction(float(factor) * float(x)) == product and product < Fraction(1, 2**1000)
                assert product >= Fraction(sys.float_info.min)
                expected, bound = out.term(
                    f"{name}_{place}",
                    call,
                    f"compressed_small_within (p := {lean(product)}) {DECIDE} {DECIDE} {DECIDE}",
                    (product / (1 + product), product),
                    Decimal(product.numerator) / Decimal(product.denominator),
                )
                assert Fraction(expected) == product
                proved[factor, x] = (f"{name}_{place}", expected, bound)
                terms.append(proved[factor, x])
            elif series != LARGE:
                one_more = 1 + product
                expected, bound = out.term(
                    f"{name}_{place}",
                    call,
                    f"compressed_term_within (q := {lean(one_more)}) {DECIDE} {DECIDE} {DECIDE}",
                    kernel_logarithm(one_more),
                    logarithm(one_more),
                )
                proved[factor, x] = (f"{name}_{place}", expected, bound)
                terms.append(proved[factor, x])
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
                f"which is 4 roundings (an assumption: the largest known errors in {PAPER}, are 0.520 units for "
                "log and 0.899 for log1p in GNU libc, 0.508 and 0.667 in Apple's library and 0.577 and 1.44 in "
                "Microsoft's, and no library promises a bound); where the product by the factor "
                "overflows, the calls of log for the factor and for the value, whose logarithms are above 0, "
                "and their sum, which the logarithm of one more than the product is above by less than 1e-300; "
                "where it does not, the product, which moves the logarithm by less than one rounding, and the "
                "call of log1p"
            )
        else:
            rounded = any(Fraction(float(factor) * float(x)) != factor * x for x in xs)
            assert rounded == (decimal == "20")
            roundings = 4 + rounded
            if rounded:
                reason = "the product by the factor, which moves the logarithm by less than one rounding; " + LOG1P
            else:
                reason = "no product by the factor is rounded; " + LOG1P
        with out.varying(varies, "lambda" if varies == "setting" else None):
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
                limit=f"set_option maxRecDepth {64 * len(xs)} in\n{UNLIMITED}" if len(xs) >= 64 else "",
            )

    out.store("logarithm", "Logarithm", ["Logarithm"], "the logarithm of each value of a series")


if __name__ == "__main__":
    main()
