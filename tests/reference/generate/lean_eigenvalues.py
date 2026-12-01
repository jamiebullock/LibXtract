# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two symmetric matrices, the principal variances of each, and a
theorem for each list of those values that Lean checks.

usage: lean_eigenvalues.py

The series go to ../series, the values to ../values/lean_eigenvalues.json
and the theorems to spec/XtractSpec/Records/Eigenvalues.lean. A series is a
square matrix stored by rows, in decimal, and the results are those of the
doubles nearest its values, which is what the library is given: the theorems
state each double as a fraction. A theorem says of each expected value that
an eigenvalue is within half a unit in its last place of it: the
characteristic polynomial at the doubles changes sign across the pair of the
expected value less that half unit and plus it, and the pairs are apart. This
script only proposes the values; run `lake build` in spec to have them
checked.

The first matrix has two rows of quarters, the second three rows of tenths,
and the eigenvalues of each are apart. The library finds them by Jacobi
sweeps, which this script repeats twice: on doubles, for the count of sweeps,
and on carried values, which bound how far the library's diagonal is from
that of the same sweeps in exact arithmetic. The exact sweeps keep the
eigenvalues, and the sum of the magnitudes of what they leave off the
diagonal in a row places an eigenvalue within it of the row's diagonal value
(Gershgorin). Where the bounds cannot place a rotation's pivot or the sign of
its angle, the exact sweeps leave the matrix as it is, and the bound of each
value the library's rotation moves grows by the most that rotation can move
it. The tolerance holds after one sweep more or fewer than the doubles take.
"""

import math
from fractions import Fraction

from certificates import DECIDE, ROUNDING, Carried, Certificates, coarser, half_unit, pairs, rounded_up, square_root_of

TWO = "covariances_of_2_series_in_quarters"
THREE = "covariances_of_3_series_in_tenths"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    TWO: (["2.5", "0.75", "0.75", "1.25"], [], 0),
    THREE: (["4.1", "1.3", "0.4", "1.3", "2.9", "-0.6", "0.4", "-0.6", "1.7"], [], 0),
}
# XTRACT_JACOBI_MAX_SWEEPS
MAX_SWEEPS = 30
# Above the most that the rounding of the few operations behind a rotation's
# tangent, sine and product can add to the factors they bound
SLACK = 1 + Fraction(1, 2**40)
# The most an operation whose result is below the normal doubles can round
UNDERFLOW = Fraction(1, 2**1074)
# A rotation whose pivot is below the first moves the diagonal by less than
# its square, and the exact sweeps leave the matrix as it is. A value below
# the second is taken as 0, within its bound. Neither lets a product of the
# carried values fall below the normal doubles.
SMALLEST_PIVOT = Fraction(1, 2**400)
TINY = Fraction(1, 2**500)


def place(rows, i, j):
    """Where the library keeps the value in row i and column j: above the diagonal."""
    return i * rows + j if i <= j else j * rows + i


def sweeps_of_doubles(values, rows):
    """The library's diagonal after its sweeps, from the largest, and the
    count of the sweeps, on doubles in the library's order of operations."""
    m = [float(v) for v in values]

    def rotate(p, q):
        pivot = m[place(rows, p, q)]
        if pivot == 0.0:
            return
        theta = (0.5 * m[q * rows + q] - 0.5 * m[p * rows + p]) / pivot
        magnitude = abs(theta)
        if magnitude > 1.0:
            reciprocal = 1.0 / magnitude
            tangent = reciprocal / (1.0 + math.sqrt(reciprocal * reciprocal + 1.0))
        else:
            tangent = 1.0 / (magnitude + math.sqrt(magnitude * magnitude + 1.0))
        if theta < 0.0:
            tangent = -tangent
        cosine = 1.0 / math.sqrt(tangent * tangent + 1.0)
        sine = tangent * cosine
        tau = sine / (1.0 + cosine)
        m[p * rows + p] -= tangent * pivot
        m[q * rows + q] += tangent * pivot
        m[place(rows, p, q)] = 0.0
        for k in range(rows):
            if k in (p, q):
                continue
            g, h = m[place(rows, k, p)], m[place(rows, k, q)]
            m[place(rows, k, p)] = g - sine * (h + g * tau)
            m[place(rows, k, q)] = h + sine * (g - h * tau)

    def upper_magnitude():
        total = 0.0
        for i in range(rows):
            for j in range(i + 1, rows):
                total += abs(m[i * rows + j])
        return total

    sweeps = 0
    while sweeps < MAX_SWEEPS and upper_magnitude() != 0.0:
        for p in range(rows):
            for q in range(p + 1, rows):
                rotate(p, q)
        sweeps += 1
    return sorted((m[p * rows + p] for p in range(rows)), reverse=True), sweeps


