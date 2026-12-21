# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes pairs of frames, the modified Kullback-Leibler divergence, the
Itakura-Saito divergence and the Kullback-Leibler divergence of each pair
that MODIFIED_RECORDS, ITAKURA_SAITO_RECORDS and KULLBACK_LEIBLER_RECORDS
name, and a theorem for each that Lean checks.

usage: lean_divergence.py

The frames go to ../series, the values to ../values/lean_divergence.json
and the theorems to spec/XtractSpec/Records/Divergence.lean. A series is the
current frame and then the previous one, stored in decimal, and a
divergence is that of the doubles nearest its values and nearest the offset,
which is what the library is given: the theorems state each double as a
fraction. This script only proposes the values; run `lake build` in spec to
have them checked.

Each table gives what a record varies. The seeded series of lean_series.py
are two frames of 64 coefficients, the same times a power of two up and
down, two frames of 64 equal coefficients, and two frames of 200. The pairs
of this script are shorter: frames of 8 coefficients of which one of the
current frame is below 0, one is unchanged, and one rises from a coefficient
below 0, frames of 6 coefficients above 0, a current frame of 0, two equal
frames, frames with a coefficient of 0 and one below 0 in the current frame,
and frames of one coefficient, the least count. The pairs of a threshold
have two coefficients a frame: a coefficient of 2^-990 in the current frame
or in the previous one, which is near the least that the bounds of a
tolerance cover, a current frame whose only coefficient above 0 is that one,
and a previous frame with a coefficient of 0.

The modified Kullback-Leibler divergence is the sum, over the coefficients
of the current frame that are above 0, of the logarithm of one more than
the quotient of each by the coefficient at its place in the previous frame
and the offset. A coefficient of the previous frame that is below 0 counts
as 0. The logarithms sum to the logarithm of the product of their arguments:
the kernel takes the product, the script writes one theorem that places its
logarithm between two decimals of 25 places, and the kernel compares those
with the double that the script proposes. Its records have the default
offset of 1e-6, except those of the offset: 0 and 0.001. It has no record at
another level, since its level law moves the offset with the coefficients.

The Itakura-Saito divergence is the sum, over the places of the frames, of
the quotient of the two coefficients, less its logarithm and less 1. The
kernel takes the sum of the quotients each less 1 and the product of the
quotients, and the script writes one theorem for the logarithm of the
product. The divergence of two equal frames is 0.

The Kullback-Leibler divergence is the sum, over the places where the
current frame is above 0, of the share that the coefficient has of the sum
of its frame, times the logarithm of that share over the share of the
coefficient of the previous frame. The script writes a theorem for the
logarithm of each quotient of shares, and the kernel carries the decimals
through the products and the sum. The divergence of two equal frames is 0,
and so is that of two frames of one coefficient, where each share is 1: its
record at the least count has equal frames, since the library's logarithms
of two other coefficients leave a rounding that no relative tolerance of 0
states.

A record of the Itakura-Saito and of the Kullback-Leibler divergence at
another level has the theorem of the first record by the level law of the
definition, and a tolerance of its own.

