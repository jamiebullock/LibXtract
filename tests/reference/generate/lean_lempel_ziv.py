# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes four series, the Lempel-Ziv complexity of each and of the series
of lean_series.py about a threshold, and a theorem for each that Lean
checks.

usage: lean_lempel_ziv.py

The series go to ../series, the values to ../values/lean_lempel_ziv.json and
the theorems to spec/XtractSpec/Records/LempelZiv.lean. Each series is
stored in decimal, as a prefix and a cycle that follows it a number of
times, and the complexity is that of the doubles nearest its values about
the double nearest the threshold, which is what the library is given: the
theorems state each double as a fraction. A theorem says of the expected
value of a record that it is the value of the feature's definition, or
within half a unit in its last place of it. This script only proposes the
values; run `lake build` in spec to have them checked.

The series of lean_series.py have 1024 values, and the large one 4096. The
record that varies nothing is about a threshold of 5, the middle of the
range of the seeded values. The record of both signs is about 0. The values
of the constant are the threshold of its record, and so count as not above
it. A record at a level has the series and the threshold of the first
record times a power of two. The series of two values, about 0, is the
least count.

The first series of this script is the sequence that Lempel and Ziv give
with its exhaustive history of six components (1976, section III), as 16
values of which three are the threshold, and so count as not above it.
The second has 8 values below the threshold, whose history is the first
value and then the rest. The third has 64 values. For these three the
count of the values is a power of 2 and the complexity is rational. The
fourth has 20 values and a complexity that is a multiple of the
logarithm to base 2 of 20: the kernel compares the bounds that it
computes for it with the expected double, and the script asserts that
two fractions which those bounds are between are within half a unit of
the double.

The script counts the components twice, by the definition and as the
library's loop does, and asserts that the two counts agree.

