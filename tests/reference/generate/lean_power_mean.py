# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes series and the power mean of each at several orders, and a theorem
for every one of those values that Lean checks.

usage: lean_power_mean.py

The series of this script go to ../series, the values to
../values/lean_power_mean.json and the theorems to
spec/XtractSpec/Records/PowerMean.lean. Each series is stored in decimal, as
a prefix and a cycle that follows it a number of times, and the power mean is
that of the doubles nearest its values, which is what the library is given:
the theorems state each double as a fraction. A theorem says that an expected
value is the value of the feature's definition, or within half a unit in its
last place of it. This script only proposes the values; run `lake build` in
spec to have them checked.

At an order of 1, its default, the power mean is the mean. It has a record
there at each series that lean_series.py writes at 1024 and 4096 values above
0: the record that varies nothing, one at 4096 values, one at each level, one
at a series of one value repeated and one at the least count. The record at
a small count is at the first series of this script, the values 1, 2 and 3.

The other records vary the order. The series of 1024 values has one at an
order of 2, the root mean square, at 3 and at -1, where the library adds the
powers of the values, and at 0, the geometric mean. The values 1, 2 and 3
have the same four: their largest is 3 times their smallest, and at 3 and at
-1 the library takes the mean about their geometric mean. The second series
is two squares and two values of 0. At an order of a half its power mean is
the square of the mean of the roots, 25/16, and at an order of -1 and of 0 it
is 0.

A mean of powers is a rational at an order that is a whole number, and so is
a product. The kernel compares it with two powers of rationals, which takes
no root.

