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
within half a unit in its count place of it. This script only proposes the
values; run `lake build` in spec to have them checked.

The first series of this script has six values, and a record for each of
the nine types whose window is rational at that length: its angles are
multiples of a sixth of a turn. It has a record of the Gauss and of the
Kaiser window too, whose values are not rational. A value of the Gauss
window is the exponential of a rational, and the theorem takes a table of
two rationals either side of each, 30 places apart, which the kernel
compares with the bounds of the exponential in Exponential.lean. A value of
the Kaiser window is a quotient of two values of the modified Bessel
function, which the kernel bounds by the terms of its series before 40, at
the two bounds of π in Trigonometry.lean, and a geometric bound on the
terms after; the script repeats that arithmetic. The second has ten values, for the Bartlett
and the triangular window, which have no cosine.

The series of lean_series.py have 2, 256 and 1024 values. The Bartlett and
the triangular window of 256 values are rational too. A window with cosines
at those lengths is placed by the kernel from the integers that Turns.lean
has either side of each power of the root of unity of the length,
whose real part is a cosine, and the script repeats that arithmetic and
asserts that it places every expected value. Where a cosine is rational, at
a multiple of a sixth or of a quarter of a turn, the kernel and the script
take its value: the product of a double and a rational can be midway between
two doubles. The Hann window, the type that xtract_init_window() takes by
default, has a record of each variation that the coverage requires, and
each other type one of 256 values. The window of two values, the shortest
that the library builds, is the Hamming one.

A tolerance is the most that the library's own operations can move a
product from its exact value: each constant, quotient, product and sum is
carried with its bound. The library takes a cosine from the mathematics
library, which the C standard gives no accuracy for. A call is taken as
within two units in the count place of the cosine of its argument, which is
above the largest known errors of `cos` on the platforms the tests run on in
Gladman, Innocente, Mather, Ozaki and Zimmermann, "Accuracy of Mathematical
Functions in Single, Double, Double Extended, and Quadruple Precision"
(hal-03141101, table 3): 0.516 units for GNU libc, 0.948 for Apple's library
and 0.897 for Microsoft's. Those are the largest errors a search found and
no library promises a bound, so the figure is an assumption that the tests
on the three platforms check.
"""

import json
import math
from decimal import Decimal, localcontext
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
    decimal_pi,
    exponential_of,
    fixed_complex_product,
    fixed_turns,
    lean,
    recursion_limit,
    square_root_of,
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

SIX = "six_values_of_both_signs_for_a_window"
TEN = "ten_values_of_both_signs"
SERIES = {
    SIX: ["0.8", "-1.3", "2.5", "0.45", "-0.7", "1.9"],
    TEN: ["1.7", "-0.4", "0.95", "2.3", "-1.6", "0.2", "-2.8", "1.1", "0.65", "-0.9"],
}
# The types that each series has a record for
TYPES = {
    SIX: [
        "hamming",
        "hann",
        "bartlett",
        "triangular",
        "bartlett_hann",
        "blackman",
        "blackman_harris_92",
        "blackman_harris_67",
        "blackman_harris_61",
    ],
    TEN: ["bartlett", "triangular"],
}
# The coefficients of each Blackman-Harris window of three terms
THREE_TERMS = {
    "blackman_harris_67": ("0.42323", "0.49755", "0.07922"),
    "blackman_harris_61": ("0.44959", "0.49364", "0.05677"),
}
WITH_COSINES = {"hamming", "hann", "bartlett_hann", "blackman", "blackman_harris_92", *THREE_TERMS}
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
    ("blackman_harris_92", POSITIVE_256, None),
    ("blackman_harris_67", POSITIVE_256, None),
    ("blackman_harris_61", POSITIVE_256, None),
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

def rational_cosine(j, count):
    """The cosine of part j of a turn of `count` where it is rational, at a
    multiple of a sixth or of a quarter of the turn, or None."""
    if 6 * j % count == 0:
        return SIXTHS[6 * j // count % 6]
    if 4 * j % count == 0:
        return QUARTERS[4 * j // count % 4]
    return None


def turn(multiple, n, count):
    """The cosine of `multiple` times the angle of value n of a window of
    `count` values: exact where it is rational, and to 70 digits otherwise."""
    rational = rational_cosine(multiple * n, count)
    return exact_cosines(count)[multiple * n % count] if rational is None else rational


def cosine(multiple, n, count):
    """The library's cos(multiple * 2 * M_PI * n / count). The angle is moved
    by the rounding of M_PI, of its product by a multiple that is not a
    power of two, of the product by n and of the quotient, and the cosine by
    no more than its angle."""
    exact = turn(multiple, n, count)
    roundings = 3 if multiple in (1, 2) else 4
    moved = multiple * 2 * PI_ABOVE * n / count * ((1 + ROUNDING) ** roundings - 1)
    return Carried(exact, coarser(moved + TWO_UNITS * (abs(exact) + moved)))


def library_window(kind, n, count):
    """Value n of the window as the library's expressions give it."""
    half = Fraction(count, 2)
    if kind == "hamming":
        return constant("0.54") - constant("0.46") * cosine(1, n, count)
    if kind == "hann":
        return Carried(Fraction(1, 2)) * (1 - cosine(1, n, count))
    if kind == "bartlett":
        return Carried(2) / count * (half - abs(n - half))
    if kind == "triangular":
        return Carried(2) / (count + 1) * (Fraction(count + 1, 2) - abs(n - half))
    if kind == "bartlett_hann":
        ramp = abs(Carried(n) / count - Fraction(1, 2))
        return constant("0.62") - constant("0.48") * ramp - constant("0.38") * cosine(1, n, count)
    if kind == "blackman":
        return constant("0.42") - Carried(Fraction(1, 2)) * cosine(1, n, count) + constant("0.08") * cosine(2, n, count)
    if kind in THREE_TERMS:
        a0, a1, a2 = THREE_TERMS[kind]
        return constant(a0) - constant(a1) * cosine(1, n, count) + constant(a2) * cosine(2, n, count)
    assert kind == "blackman_harris_92"
    return (
        constant("0.35875")
        - constant("0.48829") * cosine(1, n, count)
        + constant("0.14128") * cosine(2, n, count)
        - constant("0.01168") * cosine(3, n, count)
    )


