# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes four series, the Petrosian, the Katz and the Higuchi fractal
dimension of them and of the series of lean_series.py, and a theorem for
each that Lean checks.

usage: lean_fractal.py

The series go to ../series, the values to ../values/lean_fractal.json and
../values/lean_fractal_large.json, and the theorems to
spec/XtractSpec/Records/Fractal.lean and FractalLarge.lean, the second of
each for the series of 4096 values. The logarithm of each scale of the
Higuchi dimension has one theorem, in Fractal.lean, which FractalLarge.lean
imports. Each series is stored in decimal, as a prefix and a cycle that
follows it a number of times, and a dimension is that of the doubles nearest
its values, which is what the library is given: the theorems state each
double as a fraction. A theorem
says of the expected value of a record that it is the value of the
feature's definition, or within half a unit in its last place of it. This
script only proposes the values; run `lake build` in spec to have them
checked.

The series of lean_series.py have 1024 values, and the large one 4096. A
record at a level has the series of the record that varies nothing times a
power of two. A constant has a Petrosian dimension of 1, as the series of
two values has, and neither has a Katz or a Higuchi dimension: the diameter
is not above the mean step, and the mean curve length is 0. The Higuchi
dimension at its default largest scale of 10 takes 20 values at least,
which the fourth series of this script has.

The Petrosian and the Katz dimension are each the logarithm of a whole
number over the logarithm of a rational: for the Petrosian dimension the
count of the values, and a rational that the count of the changes of sign
of the differences gives, and for the Katz dimension the count of the
steps, and the diameter of the series over the mean length of a step. The
script proposes the double nearest the dimension, and the kernel compares
the quotient of the bounds that it computes for the two logarithms with the
double: the script asserts that two fractions which that quotient is between
are within half a unit of the double. The first
series has 16 values of which two are equal and next to each other, whose
difference of 0 counts as not below 0. The second only rises: it has no
change of sign and its diameter is the length of its path, and both
dimensions are 1. The third has 120 values.

For the Petrosian dimension the library takes each difference rounded. The
script asserts that each rounded difference is below 0 when the exact one
is, and only then. For the Katz dimension the library gives a result where
its rounded diameter is above its rounded mean step, and the script asserts
that the bounds of the two leave that comparison as the exact one.

The Higuchi dimension is the slope of the line of least squares through the
logarithm of the mean curve length at each scale, against the logarithm of
one over the scale. The script writes a theorem for each logarithm, which
the kernel places between two decimals of 25 places. The kernel carries
those through the sums, the products and the quotient of the slope, and
compares the result with the double that the script proposes. The first
series has a record at a largest scale of 3 and one at the least, 2, and
the third at the default largest scale of 10.

