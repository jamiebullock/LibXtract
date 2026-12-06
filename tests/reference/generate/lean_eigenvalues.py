# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the principal variances of symmetric matrices and a theorem for
each list of those values that Lean checks.

usage: lean_eigenvalues.py

The series of this script go to ../series, the values to
../values/lean_eigenvalues.json and ../values/lean_eigenvalues_large.json,
and the theorems to the modules Eigenvalues and EigenvaluesLarge of
spec/XtractSpec/Records, the second of which has the matrix of 64 rows. A
series is a square matrix stored by rows, in decimal, and the results are
those of the doubles nearest its values, which is what the library is given:
the theorems state each double as a fraction. A theorem says of each expected
value that an eigenvalue is within half a unit in its last place of it: the
characteristic polynomial changes sign across the pair of the expected value
less that half unit and plus it, and the pairs are apart. This script only
proposes the values; run `lake build` in spec to have them checked.

The first matrix has two rows of quarters, the second three rows of tenths,
and the eigenvalues of each are apart. Lean computes the polynomial of each at
the ends of the pairs. The library finds the eigenvalues by Jacobi sweeps,
which this script repeats twice for these two: on doubles, for the count of
sweeps, and on carried values, which bound how far the library's diagonal is
from that of the same sweeps in exact arithmetic. The exact sweeps keep the
eigenvalues, and the sum of the magnitudes of what they leave off the
diagonal in a row places an eigenvalue within it of the row's diagonal value
(Gershgorin). Where the bounds cannot place a rotation's pivot or the sign of
its angle, the exact sweeps leave the matrix as it is, and the bound of each
value the library's rotation moves grows by the most that rotation can move
it. The tolerance holds after one sweep more or fewer than the doubles take.

The other matrices are those of lean_series.py, of 1, 32 and 64 rows. One of
32 rows has one value throughout: its principal variances are that value times
its rows, then 0 for every other row, which Lean proves from its
characteristic polynomial. For each of the others, this script finds the
eigenvectors by sweeps in decimal and gives Lean the vectors as whole numbers
at a scale, with the products of the matrix and each vector and, for each
vector, a summary: its product with itself and with its own image, and the
sums of the magnitudes of its products with the other vectors and with their
images. Lean checks the products, in a theorem for each vector, and that the
summary places the sign of the polynomial at each end of each pair.

