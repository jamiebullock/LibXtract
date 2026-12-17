# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes square matrices, statistics of each as a co-occurrence matrix,
grids of levels, the co-occurrence matrix of each, and a theorem for every
one of those values that Lean checks.

usage: lean_cooccurrence.py

The series of this script go to ../series, the values to
../values/lean_cooccurrence.json and the theorems to
spec/XtractSpec/Records/Cooccurrence.lean. A series is a matrix or a grid
stored by rows. It is stored in decimal, as a prefix and a cycle that
follows it a number of times, and the statistics are those of the doubles
nearest its values, which is what the library is given: the theorems state
each double as a fraction. A theorem says that an expected value is the
value of the feature's definition, or within half a unit in its last place
of it. This script only proposes the values; run `lake build` in spec to
have them checked.

The statistics take the seeded series of 1024 positive values as a matrix of
32 rows and that of 4096 values as one of 64 rows, a matrix of 32 rows of
one value, a matrix of one value, and two small matrices on which the
library's arithmetic is exact: one of two rows, whose values sum to 8, and
one of three rows, which is not symmetric, has a zero, and whose values sum
to 16. `cooccurrence_correlation` has a matrix of 32 rows of its own, whose
largest values are on the diagonal, in place of the seeded one.

`cooccurrence_matrix` takes seeded grids of eight levels, of 32 rows of 32
values and of 64 rows of 64, a grid of 32 rows at one level, a row of two
values, five rows of five values at three levels, and 30 rows of 32 values
at four levels, a cycle of six, so that each row begins two values further
into the cycle than the one before it. A record pairs a value with the one a
column to its right, in both orders. The records of a setting move the
partner two columns to the right, a column to the left, a row down and a row
up on the seeded grid, and four columns and four rows on the grid of five
rows, which is as far as that grid has a partner, and count a pair in one
order alone.
"""

import math
from fractions import Fraction

from certificates import DECIDE, ROUNDING, UNLIMITED, Carried, Certificates, cast, coarser, half_unit, lean
from certificates import nearest_root
from lean_series import CONSTANT, GRID_LEVELS, LARGE, LARGE_LEVELS_GRID, LEVELS_GRID, ONE_VALUE, POSITIVE
from lean_series import SERIES as SHARED

LEAST = "matrix_of_2_rows"
SHORT = "matrix_of_3_rows_with_a_zero"
# A matrix of 32 rows whose largest values are on its diagonal
RIDGE = "matrix_of_32_rows_with_a_ridge"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    LEAST: (["3", "1", "1.5", "2.5"], [], 0),
    SHORT: (["4", "2", "0", "1", "3", "1.5", "2.5", "1", "1"], [], 0),
    RIDGE: (["0.9"], ["0.4", "0.1"] + ["0.05"] * 28 + ["0.1", "0.4", "0.9"], 31),
}
# What each record of a statistic varies, with its matrix
STATISTICS = [
    ("nothing", POSITIVE),
    ("nothing", RIDGE),
    ("constant", CONSTANT),
    ("count_small", LEAST),
    ("count_small", SHORT),
    ("count_least", ONE_VALUE),
    ("count_large", LARGE),
]
# The matrices with no record of the correlation: the rows and the columns
# of a seeded matrix of 32 rows have next to none, where the matrix with a
# ridge has a record in its place, and a matrix of one value has no result
WITHOUT_A_CORRELATION = (POSITIVE, ONE_VALUE)
LEAST_GRID = "levels_of_1_row_of_2"
SMALL_GRID = "levels_of_5_rows_of_5"
CYCLE_GRID = "levels_of_30_rows_cycle"
ONE_LEVEL = "levels_of_32_rows_at_one_level"
# The grids of levels of this script, each with its width and the count of its levels
GRIDS = {
    LEAST_GRID: ((["1", "0"], [], 0), 2, 2),
    SMALL_GRID: (
        (
            ["0", "1", "1", "2", "0", "2", "2", "0", "1", "1", "0", "0", "2", "1", "2"]
            + ["1", "2", "0", "0", "1", "2", "1", "1", "0", "2"],
            [],
            0,
        ),
        5,
        3,
    ),
    CYCLE_GRID: (([], ["0", "1", "3", "2", "1", "1"], 160), 32, 4),
    ONE_LEVEL: (([], ["3"], 1024), 32, GRID_LEVELS),
}
SEEDED_GRIDS = {LEVELS_GRID: (32, GRID_LEVELS), LARGE_LEVELS_GRID: (64, GRID_LEVELS)}
# The offset in columns and in rows of a partner, and whether a pair counts in both orders
DEFAULTS = {"column_offset": 1, "row_offset": 0, "symmetric": 1}
# What each record of the co-occurrence matrix varies, with its grid and the settings off their defaults
MATRICES = [
    ("nothing", LEVELS_GRID, {}),
    ("constant", ONE_LEVEL, {}),
    ("count_small", LEAST_GRID, {}),
    ("count_small", SMALL_GRID, {}),
    ("count_small", CYCLE_GRID, {}),
    ("count_large", LARGE_LEVELS_GRID, {}),
    ("setting", LEVELS_GRID, {"column_offset": 2}),
    ("setting", LEVELS_GRID, {"column_offset": -1}),
    ("setting", SMALL_GRID, {"column_offset": 4}),
    ("setting", LEVELS_GRID, {"row_offset": 1}),
    ("setting", LEVELS_GRID, {"row_offset": -1}),
    ("setting", SMALL_GRID, {"row_offset": 4}),
    ("setting", LEVELS_GRID, {"symmetric": 0}),
]


def exact_in_doubles(terms):
    """Whether each of the fractions is a double, and each sum of the
    first of them."""
    running, total = [], Fraction(0)
    for term in terms:
        total += term
        running.append(total)
    return all(Fraction(float(value)) == value for value in terms + running)


def exact_as_the_library(xs, shares, terms):
    """Whether the library's operations give the sum of the terms exactly:
    it adds the values in order, divides each by their sum, and adds the
    terms in order."""
    return exact_in_doubles(xs) and all(Fraction(float(share)) == share for share in shares) and exact_in_doubles(terms)


def cooccurrence_matrix(levels_of, width, levels, column_offset, row_offset, symmetric):
    """The share of the pairs of a value and its partner that each pair of
    levels has, by rows, the count of the pairs, and the cell of the matrix
    of each value and its partner."""
    height = len(levels_of) // width
    counts = [0] * (levels * levels)
    cells = []
    for y in range(height):
        for x in range(width):
            if 0 <= x + column_offset < width and 0 <= y + row_offset < height:
                level = int(levels_of[y * width + x])
                partner = int(levels_of[(y + row_offset) * width + x + column_offset])
                counts[level * levels + partner] += 1
                cells.append(level * levels + partner)
                if symmetric:
                    counts[partner * levels + level] += 1
    pairs = (1 + symmetric) * (width - abs(column_offset)) * (height - abs(row_offset))
    assert sum(counts) == pairs
    return [Fraction(count, pairs) for count in counts], pairs, cells


def lattice_sums(count, shift):
    """The library's sums over 0 to count - 1 of the powers 0 to 3 of the
    distance from a centre that is `shift` from the middle, by its
    operations in its order."""
    numbers = Carried(count)
    about_the_middle = numbers * (numbers * numbers - 1) / 12
    return [
        numbers,
        -numbers * shift,
        about_the_middle + numbers * shift * shift,
        -3 * shift * about_the_middle - numbers * shift * shift * shift,
    ]


def about_the_mean(offsets, level, places, shift, rows, level_part):
    """The distance of each place from the mean as the library takes it, and
    the mean that it gives `lattice_sums`. The library's first part of the
    mean is a double within the bound of `shift` of the mean, the second is
    the sum of the offsets times the distances of their places from the
    first, with the part of the level that `level_part` gives of the first,
    and a distance is a place less the first, less the second. The second
    part is exactly the mean less the first, whatever double the first is,
    so the rounding of the first moves no distance: a distance is moved by
    its own subtractions and by the operations of the second part."""
    if shift.bound == 0:
        first = [Carried(place) - shift for place in places]
        rest = Carried(0)
        for offset, distance in zip(offsets, first):
            rest = rest + offset * distance
        rest = rest + level_part(shift)
        return [distance - rest for distance in first], shift + rest
    # Each operation of the second part rounds a value no larger than the
    # same operation on these magnitudes gives
    spans = [abs(place - shift.exact) + shift.bound for place in places]
    largest = abs(shift.exact) + shift.bound
    rest = Carried(0)
    for offset, span in zip(offsets, spans):
        rest = rest + abs(offset) * Carried(span, ROUNDING * span)
    of_rest = (rest + abs(level_part(Carried(largest, ROUNDING * largest)))).bound
    distances = [
        Carried(place - shift.exact, coarser(ROUNDING * span + of_rest + ROUNDING * (span + ROUNDING * span + of_rest)))
        for place, span in zip(places, spans)
    ]
    return distances, Carried(shift.exact, coarser(of_rest + ROUNDING * (largest + of_rest)))


def correlation_sums_as_the_library(values, rows):
    """The sum of the products of the shares about the mean row and the
    mean column, and the spread of the shares about each, by the library's
    operations in its order: each share as the share of the smallest value
    and an offset from it, each mean as the middle and two parts of a shift,
    and the part of the smallest value in each sum from `lattice_sums`."""
    total = Carried(0)
    for value in values:
        total = total + value
    smallest = min(values, key=lambda value: value.exact)
    level = smallest / total
    middle = Fraction(rows - 1, 2)
    offsets = [(value - smallest) / total for value in values]
    row_places = [index // rows - middle for index in range(len(values))]
    column_places = [index % rows - middle for index in range(len(values))]
    shift_row = shift_column = Carried(0)
    for offset, row, column in zip(offsets, row_places, column_places):
        shift_row = shift_row + offset * row
        shift_column = shift_column + offset * column
    from_rows, mean_row = about_the_mean(
        offsets, level, row_places, shift_row, rows, lambda shift: level * lattice_sums(rows, shift)[1] * rows
    )
    from_columns, mean_column = about_the_mean(
        offsets, level, column_places, shift_column, rows, lambda shift: level * rows * lattice_sums(rows, shift)[1]
    )
    spread_row = spread_column = products = Carried(0)
    for offset, from_row, from_column in zip(offsets, from_rows, from_columns):
        spread_row = spread_row + offset * from_row * from_row
        spread_column = spread_column + offset * from_column * from_column
        products = products + offset * from_row * from_column
    of_rows = lattice_sums(rows, mean_row)
    of_columns = lattice_sums(rows, mean_column)
    spread_row = spread_row + level * of_rows[2] * of_columns[0]
    spread_column = spread_column + level * of_rows[0] * of_columns[2]
    products = products + level * of_rows[1] * of_columns[1]
    return products, spread_row, spread_column


def limit(values):
    """The line of options for a theorem about the values."""
    return UNLIMITED if len(values) > 1024 else ""


def sums_of_shares(out, varies, series, xs):
    """Adds the records of the contrast, the angular second moment and the
    inverse difference moment of the matrix, and returns the features whose
    sums the library rounds."""
    n = len(xs)
    rows = math.isqrt(n)
    total = sum(xs)
    shares = [x / total for x in xs]
    differences = [index // rows - index % rows for index in range(n)]
    features = (
        (
            "cooccurrence_contrast",
            "cooccurrenceContrast",
            [share * difference**2 for share, difference in zip(shares, differences)],
            2 * n + 1,
            "every share, every product and every sum of the products is a double, so each division, each "
            "multiplication and each addition is exact",
            "the N - 1 additions of the values, of one sign, in any order, which every share has in common; "
            "the division of a value by their sum and the two multiplications by the difference of its row and "
            "its column, in every term; the N - 1 additions of the terms, of one sign, in any order",
        ),
        (
            "angular_second_moment",
            "angularSecondMoment",
            [share**2 for share in shares],
            3 * n,
            "every share, every square and every sum of the squares is a double, so each division, each "
            "multiplication and each addition is exact",
            "the N - 1 additions of the values, of one sign, in any order, which every share has in common, "
            "and the division of a value by their sum, all of which the square of a share counts twice; the "
            "square, in every term; the N - 1 additions of the terms, in any order",
        ),
        (
            "inverse_difference_moment",
            "inverseDifferenceMoment",
            [share / (1 + difference**2) for share, difference in zip(shares, differences)],
            2 * n,
            "every share, every quotient and every sum of the quotients is a double, so each division and each "
            "addition is exact",
            "the N - 1 additions of the values, of one sign, in any order, which every share has in common; "
            "the division of a value by their sum and the division by 1 and the square of the difference of its "
            "row and its column, which is a whole number, in every term; the N - 1 additions of the terms, of "
            "one sign, in any order",
        ),
    )
    inexact = []
    for feature, definition, terms, roundings, exactly, rounded in features:
        exact = exact_as_the_library(xs, shares, terms)
        with out.varying(varies):
            out.rational(
                feature,
                series,
                f"{definition} ({series}.map (↑) : List ℝ)",
                f"{definition}_cast _",
                sum(terms),
                0 if exact else roundings,
                "the values sum to a double, and " + exactly if exact else rounded,
                limit=limit(xs),
            )
        inexact += [] if exact else [feature]
    return inexact


def correlation(out, varies, series, xs):
    """Adds the record of the correlation of the matrix, and returns
    whether the library's operations are exact."""
    rows = math.isqrt(len(xs))
    total = sum(xs)
    shares = [x / total for x in xs]
    mean_row = sum(share * (index // rows) for index, share in enumerate(shares))
    mean_column = sum(share * (index % rows) for index, share in enumerate(shares))
    spread_row = sum(share * (index // rows - mean_row) ** 2 for index, share in enumerate(shares))
    spread_column = sum(share * (index % rows - mean_column) ** 2 for index, share in enumerate(shares))
    products = sum(
        share * (index // rows - mean_row) * (index % rows - mean_column) for index, share in enumerate(shares)
    )
    carried = correlation_sums_as_the_library([Carried(x) for x in xs], rows)
    assert [value.exact for value in carried] == [products, spread_row, spread_column]
    square = products**2 / (spread_row * spread_column)
    expected = (1 if products >= 0 else -1) * nearest_root(square)
    exact = not any(value.bound for value in carried)
    if products == 0:
        # The library divides a sum of exactly zero by the product of the roots
        assert exact and expected == 0.0
        bound, roundings = 0.0, 0
    else:
        # The library limits the quotient to the range from -1 to 1, which it is well inside
        assert Fraction(expected) ** 2 != square and 0 < abs(expected) < 0.99
        moved = [value.bound / abs(value.exact) for value in carried]
        of_sums = math.ceil(((1 + moved[0]) / ((1 - moved[1]) * (1 - moved[2])) - 1) / ROUNDING)
        assert exact == (of_sums == 0)
        bound, roundings = half_unit(expected), of_sums + 4
    with out.varying(varies):
        out.add(
            "cooccurrence_correlation",
            series,
            f"|cooccurrenceCorrelation ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
            f"  cooccurrenceCorrelation_within_of_rat (row := {lean(mean_row)}) (column := {lean(mean_column)}) "
            f"{' '.join([DECIDE] * 7)}",
            expected,
            True,
            None,
            roundings,
            "the sum of the products about the two means is zero, and the exact result of each of the library's "
            "operations before the division is a double"
            if products == 0
            else "the two square roots, their product and the division; the exact result of each of the "
            "library's operations before them is a double"
            if exact
            else "the rounding of each of the library's operations on the way to its three sums, carried "
            f"through them from the exact values, moves the quotient by at most {roundings - 4} times its "
            "rounding; the two square roots, their product and the division",
            products == 0,
            limit=limit(xs) and limit(xs) + out.limits.get(series, ""),
        )
    return exact


def main():
    out = Certificates()
    doubles = {series: out.series(series, *stored) for series, stored in SERIES.items()}

    def data(series):
        return f"({series}.map (↑) : List ℝ)"

    for varies, series in STATISTICS:
        if series not in doubles:
            doubles[series] = out.shared(series, *SHARED[series])
        xs = doubles[series]
        assert math.isqrt(len(xs)) ** 2 == len(xs)
        # The bound on a sum holds for terms of one sign
        assert all(value >= 0 for value in xs)
        if series != RIDGE:
            inexact = sums_of_shares(out, varies, series, xs)
            # A share of a matrix of one value is exact, and its quotient by 1 and a square is not
            assert inexact == (
                []
                if series in (LEAST, SHORT, ONE_VALUE)
                else ["inverse_difference_moment"]
                if varies == "constant"
                else ["cooccurrence_contrast", "angular_second_moment", "inverse_difference_moment"]
            )
        if series not in WITHOUT_A_CORRELATION:
            exact = correlation(out, varies, series, xs)
            assert exact == (series in (LEAST, SHORT, CONSTANT))

    grids = {series: out.series(series, *stored) for series, (stored, _, _) in GRIDS.items()}
    sizes = {series: (width, levels) for series, (_, width, levels) in GRIDS.items()} | SEEDED_GRIDS
    for varies, series, moved in MATRICES:
        if series not in grids:
            grids[series] = out.shared(series, *SHARED[series])
        grid = grids[series]
        width, levels = sizes[series]
        settings = DEFAULTS | moved
        column_offset, row_offset, symmetric = (settings[name] for name in DEFAULTS)
        assert len(moved) == (varies == "setting")
        assert all(value.denominator == 1 and 0 <= value < levels for value in grid)
        matrix, pairs, cells = cooccurrence_matrix(
            grid, width, levels, column_offset, row_offset, symmetric
        )
        # A digit in this base holds the count of the pairs of a cell
        digit = len(cells).bit_length()
        packed = sum(1 << digit * cell for cell in cells)
        exact = all(Fraction(float(share)) == share for share in matrix)
        # In one order alone the matrix is not its transpose
        assert symmetric or any(
            matrix[i * levels + j] != matrix[j * levels + i] for i in range(levels) for j in range(levels)
        )
        name = f"cooccurrence_matrix_{series}"
        for setting, value in moved.items():
            name += f"_with_{setting}_{'minus_' if value < 0 else ''}{abs(value)}"
        with out.varying(varies, *moved):
            out.vector(
                "cooccurrence_matrix",
                series,
                f"cooccurrenceMatrix {data(series)} {width} {levels} ({column_offset}) ({row_offset}) "
                f"{'true' if symmetric else 'false'}",
                f"cooccurrenceMatrix_digits _ _ _ _ _ _ (base := 2 ^ {digit}) (packed := {packed}) "
                + " ".join([DECIDE] * 5),
                matrix,
                0 if exact else 1,
                f"a count is a whole number and each quotient by the {pairs} pairs is a double"
                if exact
                else f"the division of a count, which is a whole number, by the {pairs} pairs",
                {"width": width, "levels": levels} | settings,
                name=name,
                limit=limit(grid),
            )

    out.store(
        "cooccurrence", "Cooccurrence", ["Cooccurrence"], "a co-occurrence matrix and the statistics of one"
    )


if __name__ == "__main__":
    main()
