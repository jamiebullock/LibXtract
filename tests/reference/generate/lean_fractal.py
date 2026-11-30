# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes three series, the Petrosian, the Katz and the Higuchi fractal
dimension of each, and a theorem for each that Lean checks.

usage: lean_fractal.py

The series go to ../series, the values to ../values/lean_fractal.json and
the theorems to spec/XtractSpec/Records/Fractal.lean. Each series is stored
in decimal, as a prefix and a cycle that follows it a number of times, and
a dimension is that of the doubles nearest its values, which is what the
library is given: the theorems state each double as a fraction. A theorem
says of the expected value of a record that it is the value of the
feature's definition, or within half a unit in its last place of it. This
script only proposes the values; run `lake build` in spec to have them
checked.

The Petrosian and the Katz dimension are each the logarithm of a whole
number over the logarithm of a rational: for the Petrosian dimension the
count of the values, and a rational that the count of the changes of sign
of the differences gives, and for the Katz dimension the count of the
steps, and the diameter of the series over the mean length of a step. The
script proposes the double nearest the dimension and two decimals of 20
places that enclose it, LeanCert proves that the logarithm of the whole
number is between the two decimals, each times the logarithm of the
rational, and the kernel compares the decimals with the double. The first
series has 16 values of which two are equal and next to each other, whose
difference of 0 counts as not below 0. The second only rises: it has no
change of sign and its diameter is the length of its path, and both
dimensions are 1. The third has 120 values.

For the Petrosian dimension the library takes each difference rounded. The
script asserts that each rounded difference is below 0 when the exact one
is, and only then. For the Katz dimension the library gives a result where
its rounded diameter is above its rounded mean step, and the script asserts
that the bounds of the two leave that comparison as the exact one.

The Higuchi dimension is the slope of the line of least squares through
the logarithm of the mean curve length at each scale, against the logarithm
of one over the scale. The script writes a theorem for each logarithm,
which LeanCert places between two decimals of 25 places. The kernel carries
those through the sums, the products and the quotient of the slope, and
compares the result with the double that the script proposes. The first
series has a record at a largest scale of 3, and the third at the default
largest scale of 10.

