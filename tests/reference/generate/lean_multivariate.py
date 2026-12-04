# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes sets of series and square matrices, statistics of each and of
the series and the matrices that several features share, and a theorem for
every one of those values, or list of them, that Lean checks.

usage: lean_multivariate.py

The series go to ../series, the values to ../values/lean_multivariate.json
and the theorems to spec/XtractSpec/Records/Multivariate.lean. A stored
series is a number of series of one length, one after the other. It is
stored in decimal, as a prefix and a cycle that follows it a number of
times, and the statistics are those of the doubles nearest its values, which
is what the library is given: the theorems state each double as a fraction.
A theorem says of each expected value of a record that it is the value of
the feature's definition at its place, or within half a unit in its last
place of it. This script only proposes the values; run `lake build` in spec
to have them checked.

Each feature has a record at each series or matrix of lean_series.py of its
kind: the record that varies nothing, one of both signs, one of a constant,
one of the larger count, and one at each level where the feature has a
level law, which gives the power of two that the expected values of the
first record are each times. `covariance_matrix` takes a series of
lean_series.py as four series of one length. `correlation_matrix` takes the
matrices of covariances and `average_correlation` those of correlations.
Each has a record at the least count that it accepts.

The first set of this script has two series of four multiples of 1/4 whose
means are multiples of 1/4 too, on which the library's arithmetic is exact
up to its last division. The second has three series of 325 values of one
cycle of eight, each beginning at another place in the cycle.

A matrix is stored by rows. The first of this script has three rows, a
diagonal of ones and multiples of 1/4 of both signs off it. The second has
two rows, the least that `average_correlation` accepts.