def defined_window(kind, n, count):
    """Value n of the window as the feature's definition gives it."""
    if kind == "hamming":
        return Fraction("0.54") - Fraction("0.46") * turn(1, n, count)
    if kind == "hann":
        return (1 - turn(1, n, count)) / 2
    if kind == "bartlett":
        return 1 - abs(Fraction(2 * n, count) - 1)
    if kind == "triangular":
        return Fraction(2, count + 1) * (Fraction(count + 1, 2) - abs(n - Fraction(count, 2)))
    if kind == "bartlett_hann":
        ramp = abs(Fraction(n, count) - Fraction(1, 2))
        return Fraction("0.62") - Fraction("0.48") * ramp - Fraction("0.38") * turn(1, n, count)
    if kind == "blackman":
        return Fraction("0.42") - turn(1, n, count) / 2 + Fraction("0.08") * turn(2, n, count)
    if kind in THREE_TERMS:
        a0, a1, a2 = THREE_TERMS[kind]
        return Fraction(a0) - Fraction(a1) * turn(1, n, count) + Fraction(a2) * turn(2, n, count)
    assert kind == "blackman_harris_92"
    return (
        Fraction("0.35875")
        - Fraction("0.48829") * turn(1, n, count)
        + Fraction("0.14128") * turn(2, n, count)
        - Fraction("0.01168") * turn(3, n, count)
    )


