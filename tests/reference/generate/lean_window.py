# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the records of a windowed frame, with two series of their own,
and a theorem for every list of products that Lean checks.

usage: lean_window.py

The series go to ../series, the values to ../values/lean_window.json and the
theorems to spec/XtractSpec/Records/Window.lean. Each series is stored in
decimal, and the products are those of the doubles nearest its values, which
is what the library is given: the theorems state each double as a fraction.
A record gives the length and the type of the window, and the test has the
library build the window from them. A theorem says of each expected value of
a record that it is the value of the feature's definition at its place, or
within half a unit in its last place of it. This script only proposes the
values; run `lake build` in spec to have them checked.

The first series of this script has seven values, and a record for each of
the seven types whose window is rational at that length: its angles are
multiples of a sixth of a turn. The second has ten values, for the Bartlett
and the triangular window, which have no cosine.

The series of lean_series.py have 2, 256 and 1024 values. The Bartlett and
the triangular window of 256 values are rational too. A window with cosines
at those lengths is placed by the kernel from the integers that Turns.lean
has either side of each power of the root of unity of the length less 1,
whose real part is a cosine, and the script repeats that arithmetic and
asserts that it places every expected value. Where a cosine is rational, at
a multiple of a sixth or of a quarter of a turn, the kernel and the script
take its value: the product of a double and a rational can be midway between
two doubles. The Hann window, the type that xtract_init_window() takes by
default, has a record of each variation that the coverage requires, and
each other type one of 256 values. The window of two values, the shortest
that the library builds, is the Hamming one, since the Hann one is 0.

A tolerance is the most that the library's own operations can move a
product from its exact value: each constant, quotient, product and sum is
carried with its bound. The library takes a cosine from the mathematics
library, which the C standard gives no accuracy for. A call is taken as
within two units in the last place of the cosine of its argument, which is
above every largest known error of `cos` in Gladman, Innocente, Mather,
Ozaki and Zimmermann, "Accuracy of Mathematical Functions in Single, Double,
Double Extended, and Quadruple Precision" (hal-03141101, table 3): 0.516
units for GNU libc, 0.948 for Apple's library and 0.897 for Microsoft's.
Those are the largest errors a search found and no library promises a
bound, so the figure is an assumption that the tests on the three platforms
check.
"""

import json
import math
from fractions import Fraction

from certificates import (
    DECIDE,
    FIXED_BITS,
    ROOT,
    ROUNDING,
    TWO_UNITS,
    UNLIMITED,
    Bounds,
    Carried,
    Certificates,
    coarser,
    constant,
    fixed_complex_product,
    fixed_turns,
    recursion_limit,
)
from lean_dct import exact_cosines
from lean_fourier import stated_bounds
from lean_series import (
    CONSTANT_256,
    POSITIVE,
    POSITIVE_256,
    SCALE,
    SCALED_DOWN_256,
    SCALED_UP_256,
    SIGNED_256,
    TWO_VALUES,
)
from lean_series import SERIES as SHARED

SEVEN = "seven_values_of_both_signs"
TEN = "ten_values_of_both_signs"
SERIES = {
    SEVEN: ["0.8", "-1.3", "2.5", "0.45", "-0.7", "1.9", "-2.2"],
    TEN: ["1.7", "-0.4", "0.95", "2.3", "-1.6", "0.2", "-2.8", "1.1", "0.65", "-0.9"],
}
# The types that each series has a record for
TYPES = {
    SEVEN: ["hamming", "hann", "bartlett", "triangular", "bartlett_hann", "blackman", "blackman_harris"],
    TEN: ["bartlett", "triangular"],
}
WITH_COSINES = {"hamming", "hann", "bartlett_hann", "blackman", "blackman_harris"}
# The type, the series of lean_series.py and what the record varies, if it states it
GRID = [
    ("hann", POSITIVE_256, "nothing"),
    ("hann", SIGNED_256, "sign"),
    ("hann", CONSTANT_256, "constant"),
    ("hann", POSITIVE, "count_large"),
    ("hamming", TWO_VALUES, None),
    ("hamming", POSITIVE_256, None),
    ("bartlett", POSITIVE_256, None),
    ("triangular", POSITIVE_256, None),
    ("bartlett_hann", POSITIVE_256, None),
    ("blackman", POSITIVE_256, None),
    ("blackman_harris", POSITIVE_256, None),
]
# What a record of the Hann window at the first series times a level varies, and the level
LEVELS = {
    SCALED_UP_256: ("level_up", Fraction(2) ** SCALE),
    SCALED_DOWN_256: ("level_down", Fraction(1, 2**SCALE)),
}

# The cosine of each multiple of a sixth of a turn
SIXTHS = [Fraction(1), Fraction(1, 2), Fraction(-1, 2), Fraction(-1), Fraction(-1, 2), Fraction(1, 2)]
# The cosine of each multiple of a quarter of a turn
QUARTERS = [Fraction(1), Fraction(0), Fraction(-1), Fraction(0)]
# Above pi, for a bound on an angle
PI_ABOVE = Fraction(355, 113)

def rational_cosine(j, last):
    """The cosine of part j of a turn of `last` where it is rational, at a
    multiple of a sixth or of a quarter of the turn, or None."""
    if 6 * j % last == 0:
        return SIXTHS[6 * j // last % 6]
    if 4 * j % last == 0:
        return QUARTERS[4 * j // last % 4]
    return None


def turn(multiple, n, last):
    """The cosine of `multiple` times the angle of value n of a window whose
    last value is at `last`: exact where it is rational, and to 70 digits
    otherwise."""
    rational = rational_cosine(multiple * n, last)
    return exact_cosines(last)[multiple * n % last] if rational is None else rational


def cosine(multiple, n, last):
    """The library's cos(multiple * 2 * M_PI * n / last). The angle is moved
    by the rounding of M_PI, of its product by a multiple that is not a
    power of two, of the product by n and of the quotient, and the cosine by
    no more than its angle."""
    exact = turn(multiple, n, last)
    roundings = 3 if multiple in (1, 2) else 4
    moved = multiple * 2 * PI_ABOVE * n / last * ((1 + ROUNDING) ** roundings - 1)
    return Carried(exact, coarser(moved + TWO_UNITS * (abs(exact) + moved)))


def library_window(kind, n, count):
    """Value n of the window as the library's expressions give it."""
    last = count - 1
    half = Fraction(last, 2)
    if kind == "hamming":
        return constant("0.54") - constant("0.46") * cosine(1, n, last)
    if kind == "hann":
        return Carried(Fraction(1, 2)) * (1 - cosine(1, n, last))
    if kind == "bartlett":
        return Carried(2) / last * (half - abs(n - half))
    if kind == "triangular":
        return Carried(2) / count * (Fraction(count, 2) - abs(n - half))
    if kind == "bartlett_hann":
        ramp = abs(Carried(n) / last - Fraction(1, 2))
        return constant("0.62") - constant("0.48") * ramp - constant("0.38") * cosine(1, n, last)
    if kind == "blackman":
        return constant("0.42") - Carried(Fraction(1, 2)) * cosine(1, n, last) + constant("0.08") * cosine(2, n, last)
    assert kind == "blackman_harris"
    return (
        constant("0.35875")
        - constant("0.48829") * cosine(1, n, last)
        + constant("0.14128") * cosine(2, n, last)
        - constant("0.01168") * cosine(3, n, last)
    )