A tolerance is the most that the library's own operations can move the
result: each sum, difference, product, quotient and logarithm are carried
with their bounds. The library takes the logarithm from the mathematics
library, which the C standard gives no accuracy for. A call is taken as
within two units in the last place of the logarithm of its argument, which
is above the largest known errors of `log` on the platforms the tests run on
in Gladman, Innocente, Mather, Ozaki and Zimmermann, "Accuracy of
Mathematical Functions in Single, Double, Double Extended, and Quadruple
Precision" (hal-03141101, table 3): 0.520 units for GNU libc, 0.508 for
Apple's library and 0.577 for Microsoft's. Those are the largest errors a
search found and no library promises a bound, so the figure is an assumption
that the tests on the three platforms check.
"""

import math
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    UNLIMITED,
    Bounds,
    Carried,
    Certificates,
    cast,
    half_unit,
    lean,
    logarithm_of,
)
from lean_series import (
    CONSTANT_128,
    POSITIVE_128,
    POSITIVE_400,
    SCALED_DOWN_128,
    SCALED_UP_128,
)
from lean_series import SERIES as SHARED

RISE = "two_frames_of_8_with_a_rise_from_below_0"
ABOVE = "two_frames_of_6_above_0"
EMPTY = "two_frames_of_4_the_first_at_0"
EQUAL = "two_equal_frames_of_4"
GAPS = "two_frames_of_6_with_empty_places"
ONE = "two_frames_of_1"
SAME = "two_equal_frames_of_1"
CURRENT_LEAST = "two_frames_of_2_with_a_least_value_in_the_first"
PREVIOUS_LEAST = "two_frames_of_2_with_a_least_value_in_the_second"
ALONE = "two_frames_of_2_with_one_least_value_above_0"
UNMATCHED = "two_frames_of_2_with_a_0_in_the_second"
# A coefficient near the least that the bounds of a tolerance cover
LEAST = repr(float.fromhex("0x1p-990"))
# The current frame, then the previous frame
FRAMES = {
    RISE: ["0.6", "-0.4", "2.3", "0.15", "1.1", "0.9", "0.45", "3.2"]
    + ["0.5", "0.2", "-0.2", "0.3", "1.1", "2.7", "0.05", "1.6"],
    ABOVE: ["1.2", "0.4", "2.5", "0.7", "0.9", "3.1"] + ["0.6", "0.8", "2.5", "0.35", "1.8", "0.2"],
    EMPTY: ["0", "0", "0", "0"] + ["0.5", "1.2", "0", "0.3"],
    EQUAL: ["0.7", "1.9", "0.25", "3.2"] * 2,
    GAPS: ["0.9", "0", "1.6", "-0.3", "2.4", "0.5"] + ["1.8", "0.7", "0.4", "0.2", "2.4", "1.5"],
    ONE: ["0.7", "1.9"],
    SAME: ["0.7", "0.7"],
    CURRENT_LEAST: [LEAST, "0.5", "0.75", "0.25"],
    PREVIOUS_LEAST: ["0.5", "0.75", LEAST, "0.25"],
    ALONE: [LEAST, "0", "0.75", "0.25"],
    UNMATCHED: ["0.5", "0.75", "0", "0.25"],
}
DEFAULT_OFFSET = "1e-6"
# What each record of the modified Kullback-Leibler divergence varies, with
# its setting, its frames and its offset
MODIFIED_RECORDS = [
    ("nothing", None, POSITIVE_128, DEFAULT_OFFSET),
    ("constant", None, CONSTANT_128, DEFAULT_OFFSET),
    ("count_small", None, RISE, DEFAULT_OFFSET),
    ("count_least", None, ONE, DEFAULT_OFFSET),
    ("count_large", None, POSITIVE_400, DEFAULT_OFFSET),
    ("setting", "offset", ABOVE, "0"),
    ("setting", "offset", EMPTY, "0"),
    ("setting", "offset", POSITIVE_128, "0.001"),
    ("threshold", None, UNMATCHED, DEFAULT_OFFSET),
    ("threshold", None, PREVIOUS_LEAST, "0"),
]
# What each record of the Itakura-Saito divergence varies, with its frames
ITAKURA_SAITO_RECORDS = [
    ("nothing", POSITIVE_128),
    ("constant", CONSTANT_128),
    ("count_small", ABOVE),
    ("count_small", EQUAL),
    ("count_least", ONE),
    ("count_large", POSITIVE_400),
    ("threshold", CURRENT_LEAST),
    ("threshold", PREVIOUS_LEAST),
]
# What each record of the Kullback-Leibler divergence varies, with its frames
KULLBACK_LEIBLER_RECORDS = [
    ("nothing", POSITIVE_128),
    ("constant", CONSTANT_128),
    ("count_small", ABOVE),
    ("count_small", EQUAL),
    ("count_small", GAPS),
    ("count_least", SAME),
    ("count_large", POSITIVE_400),
    ("threshold", ALONE),
    ("threshold", PREVIOUS_LEAST),
]
# The frames of the first record times a power of two, with what the record
# of each varies
LEVELS = {SCALED_UP_128: "level_up", SCALED_DOWN_128: "level_down"}
LOG = (
    "a call of log is taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
    "hal-03141101, are 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 for Microsoft's, and no "
    "library promises a bound)"
)


def halves(xs):
    half = len(xs) // 2
    return xs[:half], xs[half:]


def natural_logarithm(value):
    """The logarithm of a fraction above 0 to 60 digits."""
    with localcontext() as context:
        context.prec = 60
        return (Decimal(value.numerator) / Decimal(value.denominator)).ln()


def agrees(library, value):
    """Whether the library's expressions, carried exactly, give the value of
    the definition to 40 digits."""
    return abs(library.exact - Fraction(value)) < (1 + abs(Fraction(value))) / 10**40


def product_of(ratios):
    product = Fraction(1)
    for ratio in ratios:
        product *= ratio
    return product


def rising_ratios(xs, offset):
    """The argument of the logarithm of each term of the modified
    Kullback-Leibler divergence."""
    pairs = [(current, previous) for current, previous in zip(*halves(xs)) if current > 0]
    # The library gives a result where no coefficient above 0 is over 0
    assert all(max(previous, 0) + offset > 0 for _, previous in pairs)
    return [1 + current / (max(previous, 0) + offset) for current, previous in pairs]


def modified_tolerance(xs, offset, value, expected):
    """The roundings of the library's modified Kullback-Leibler divergence
    of the frames, and the reason."""
    # The library's expressions, in its order
    library = Carried(0)
    for current, previous in zip(*halves(xs)):
        if current > 0:
            library = library + logarithm_of(1 + Carried(current) / (Carried(max(previous, 0)) + offset))
    assert agrees(library, value)
    if expected == 0:
        assert library.bound == 0
        return 0, "no coefficient of the current frame is above 0, and the library adds nothing to 0"
    roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(expected)))
    return roundings, (
        f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
        f"coefficients, through each sum, quotient and logarithm; {LOG}"
    )


def modified_kullback_leibler(out, series, xs, offset, name):
    ratios = rising_ratios(xs, offset)
    assert (len(ratios) == 0) == (series == EMPTY)
    assert any(previous < 0 for current, previous in zip(*halves(xs)) if current > 0) == (series == RISE)
    product = product_of(ratios)
    proof, (low, high) = out.logarithm(f"{name}_product", product)
    with localcontext() as context:
        context.prec = 60
        value = sum((natural_logarithm(ratio) for ratio in ratios), Decimal(0))
    expected = float(value)
    bound = Fraction(0) if low == high else half_unit(expected)
    assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
    roundings, reason = modified_tolerance(xs, offset, value, expected)
    theorem = (
        f"|modifiedKullbackLeibler {cast(offset)} ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ "
        f"{cast(bound)} :=\n"
        f"  modifiedKullbackLeibler_within (product := {lean(product)})\n"
        f"    {DECIDE} {DECIDE} {proof} {DECIDE}"
    )
    arguments = {"offset": float(offset)}
    out.add(
        "modified_kullback_leibler", series, theorem, expected, True, arguments, roundings, reason, bound == 0, name
    )


def itakura_saito_tolerance(xs, value, expected):
    """The roundings of the library's Itakura-Saito divergence of the
    frames, and the reason."""
    current_frame, previous_frame = halves(xs)
    # The library's expressions, in its order
    library = Carried(0)
    for current, previous in zip(current_frame, previous_frame):
        ratio = Carried(current) / previous
        library = library + (ratio - logarithm_of(ratio) - 1)
    assert agrees(library, value)
    if current_frame == previous_frame:
        assert library.bound == 0 and expected == 0
        return 0, (
            "the frames are equal: each quotient is 1, whose logarithm is 0, and each term is the difference of 1 "
            "from 1"
        )
    roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(expected)))
    return roundings, (
        f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
        f"coefficients, through each quotient, logarithm, difference and sum; {LOG}"
    )


def frame_ratios(xs):
    # The library gives a result where every coefficient is above 0
    assert all(x > 0 for x in xs)
    return [current / previous for current, previous in zip(*halves(xs))]


def itakura_saito_value(ratios):
    with localcontext() as context:
        context.prec = 60
        return sum(
            (Decimal(r.numerator) / Decimal(r.denominator) - natural_logarithm(r) - 1 for r in ratios), Decimal(0)
        )


def itakura_saito(out, series, xs):
    """Adds the record of the Itakura-Saito divergence of the frames, and
    returns the double of the record and its bound."""
    ratios = frame_ratios(xs)
    product = product_of(ratios)
    excess = sum((ratio - 1 for ratio in ratios), Fraction(0))
    proof, pair = out.logarithm(f"itakura_saito_divergence_{series}_product", product)
    low, high = Bounds.sub(Bounds.exactly(excess), pair)
    value = itakura_saito_value(ratios)
    expected = float(value)
    bound = Fraction(0) if low == high else half_unit(expected)
    assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
    roundings, reason = itakura_saito_tolerance(xs, value, expected)
    theorem = (
        f"|itakuraSaitoDivergence ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  itakuraSaitoDivergence_within (product := {lean(product)}) (excess := {lean(excess)})\n"
        f"    {DECIDE} {DECIDE} {DECIDE} {proof} {DECIDE}"
    )
    out.add("itakura_saito_divergence", series, theorem, expected, True, None, roundings, reason, bound == 0)
    return expected, bound


def share_terms(xs):
    """For each place where the current frame is above 0, the share of its
    coefficient and the quotient of that share by the share of the
    coefficient of the previous frame."""
    pairs = [(max(current, 0), max(previous, 0)) for current, previous in zip(*halves(xs))]
    current_sum = sum((current for current, _ in pairs), Fraction(0))
    previous_sum = sum((previous for _, previous in pairs), Fraction(0))
    # The library gives a result where the current frame has a coefficient above 0 and the
    # previous frame has one wherever the current frame does
    assert current_sum > 0 and all(previous > 0 for current, previous in pairs if current > 0)
    return [
        (current / current_sum, current / current_sum / (previous / previous_sum))
        for current, previous in pairs
        if current > 0
    ]


def kullback_leibler_value(terms):
    with localcontext() as context:
        context.prec = 60
        return sum(
            (Decimal(share.numerator) / Decimal(share.denominator) * natural_logarithm(r) for share, r in terms),
            Decimal(0),
        )


def kullback_leibler_tolerance(xs, value, expected):
    """The roundings of the library's Kullback-Leibler divergence of the
    frames, and the reason."""
    current_frame, previous_frame = halves(xs)
    # The library's expressions, in its order
    current_total = previous_total = weighted = Carried(0)
    for current, previous in zip(current_frame, previous_frame):
        if previous > 0:
            previous_total = previous_total + previous
        if current > 0:
            current_total = current_total + current
            weighted = weighted + Carried(current) * logarithm_of(Carried(current) / previous)
    library = weighted / current_total + logarithm_of(previous_total / current_total)
    assert agrees(library, value)
    if current_frame == previous_frame:
        # The two sums are the same additions in the same order, which the bounds do not know
        assert expected == 0
        return 0, (
            "the frames are equal: each quotient of two coefficients is 1 and so is the quotient of the two "
            "sums, which the library adds in the same order, the logarithm of 1 is 0, and the result is a sum "
            "of products by 0"
        )
    roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(expected)))
    return roundings, (
        f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
        f"coefficients, through each sum, quotient, logarithm and product; {LOG}"
    )


def kullback_leibler(out, series, xs):
    """Adds the record of the Kullback-Leibler divergence of the frames,
    and returns the double of the record and its bound."""
    terms = share_terms(xs)
    assert (len(terms) < len(xs) // 2) == (series in (GAPS, ALONE))
    proved, named = [], {}
    for _, ratio in terms:
        # Equal quotients have one theorem
        if ratio not in named:
            named[ratio] = out.logarithm(f"kullback_leibler_divergence_{series}_quotient_{len(named)}", ratio)
        proved.append(named[ratio])
    low, high = Bounds.sum(Bounds.mul(Bounds.exactly(share), pair) for (share, _), (_, pair) in zip(terms, proved))
    value = kullback_leibler_value(terms)
    expected = float(value)
    bound = Fraction(0) if low == high else half_unit(expected)
    assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
    roundings, reason = kullback_leibler_tolerance(xs, value, expected)
    chain = " ".join(f"(.cons {proof}" for proof, _ in proved) + " .nil" + ")" * len(proved)
    listed = ", ".join(f"({lean(share)}, {lean(ratio)})" for share, ratio in terms)
    # A chain of the logarithms of 64 terms or more takes more than Lean's default steps and depth of recursion
    limit = f"set_option maxRecDepth {64 * len(terms)} in\n{UNLIMITED}" if len(terms) >= 64 else ""
    out.blocks.append(
        f"{limit}theorem kullback_leibler_divergence_{series}_logarithms :\n"
        f"    List.Forall₂ (fun (t : ℚ × ℚ) (b : ℚ × ℚ) => Between (Real.log (t.2 : ℝ)) b)\n"
        f"      [{listed}]\n"
        f"      [{', '.join(Bounds.lean(pair) for _, pair in proved)}] :=\n"
        f"  {chain}\n"
    )
    theorem = (
        f"|kullbackLeiblerDivergence ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  kullbackLeiblerDivergence_within\n"
        f"    {DECIDE} kullback_leibler_divergence_{series}_logarithms {DECIDE}"
    )
    limit = f"set_option maxRecDepth {64 * len(terms)} in\n" if len(terms) >= 64 else ""
    out.add(
        "kullback_leibler_divergence", series, theorem, expected, True, None, roundings, reason, bound == 0, None, limit
    )
    return expected, bound


def at_a_level(out, feature, definition, series, xs, of, tolerance_of):
    """Adds the record of the divergence of the frames of the first record
    times a power of two: by the level law it is the divergence of those
    frames, whose record states the double and the bound `of`. The tolerance
    is that of the library's expressions at these frames."""
    expected, bound, value = of
    values = [Fraction(float(value)) for value in SHARED[POSITIVE_128][0]]
    factor = xs[0] / values[0]
    assert factor > 0 and xs == [value * factor for value in values]
    roundings, reason = tolerance_of(xs, value, expected)
    rewrite = "map_cast_times" if factor > 1 else "map_cast_over"
    theorem = (
        f"|{definition} ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  by rw [{series}, {rewrite}, {definition}_level _ (by norm_num)]; exact {feature}_{POSITIVE_128}"
    )
    out.add(feature, series, theorem, expected, True, None, roundings, reason, bound == 0)


