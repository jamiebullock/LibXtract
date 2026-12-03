# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes series, the levels of the values of each of some and the shares of
the levels of each of the others, and a theorem for every list of those
values that Lean checks.

usage: lean_levels.py

The series of this script go to ../series, the values to
../values/lean_levels.json and the theorems to
spec/XtractSpec/Records/Levels.lean. Each series is stored in decimal, as a
prefix and a cycle that follows it a number of times, and the levels are
those of the doubles nearest its values, which is what the library is given:
the theorems state each double as a fraction. A theorem says of each
expected value of a record that it is the value of the feature's definition
at its place, or within half a unit in its last place of it. This script
only proposes the values; run `lake build` in spec to have them checked.

The levels have a record at each series that lean_series.py writes at 1024
and 4096 values: the record that varies nothing, one of both signs, one at
4096 values, one at each level, one at a series of one value repeated and
one at a series of one value, the least count. Each is at 256 levels between
the bounds 1 and 9, or -8 and 8 for the series of both signs. Each series of
1024 or 4096 seeded values has values below the lower bound, above the upper
one and on the edge between two levels. A record at a level has the bounds
at that level too.

The first series of this script has eight multiples of 1/2 from 0 to 4. It
is quantised between its lowest and its highest value to four levels, to
one, and to 2147483647, the most that the library takes: it has both bounds
and values on the edge between two levels. The second repeats eight values
between 0.05 and 0.9 five times, quantised to 256 levels.