def settled(value):
    """The carried value with an exact value so small that the library's
    operations on it fall below the normal doubles moved to 0, the distance
    added to its bound."""
    if 0 < abs(value.exact) < TINY:
        return Carried(0, coarser(value.bound + abs(value.exact)))
    return value


def underflowed(value, operations):
    """The carried value with the most that `operations` roundings below the
    normal doubles can add."""
    return Carried(value.exact, coarser(value.bound + operations * UNDERFLOW))


def merged(options):
    """One carried value for any of the options, whose exact values agree."""
    first = options[0]
    bound = first.bound
    for other in options[1:]:
        bound = max(bound, other.bound + abs(other.exact - first.exact))
    return Carried(first.exact, coarser(bound))


def rotate_carried(m, rows, p, q):
    """The library's rotation of rows and columns p and q, on carried values.
    Where the bounds place the pivot away from 0 and the sign of the angle,
    the exact rotation zeroes the pivot as the library's does; elsewhere the
    exact matrix stays as it is and each bound grows by the most the library's
    rotation can move its value."""
    pp, qq, pq = p * rows + p, q * rows + q, place(rows, p, q)
    pivot = m[pq]
    half = Fraction(1, 2)
    if abs(pivot.exact) > max(pivot.bound, SMALLEST_PIVOT):
        theta = (half * m[qq] - half * m[pp]) / pivot
        if abs(theta.exact) > theta.bound:
            magnitude = abs(theta)
            options = []
            if magnitude.exact + magnitude.bound > 1:
                reciprocal = Carried(1) / magnitude
                options.append(reciprocal / (1 + square_root_of(reciprocal * reciprocal + 1)))
            if magnitude.exact - magnitude.bound <= 1:
                options.append(Carried(1) / (magnitude + square_root_of(magnitude * magnitude + 1)))
            tangent = merged(options)
            if theta.exact < 0:
                tangent = -tangent
            cosine = Carried(1) / square_root_of(tangent * tangent + 1)
            sine = tangent * cosine
            tau = sine / (1 + cosine)
            shift = tangent * pivot
            m[pp] = underflowed((m[pp] - shift).trimmed(), 2)
            m[qq] = underflowed((m[qq] + shift).trimmed(), 2)
            m[pq] = Carried(0)
            for k in range(rows):
                if k in (p, q):
                    continue
                g, h = settled(m[place(rows, k, p)]), settled(m[place(rows, k, q)])
                m[place(rows, k, p)] = underflowed((g - sine * (h + g * tau)).trimmed(), 4)
                m[place(rows, k, q)] = underflowed((h + sine * (g - h * tau)).trimmed(), 4)
            return
    largest_pivot = abs(pivot.exact) + pivot.bound
    apart = abs(m[qq].exact - m[pp].exact) - m[qq].bound - m[pp].bound
    assert apart > 0
    tangent = min(Fraction(1), largest_pivot / apart) * SLACK
    shift = tangent * largest_pivot * SLACK
    for d in (pp, qq):
        size = abs(m[d].exact) + m[d].bound + shift
        m[d] = Carried(m[d].exact, coarser(m[d].bound + shift + ROUNDING * size + UNDERFLOW))
    m[pq] = Carried(0, coarser(largest_pivot))
    for k in range(rows):
        if k in (p, q):
            continue
        g, h = place(rows, k, p), place(rows, k, q)
        g_size, h_size = abs(m[g].exact) + m[g].bound, abs(m[h].exact) + m[h].bound
        for index, size, other in ((g, g_size, h_size), (h, h_size, g_size)):
            moved = tangent * (other + size * tangent) * SLACK
            m[index] = Carried(m[index].exact, coarser(m[index].bound + moved + ROUNDING * (size + moved) + 2 * UNDERFLOW))


def diagonal_bounds(m, rows):
    """The most the library's diagonal, from the largest, can be from the
    eigenvalue at its place: the bound of the diagonal value twice, since the
    library's value and the exact one are each within it of the carried one,
    and the Gershgorin sum of the exact matrix's row. The intervals of the
    rows must be apart, so that each holds one eigenvalue and the library's
    order is theirs."""
    rows_bounds = []
    for i in range(rows):
        radius = sum(abs(m[place(rows, i, j)].exact) + m[place(rows, i, j)].bound for j in range(rows) if j != i)
        centre = m[i * rows + i]
        rows_bounds.append((centre.exact, centre.bound, 2 * centre.bound + radius, centre.bound + radius))
    rows_bounds.sort(key=lambda row: row[0], reverse=True)
    for upper, lower in zip(rows_bounds, rows_bounds[1:]):
        assert lower[0] + lower[3] < upper[0] - upper[3]
    return [row[2] for row in rows_bounds]