A tolerance is the most that the library's own operations can move the
result: each constant, difference, sum, product and quotient, and each
logarithm are carried with their bounds. The library takes a logarithm from the
mathematics library, which the C standard gives no accuracy for. A call is
taken as within two units in the last place of the logarithm of its
argument, which is above the largest known errors of `log10` and of `log` on
the platforms the tests run on in Gladman, Innocente, Mather, Ozaki and
Zimmermann, "Accuracy of Mathematical Functions in Single, Double, Double
Extended, and Quadruple Precision" (hal-03141101, table 3): for `log10` 1.62
units for GNU libc, 0.514 for Apple's library and 0.633 for Microsoft's, and
for `log` 0.577 at most. Those are the largest errors a search found and no
library promises a bound, so the figure is an assumption that the tests on the
three platforms check.
"""

import math
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    UNLIMITED,
    Bounds,
    Carried,
    Certificates,
    cast,
    constant,
    half_unit,
    kernel_logarithm,
    lean,
    logarithm_of,
)

from lean_series import CONSTANT, LARGE, POSITIVE, SCALED_DOWN, SCALED_UP, SIGNED, TWO_VALUES
from lean_series import SERIES as SHARED

TURNS = "sixteen_values_with_a_level_step"
RISING = "eight_rising_values"
LONG = "tenths_with_turns_cycle_of_120"
TWENTY = "twenty_tenths_with_turns"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    TURNS: (
        ["0.4", "1.3", "0.9", "0.9", "2.1", "1.6", "2.4", "3.2", "2.8", "1.1", "1.5", "0.2", "0.7", "1.9", "1.4"]
        + ["2.6"],
        [],
        0,
    ),
    RISING: (["-1.5", "-0.3", "0.1", "0.8", "2.2", "2.9", "4.1", "4.6"], [], 0),
    LONG: ([], ["0.3", "0.8", "1.4", "0.9", "0.2", "0.6", "1.7", "1.2", "1.1", "0.5", "0.7", "1.0"], 10),
    TWENTY: (
        ["1.6", "0.4", "0.9", "1.3", "0.1", "0.8", "1.9", "1.5"],
        ["0.3", "0.8", "1.4", "0.9", "0.2", "0.6", "1.7", "1.2", "1.1", "0.5", "0.7", "1.0"],
        1,
    ),
}
# What the records of each series of lean_series.py vary
VARIATIONS = {
    POSITIVE: "nothing",
    SIGNED: "sign",
    CONSTANT: "constant",
    SCALED_UP: "level_up",
    SCALED_DOWN: "level_down",
    LARGE: "count_large",
    TWO_VALUES: "count_least",
}
# The series whose differences are all 0 or are one, which have no Katz and
# no Higuchi dimension
WITHOUT_A_PATH = (CONSTANT, TWO_VALUES)
DEFAULT_SCALE = 10
LEAST_SCALE = 2
LOG10 = (
    "a call of log10 is taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log10 in table 3 of Gladman, Innocente, Mather, Ozaki and "
    "Zimmermann, hal-03141101, are 1.62 units for GNU libc and below one unit for the libraries of Apple and "
    "Microsoft, and no library promises a bound)"
)


def limit(xs):
    """The line of options for a theorem about the path of a series or its
    curves: the fold of the diameter is deeper than Lean's default depth of
    recursion allows from 1024 values, and 4096 values take more steps than
    it allows a declaration by default."""
    if len(xs) < 1024:
        return ""
    return f"set_option maxRecDepth {16 * len(xs)} in\n" + UNLIMITED * (len(xs) > 1024)


def fall_changes(xs):
    """The count of the differences after the first that are below 0 where
    the one before is not, or are not where the one before is."""
    falls = [after - before < 0 for before, after in zip(xs, xs[1:])]
    return sum(first != second for first, second in zip(falls, falls[1:]))


def quotient_of_logarithms(whole, rational):
    """The logarithm of the whole number over that of the fraction, to 60
    digits."""
    with localcontext() as context:
        context.prec = 60
        return Decimal(whole).ln() / (Decimal(rational.numerator) / Decimal(rational.denominator)).ln()


def quotient_bounds(whole, rational):
    """Two fractions that have between them the two that the kernel
    computes for the logarithm of the whole number over that of the
    fraction, as `logQuotientBounds` of Fractal.lean has them."""
    return Bounds.div(kernel_logarithm(Fraction(whole)), kernel_logarithm(rational))


def petrosian(out, series, xs):
    n = len(xs)
    # The library's rounded difference has the sign of the exact one
    assert all((float(after) - float(before) < 0) == (after < before) for before, after in zip(xs, xs[1:]))
    changes = fall_changes(xs)
    assert (changes == 0) == (series in (RISING, *WITHOUT_A_PATH))
    assert series not in SERIES or any(before == after for before, after in zip(xs, xs[1:])) == (series == TURNS)
    call = f"petrosianFractalDimension ({series}.map (↑) : List ℝ)"
    if changes == 0:
        out.rational(
            "petrosian_fractal_dimension",
            series,
            call,
            f"petrosianFractalDimension_eq_one {DECIDE} {DECIDE}",
            Fraction(1),
            0,
            "no difference changes sign: the count over itself is 1, whose logarithm is 0, and the result is "
            "the quotient of the logarithm of the count by itself",
        )
        return
    rational = Fraction(n**2) / (n + Fraction(2, 5) * changes)
    value = quotient_of_logarithms(n, rational)
    theorem, expected, _ = out.placed(
        call,
        f"petrosianFractalDimension_within (n := {n}) (c := {changes}) (q := {lean(rational)}) "
        f"{DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}",
        quotient_bounds(n, rational),
        value,
    )
    # The library's expressions, in its order
    log_n = logarithm_of(n, 10)
    library = log_n / (log_n + logarithm_of(Carried(n) / (Carried(n) + constant("0.4") * changes), 10))
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(expected)))
    reason = (
        f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
        f"count of the values and the count of the changes, with the constant 0.4 as its double; {LOG10}"
    )
    feature = "petrosian_fractal_dimension"
    out.add(feature, series, theorem, expected, True, None, roundings, reason, False)


def katz(out, series, xs):
    steps = len(xs) - 1
    exact_length = sum((abs(after - before) for before, after in zip(xs, xs[1:])), Fraction(0))
    exact_diameter = max(abs(x - xs[0]) for x in xs[1:])
    # The library's expressions, in its order
    length = Carried(0)
    diameter = Carried(0)
    for before, after in zip(xs, xs[1:]):
        length = length + abs(Carried(after) - before)
        step = abs(Carried(after) - xs[0])
        diameter = Carried(max(step.exact, diameter.exact), max(step.bound, diameter.bound))
    mean_step = length / steps
    assert (length.exact, diameter.exact) == (exact_length, exact_diameter)
    # The library gives a result where its diameter is above its mean step
    assert diameter.exact - diameter.bound > mean_step.exact + mean_step.bound
    rational = exact_diameter / (exact_length / steps)
    library = logarithm_of(steps, 10) / logarithm_of(diameter / mean_step, 10)
    call = f"katzFractalDimension ({series}.map (↑) : List ℝ)"
    feature = "katz_fractal_dimension"
    if rational == steps:
        assert series == RISING
        roundings = math.ceil(library.bound / ROUNDING)
        assert abs(library.exact - 1) < Fraction(1, 10**40)
        out.rational(
            feature,
            series,
            call,
            f"katzFractalDimension_eq_one (m := {steps}) {DECIDE} {DECIDE} {DECIDE}",
            Fraction(1),
            roundings,
            f"at most {roundings} times the rounding of the result, which the library limits to 1 from below: "
            f"its expressions carried from the values; {LOG10}",
        )
        return
    value = quotient_of_logarithms(steps, rational)
    theorem, expected, _ = out.placed(
        call,
        f"katzFractalDimension_within (m := {steps}) (r := {lean(rational)}) "
        f"{DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}",
        quotient_bounds(steps, rational),
        value,
    )
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(expected)))
    reason = (
        f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
        f"values; {LOG10}"
    )
    out.add(feature, series, theorem, expected, True, None, roundings, reason, False, limit=limit(xs))


def mean_curve_length(xs, scale):
    """The mean of the lengths of the curves through every `scale`-th
    value, as the definition has it."""
    n = len(xs)
    total = Fraction(0)
    for start in range(scale):
        segments = (n - start - 1) // scale
        curve = sum(
            (abs(xs[start + (j + 1) * scale] - xs[start + j * scale]) for j in range(segments)), Fraction(0)
        )
        total += curve * (n - 1) / (segments * scale**2)
    return total / scale


def library_higuchi(xs, largest):
    """The library's expressions, in its order, carried from the values."""
    n = len(xs)
    sum_x = sum_y = sum_xx = sum_xy = Carried(0)
    for scale in range(1, largest + 1):
        mean_length = Carried(0)
        for start in range(scale):
            segments = (n - start - 1) // scale
            curve = Carried(0)
            for j in range(1, segments + 1):
                curve = curve + abs(Carried(xs[start + j * scale]) - xs[start + (j - 1) * scale])
            mean_length = mean_length + curve * (n - 1) / (segments * scale * scale)
        mean_length = mean_length / scale
        assert mean_length.exact == mean_curve_length(xs, scale)
        log_scale = -logarithm_of(scale)
        log_length = logarithm_of(mean_length)
        sum_x = sum_x + log_scale
        sum_y = sum_y + log_length
        sum_xx = sum_xx + log_scale * log_scale
        sum_xy = sum_xy + log_scale * log_length
    return (largest * sum_xy - sum_x * sum_y) / (largest * sum_xx - sum_x * sum_x)