A matrix of covariances for `correlation_matrix` has values below its
diagonal that are not those above it, which the feature does not read. The
first has three rows whose variances have whole numbers and halves for their
square roots, on which the library's arithmetic is exact, and one covariance
that is the product of those roots. The second has six rows in decimal.
"""

import math
from fractions import Fraction

from certificates import DECIDE, ROUNDING, UNLIMITED, Carried, Certificates, is_double, stated_signed_roots
from lean_series import (
    CONSTANT,
    CORRELATIONS,
    COVARIANCES,
    COVARIANCES_DOWN,
    COVARIANCES_UP,
    EQUAL_CORRELATIONS,
    LARGE,
    LARGE_CORRELATIONS,
    LARGE_COVARIANCES,
    ONE_VALUE,
    POSITIVE,
    SCALE,
    SCALED_DOWN,
    SCALED_UP,
    SIGNED,
    SIGNED_CORRELATIONS,
    SIGNED_COVARIANCES,
    TWO_VALUES,
)
from lean_series import SERIES as SHARED

SHORT = "two_series_of_4"
LONG = "three_series_of_325_cycle"
CYCLE = ["0.6", "0.15", "0.9", "0.3", "0.05", "0.75", "0.45", "0.2"]
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["1", "3.5", "-0.5", "2"] + ["0.25", "-1", "2.75", "1"], [], 0),
    LONG: (CYCLE[1:], CYCLE, 121),
}
COUNT = {SHORT: 2, LONG: 3}
# The count of the series that a series of lean_series.py is taken as
SERIES_OF_SHARED = 4
SMALL = "correlations_of_3_series"
LEAST = "correlations_of_2_series"
MATRICES = {
    SMALL: (["1", "0.5", "-0.25", "0.5", "1", "0.75", "-0.25", "0.75", "1"], [], 0),
    LEAST: (["1", "0.5", "0.5", "1"], [], 0),
}
VARIANCES = ["1.3", "0.8", "2.1", "0.55", "1.7", "0.95"]
EXACT = "covariances_of_3_series"
COVARIANCE_MATRICES = {
    EXACT: (["4", "2", "-1.5"] + ["9", "1", "0.75"] + ["9", "9", "2.25"], [], 0),
    "covariances_of_6_series": (
        [
            VARIANCES[i] if i == j else f"{((3 * i + 5 * j) % 9 - 4) / 10}" if i < j else f"{(i + j) / 20}"
            for i in range(6)
            for j in range(6)
        ],
        [],
        0,
    ),
}
UP, DOWN = Fraction(2**SCALE), Fraction(1, 2**SCALE)


def data(series):
    return f"({series}.map (↑) : List ℝ)"


def roundings_of(carried):
    """The most that the rounding of the library's operations moves one of
    the values, in roundings of the largest of them."""
    moved = max(value.bound for value in carried)
    return math.ceil(moved / (ROUNDING * max(abs(value.exact) for value in carried))) if moved else 0


def covariance_matrix(out, series, xs, count, **form):
    """Adds the record of the covariances of the `count` series of the
    stored series, and returns whether the library's operations are exact.
    The library takes the mean of a series as its first value and the sum
    of the differences of the others from it over the count, adds the
    products of the differences of two series from their means in order,
    and divides the sum by the count less one."""
    length = len(xs) // count
    each = [xs[i * length : (i + 1) * length] for i in range(count)]
    means = []
    for one in each:
        offset = Carried(0)
        for x in one[1:]:
            offset = offset + (Carried(x) - one[0])
        means.append(one[0] + offset / length)
    assert [mean.exact for mean in means] == [sum(one) / length for one in each]
    upper = {}
    for i in range(count):
        for j in range(i, count):
            total = Carried(0)
            for a, b in zip(each[i], each[j]):
                total = total + (a - means[i]) * (b - means[j])
            upper[i, j] = total / (length - 1)
    carried = [upper[min(i, j), max(i, j)] for i in range(count) for j in range(count)]
    roundings = roundings_of(carried)
    out.vector(
        "covariance_matrix",
        series,
        f"covarianceMatrix {data(series)} {count}",
        "covarianceMatrix_cast _ _",
        [value.exact for value in carried],
        roundings,
        "each mean, each difference, each product and each addition is exact, and each division gives the "
        "quotient itself, which is a double"
        if roundings == 0
        else "the rounding of each mean, each difference, each product, each addition and the division, carried "
        "through the library's operations from the exact values, moves a result by at most "
        f"{roundings} times the rounding of the largest",
        {"series": count},
        **form,
    )
    return roundings == 0


def average_correlation(out, series, xs):
    """Adds the record of the average of the values off the diagonal of the
    matrix, and returns whether the library's operations are exact. The
    library adds the values by rows and divides the sum by their count."""
    rows = math.isqrt(len(xs))
    assert rows * rows == len(xs)
    total = Carried(0)
    for index, x in enumerate(xs):
        if index // rows != index % rows:
            total = total + x
    average = total / (rows * (rows - 1))
    roundings = roundings_of([average])
    out.rational(
        "average_correlation",
        series,
        f"averageCorrelation {data(series)}",
        "averageCorrelation_cast _",
        average.exact,
        roundings,
        "each addition is exact, and the division gives the quotient itself, which is a double"
        if roundings == 0
        else "the rounding of each addition and of the division, carried through the library's operations from "
        f"the exact values, moves the result by at most {roundings} times its rounding",
    )
    return roundings == 0


def root(square):
    """The square root of the fraction where it is a double, or None."""
    numerator, denominator = math.isqrt(square.numerator), math.isqrt(square.denominator)
    exact = numerator**2 == square.numerator and denominator**2 == square.denominator
    return Fraction(numerator, denominator) if exact and is_double(Fraction(numerator, denominator)) else None


def correlation_matrix(out, series, xs, **form):
    """Adds the record of the correlations from the upper triangle of the
    matrix of covariances, and returns whether the library's operations are
    exact: the square roots of the two variances, their product and the
    division of the covariance by it."""
    rows = math.isqrt(len(xs))
    assert rows * rows == len(xs)

    def upper(i, j):
        return xs[min(i, j) * rows + max(i, j)]

    signed = []
    for index in range(rows * rows):
        i, j = divmod(index, rows)
        covariance = upper(i, j)
        signed.append(
            (1, Fraction(1)) if i == j else (1 if covariance >= 0 else -1, covariance**2 / (upper(i, i) * upper(j, j)))
        )
    assert all(square <= 1 for _, square in signed)
    roots = [root(upper(i, i)) for i in range(rows)]
    exact = all(
        roots[i] is not None
        and roots[j] is not None
        and is_double(roots[i] * roots[j])
        and is_double(upper(i, j) / (roots[i] * roots[j]))
        for i in range(rows)
        for j in range(i + 1, rows)
    )
    out.each(
        "correlation_matrix",
        series,
        f"correlationMatrix {data(series)}",
        f"correlationMatrix_within {DECIDE} {DECIDE}",
        stated_signed_roots(signed),
        0 if exact else 4,
        "the square root of each variance is a double and so is every quotient, so each square root, each product "
        "and each division is exact"
        if exact
        else "the two square roots, their product and the division",
        None,
        None,
        form.get("repeated", False),
        form.get("named", False),
        form.get("limit", ""),
    )
    return exact


def main():
    out = Certificates()

    with out.varying("nothing"):
        xs = out.shared(POSITIVE, *SHARED[POSITIVE])
        exact = covariance_matrix(out, POSITIVE, xs, SERIES_OF_SHARED, named=True)
        assert not exact
    with out.varying("sign"):
        xs = out.shared(SIGNED, *SHARED[SIGNED])
        assert min(xs) < 0 < max(xs)
        covariance_matrix(out, SIGNED, xs, SERIES_OF_SHARED)
    with out.varying("constant"):
        exact = covariance_matrix(out, CONSTANT, out.shared(CONSTANT, *SHARED[CONSTANT]), SERIES_OF_SHARED, repeated=True)
        assert exact
    with out.varying("count_large"):
        covariance_matrix(out, LARGE, out.shared(LARGE, *SHARED[LARGE]), SERIES_OF_SHARED)
    for series, varies, level in ((SCALED_UP, "level_up", UP), (SCALED_DOWN, "level_down", DOWN)):
        out.shared(series, *SHARED[series])
        with out.varying(varies):
            out.level(
                "covariance_matrix",
                series,
                f"covarianceMatrix {data(series)} {SERIES_OF_SHARED}",
                "covarianceMatrix_level",
                f"covariance_matrix_{POSITIVE}",
                level,
                2,
                {"series": SERIES_OF_SHARED},
            )
    with out.varying("count_least"):
        exact = covariance_matrix(out, TWO_VALUES, out.shared(TWO_VALUES, *SHARED[TWO_VALUES]), 1)
        assert exact
    with out.varying("count_small"):
        for series, (prefix, cycle, repeats) in SERIES.items():
            xs = out.series(series, prefix, cycle, repeats)
            assert series != SHORT or all((4 * value).denominator == 1 for value in xs)
            covariance_matrix(out, series, xs, COUNT[series])

    with out.varying("nothing"):
        exact = average_correlation(out, CORRELATIONS, out.shared(CORRELATIONS, *SHARED[CORRELATIONS]))
        assert not exact
    with out.varying("sign"):
        xs = out.shared(SIGNED_CORRELATIONS, *SHARED[SIGNED_CORRELATIONS])
        assert min(xs) < 0 < max(xs)
        average_correlation(out, SIGNED_CORRELATIONS, xs)
    with out.varying("constant"):
        exact = average_correlation(out, EQUAL_CORRELATIONS, out.shared(EQUAL_CORRELATIONS, *SHARED[EQUAL_CORRELATIONS]))
        assert exact
    with out.varying("count_large"):
        average_correlation(out, LARGE_CORRELATIONS, out.shared(LARGE_CORRELATIONS, *SHARED[LARGE_CORRELATIONS]))
    with out.varying("count_least"):
        exact = average_correlation(out, LEAST, out.series(LEAST, *MATRICES[LEAST]))
        assert exact
    with out.varying("count_small"):
        xs = out.series(SMALL, *MATRICES[SMALL])
        assert all((4 * x).denominator == 1 for x in xs)
        average_correlation(out, SMALL, xs)

    with out.varying("nothing"):
        xs = out.shared(COVARIANCES, *SHARED[COVARIANCES])
        # The values below the diagonal are not those above it, and every value is above 0
        assert min(xs) > 0 and any(xs[i * 32 + j] != xs[j * 32 + i] for i in range(32) for j in range(i))
        exact = correlation_matrix(out, COVARIANCES, xs, named=True)
        assert not exact
    with out.varying("sign"):
        xs = out.shared(SIGNED_COVARIANCES, *SHARED[SIGNED_COVARIANCES])
        assert min(xs) < 0 < max(xs)
        correlation_matrix(out, SIGNED_COVARIANCES, xs)
    with out.varying("constant"):
        # The square root of the constant is no double, and every correlation is 1
        exact = correlation_matrix(out, CONSTANT, out.shared(CONSTANT, *SHARED[CONSTANT]), repeated=True)
        assert not exact
    with out.varying("count_large"):
        xs = out.shared(LARGE_COVARIANCES, *SHARED[LARGE_COVARIANCES])
        correlation_matrix(out, LARGE_COVARIANCES, xs, limit=UNLIMITED)
    for series, varies, level in ((COVARIANCES_UP, "level_up", UP), (COVARIANCES_DOWN, "level_down", DOWN)):
        out.shared(series, *SHARED[series])
        with out.varying(varies):
            out.level(
                "correlation_matrix",
                series,
                f"correlationMatrix {data(series)}",
                "correlationMatrix_level _ (by norm_num)",
                f"correlation_matrix_{COVARIANCES}",
                level,
                0,
            )
    with out.varying("count_least"):
        exact = correlation_matrix(out, ONE_VALUE, out.shared(ONE_VALUE, *SHARED[ONE_VALUE]))
        assert exact
    with out.varying("count_small"):
        for series, (prefix, cycle, repeats) in COVARIANCE_MATRICES.items():
            xs = out.series(series, prefix, cycle, repeats)
            rows = math.isqrt(len(xs))
            # The values below the diagonal are not those above it, and a covariance is below 0
            assert any(xs[i * rows + j] != xs[j * rows + i] for i in range(rows) for j in range(i))
            assert any(xs[i * rows + j] < 0 for i in range(rows) for j in range(i + 1, rows))
            exact = correlation_matrix(out, series, xs)
            assert exact == (series == EXACT)

    out.store("multivariate", "Multivariate", ["Multivariate"], "the statistics of several series")


if __name__ == "__main__":
    main()