def defined_window(kind, n, count):
    """Value n of the window as the feature's definition gives it."""
    last = count - 1
    if kind == "hamming":
        return Fraction("0.54") - Fraction("0.46") * turn(1, n, last)
    if kind == "hann":
        return (1 - turn(1, n, last)) / 2
    if kind == "bartlett":
        return 1 - abs(Fraction(2 * n, last) - 1)
    if kind == "triangular":
        return Fraction(2, count) * (Fraction(count, 2) - abs(n - Fraction(last, 2)))
    if kind == "bartlett_hann":
        ramp = abs(Fraction(n, last) - Fraction(1, 2))
        return Fraction("0.62") - Fraction("0.48") * ramp - Fraction("0.38") * turn(1, n, last)
    if kind == "blackman":
        return Fraction("0.42") - turn(1, n, last) / 2 + Fraction("0.08") * turn(2, n, last)
    assert kind == "blackman_harris"
    return (
        Fraction("0.35875")
        - Fraction("0.48829") * turn(1, n, last)
        + Fraction("0.14128") * turn(2, n, last)
        - Fraction("0.01168") * turn(3, n, last)
    )


def window_bounds(kind, n, count, powers):
    """The two rationals that the kernel has either side of value n of a
    window with cosines: `windowBoundsAt` of spec/XtractSpec/Window.lean, by
    the same arithmetic, from the bounds `powers` of each power of the root
    of unity of the count less 1."""
    last = count - 1
    exactly = Bounds.exactly
    scale = 2**FIXED_BITS

    def part(multiple):
        # `windowCosineBounds`: the value of a rational cosine, and the real part of a power of the bounds otherwise
        rational = rational_cosine(multiple * n, last)
        if rational is not None:
            return exactly(rational)
        z = powers[n]
        for _ in range(multiple - 1):
            z = fixed_complex_product(z, powers[n])
        return Fraction(z[0][0], scale), Fraction(z[0][1], scale)

    if kind == "hamming":
        return Bounds.sub(exactly(Fraction(27, 50)), Bounds.mul(exactly(Fraction(23, 50)), part(1)))
    if kind == "hann":
        return Bounds.mul(exactly(Fraction(1, 2)), Bounds.sub(exactly(Fraction(1)), part(1)))
    if kind == "bartlett_hann":
        ramp = Fraction(31, 50) - Fraction(12, 25) * abs(Fraction(n, last) - Fraction(1, 2))
        return Bounds.sub(exactly(ramp), Bounds.mul(exactly(Fraction(19, 50)), part(1)))
    if kind == "blackman":
        return Bounds.add(
            Bounds.sub(exactly(Fraction(21, 50)), Bounds.mul(exactly(Fraction(1, 2)), part(1))),
            Bounds.mul(exactly(Fraction(2, 25)), part(2)),
        )
    assert kind == "blackman_harris"
    return Bounds.sub(
        Bounds.add(
            Bounds.sub(exactly(Fraction(287, 800)), Bounds.mul(exactly(Fraction(48829, 100000)), part(1))),
            Bounds.mul(exactly(Fraction(883, 6250)), part(2)),
        ),
        Bounds.mul(exactly(Fraction(73, 6250)), part(3)),
    )