A tolerance is the most that the library's own operations can move the
result: each constant, difference, sum, product and quotient, and each
logarithm are carried with their bounds. The library takes a logarithm from the
mathematics library, which the C standard gives no accuracy for. A call is
taken as within two units in the last place of the logarithm of its
argument, which is above every largest known error of `log10` and of `log`
in Gladman, Innocente, Mather, Ozaki and Zimmermann, "Accuracy of
Mathematical Functions in Single, Double, Double Extended, and Quadruple
Precision" (hal-03141101, table 3): for `log10` 1.62 units for GNU libc,
0.514 for Apple's library and 0.633 for Microsoft's, and for `log` 0.577 at
most. Those are the largest errors a search found and no library promises a
bound, so the figure is an assumption that the tests on the three platforms
check.
"""

import math
from decimal import ROUND_CEILING, ROUND_FLOOR, Decimal, localcontext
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
    lean,
    logarithm_of,
)

TURNS = "sixteen_values_with_a_level_step"
RISING = "eight_rising_values"
LONG = "tenths_with_turns_cycle_of_120"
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
}
PLACES = 20
# The largest scale of the Higuchi dimension that a series has a record for
LARGEST_SCALE = {TURNS: 3, LONG: 10}
LOG10 = (
    "a call of log10 is taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log10 in table 3 of Gladman, Innocente, Mather, Ozaki and "
    "Zimmermann, hal-03141101, are 1.62 units for GNU libc and below one unit for the libraries of Apple and "
    "Microsoft, and no library promises a bound)"
)


def fall_changes(xs):
    """The count of the differences after the first that are below 0 where
    the one before is not, or are not where the one before is."""
    falls = [after - before < 0 for before, after in zip(xs, xs[1:])]
    return sum(first != second for first, second in zip(falls, falls[1:]))


def enclosing(value):
    """The two decimals that have the value between them, the double
    nearest it and half a unit in its last place, which has the two within
    it."""
    place = Decimal(1).scaleb(-PLACES)
    lo = Fraction(value.quantize(place, rounding=ROUND_FLOOR))
    hi = Fraction(value.quantize(place, rounding=ROUND_CEILING))
    expected = float(value)
    bound = half_unit(expected)
    assert Fraction(expected) - bound <= lo and hi <= Fraction(expected) + bound
    return lo, hi, expected, bound


def quotient_of_logarithms(whole, rational):
    """The logarithm of the whole number over that of the fraction, to 60
    digits."""
    with localcontext() as context:
        context.prec = 60
        return Decimal(whole).ln() / (Decimal(rational.numerator) / Decimal(rational.denominator)).ln()


def comparisons(out, whole, rational, lo, hi):
    """The two steps in which LeanCert proves that the logarithm of the
    whole number is between the two decimals, each times the logarithm of
    the fraction."""
    tactic = out.leancert()
    return (
        f"  have lower : ({lean(lo)} : ℝ) * Real.log ({lean(rational)}) ≤ Real.log {whole} := by\n    {tactic}\n"
        f"  have upper : Real.log {whole} ≤ ({lean(hi)} : ℝ) * Real.log ({lean(rational)}) := by\n    {tactic}\n"
    )


def petrosian(out, series, xs):
    n = len(xs)
    # The library's rounded difference has the sign of the exact one
    assert all((float(after) - float(before) < 0) == (after < before) for before, after in zip(xs, xs[1:]))
    changes = fall_changes(xs)
    assert (changes == 0) == (series == RISING)
    assert any(before == after for before, after in zip(xs, xs[1:])) == (series == TURNS)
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
    lo, hi, expected, bound = enclosing(value)
    theorem = (
        f"|{call} - {cast(expected)}| ≤ {cast(bound)} := by\n"
        + comparisons(out, n, rational, lo, hi)
        + f"  exact petrosianFractalDimension_within (n := {n}) (c := {changes}) (q := {lean(rational)}) "
        f"(lo := {lean(lo)}) (hi := {lean(hi)}) {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE} "
        f"(by push_cast; exact lower) (by push_cast; exact upper) {DECIDE}"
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
    out.add(feature, series, theorem, expected, True, None, roundings, reason, False, limit=UNLIMITED)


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
    lo, hi, expected, bound = enclosing(value)
    theorem = (
        f"|{call} - {cast(expected)}| ≤ {cast(bound)} := by\n"
        + comparisons(out, steps, rational, lo, hi)
        + f"  exact katzFractalDimension_within (m := {steps}) (r := {lean(rational)}) (lo := {lean(lo)}) "
        f"(hi := {lean(hi)}) {DECIDE} {DECIDE} {DECIDE} (by push_cast; exact lower) (by push_cast; exact upper) "
        f"{DECIDE}"
    )
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(expected)))
    reason = (
        f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
        f"values; {LOG10}"
    )
    out.add(feature, series, theorem, expected, True, None, roundings, reason, False, limit=UNLIMITED)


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


def higuchi(out, series, xs, largest, scale_logarithms):
    assert 2 <= largest <= len(xs) // 2
    scales = [Fraction(1, scale) for scale in range(1, largest + 1)]
    lengths = [mean_curve_length(xs, scale) for scale in range(1, largest + 1)]
    assert all(length > 0 for length in lengths)
    proofs, bounds = [], []
    for scale, (inverse, length) in enumerate(zip(scales, lengths), start=1):
        # The logarithm of one over a scale is the same in every record
        if scale not in scale_logarithms:
            scale_logarithms[scale] = out.logarithm(f"higuchi_scale_{scale}", inverse)
        of_scale, scale_bounds = scale_logarithms[scale]
        of_length, length_bounds = out.logarithm(f"higuchi_length_{scale}_{series}", length)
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
    pairs = ",\n      ".join(f"({Bounds.lean(first)}, {Bounds.lean(second)})" for first, second in bounds)
    theorem = (
        f"|higuchiFractalDimension {largest} ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  higuchiFractalDimension_within\n"
        f"    (scales := [{', '.join(lean(inverse) for inverse in scales)}])\n"
        f"    (lengths := [{', '.join(lean(length) for length in lengths)}])\n"
        f"    (bounds := [{pairs}])\n"
        f"    {DECIDE} {DECIDE}\n    {gathered}\n    {DECIDE} {DECIDE}"
    )
    reason = (
        f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
        f"values; a call of log is taken as within two units in the last place of the logarithm, which is 4 "
        f"roundings (an assumption: the largest known errors of log in table 3 of Gladman, Innocente, Mather, "
        f"Ozaki and Zimmermann, hal-03141101, are 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 "
        f"for Microsoft's, and no library promises a bound)"
    )
    feature = "higuchi_fractal_dimension"
    out.add(feature, series, theorem, expected, True, {"k_max": largest}, roundings, reason, False)


def main():
    out = Certificates()
    scale_logarithms = {}
    for series, (prefix, cycle, repeats) in SERIES.items():
        xs = out.series(series, prefix, cycle, repeats)
        petrosian(out, series, xs)
        katz(out, series, xs)
        if series in LARGEST_SCALE:
            higuchi(out, series, xs, LARGEST_SCALE[series], scale_logarithms)
    out.store("fractal", "Fractal", ["Fractal"], "the Petrosian, the Katz and the Higuchi fractal dimension")


if __name__ == "__main__":
    main()