def slope_bounds(bounds):
    """The bounds of the slope of least squares from those of the two
    coordinates of each point, as `slopeBounds` has them, and those of its
    denominator."""
    count = Bounds.exactly(len(bounds))
    firsts = Bounds.sum(first for first, _ in bounds)
    seconds = Bounds.sum(second for _, second in bounds)
    products = Bounds.sum(Bounds.mul(first, second) for first, second in bounds)
    squares = Bounds.sum(Bounds.mul(first, first) for first, _ in bounds)
    denominator = Bounds.sub(Bounds.mul(count, squares), Bounds.mul(firsts, firsts))
    numerator = Bounds.sub(Bounds.mul(count, products), Bounds.mul(firsts, seconds))
    return Bounds.div(numerator, denominator), denominator


def higuchi(out, series, xs, largest, logarithms, name=None):
    """Adds the record of the series at a largest scale. `logarithms` has
    the theorem of each logarithm that a record before this one took, which
    a scale has one of and a series one a scale, and `(series, scale)` the
    theorem of the mean curve length of the series at the scale."""
    assert LEAST_SCALE <= largest <= len(xs) // 2
    scales = [Fraction(1, scale) for scale in range(1, largest + 1)]
    lengths = [mean_curve_length(xs, scale) for scale in range(1, largest + 1)]
    assert all(length > 0 for length in lengths)
    proofs, bounds, curves = [], [], []
    for scale, (inverse, length) in enumerate(zip(scales, lengths), start=1):
        if (series, scale) not in logarithms:
            logarithms[series, scale] = f"higuchi_curve_{scale}_{series}"
            out.blocks.append(
                f"{limit(xs)}theorem {logarithms[series, scale]} :\n"
                f"    meanCurveLengthWalked {series} {scale} = {lean(length)} := by\n  decide +kernel\n"
            )
        curves.append(logarithms[series, scale])
        if scale not in logarithms:
            logarithms[scale] = out.logarithm(f"higuchi_scale_{scale}", inverse)
        if (scale, series) not in logarithms:
            logarithms[scale, series] = out.logarithm(f"higuchi_length_{scale}_{series}", length)
        of_scale, scale_bounds = logarithms[scale]
        of_length, length_bounds = logarithms[scale, series]
        proofs.append(f"⟨{of_scale}, {of_length}⟩")
        bounds.append((scale_bounds, length_bounds))
    with localcontext() as context:
        context.prec = 60
        points = [
            (
                (Decimal(inverse.numerator) / Decimal(inverse.denominator)).ln(),
                (Decimal(length.numerator) / Decimal(length.denominator)).ln(),
            )
            for inverse, length in zip(scales, lengths)
        ]
        sum_x = sum(x for x, _ in points)
        sum_y = sum(y for _, y in points)
        value = (largest * sum(x * y for x, y in points) - sum_x * sum_y) / (
            largest * sum(x * x for x, _ in points) - sum_x * sum_x
        )
    expected = float(value)
    bound = half_unit(expected)
    slope, denominator = slope_bounds(bounds)
    assert denominator[0] > 0
    assert Fraction(expected) - bound <= slope[0] and slope[1] <= Fraction(expected) + bound
    library = library_higuchi(xs, largest)
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * abs(Fraction(expected))))
    gathered = " ".join(f"(.cons {proof}" for proof in proofs) + " .nil" + ")" * len(proofs)
    each_curve = " ".join(f"(.cons {curve}" for curve in curves) + " .nil" + ")" * len(curves)
    pairs = ",\n      ".join(f"({Bounds.lean(first)}, {Bounds.lean(second)})" for first, second in bounds)
    theorem = (
        f"|higuchiFractalDimension {largest} ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  higuchiFractalDimension_within\n"
        f"    (scales := [{', '.join(lean(inverse) for inverse in scales)}])\n"
        f"    (lengths := [{', '.join(lean(length) for length in lengths)}])\n"
        f"    (bounds := [{pairs}])\n"
        f"    {DECIDE}\n    {each_curve}\n    {gathered}\n    {DECIDE} {DECIDE}"
    )
    reason = (
        f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
        f"values; a call of log is taken as within two units in the last place of the logarithm, which is 4 "
        f"roundings (an assumption: the largest known errors of log in table 3 of Gladman, Innocente, Mather, "
        f"Ozaki and Zimmermann, hal-03141101, are 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 "
        f"for Microsoft's, and no library promises a bound)"
    )
    feature = "higuchi_fractal_dimension"
    out.add(feature, series, theorem, expected, True, {"k_max": largest}, roundings, reason, False, name)


