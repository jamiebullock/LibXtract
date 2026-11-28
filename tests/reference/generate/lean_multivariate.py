# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two sets of series and two square matrices, statistics of each,
and a theorem for every one of those values, or list of them, that Lean
checks.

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

The first set has two series of four multiples of 1/4 whose means are
multiples of 1/4 too, on which the library's arithmetic is exact up to its
last division. The second has three series of 325 values of one cycle of
eight, each beginning at another place in the cycle.

A matrix is stored by rows. The first has three rows, a diagonal of ones and
multiples of 1/4 of both signs off it. The second has 32 rows of a cycle of
eight values between -0.6 and 1.

A matrix of covariances for `correlation_matrix` has values below its
diagonal that are not those above it, which the feature does not read. The
first has three rows whose variances have whole numbers and halves for their
square roots, on which the library's arithmetic is exact, and one covariance
that is the product of those roots. The second has six rows in decimal.
"""

import math
from fractions import Fraction

from certificates import DECIDE, ROUNDING, Certificates, pairs, rounded_up, stated_signed_roots

SHORT = "two_series_of_4"
LONG = "three_series_of_325_cycle"
CYCLE = ["0.6", "0.15", "0.9", "0.3", "0.05", "0.75", "0.45", "0.2"]
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["1", "3.5", "-0.5", "2"] + ["0.25", "-1", "2.75", "1"], [], 0),
    LONG: (CYCLE[1:], CYCLE, 121),
}
COUNT = {SHORT: 2, LONG: 3}
SMALL = "correlations_of_3_series"
LARGE = "matrix_of_32_rows_of_both_signs"
MATRICES = {
    SMALL: (["1", "0.5", "-0.25", "0.5", "1", "0.75", "-0.25", "0.75", "1"], [], 0),
    LARGE: ([], ["1", "0.4", "-0.3", "0.8", "-0.6", "0.1", "0.9", "-0.2"], 128),
}
VARIANCES = ["1.3", "0.8", "2.1", "0.55", "1.7", "0.95"]
COVARIANCES = {
    "covariances_of_3_series": (["4", "2", "-1.5"] + ["9", "1", "0.75"] + ["9", "9", "2.25"], [], 0),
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


def main():
    out = Certificates()
    doubles = {}
    for series, (prefix, cycle, repeats) in SERIES.items():
        doubles[series] = out.series(series, prefix, cycle, repeats)

    def data(series):
        return f"({series}.map (↑) : List ℝ)"

    for series in SERIES:
        xs = doubles[series]
        count = COUNT[series]
        length = len(xs) // count
        exact = series == SHORT
        each = [xs[i * length : (i + 1) * length] for i in range(count)]
        means = [sum(one) / length for one in each]
        covariances = []
        bounds = []
        for i in range(count):
            for j in range(count):
                terms = [(a - means[i]) * (b - means[j]) for a, b in zip(each[i], each[j])]
                covariances.append(sum(terms) / (length - 1))
                # The two differences, the product and the additions of the
                # terms, which have both signs; then the division
                bounds.append(
                    (length + 2) * sum(abs(term) for term in terms) / (length - 1) + abs(covariances[-1])
                )
                # The library takes the deviations from the rounded means,
                # which adds the product of their roundings to every term
                of_means = length * ((length + 1) * ROUNDING) ** 2 * abs(means[i] * means[j])
                assert exact or of_means < ROUNDING * abs(sum(terms))
        largest = max(abs(covariance) for covariance in covariances)
        if exact:
            assert all((4 * value).denominator == 1 for value in xs + means)
        bound = max(bounds) / largest + 1
        out.vector(
            "covariance_matrix",
            series,
            f"covarianceMatrix {data(series)} {count}",
            "covarianceMatrix_cast _ _",
            covariances,
            1 if exact else math.ceil(bound),
            "the division by 3; the values and the means of the series are multiples of 1/4, so each difference, "
            "each product and each addition is exact"
            if exact
            else "the rounding of the means, which changes a sum of products by less than one rounding; the two "
            "differences from the means, their product and the M - 1 additions, in every sum of the products of "
            "two series, whose terms have both signs, and the division: the bound that this gives from the "
            f"exact values is at most {math.ceil(bound)} roundings of the largest covariance",
            {"series": count},
        )

    for series, (prefix, cycle, repeats) in MATRICES.items():
        xs = out.series(series, prefix, cycle, repeats)
        rows = math.isqrt(len(xs))
        assert rows * rows == len(xs)
        off = [x for index, x in enumerate(xs) if index // rows != index % rows]
        exact = series == SMALL
        # The terms have both signs: a bound on the rounding of their sum
        # is relative to the sum of their magnitudes
        factor = sum(abs(x) for x in off) / abs(sum(off))
        assert not exact or all((4 * x).denominator == 1 for x in xs)
        out.rational(
            "average_correlation",
            series,
            f"averageCorrelation {data(series)}",
            "averageCorrelation_cast _",
            sum(off) / (rows * (rows - 1)),
            1 if exact else math.ceil((len(off) - 1) * factor) + 1,
            "the division; every value is a multiple of 1/4, so each addition is exact"
            if exact
            else "the additions of the values off the diagonal, one fewer than those values, in any order, are "
            f"roundings of a sum of magnitudes that is {rounded_up(factor)} times the magnitude of the sum; the "
            "division",
        )

    for series, (prefix, cycle, repeats) in COVARIANCES.items():
        xs = out.series(series, prefix, cycle, repeats)
        rows = math.isqrt(len(xs))

        def upper(i, j):
            return xs[min(i, j) * rows + max(i, j)]

        # The values below the diagonal are not those above it
        assert any(xs[i * rows + j] != upper(i, j) for i in range(rows) for j in range(i))
        signed = []
        for index in range(rows * rows):
            i, j = divmod(index, rows)
            covariance = upper(i, j)
            signed.append(
                (1, Fraction(1))
                if i == j
                else (1 if covariance >= 0 else -1, covariance**2 / (upper(i, i) * upper(j, j)))
            )
        assert all(square <= 1 for _, square in signed) and any(sign < 0 for sign, _ in signed)
        correlations, bounds = stated_signed_roots(signed)
        exact = not any(bounds)
        assert exact == (series == "covariances_of_3_series")
        # A correlation of 1 off the diagonal, which the limit leaves as it is
        assert not exact or sum(1 for correlation in correlations if correlation == 1) > rows
        out.add(
            "correlation_matrix",
            series,
            f"EachWithin (correlationMatrix {data(series)})\n    {pairs(correlations, bounds)} :=\n"
            f"  correlationMatrix_within {DECIDE} {DECIDE}",
            correlations,
            True,
            None,
            0 if exact else 4,
            "the square root of each variance is a whole number or a half and every quotient is a double, so "
            "each square root, each product and each division is exact"
            if exact
            else "the two square roots, their product and the division",
            exact,
        )

    out.store("multivariate", "Multivariate", ["Multivariate"], "the statistics of several series")


if __name__ == "__main__":
    main()