The library takes each logarithm, exponential, power and cube root from the
mathematics library, which the C standard gives no accuracy for. A call of
`log`, `exp`, `log1p` or `pow` is taken as within two units in the last place
of the function's value at its argument, and one of `cbrt` or `expm1` as
within four, which is above the largest known errors on the platforms the
tests run on in Gladman, Innocente, Mather, Ozaki and Zimmermann, "Accuracy
of Mathematical Functions in Single, Double, Double Extended, and Quadruple
Precision" (hal-03141101, table 3): for `cbrt` 3.67 units for GNU libc, 0.729
for Apple's library and 1.86 for Microsoft's, for `expm1` 0.913, 0.706 and
3.06, for `log1p` 0.899, 0.667 and 1.44, for `pow` 0.523, 0.757 and 0.505,
for `log` 0.577 at most, and for `exp` 0.511, 0.521 and 1.50. Those are the
largest errors a search found and no library promises a bound, so the figures
are an assumption that the tests on the three platforms check.
"""

import math
import sys
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import DECIDE, Certificates, cast, geometric_mean_roundings, half_unit, nearest_root_of
from lean_series import CONSTANT, LARGE, ONE_VALUE, POSITIVE, SCALED_DOWN, SCALED_UP
from lean_series import SERIES as SHARED
from lean_statistics import mean_roundings, rms_roundings

NEAR = "three_values_near_each_other"
SQUARES = "two_squares_and_two_values_of_0"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    NEAR: (["1", "2", "3"], [], 0),
    SQUARES: (["4", "0", "9", "0"], [], 0),
}
# What the record at the default order of a series of lean_series.py varies
VARIATIONS = {
    POSITIVE: "nothing",
    LARGE: "count_large",
    SCALED_UP: "level_up",
    SCALED_DOWN: "level_down",
    CONSTANT: "constant",
    ONE_VALUE: "count_least",
}
HALF = Fraction(1, 2)
# An order as Lean writes it, and in the name of a theorem
ORDERS = {
    1: ("1", ""),
    2: ("2", "_at_order_2"),
    3: ("3", "_at_order_3"),
    0: ("0", "_at_order_0"),
    -1: ("(-1)", "_at_order_minus_1"),
    HALF: ("(1 / 2)", "_at_order_a_half"),
}
# The largest product of the magnitude of the order and the logarithm of the
# largest value over the smallest at which the library takes the mean about
# the geometric mean
ABOUT_GEOMETRIC = 4.0
ASSUMPTION = (
    "(an assumption: the largest known errors in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
    "hal-03141101, are {}, and no library promises a bound)"
)
CBRT = "the call of cbrt, taken as within four units in the last place of its value, which is 8 roundings " + (
    ASSUMPTION.format("3.67 units in GNU libc, 0.729 in Apple's library and 1.86 in Microsoft's")
)
POW = "the call of pow, taken as within two units in the last place of its value, which is 4 roundings " + (
    ASSUMPTION.format("0.523 units in GNU libc, 0.757 in Apple's library and 0.505 in Microsoft's")
)
CALLS = (
    "each call of log, of log1p and of exp is taken as within two units in the last place of its value, which is "
    "4 roundings, and each call of expm1 as within four, 8 roundings "
) + ASSUMPTION.format(
    "0.520 units for log, 0.899 for log1p, 0.511 for exp and 0.913 for expm1 in GNU libc, 0.508, 0.667, 0.521 "
    "and 0.706 in Apple's library and 0.577, 1.44, 1.50 and 3.06 in Microsoft's"
)


def data(series):
    """The series as a list of real numbers in Lean."""
    return f"({series}.map (↑) : List ℝ)"


def about_geometric(xs, order):
    """Whether the library takes the power mean of the fractions above 0
    about their geometric mean."""
    product = abs(order) * (math.log(float(max(xs))) - math.log(float(min(xs))))
    assert abs(product - ABOUT_GEOMETRIC) > 1e-6
    return product <= ABOUT_GEOMETRIC


def of_powers_roundings(xs, order):
    """The roundings of the library's power mean of the fractions above 0
    at an order of 3 or of -1, where it adds their powers, and the reason."""
    n = len(xs)
    mean_power = sum(x**order for x in xs) / n
    # The mean power is a double at its own spacing, so the library adds the powers as they are
    assert Fraction(sys.float_info.min) / Fraction(sys.float_info.epsilon) < mean_power < sys.float_info.max / 2
    if order == 3:
        return math.ceil(Fraction(n + 2, 3)) + 8, (
            f"the cube of every value, two products; the {n - 1} additions; the division by the count: {n + 2} "
            f"roundings of the mean cube, a third as many of its root; {CBRT}"
        )
    assert order == -1
    return n + 5, (
        f"the reciprocal of every value; the {n - 1} additions; the division by the count; {POW}, at an order of "
        "-1, whose reciprocal is exact"
    )


def about_geometric_roundings(xs, order):
    """The roundings of the library's power mean of the fractions above 0
    where it takes the mean about their geometric mean, and the reason."""
    n = len(xs)
    with localcontext() as context:
        context.prec = 60
        p = abs(Decimal(order.numerator) / Decimal(order.denominator))
        logarithms = [(Decimal(x.numerator) / Decimal(x.denominator)).ln() for x in xs]
        mean = sum(logarithms) / n
        arguments = [(logarithm - mean) * p * (1 if order > 0 else -1) for logarithm in logarithms]
        terms = [argument.exp() - 1 for argument in arguments]
        # The quotient moves its logarithm by a rounding of 1; the logarithm and the product
        # by the order move the argument of expm1 by 5 roundings of it; expm1 turns that
        # into as large a part of the exponential, and its call is 8 roundings of its value
        moved = sum((p + 5 * abs(a)) * a.exp() + 8 * abs(t) for a, t in zip(arguments, terms))
        moved += (n - 1) * sum(abs(t) for t in terms)
        total = sum(terms) / n
        moved = moved / n + abs(total)
        logarithm = (1 + total).ln()
        moved = (moved / (1 + total) + 5 * abs(logarithm)) / p
        # The library's geometric mean is within 1e-12 of the one here, which moves the count
        # by less than 1
        moved = math.ceil(moved) + 1
    return moved + 5, (
        f"{CALLS}; the library takes the mean about the geometric mean of the values above 0: the quotient of each "
        "by it, the logarithm, the product by the order and the call of expm1, the additions, the division by the "
        "count, the call of log1p, the division by the order, the call of exp and the product by the geometric "
        "mean, which give the power mean whatever value stands for the geometric mean, so its own roundings do "
        "not count; a quotient moves its logarithm by one rounding of 1, the logarithm and the product by the "
        "order move the argument of expm1 by 5 roundings of it, which expm1 turns into as large a part of the "
        "exponential, each addition rounds the sum by at most a rounding of the sum of the magnitudes, and log1p "
        "and the division by the order turn what the mean is moved by into a part of the result: counted at these "
        f"values, {moved} roundings; the call of exp and the product"
    )


def with_zeros_roundings(xs, order):
    """The roundings that the values of 0 among the fractions add at an
    order above 0, and the reason, or none."""
    if all(x > 0 for x in xs):
        return 0, ""
    # The library multiplies by the root of twice the order twice, and at an order of 1 that root is the quotient
    assert 2 * order == 1
    return math.ceil(1 / order) + 2, (
        "; the quotient of the count of the values above 0 by the count, which is its own root of twice the order "
        "and whose rounding the two roots divide by the order; the two products of the mean of the values above "
        "0 by that root"
    )


def tolerance_of(xs, order):
    """The roundings of the library's power mean of the fractions, none of
    which is below 0, and the reason."""
    above = [x for x in xs if x > 0]
    if len(above) < len(xs) and order <= 0:
        return 0, "a value is 0, for which the library gives 0 without arithmetic"
    if order == 1:
        return mean_roundings(xs)
    if order == 2:
        return rms_roundings(xs)
    if order == 0:
        return geometric_mean_roundings(xs)
    if about_geometric(above, order):
        roundings, reason = about_geometric_roundings(above, Fraction(order))
    else:
        roundings, reason = of_powers_roundings(above, order)
    more, of_zeros = with_zeros_roundings(xs, order)
    return roundings + more, reason + of_zeros


def stated(out, series, order, lemma, value, roundings, reason):
    """Adds the record of a power mean that is the fraction `value`."""
    call, name = ORDERS[order]
    out.rational(
        "power_mean",
        series,
        f"powerMean {data(series)} {call}",
        lemma,
        value,
        roundings,
        reason,
        {"order": float(order)},
        name=f"power_mean_{series}{name}",
    )


def of_root(out, series, order, value, count, roundings, reason):
    """Adds the record of a power mean that is the root `count` of the
    fraction `value`: of the mean of the powers at an order that is a whole
    number above 0, and of the product at an order of 0."""
    call, name = ORDERS[order]
    call = f"powerMean {data(series)} {call}"
    lemma = "powerMean_zero" if order == 0 else "powerMean"
    given = DECIDE if order == 0 else f"(k := {order}) (by norm_num) (by decide)"
    expected = nearest_root_of(value, count)
    exact = Fraction(expected) ** count == value
    if exact:
        theorem = f"{call} = {cast(expected)} :=\n  {lemma}_eq_of_rat {given} {DECIDE} {DECIDE}"
    else:
        bound = half_unit(expected)
        assert (Fraction(expected) - bound) ** count <= value <= (Fraction(expected) + bound) ** count
        theorem = (
            f"|{call} - {cast(expected)}| ≤ {cast(bound)} :=\n"
            f"  {lemma}_within_of_rat {given} {DECIDE} {DECIDE} {DECIDE} {DECIDE}"
        )
    out.add(
        "power_mean",
        series,
        theorem,
        expected,
        True,
        {"order": float(order)},
        roundings,
        reason,
        exact,
        f"power_mean_{series}{name}",
    )


def power_mean(out, series, xs, order):
    """Adds the record of the power mean of the series at the order."""
    n = len(xs)
    roundings, reason = tolerance_of(xs, order)
    assert all(x >= 0 for x in xs)
    if order == 1:
        stated(out, series, order, "powerMean_one_cast _", sum(xs) / n, roundings, reason)
    elif order in (2, 3):
        of_root(out, series, order, sum(x**order for x in xs) / n, order, roundings, reason)
    elif 0 in xs:
        assert order in (0, -1)
        lemma = "powerMean_zero_of_zero_cast" if order == 0 else "powerMean_of_neg_of_zero_cast (by norm_num)"
        stated(out, series, order, f"{lemma} {DECIDE}", Fraction(0), roundings, reason)
    elif order == 0:
        of_root(out, series, order, math.prod(xs), n, roundings, reason)
    else:
        assert order == -1
        stated(out, series, order, f"powerMean_neg_one_cast {DECIDE}", n / sum(1 / x for x in xs), roundings, reason)


def of_squares(out, series, xs):
    """Adds the record of the power mean of the series at an order of a
    half, where each value is the square of a fraction."""
    roots = [Fraction(math.isqrt(x.numerator), math.isqrt(x.denominator)) for x in xs]
    roundings, reason = tolerance_of(xs, HALF)
    assert [root**2 for root in roots] == xs
    stated(
        out,
        series,
        HALF,
        f"powerMean_half_cast (roots := [{', '.join(str(root) for root in roots)}]) {DECIDE} {DECIDE}",
        (sum(roots) / len(roots)) ** 2,
        roundings,
        reason,
    )


def main():
    out = Certificates()

    for series, varies in VARIATIONS.items():
        xs = out.shared(series, *SHARED[series])
        with out.varying(varies):
            power_mean(out, series, xs, 1)
    doubles = {series: out.series(series, *of) for series, of in SERIES.items()}
    with out.varying("count_small"):
        power_mean(out, NEAR, doubles[NEAR], 1)

    with out.varying("setting", "order"):
        for series, xs in ((POSITIVE, out.shared(POSITIVE, *SHARED[POSITIVE])), (NEAR, doubles[NEAR])):
            for order in (2, 3, -1, 0):
                power_mean(out, series, xs, order)
            # The library adds the powers of the first and takes the mean of the second about the geometric mean
            assert [about_geometric(xs, order) for order in (3, -1)] == [series == NEAR] * 2
        xs = doubles[SQUARES]
        assert 0 in xs and about_geometric([x for x in xs if x > 0], HALF)
        of_squares(out, SQUARES, xs)
        for order in (-1, 0):
            power_mean(out, SQUARES, xs, order)

    out.store("power_mean", "PowerMean", ["PowerMean"], "the power mean of a series")


if __name__ == "__main__":
    main()