def sweep_bounds(values, rows, sweeps):
    """The bounds of `diagonal_bounds` after each count of sweeps up to the
    one given."""
    m = [Carried(v) for v in values]
    stages = {}
    for sweep in range(1, sweeps + 1):
        for p in range(rows):
            for q in range(p + 1, rows):
                rotate_carried(m, rows, p, q)
        stages[sweep] = diagonal_bounds(m, rows)
    return stages


def characteristic(values, rows, t):
    """The characteristic polynomial at t of the symmetric matrix that the
    diagonal and the values above it give, as the Lean definitions state it."""

    def upper(i, j):
        return values[place(rows, i, j)]

    if rows == 2:
        return (t - upper(0, 0)) * (t - upper(1, 1)) - upper(0, 1) * upper(0, 1)
    a, b, c = t - upper(0, 0), t - upper(1, 1), t - upper(2, 2)
    d, e, f = upper(0, 1), upper(0, 2), upper(1, 2)
    return a * b * c - a * f * f - d * d * c - d * f * e - e * d * f - e * b * e


def nearest_double_of_root(values, rows, near):
    """The double nearest the eigenvalue near the given double, found by
    halving an interval across which the polynomial changes sign."""
    width = Fraction(math.ulp(near)) * 2**20
    low, high = Fraction(near) - width, Fraction(near) + width
    sign_low = characteristic(values, rows, low) > 0
    assert sign_low != (characteristic(values, rows, high) > 0)
    while Fraction(float(low)) != Fraction(float(high)):
        middle = (low + high) / 2
        if (characteristic(values, rows, middle) > 0) == sign_low:
            low = middle
        else:
            high = middle
    return float(low)


def main():
    out = Certificates()
    for series, (prefix, cycle, repeats) in SERIES.items():
        values = out.series(series, prefix, cycle, repeats)
        rows = math.isqrt(len(values))
        assert rows * rows == len(values)
        assert all(values[place(rows, i, j)] == values[j * rows + i] for i in range(rows) for j in range(rows))

        library, sweeps = sweeps_of_doubles(values, rows)
        assert 1 <= sweeps < MAX_SWEEPS - 1
        expected = [nearest_double_of_root(values, rows, value) for value in library]
        bounds = [half_unit(d) for d in expected]
        for d, bound in zip(expected, bounds):
            low, high = Fraction(d) - bound, Fraction(d) + bound
            assert characteristic(values, rows, low) * characteristic(values, rows, high) < 0
        for (upper, upper_bound), (lower, lower_bound) in zip(zip(expected, bounds), zip(expected[1:], bounds[1:])):
            assert Fraction(lower) + lower_bound < Fraction(upper) - upper_bound

        stages = sweep_bounds(values, rows, sweeps + 1)
        most = max(max(stages[count]) for count in (max(1, sweeps - 1), sweeps, sweeps + 1))
        largest = max(abs(Fraction(d)) for d in expected)
        roundings = math.ceil(most / (ROUNDING * largest))
        for value, d in zip(library, expected):
            assert abs(Fraction(value) - Fraction(d)) <= (roundings + 1) * ROUNDING * largest

        within = "principalVariances_two_within" if rows == 2 else "principalVariances_three_within"
        theorem = (
            f"EachWithin (principalVariances ({series}.map (↑) : List ℝ))\n    {pairs(expected, bounds)} :=\n"
            f"  {within} {DECIDE} rfl {DECIDE} {DECIDE}"
        )
        out.add(
            "principal_variances",
            series,
            theorem,
            expected,
            True,
            None,
            roundings,
            f"the library's Jacobi sweeps on {rows} rows, {sweeps} or one more or fewer, carried from the exact "
            f"sweeps, which keep the eigenvalues, with the sums of what they leave off the diagonal in each row: "
            f"at most {rounded_up(most)} in all from the eigenvalue at each place",
            False,
        )

    out.store("eigenvalues", "Eigenvalues", ["Eigenvalues"], "the principal variances of a matrix")


if __name__ == "__main__":
    main()
