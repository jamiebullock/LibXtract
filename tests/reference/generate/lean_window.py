# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two series, each times a window of its length for several types of
window, and a theorem for every product that Lean checks.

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

The first series has seven values, and a record for each of the seven types
whose window is rational at that length: its angles are multiples of a sixth
of a turn. The second has ten values, for the Bartlett and the triangular
window, which have no cosine.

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

from certificates import ROOT, ROUNDING, Carried, Certificates, coarser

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

# The cosine of each multiple of a sixth of a turn
SIXTHS = [Fraction(1), Fraction(1, 2), Fraction(-1, 2), Fraction(-1), Fraction(-1, 2), Fraction(1, 2)]
# Above pi, for a bound on an angle
PI_ABOVE = Fraction(355, 113)
# Two units in the last place of a value, as a fraction of it at most
TWO_UNITS = 4 * ROUNDING


def constant(decimal):
    """A constant of the library: the decimal, and how far the double that
    the compiler reads is from it."""
    return Carried(Fraction(decimal), abs(Fraction(float(decimal)) - Fraction(decimal)))


def cosine(multiple, n, last):
    """The library's cos(multiple * 2 * M_PI * n / last), for a window whose
    angles are multiples of a sixth of a turn. The angle is moved by the
    rounding of M_PI, of its product by a multiple that is not a power of
    two, of the product by n and of the quotient, and the cosine by no more
    than its angle."""
    assert last == 6
    exact = SIXTHS[(multiple * n) % 6]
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
    turn = lambda multiple: SIXTHS[(multiple * n) % 6]
    if kind == "hamming":
        return Fraction("0.54") - Fraction("0.46") * turn(1)
    if kind == "hann":
        return (1 - turn(1)) / 2
    if kind == "bartlett":
        return 1 - abs(Fraction(2 * n, last) - 1)
    if kind == "triangular":
        return Fraction(2, count) * (Fraction(count, 2) - abs(n - Fraction(last, 2)))
    if kind == "bartlett_hann":
        return Fraction("0.62") - Fraction("0.48") * abs(Fraction(n, last) - Fraction(1, 2)) - Fraction("0.38") * turn(1)
    if kind == "blackman":
        return Fraction("0.42") - turn(1) / 2 + Fraction("0.08") * turn(2)
    assert kind == "blackman_harris"
    return Fraction("0.35875") - Fraction("0.48829") * turn(1) + Fraction("0.14128") * turn(2) - Fraction("0.01168") * turn(3)


def main():
    out = Certificates()
    features = json.loads((ROOT / "src" / "features.json").read_text(encoding="utf-8"))
    builder = next(builder for builder in features["builders"] if builder["name"] == "init_window")
    numbers = next(parameter["values"] for parameter in builder["parameters"] if parameter["name"] == "type")

    for series, values in SERIES.items():
        xs = out.series(series, values, [], 0)
        count = len(xs)
        for kind in TYPES[series]:
            number = numbers.index(kind)
            assert kind not in WITH_COSINES or count == 7
            carried = [Carried(x) * library_window(kind, n, count) for n, x in enumerate(xs)]
            products = [x * defined_window(kind, n, count) for n, x in enumerate(xs)]
            assert [value.exact for value in carried] == products
            largest = max(abs(float(product)) for product in products)
            roundings = math.ceil(max(value.bound for value in carried) / (ROUNDING * largest))
            if kind in WITH_COSINES:
                reason = (
                    "the library's expressions carried from the exact values, with each call of cos taken as "
                    "within two units in the last place of the cosine of its rounded angle (an assumption: the "
                    "largest known errors of cos in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
                    "hal-03141101, are below one unit, and no library promises a bound)"
                )
                lemma = "windowed_of_rat (window_seven_cast (by decide)) _"
            else:
                reason = "the library's expressions carried from the exact values"
                lemma = "windowed_of_rat (window_cast_of_no_cosine (by decide) _) _"
            out.vector(
                "windowed",
                series,
                f"windowed (window {number} {count}) ({series}.map (↑) : List ℝ)",
                lemma,
                products,
                roundings,
                f"at most {roundings} times the rounding of the largest product: {reason}",
                {"window": {"length": count, "type": number}},
                name=f"windowed_{kind}_{series}",
            )

    out.store("window", "Window", ["Window"], "a windowed frame")


if __name__ == "__main__":
    main()