def window_bounds(kind, n, count, powers):
    """The two rationals that the kernel has either side of value n of a
    window with cosines: `windowBoundsAt` of spec/XtractSpec/Window.lean, by
    the same arithmetic, from the bounds `powers` of each power of the root
    of unity of the count."""
    exactly = Bounds.exactly
    scale = 2**FIXED_BITS

    def part(multiple):
        # `windowCosineBounds`: the value of a rational cosine, and the real part of a power of the bounds otherwise
        rational = rational_cosine(multiple * n, count)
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
        ramp = Fraction(31, 50) - Fraction(12, 25) * abs(Fraction(n, count) - Fraction(1, 2))
        return Bounds.sub(exactly(ramp), Bounds.mul(exactly(Fraction(19, 50)), part(1)))
    if kind == "blackman":
        return Bounds.add(
            Bounds.sub(exactly(Fraction(21, 50)), Bounds.mul(exactly(Fraction(1, 2)), part(1))),
            Bounds.mul(exactly(Fraction(2, 25)), part(2)),
        )
    if kind in THREE_TERMS:
        a0, a1, a2 = THREE_TERMS[kind]
        return Bounds.add(
            Bounds.sub(exactly(Fraction(a0)), Bounds.mul(exactly(Fraction(a1)), part(1))),
            Bounds.mul(exactly(Fraction(a2)), part(2)),
        )
    assert kind == "blackman_harris_92"
    return Bounds.sub(
        Bounds.add(
            Bounds.sub(exactly(Fraction(287, 800)), Bounds.mul(exactly(Fraction(48829, 100000)), part(1))),
            Bounds.mul(exactly(Fraction(883, 6250)), part(2)),
        ),
        Bounds.mul(exactly(Fraction(73, 6250)), part(3)),
    )


# The bounds of π / 6 in spec/XtractSpec/Trigonometry.lean, whose six times are those of π there
SIXTH_BELOW = Fraction(5235987755982988730771072305465838140328, 10**40)
PI_BOUNDS = (6 * SIXTH_BELOW, 6 * (SIXTH_BELOW + Fraction(1, 10**40)))
# `besselDegree` of spec/XtractSpec/Window.lean
BESSEL_DEGREE = 40
# The places of the table of the exponentials of a Gauss window
GAUSS_PLACES = 30


def gauss_exponent(count, n):
    """`gaussExponent` of spec/XtractSpec/Window.lean."""
    return Fraction(-1, 2) * ((n - Fraction(count, 2)) / (Fraction(2, 5) * count / 2)) ** 2


def decimal_exp(q):
    """The exponential of a fraction to 70 digits."""
    with localcontext() as context:
        context.prec = 75
        return Fraction((Decimal(q.numerator) / Decimal(q.denominator)).exp())


def gauss_table(count):
    """Two rationals GAUSS_PLACES places either side of each value of the
    Gauss window, a unit of that place beyond the value to 70 digits."""
    unit = Fraction(1, 10**GAUSS_PLACES)
    table = []
    for n in range(count):
        value = decimal_exp(gauss_exponent(count, n))
        low = Fraction(math.floor(value / unit)) * unit - unit
        table.append((low, low + 3 * unit))
    return table


def bessel_sum(t, terms):
    """`besselSum` of spec/XtractSpec/Window.lean."""
    return sum((t**k / Fraction(math.factorial(k)) ** 2 for k in range(terms)), Fraction(0))


def bessel_tail(t, terms):
    """`besselTail` of spec/XtractSpec/Window.lean."""
    return t**terms / Fraction(math.factorial(terms)) ** 2 / (1 - t / Fraction(terms + 1) ** 2)


def kaiser_ratio(count, n):
    """`kaiserRatio` of spec/XtractSpec/Window.lean."""
    return 1 - (Fraction(2 * n, count) - 1) ** 2


def kaiser_bessel(r):
    """`kaiserBessel` of spec/XtractSpec/Window.lean."""
    low = 9 * PI_BOUNDS[0] ** 2 * r / 4
    high = 9 * PI_BOUNDS[1] ** 2 * r / 4
    return (bessel_sum(low, BESSEL_DEGREE), bessel_sum(high, BESSEL_DEGREE) + bessel_tail(high, BESSEL_DEGREE))


def kaiser_bounds(count):
    """`kaiserBounds` of spec/XtractSpec/Window.lean."""
    return [Bounds.div(kaiser_bessel(kaiser_ratio(count, n)), kaiser_bessel(Fraction(1))) for n in range(count)]