def main():
    out = Certificates()
    values_of = {}

    def values(series):
        if series not in values_of:
            if series in SHARED:
                values_of[series] = out.shared(series, *SHARED[series])
            else:
                values_of[series] = out.series(series, FRAMES[series], [], 0)
        return values_of[series]

    seen = set()
    for varies, setting, series, offset in MODIFIED_RECORDS:
        name = f"modified_kullback_leibler_{series}"
        if series in seen:
            name += "_at_another_offset"
        seen.add(series)
        with out.varying(varies, setting):
            modified_kullback_leibler(out, series, values(series), Fraction(float(offset)), name)
    for varies, series in ITAKURA_SAITO_RECORDS:
        with out.varying(varies):
            stated = itakura_saito(out, series, values(series))
        if varies == "nothing":
            of = (*stated, itakura_saito_value(frame_ratios(values(series))))
    for series, varies in LEVELS.items():
        with out.varying(varies):
            at_a_level(
                out,
                "itakura_saito_divergence",
                "itakuraSaitoDivergence",
                series,
                values(series),
                of,
                itakura_saito_tolerance,
            )
    for varies, series in KULLBACK_LEIBLER_RECORDS:
        with out.varying(varies):
            stated = kullback_leibler(out, series, values(series))
        if varies == "nothing":
            of = (*stated, kullback_leibler_value(share_terms(values(series))))
    for series, varies in LEVELS.items():
        with out.varying(varies):
            at_a_level(
                out,
                "kullback_leibler_divergence",
                "kullbackLeiblerDivergence",
                series,
                values(series),
                of,
                kullback_leibler_tolerance,
            )
    out.store(
        "divergence",
        "Divergence",
        ["Divergence", "Interval"],
        "the modified Kullback-Leibler, the Itakura-Saito and the Kullback-Leibler divergence of two frames",
    )


if __name__ == "__main__":
    main()