COSINES = (
    "the library's expressions carried from the exact values, with each call of cos taken as "
    "within two units in the last place of the cosine of its rounded angle (an assumption: the "
    "largest known errors of cos in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
    "hal-03141101, are below one unit, and no library promises a bound)"
)
NO_COSINE = "the library's expressions carried from the exact values"


def main():
    out = Certificates()
    features = json.loads((ROOT / "src" / "features.json").read_text(encoding="utf-8"))
    builder = next(builder for builder in features["builders"] if builder["name"] == "init_window")
    numbers = next(parameter["values"] for parameter in builder["parameters"] if parameter["name"] == "type")

    def record(kind, series, xs, named=False):
        """The record of the series times the window of the type: by the
        rational values of the window where it has them, and by the bounds
        of its cosines otherwise."""
        count = len(xs)
        number = numbers.index(kind)
        carried = [Carried(x) * library_window(kind, n, count) for n, x in enumerate(xs)]
        products = [x * defined_window(kind, n, count) for n, x in enumerate(xs)]
        assert [value.exact for value in carried] == products
        largest = max(abs(float(product)) for product in products)
        roundings = math.ceil(max(value.bound for value in carried) / (ROUNDING * largest))
        reason = f"at most {roundings} times the rounding of the largest product: " + (
            COSINES if kind in WITH_COSINES else NO_COSINE
        )
        call = f"windowed (window {number} {count}) ({series}.map (↑) : List ℝ)"
        arguments = {"window": {"length": count, "type": number}}
        name = f"windowed_{kind}_{series}"
        if kind in WITH_COSINES and count != 7:
            # The values to 70 digits are within 10 to the power -60 of the exact ones
            powers = fixed_turns(count - 1, count)
            bounds = [Bounds.mul(Bounds.exactly(x), window_bounds(kind, n, count, powers)) for n, x in enumerate(xs)]
            out.each(
                "windowed",
                series,
                call,
                f"windowed_within (last := {count - 1}) (by decide) (by norm_num) {DECIDE}",
                stated_bounds(products, bounds),
                roundings,
                reason,
                arguments,
                name,
                False,
                named,
                UNLIMITED + (recursion_limit(64 * count) if count >= 1024 else ""),
            )
            return
        lemma = (
            "windowed_of_rat (window_seven_cast (by decide)) _"
            if kind in WITH_COSINES
            else "windowed_of_rat (window_cast_of_no_cosine (by decide) _) _"
        )
        out.vector("windowed", series, call, lemma, products, roundings, reason, arguments, name=name)

    for series, values in SERIES.items():
        xs = out.series(series, values, [], 0)
        for kind in TYPES[series]:
            assert kind not in WITH_COSINES or len(xs) == 7
            # A record of another type than the builder's default varies the type with the count
            with out.varying("count_small" if kind == "hann" else None):
                record(kind, series, xs)
    for kind, series, varies in GRID:
        xs = out.shared(series, *SHARED[series])
        with out.varying(varies):
            record(kind, series, xs, varies == "nothing")
    for series, (varies, level) in LEVELS.items():
        out.shared(series, *SHARED[series])
        with out.varying(varies):
            out.level(
                "windowed",
                series,
                f"windowed (window {numbers.index('hann')} 256) ({series}.map (↑) : List ℝ)",
                "windowed_level",
                f"windowed_hann_{POSITIVE_256}",
                level,
                arguments={"window": {"length": 256, "type": numbers.index("hann")}},
            )

    out.store("window", "Window", ["Window"], "a windowed frame")


if __name__ == "__main__":
    main()