def decimal_bessel(t):
    """The modified Bessel function of the first kind and order 0 at an
    argument whose square over 4 is the decimal t, to 70 digits."""
    with localcontext() as context:
        context.prec = 80
        term, total, k = Decimal(1), Decimal(1), 0
        while term > Decimal(10) ** -78 * total:
            k += 1
            term = term * t / (k * k)
            total += term
        return Fraction(total)


def defined_kaiser(n, count):
    """Value n of the Kaiser window as the definition gives it, to 70 digits."""
    pi = decimal_pi()
    with localcontext() as context:
        context.prec = 80
        r = kaiser_ratio(count, n)
        nine_quarters = 9 * pi * pi / 4
        top = decimal_bessel(nine_quarters * Decimal(r.numerator) / Decimal(r.denominator))
        return top / decimal_bessel(nine_quarters)


def libm_call(value):
    """A carried value that a call of the mathematics library returns, taken
    as within two units in the count place of the exact function of its
    rounded argument, and as exact where its arguments are and its exact
    value is a double, as pow(-1, 2) is."""
    if value.bound == 0 and Fraction(float(value.exact)) == value.exact:
        return value
    return Carried(value.exact, coarser(value.bound + TWO_UNITS * (abs(value.exact) + value.bound)))


def library_gauss(n, count):
    """Value n of the Gauss window as the library's expressions give it:
    exp(-0.5 * pow((n - N / 2) / (0.4 * N / 2), 2))."""
    length = Carried(count)
    ratio = (Carried(n) - length / 2) / (constant("0.4") * length / 2)
    return exponential_of(Carried(Fraction(-1, 2)) * libm_call(ratio * ratio))


def library_bessel(x, as_doubles):
    """The library's bessel_i0 of a carried value: the terms it adds, until
    one is at most DBL_EPSILON times the sum, which `as_doubles` gives the
    count of. The terms after, and the count term itself, which a library
    that rounds otherwise may leave out, are added to the bound."""
    quarter_square = (x * x / 4).trimmed()
    term = Carried(1)
    total = Carried(1)
    for k in range(1, as_doubles + 1):
        term = (term * (quarter_square / (k * k))).trimmed()
        total = (total + term).trimmed()
    exact_t = quarter_square.exact
    next_term = term.exact * exact_t / (as_doubles + 1) ** 2
    tail = next_term / (1 - exact_t / Fraction(as_doubles + 2) ** 2)
    return Carried(total.exact, coarser(total.bound + tail + abs(term.exact) + term.bound))


def bessel_terms(x):
    """The count of terms after the first that the library's bessel_i0 adds
    at the double x."""
    quarter_square = x * x / 4.0
    term = 1.0
    total = 1.0
    k = 1
    while term > 2.0**-52 * total:
        term *= quarter_square / (float(k) * k)
        total += term
        k += 1
    return k - 1


def library_kaiser(n, count):
    """Value n of the Kaiser window as the library's expressions give it:
    bessel_i0(alpha * sqrt(1 - pow(2 n / N - 1, 2))) / bessel_i0(alpha), with
    alpha 3 times the double PI."""
    alpha = Carried(3) * constant("3.1415926535897931")
    step = Carried(2 * n) / count - 1
    argument = alpha * square_root_of(1 - libm_call(step * step))
    double_alpha = 3 * 3.1415926535897931
    double_argument = double_alpha * math.sqrt(1.0 - math.pow(2.0 * n / count - 1, 2))
    top = library_bessel(argument, bessel_terms(double_argument))
    bottom = library_bessel(alpha, bessel_terms(double_alpha))
    return top / bottom


TRANSCENDENTAL = (
    "the library's expressions carried from the exact values, with each call of exp and pow taken as "
    "within two units in the count place of its value and exact where that value is a double (an "
    "assumption: no library promises a bound), the "
    "terms of the Bessel series that the library leaves out, and the distance of the exact values of "
    "those expressions from the definition's"
)