The library takes the logarithm of the count of the values from the
mathematics library, which the C standard gives no accuracy for. A call is
taken as within two units in the last place of the logarithm of its
argument, which is above the largest known errors of `log` on the platforms
the tests run on in Gladman, Innocente, Mather, Ozaki and Zimmermann,
"Accuracy of Mathematical Functions in Single, Double, Double Extended, and
Quadruple Precision" (hal-03141101, table 3): 0.520 units for GNU libc,
0.508 for Apple's library and 0.577 for Microsoft's. Those are the largest
errors a search found and no library promises a bound, so the figure is an
assumption that the tests on the three platforms check.
"""

from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import DECIDE, ROUNDING, Bounds, Certificates, cast, kernel_logarithm, lean
from lean_series import (
    CONSTANT,
    LARGE,
    POSITIVE,
    SCALE,
    SCALED_DOWN,
    SCALED_UP,
    SIGNED,
    TWO_VALUES,
)
from lean_series import SERIES as SHARED

PAPER = "sixteen_values_three_at_the_threshold"
BELOW = "eight_values_below_the_threshold"
LONG = "tenths_about_a_half_cycle_of_64"
TWENTY = "twenty_values_of_both_signs"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    PAPER: (
        ["0.3", "1.2", "0.75", "2.6", "1.9", "1.2", "3.1", "0.4", "1.05", "1.25", "0.6", "1.2", "0.9", "2.2"]
        + ["0.15", "1.7"],
        [],
        0,
    ),
    BELOW: (["0.2", "1.4", "0.65", "1.1", "0.9", "0.35", "1.45", "0.8"], [], 0),
    LONG: (
        ["0.7", "0.2", "0.9", "0.6", "0.1", "0.4", "0.8", "0.3", "0.5", "0.95"],
        ["0.4", "0.6", "0.9", "0.1", "0.7", "0.2"],
        9,
    ),
    TWENTY: (
        ["-0.4", "1.3", "0.7", "-2.1", "-0.6", "0.25", "1.8", "-0.9", "0.05", "-1.4", "2.2", "-0.3", "-0.75"]
        + ["0.6", "1.1", "-1.7", "0.45", "-0.2", "0.9", "-1.05"],
        [],
        0,
    ),
}
THRESHOLD = {PAPER: "1.2", BELOW: "1.5", LONG: "0.5", TWENTY: "0"}
# For each series of lean_series.py: what its record varies, and its threshold
MIDDLE = 5
VARIATIONS = {
    POSITIVE: ("nothing", Fraction(MIDDLE)),
    SIGNED: ("sign", Fraction(0)),
    CONSTANT: ("constant", Fraction(SHARED[CONSTANT][1][0])),
    SCALED_UP: ("level_up", Fraction(MIDDLE * 2**SCALE)),
    SCALED_DOWN: ("level_down", Fraction(MIDDLE, 2**SCALE)),
    LARGE: ("count_large", Fraction(MIDDLE)),
    TWO_VALUES: ("count_least", Fraction(0)),
}

# The library's constant for the logarithm of 2
LN_2 = "0.69314718055994531"
LOG = (
    "the call of log, taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
    "hal-03141101, are 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 for Microsoft's, and no "
    "library promises a bound)"
)


def occurs(word, sequence):
    return any(sequence[i : i + len(word)] == word for i in range(len(sequence) - len(word) + 1))


def exhaustive_history(sequence):
    """The components of the exhaustive history: each is the shortest word
    that follows those before it and does not occur in them followed by the
    word less its last letter, and the last is what is left."""
    components = []
    before, rest = [], list(sequence)
    while rest:
        length = next((n for n in range(1, len(rest)) if not occurs(rest[:n], before + rest[: n - 1])), len(rest))
        components.append(rest[:length])
        before, rest = before + rest[:length], rest[length:]
    return components


def library_count(sequence):
    """The count of the components as the library's loop finds it: the
    longest run from the start of a component that a run from an earlier
    place equals, and one letter more."""
    count = start = 0
    while start < len(sequence):
        longest = 0
        for candidate in range(start):
            length = 0
            while start + length < len(sequence) and sequence[candidate + length] == sequence[start + length]:
                length += 1
            longest = max(longest, length)
        count += 1
        start += longest + 1
    return count


def is_power_of_two(n):
    return n & (n - 1) == 0


def main():
    out = Certificates()

    with localcontext() as context:
        context.prec = 60
        ln_2 = Decimal(2).ln()
        # The constant is the double nearest the logarithm of 2
        assert abs(Decimal(float(LN_2)) - ln_2) <= ln_2 * ROUNDING.numerator / ROUNDING.denominator

    records = [(series, "count_small", Fraction(float(THRESHOLD[series]))) for series in SERIES]
    records = [(series, *of) for series, of in VARIATIONS.items()] + records
    counts = {}
    for series, varies, threshold in records:
        xs = out.series(series, *SERIES[series]) if series in SERIES else out.shared(series, *SHARED[series])
        assert Fraction(float(threshold)) == threshold
        above = [x > threshold for x in xs]
        components = exhaustive_history(above)
        count = counts[series] = len(components)
        assert count == library_count(above)
        n = len(xs)
        assert (series == PAPER) == (
            [len(component) for component in components] == [1, 3, 2, 3, 4, 3] and xs.count(threshold) == 3
        )
        assert (series in (BELOW, CONSTANT)) == (not any(above))
        assert any(above) != all(above) or series in (BELOW, CONSTANT)
        assert (min(xs) < 0 < max(xs)) == (varies == "sign" or series in (TWENTY, TWO_VALUES))
        with out.varying(varies):
            call = f"lempelZivComplexity {cast(threshold)} ({series}.map (↑) : List ℝ)"
            arguments = {"threshold": float(threshold)}
            product = "" if is_power_of_two(count) else "its product by the count of the components; "
            constant = "the constant for the logarithm of 2, which is the double nearest it; "
            if is_power_of_two(n):
                power = n.bit_length() - 1
                out.rational(
                    "lempel_ziv_complexity",
                    series,
                    call,
                    f"lempelZivComplexity_of_pow (k := {power}) (count := {count}) {DECIDE} "
                    f"(length_exhaustiveHistory_of_packed {DECIDE})",
                    Fraction(count * power, n),
                    6 + bool(product),
                    f"{LOG}; {product}{constant}the quotient",
                    arguments,
                )
            else:
                assert series == TWENTY
                ratio = Fraction(count, n)
                with localcontext() as context:
                    context.prec = 60
                    value = Decimal(count) / Decimal(n) * Decimal(n).ln() / Decimal(2).ln()
                out.enclosed(
                    "lempel_ziv_complexity",
                    series,
                    call,
                    f"lempelZivComplexity_within (n := {n}) (q := {lean(ratio)}) {DECIDE} {DECIDE} {DECIDE} {DECIDE}",
                    # As `complexityBounds` of LempelZiv.lean has them
                    Bounds.div(
                        Bounds.mul(Bounds.exactly(ratio), kernel_logarithm(Fraction(n))), kernel_logarithm(Fraction(2))
                    ),
                    value,
                    7 + bool(product),
                    f"{LOG}; {product}{constant}its product by the count of the values; the quotient",
                    arguments,
                    takes_data=True,
                )

    # The level of a series leaves its history
    assert counts[SCALED_UP] == counts[SCALED_DOWN] == counts[POSITIVE]

    out.store("lempel_ziv", "LempelZiv", ["LempelZiv"], "the Lempel-Ziv complexity")


if __name__ == "__main__":
    main()