The carried values of the sweeps on 32 rows grow past the distances between
the eigenvalues, so the tolerance of the records of 32 and 64 rows is a
bound of another kind (Wilkinson, The Algebraic Eigenvalue Problem, 1965, chapter 5, for the
method). With every operation of a rotation rounded once, the values that the
library leaves are those of an exact rotation of a matrix near the one it
began with. The exact rotation has the sine that the library computed. The
two matrices differ in the two diagonal values, by a rounding of each and
36.5 roundings of the pivot; in the pivot, by 28 roundings of it; and in the
other values of the two rows, by 5 roundings of the root of the sum of their
squares. The constants follow from the count of the operations behind each
value and hold for a multiply-add that rounds once. Exact rotations keep the
eigenvalues, so the diagonal that the sweeps leave, with nothing above it,
has the eigenvalues of the data plus the differences of every rotation, and
each of those eigenvalues is within the sum of the norms of the differences
of the one of the data at its place (Weyl). A rotation that makes its pivot 0
takes twice the square of the pivot from the sum of the squares off the
diagonal, which never grows otherwise, so the squares of the pivots of every
rotation add to at most half that sum for the data, and the values of two
rows have at most half of it at any time. The library makes 30 sweeps at
most.
"""

import math
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    Carried,
    Certificates,
    coarser,
    half_unit,
    lean,
    pairs,
    recursion_limit,
    rounded_up,
    square_root_of,
)
from lean_series import (
    CONSTANT,
    COVARIANCES,
    COVARIANCES_DOWN,
    COVARIANCES_UP,
    LARGE_COVARIANCES,
    ONE_VALUE,
    SCALE,
    SIGNED_COVARIANCES,
)
from lean_series import SERIES as SHARED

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
# The bits after the point of a whole number that stands for a value of a
# vector, and the decimal digits of the sweeps that find the vectors
VECTOR_BITS = 96
DIGITS = 70
# For one rotation, in roundings: of the root of the sum of the squares of
# the other values of its two rows, and of its pivot, which is the 36.5 of a
# diagonal value and the 28 of the pivot itself
ROW_ROUNDINGS = 5
PIVOT_ROUNDINGS = Fraction(129, 2)
# Above the square root of a half
ROOT_OF_HALF = Fraction(7072, 10000)
# Above what the products of two roundings, the growth of the matrix by the
# differences before it and the operations whose results fall below the
# normal doubles add to the bound of every rotation
ALLOWANCE = 1 + Fraction(1, 2**20)
OPTIONS = "set_option maxHeartbeats 0 in\nset_option maxRecDepth 1000000 in\n"
UP, DOWN = Fraction(2**SCALE), Fraction(1, 2**SCALE)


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


def root_above(value):
    """A fraction above the square root of a fraction of 0 or more."""
    scale = 2**64
    return Fraction(math.isqrt(value.numerator * value.denominator * scale * scale) + 1, value.denominator * scale)


def rotations_bound(values, rows, largest):
    """The most the diagonal that the library's sweeps leave, with nothing
    above it, can be from the eigenvalues of the matrix, each at its place
    from the largest, where `largest` is at or above the magnitude of every
    eigenvalue: the sum over every rotation of 30 sweeps of what the module's
    text gives for one."""
    off_diagonal = root_above(2 * sum(values[place(rows, i, j)] ** 2 for i in range(rows) for j in range(i + 1, rows)))
    rotations = MAX_SWEEPS * rows * (rows - 1) // 2
    of_diagonal = rotations * largest
    of_rows = rotations * ROW_ROUNDINGS * ROOT_OF_HALF * off_diagonal
    of_pivots = PIVOT_ROUNDINGS * root_above(Fraction(rotations)) * ROOT_OF_HALF * off_diagonal
    bound = ALLOWANCE * ROUNDING * (of_diagonal + of_rows + of_pivots)
    # The matrix stays within the allowance of the data, and far above the
    # least normal double
    assert bound * 2**25 < largest and largest > Fraction(1, 2**500)
    return bound


def eigenvectors(values, rows):
    """The eigenvalues of the matrix from the largest, and a vector near the
    eigenvector of each, by Jacobi sweeps in decimal."""
    with localcontext() as context:
        context.prec = DIGITS
        b = [[Decimal(v.numerator) / Decimal(v.denominator) for v in (values[place(rows, i, j)] for j in range(rows))] for i in range(rows)]
        v = [[Decimal(int(i == j)) for j in range(rows)] for i in range(rows)]
        for _ in range(MAX_SWEEPS):
            if sum(b[i][j] ** 2 for i in range(rows) for j in range(rows) if i != j) < Decimal(10) ** -100:
                break
            for p in range(rows - 1):
                for q in range(p + 1, rows):
                    if b[p][q] == 0:
                        continue
                    theta = (b[q][q] - b[p][p]) / (2 * b[p][q])
                    tangent = (1 if theta >= 0 else -1) / (abs(theta) + (theta * theta + 1).sqrt())
                    cosine = 1 / (tangent * tangent + 1).sqrt()
                    sine = tangent * cosine
                    for k in range(rows):
                        b[k][p], b[k][q] = cosine * b[k][p] - sine * b[k][q], sine * b[k][p] + cosine * b[k][q]
                    for k in range(rows):
                        b[p][k], b[q][k] = cosine * b[p][k] - sine * b[q][k], sine * b[p][k] + cosine * b[q][k]
                    for k in range(rows):
                        v[k][p], v[k][q] = cosine * v[k][p] - sine * v[k][q], sine * v[k][p] + cosine * v[k][q]
        else:
            raise AssertionError("the sweeps in decimal do not end")
        order = sorted(range(rows), key=lambda i: -b[i][i])
        unit = Decimal(2) ** VECTOR_BITS
        return [b[i][i] for i in order], [[int((v[k][i] * unit).to_integral_value()) for k in range(rows)] for i in order]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def table(rows_of_wholes):
    return "[" + ",\n   ".join("[" + ", ".join(f"({x} : ℤ)" for x in row) + "]" for row in rows_of_wholes) + "]"


def by_vectors(out, series, values, named=False):
    """A record of the matrix of the series, by vectors near its
    eigenvectors: the tables that the theorem `principalVariances_within_of_vectors`
    takes, a theorem for each product that Lean computes, and the record."""
    rows = math.isqrt(len(values))
    assert rows * rows == len(values)
    library, sweeps = sweeps_of_doubles(values, rows)
    assert sweeps < MAX_SWEEPS - 1
    eigenvalues, vectors = eigenvectors(values, rows)
    expected = [float(value) for value in eigenvalues]
    bounds = [half_unit(d) for d in expected]
    for value, d, bound in zip(eigenvalues, expected, bounds):
        assert abs(Fraction(value) - Fraction(d)) < bound
    for (upper, upper_bound), (lower, lower_bound) in zip(zip(expected, bounds), zip(expected[1:], bounds[1:])):
        assert Fraction(lower) + lower_bound < Fraction(upper) - upper_bound

    # Whole numbers: the matrix times a power of two, and what Lean computes
    # from it and the vectors
    power = max(v.denominator for v in values).bit_length() - 1
    scale = 2**power
    matrix = [[values[place(rows, i, j)] * scale for j in range(rows)] for i in range(rows)]
    assert all(x.denominator == 1 for row in matrix for x in row)
    matrix = [[int(x) for x in row] for row in matrix]
    images = [[dot(row, vector) for row in matrix] for vector in vectors]

    def summary(i, products):
        return products[i], sum(abs(x) for x in products) - abs(products[i])

    summaries = [
        (summary(i, [dot(u, vector) for vector in vectors]), summary(i, [dot(u, image) for image in images]))
        for i, u in enumerate(vectors)
    ]
    assert all(rest < abs(own) for (own, rest), _ in summaries)

    def below_zero(t):
        """The count of the diagonal values below 0 at t, each above the rest of its row."""
        count = 0
        for (own, rest), (own_image, rest_image) in summaries:
            diagonal = t * scale * own - own_image
            assert abs(t) * scale * rest + rest_image < abs(diagonal)
            count += diagonal < 0
        return count

    for d, bound in zip(expected, bounds):
        assert (below_zero(Fraction(d) - bound) + below_zero(Fraction(d) + bound)) % 2 == 1

    name = f"principal_variances_{series}"
    depth = recursion_limit(len(values))
    out.blocks.append(f"{depth}def {name}_matrix : List (List ℤ) :=\n  {table(matrix)}\n")
    out.blocks.append(f"{depth}def {name}_vectors : List (List ℤ) :=\n  {table(vectors)}\n")
    for i, image in enumerate(images):
        out.blocks.append(f"def {name}_image_{i} : List ℤ :=\n  {table([image])[1:-1]}\n")
    out.blocks.append(
        f"def {name}_images : List (List ℤ) :=\n  [" + ", ".join(f"{name}_image_{i}" for i in range(rows)) + "]\n"
    )
    stated = [f"((({g} : ℤ), ({rg} : ℤ)), (({h} : ℤ), ({rh} : ℤ)))" for (g, rg), (h, rh) in summaries]
    out.blocks.append(
        f"{depth}def {name}_summary : List ((ℤ × ℤ) × (ℤ × ℤ)) :=\n  [" + ",\n   ".join(stated) + "]\n"
    )
    for i in range(rows):
        out.blocks.append(
            f"{OPTIONS}theorem {name}_image_{i}_holds :\n"
            f"    imageRow {name}_matrix {name}_vectors {i} = {name}_image_{i} :=\n  by decide +kernel\n"
        )
    chain = "".join(f"(.cons {name}_image_{i}_holds " for i in range(rows)) + ".nil" + ")" * rows
    out.blocks.append(
        f"theorem {name}_images_hold :\n    images {name}_matrix {name}_vectors = {name}_images :=\n"
        f"  images_of_rows (rows := {rows}) {DECIDE} (by unfold {name}_images; exact {chain})\n"
    )
    for i, row in enumerate(stated):
        out.blocks.append(
            f"{OPTIONS}theorem {name}_row_{i} :\n    summariseRow {i} {name}_images {name}_vectors =\n      {row} :=\n"
            "  by decide +kernel\n"
        )
    chain = "".join(f"(.cons {name}_row_{i} " for i in range(rows)) + ".nil" + ")" * rows
    out.blocks.append(
        f"theorem {name}_summarised :\n    List.Forall₂ (fun i s => summariseRow i {name}_images {name}_vectors = s)\n"
        f"      (List.range {rows}) {name}_summary :=\n  by unfold {name}_summary; exact {chain}\n"
    )

    listed = pairs(expected, bounds)
    if named:
        out.names_lists = True
        out.blocks.append(f"def {name}_expected : List (ℚ × ℚ) :=\n  {listed}\n")
        listed = f"{name}_expected"
    theorem = (
        f"EachWithin (principalVariances ({series}.map (↑) : List ℝ))\n    {listed} :=\n"
        f"  principalVariances_within_of_vectors (scale := 2 ^ {power}) (by norm_num) {DECIDE} {DECIDE} {DECIDE}\n"
        f"    {DECIDE} {name}_images_hold {name}_summarised {DECIDE} {DECIDE} {DECIDE} {DECIDE}\n"
        f"    {DECIDE}"
    )
    largest = max(abs(Fraction(d)) for d in expected)
    if rows == 1:
        assert sweeps == 0 and library == expected and Fraction(expected[0]) == values[0]
        out.add("principal_variances", series, theorem, expected, True, None, 0, "the value of a matrix of one row is its principal variance", True, limit=OPTIONS)
        return
    most = rotations_bound(values, rows, largest + max(bounds))
    roundings = math.ceil(most / (ROUNDING * largest))
    for value, d in zip(library, expected):
        assert abs(Fraction(value) - Fraction(d)) <= (roundings + 1) * ROUNDING * largest
    out.add(
        "principal_variances",
        series,
        theorem,
        expected,
        True,
        None,
        roundings,
        rotations_reason(rows, sweeps, most),
        False,
        limit=OPTIONS,
    )


def rotations_reason(rows, sweeps, most):
    return (
        f"the library's Jacobi sweeps on {rows} rows, {MAX_SWEEPS} at most, which leave nothing above the diagonal "
        f"as the {sweeps} in doubles do: each rotation is the exact one of a matrix within a rounding of the largest "
        f"eigenvalue, {ROW_ROUNDINGS} of the root of the sum of the squares of the other values of its two rows and "
        f"{PIVOT_ROUNDINGS} of its pivot, and the eigenvalues move by at most the sum of those (Weyl): at most "
        f"{rounded_up(most)} in all from the eigenvalue at each place"
    )


def constant(out, series, values):
    """A record of a matrix that has one value throughout, at or above 0."""
    rows = math.isqrt(len(values))
    assert rows * rows == len(values) and rows > 1
    value = values[0]
    assert value > 0 and all(v == value for v in values)
    library, sweeps = sweeps_of_doubles(values, rows)
    assert sweeps < MAX_SWEEPS - 1
    largest = rows * value
    expected = [float(largest)] + [0.0] * (rows - 1)
    assert Fraction(expected[0]) == largest
    most = rotations_bound(values, rows, largest)
    roundings = math.ceil(most / (ROUNDING * largest))
    for found, d in zip(library, expected):
        assert abs(Fraction(found) - Fraction(d)) <= roundings * ROUNDING * largest
    theorem = (
        f"EachWithin (principalVariances ({series}.map (↑) : List ℝ))\n    {pairs(expected, [0] * rows)} :=\n"
        f"  eachWithin_of_rat\n    (principalVariances_constant (rows := {rows}) (c := {lean(value)}) {DECIDE} "
        f"(by norm_num) (by norm_num))\n    {DECIDE}"
    )
    out.add("principal_variances", series, theorem, expected, True, None, roundings, rotations_reason(rows, sweeps, most), True)


def by_polynomial(out, series):
    """A record of a matrix of two or three rows of this script, by its
    characteristic polynomial."""
    prefix, cycle, repeats = SERIES[series]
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


def main():
    out, large = Certificates(), Certificates()
    with out.varying("count_small"):
        for series in SERIES:
            by_polynomial(out, series)
    with out.varying("nothing"):
        values = out.shared(COVARIANCES, *SHARED[COVARIANCES])
        assert min(values) > 0
        by_vectors(out, COVARIANCES, values, named=True)
    with out.varying("sign"):
        values = out.shared(SIGNED_COVARIANCES, *SHARED[SIGNED_COVARIANCES])
        assert min(values) < 0 < max(values)
        by_vectors(out, SIGNED_COVARIANCES, values)
    for series, varies, level in ((COVARIANCES_UP, "level_up", UP), (COVARIANCES_DOWN, "level_down", DOWN)):
        out.shared(series, *SHARED[series])
        with out.varying(varies):
            out.level(
                "principal_variances",
                series,
                f"principalVariances ({series}.map (↑) : List ℝ)",
                "principalVariances_level _ (by norm_num)",
                f"principal_variances_{COVARIANCES}",
                level,
            )
    with out.varying("constant"):
        constant(out, CONSTANT, out.shared(CONSTANT, *SHARED[CONSTANT]))
    with out.varying("count_least"):
        by_vectors(out, ONE_VALUE, out.shared(ONE_VALUE, *SHARED[ONE_VALUE]))
    with large.varying("count_large"):
        by_vectors(large, LARGE_COVARIANCES, large.shared(LARGE_COVARIANCES, *SHARED[LARGE_COVARIANCES]))

    out.store("eigenvalues", "Eigenvalues", ["Eigenvalues"], "the principal variances of a matrix")
    large.store(
        "eigenvalues_large",
        "EigenvaluesLarge",
        ["Eigenvalues"],
        "the principal variances of a matrix of 64 rows",
        script="eigenvalues",
    )


if __name__ == "__main__":
    main()