The others are series of levels. Four are the levels of a record above: of
the series that varies nothing, of the one at 4096 values, of the one value
repeated and of the one value, each with a histogram of 256 levels. One
more has eight levels below 4, with a histogram of five levels, the last of
which has no value. Another has 1001 levels below 8, and two of the eight
have no value. The theorem of a histogram takes the count of each level
from a digit of one sum over the series, by `histogram_cast_of_whole`.
"""

import math
from fractions import Fraction

from certificates import DECIDE, Certificates, cast
from lean_series import CONSTANT, LARGE, ONE_VALUE, POSITIVE, SCALE, SCALED_DOWN, SCALED_UP, SIGNED
from lean_series import SERIES as SHARED

SHORT = "halves_on_level_edges"
LONG = "tenths_to_quantise_cycle"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["0", "1", "2.5", "4", "3", "0.5", "2", "1"], [], 0),
    LONG: ([], ["0.35", "0.9", "0.05", "0.6", "0.15", "0.8", "0.45", "0.25"], 5),
}
# The setting of the levels at its default, at its least and at its greatest
DEFAULT_LEVELS = 256
LEAST_LEVELS = 1
MOST_LEVELS = 2147483647
BOUNDS = (Fraction(1), Fraction(9))
# What the record of the levels of a series of lean_series.py varies, and
# its bounds
QUANTISED = {
    POSITIVE: ("nothing", BOUNDS),
    SIGNED: ("sign", (Fraction(-8), Fraction(8))),
    LARGE: ("count_large", BOUNDS),
    CONSTANT: ("constant", BOUNDS),
    ONE_VALUE: ("count_least", BOUNDS),
}
# The factor of each series at a level, as Lean has it once the series is
# written as the series that varies nothing times it
AT_A_LEVEL = {
    SCALED_UP: ("level_up", Fraction(2) ** SCALE, f"((2 ^ {SCALE} : ℚ) : ℝ)"),
    SCALED_DOWN: ("level_down", Fraction(1, 2**SCALE), f"((1 / 2 ^ {SCALE} : ℚ) : ℝ)"),
}
# What the record of the shares of the levels of a series above varies
COUNTED = {POSITIVE: "nothing", LARGE: "count_large", CONSTANT: "constant", ONE_VALUE: "count_least"}
FEW = "eight_levels_below_4"
MANY = "levels_below_8_cycle"
LEVEL_SERIES = {
    FEW: (["2", "0", "3", "3", "1", "3", "0", "2"], [], 0),
    MANY: (["2"], ["0", "3", "3", "7", "1", "3", "0", "5"], 125),
}
BINS = {FEW: 5, MANY: 8}


def data(series):
    """The series as a list of real numbers in Lean."""
    return f"({series}.map (↑) : List ℝ)"


def levels_of(xs, lower, upper, levels):
    """The level of each value by the definition, with whether some value
    is on the edge between two levels. The library rounds the difference,
    the quotient and the product before the floor, and the level it gives
    must be that of the exact share."""
    quantised, on_an_edge = [], False
    for x in xs:
        if x <= lower:
            level = 0
        elif x >= upper:
            level = levels - 1
        else:
            share = levels * ((x - lower) / (upper - lower))
            level = min(math.floor(share), levels - 1)
            rounded = math.floor((float(x) - float(lower)) / (float(upper) - float(lower)) * levels)
            assert min(rounded, levels - 1) == level
            on_an_edge = on_an_edge or share.denominator == 1
        quantised.append(Fraction(level))
    return quantised, on_an_edge


def quantise(out, series, xs, lower, upper, levels, name=None, named=False):
    """Adds the record of the levels of the series, and returns them with
    whether some value is on the edge between two levels."""
    quantised, on_an_edge = levels_of(xs, lower, upper, levels)
    out.vector(
        "quantise",
        series,
        f"quantise {data(series)} {cast(lower)} {cast(upper)} {levels}",
        "quantise_cast _ _ _ _",
        quantised,
        0,
        "a level is a whole number, and the library's rounded share of the range has the whole part that "
        "the exact share has for every value",
        {"lower": float(lower), "upper": float(upper), "levels": float(levels)},
        name,
        named=named,
    )
    return quantised, on_an_edge


def histogram(out, series, xs, levels):
    """Adds the record of the shares of the levels of the series, and
    returns the shares and whether each is a double."""
    assert all(x.denominator == 1 and 0 <= x < levels for x in xs)
    shares = [Fraction(sum(1 for x in xs if x == level), len(xs)) for level in range(levels)]
    exact = all(Fraction(float(share)) == share for share in shares)
    out.vector(
        "histogram",
        series,
        f"histogram {data(series)} {levels}",
        # The least power of two above the count of the values is the base
        f"histogram_cast_of_whole {1 << len(xs).bit_length()} _ {DECIDE} {DECIDE}",
        shares,
        0 if exact else 1,
        f"a count is a whole number, and its division by {len(xs)} is exact"
        if exact
        else "the division of a count, a whole number, by N",
        {"levels": levels},
    )
    return shares, exact


def main():
    out = Certificates()

    quantised = {}
    for series, (varies, (lower, upper)) in QUANTISED.items():
        xs = out.shared(series, *SHARED[series])
        with out.varying(varies):
            quantised[series], on_an_edge = quantise(
                out, series, xs, lower, upper, DEFAULT_LEVELS, named=series == POSITIVE
            )
        if len(xs) >= 1024 and series != CONSTANT:
            # Both bounds have values outside them, and an edge has a value
            assert min(xs) < lower and max(xs) > upper and on_an_edge
    lower, upper = BOUNDS
    for series, (varies, level, factor) in AT_A_LEVEL.items():
        xs = out.shared(series, *SHARED[series])
        assert levels_of(xs, level * lower, level * upper, DEFAULT_LEVELS)[0] == quantised[POSITIVE]
        with out.varying(varies):
            out.level(
                "quantise",
                series,
                f"quantise {data(series)} ({factor} * {cast(lower)}) ({factor} * {cast(upper)}) {DEFAULT_LEVELS}",
                "quantise_level _ _ _ _ (by norm_num)",
                f"quantise_{POSITIVE}",
                level,
                0,
                {"lower": float(level * lower), "upper": float(level * upper), "levels": float(DEFAULT_LEVELS)},
                {"lower": float(lower), "upper": float(upper), "levels": float(DEFAULT_LEVELS)},
            )

    doubles = {series: out.series(series, *of) for series, of in SERIES.items()}
    with out.varying("count_small"):
        xs = doubles[LONG]
        quantise(out, LONG, xs, min(xs), max(xs), DEFAULT_LEVELS)
    xs = doubles[SHORT]
    for levels in (4, LEAST_LEVELS, MOST_LEVELS):
        with out.varying("setting", "levels"):
            # A value on the edge between two levels has the upper one
            name = None if levels == 4 else f"quantise_{SHORT}_to_{levels}"
            _, on_an_edge = quantise(out, SHORT, xs, min(xs), max(xs), levels, name)
            assert on_an_edge == (levels == 4)

    for of, varies in COUNTED.items():
        series = f"levels_of_{of}"
        values = [str(level.numerator) for level in quantised[of]]
        constant = len(set(values)) == 1 and len(values) > 1
        xs = out.series(series, *(([], values[:1], len(values)) if constant else (values, [], 0)))
        with out.varying(varies):
            shares, exact = histogram(out, series, xs, DEFAULT_LEVELS)
            assert exact and (Fraction(0) in shares or varies == "count_large")
    for series, (prefix, cycle, repeats) in LEVEL_SERIES.items():
        xs = out.series(series, prefix, cycle, repeats)
        with out.varying("count_small"):
            shares, exact = histogram(out, series, xs, BINS[series])
            assert exact == (series == FEW) and Fraction(0) in shares

    out.store("levels", "Levels", ["Levels"], "the levels of a series")


if __name__ == "__main__":
    main()