COSINES = (
    "the library's expressions carried from the exact values, with each call of cos taken as "
    "within two units in the count place of the cosine of its rounded angle (an assumption: the "
    "largest known errors of cos in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
    "hal-03141101, are below one unit for GNU libc, Apple's library and Microsoft's, and no library promises "
    "a bound)"
)
NO_COSINE = "the library's expressions carried from the exact values"


def with_window(length, number):
    return {"window": {"built_by": "init_window", "parameters": {"length": length, "type": number}}}


def main():
    out = Certificates()
    features = json.loads((ROOT / "src" / "features.json").read_text(encoding="utf-8"))
    builder = next(builder for builder in features["builders"] if builder["name"] == "init_window")
    values = next(parameter["values"] for parameter in builder["parameters"] if parameter["name"] == "type")
    numbers = [value["name"] for value in values]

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
        arguments = with_window(count, number)
        name = f"windowed_{kind}_{series}"
        if kind in WITH_COSINES and count != 6:
            # The values to 70 digits are within 10 to the power -60 of the exact ones
            powers = fixed_turns(count, count)
            bounds = [Bounds.mul(Bounds.exactly(x), window_bounds(kind, n, count, powers)) for n, x in enumerate(xs)]
            out.each(
                "windowed",
                series,
                call,
                f"windowed_within (count := {count}) (by decide) (by norm_num) {DECIDE}",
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
            "windowed_of_rat (window_six_cast (by decide)) _"
            if kind in WITH_COSINES
            else "windowed_of_rat (window_cast_of_no_cosine (by decide) _) _"
        )
        out.vector("windowed", series, call, lemma, products, roundings, reason, arguments, name=name)

    def transcendental(kind, series, xs):
        """The record of the series times the Gauss or the Kaiser window, by
        bounds of its values that the kernel computes."""
        count = len(xs)
        number = numbers.index(kind)
        name = f"windowed_{kind}_{series}"
        if kind == "gauss":
            window = gauss_table(count)
            defined = [decimal_exp(gauss_exponent(count, n)) for n in range(count)]
            library = [library_gauss(n, count) for n in range(count)]
            rows = ",\n    ".join(f"(({lean(low)} : ℚ), ({lean(high)} : ℚ))" for low, high in window)
            out.blocks.append(f"def {name}_window : List (ℚ × ℚ) :=\n  [{rows}]\n")
            proof = f"windowed_within_of (between_window_gauss (table := {name}_window) {DECIDE}) {DECIDE}"
        else:
            window = kaiser_bounds(count)
            defined = [defined_kaiser(n, count) for n in range(count)]
            library = [library_kaiser(n, count) for n in range(count)]
            proof = f"windowed_within_of (between_window_kaiser (by decide) {DECIDE}) {DECIDE}"
        for value, (low, high) in zip(defined, window):
            assert low <= value <= high and high - low < Fraction(1, 10**25)
        products = [Fraction(x) * value for x, value in zip(xs, defined)]
        bounds = [Bounds.mul(Bounds.exactly(x), pair) for x, pair in zip(xs, window)]
        moved = [
            abs(Fraction(x)) * (carried.bound + abs(carried.exact - value))
            for x, carried, value in zip(xs, library, defined)
        ]
        largest = max(abs(float(product)) for product in products)
        # The product of the data and the window rounds once more
        roundings = math.ceil(max(moved) / (ROUNDING * largest)) + 1
        reason = f"at most {roundings} times the rounding of the largest product: {TRANSCENDENTAL}"
        out.each(
            "windowed",
            series,
            f"windowed (window {number} {count}) ({series}.map (↑) : List ℝ)",
            proof,
            stated_bounds(products, bounds),
            roundings,
            reason,
            with_window(count, number),
            name,
            False,
            False,
        )

    for series, values in SERIES.items():
        xs = out.series(series, values, [], 0)
        if series == SIX:
            for kind in ("gauss", "kaiser"):
                transcendental(kind, series, xs)
        for kind in TYPES[series]:
            assert kind not in WITH_COSINES or len(xs) == 6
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
                arguments=with_window(256, numbers.index("hann")),
            )

    out.store("window", "Window", ["Window"], "a windowed frame")


if __name__ == "__main__":
    main()