def main():
    out, large = Certificates(), Certificates()
    # The logarithm of each scale has one theorem, in the module that the other imports
    logarithms = {
        scale: out.logarithm(f"higuchi_scale_{scale}", Fraction(1, scale)) for scale in range(1, DEFAULT_SCALE + 1)
    }
    large_logarithms = dict(logarithms)
    for series, varies in VARIATIONS.items():
        into, taken = (large, large_logarithms) if series == LARGE else (out, logarithms)
        xs = into.shared(series, *SHARED[series])
        with into.varying(varies):
            petrosian(into, series, xs)
            if series not in WITHOUT_A_PATH:
                katz(into, series, xs)
                higuchi(into, series, xs, DEFAULT_SCALE, taken)
    for series, (prefix, cycle, repeats) in SERIES.items():
        xs = out.series(series, prefix, cycle, repeats)
        if series == TWENTY:
            assert len(xs) == 2 * DEFAULT_SCALE
            with out.varying("count_least"):
                higuchi(out, series, xs, DEFAULT_SCALE, logarithms)
            continue
        with out.varying("count_small"):
            petrosian(out, series, xs)
            katz(out, series, xs)
            if series == LONG:
                higuchi(out, series, xs, DEFAULT_SCALE, logarithms)
        if series == TURNS:
            with out.varying("setting", "k_max"):
                higuchi(out, series, xs, 3, logarithms)
                higuchi(out, series, xs, LEAST_SCALE, logarithms, f"higuchi_fractal_dimension_{series}_to_scale_2")
    out.store("fractal", "Fractal", ["Fractal"], "the Petrosian, the Katz and the Higuchi fractal dimension")
    large.store(
        "fractal_large",
        "FractalLarge",
        ["Fractal", "Records.Fractal"],
        "the Petrosian, the Katz and the Higuchi fractal dimension at a large count of values",
        script="fractal",
    )


if __name__ == "__main__":
    main()
