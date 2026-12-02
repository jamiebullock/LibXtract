# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes five pairs of frames, the modified Kullback-Leibler divergence of
three, the Itakura-Saito divergence of two and the Kullback-Leibler
divergence of three, and a theorem for each that Lean checks.

usage: lean_divergence.py

The frames go to ../series, the values to ../values/lean_divergence.json
and the theorems to spec/XtractSpec/Records/Divergence.lean. A series is the
current frame and then the previous one, stored in decimal, and a
divergence is that of the doubles nearest its values and nearest the offset,
which is what the library is given: the theorems state each double as a
fraction. This script only proposes the values; run `lake build` in spec to
have them checked.

The modified Kullback-Leibler divergence is the sum, over the coefficients
of the current frame that are above 0, of the logarithm of one more than
the quotient of each by the coefficient at its place in the previous frame
and the offset. The script writes a theorem for each logarithm, which the
kernel places between two decimals of 25 places, and the kernel compares
the sums of the decimals with the double that the script proposes. The
first pair of frames has 8 coefficients each and an offset of 1e-6: one
coefficient of the current frame is below 0 and adds nothing, one is
unchanged, and one rises from a coefficient below 0, which counts as 0, so
that its quotient is by the offset. The second has 6 coefficients each, all
above 0, and an offset of 0. The third has a current frame of 0, whose
divergence is 0.

The Itakura-Saito divergence is the sum, over the places of the frames, of
the quotient of the two coefficients, less its logarithm and less 1. The
script writes a theorem for the logarithm of each quotient, and the kernel
carries the decimals through the differences and the sum. Its records are
the pair of frames of 6 coefficients above 0, and a pair of equal frames,
whose quotients are 1 and whose divergence is 0.

The Kullback-Leibler divergence is the sum, over the places where the
current frame is above 0, of the share that the coefficient has of the sum
of its frame, times the logarithm of that share over the share of the
coefficient of the previous frame. The script writes a theorem for the
logarithm of each quotient of shares, and the kernel carries the decimals
through the products and the sum. Its records are the pair of frames of 6
coefficients above 0, the pair of equal frames, whose divergence is 0, and
a pair in which one coefficient of the current frame is 0 and one is below
0: neither has a term.

A tolerance is the most that the library's own operations can move the
result: each sum, difference, product, quotient and logarithm are carried
with their bounds. The library takes the logarithm from the mathematics library, which
the C standard gives no accuracy for. A call is taken as within two units in
the last place of the logarithm of its argument, which is above every
largest known error of `log` in Gladman, Innocente, Mather, Ozaki and
Zimmermann, "Accuracy of Mathematical Functions in Single, Double, Double
Extended, and Quadruple Precision" (hal-03141101, table 3): 0.520 units for
GNU libc, 0.508 for Apple's library and 0.577 for Microsoft's. Those are the
largest errors a search found and no library promises a bound, so the figure
is an assumption that the tests on the three platforms check.
"""

import math
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import DECIDE, ROUNDING, Bounds, Carried, Certificates, cast, half_unit, lean, logarithm_of

RISE = "two_frames_of_8_with_a_rise_from_below_0"
ABOVE = "two_frames_of_6_above_0"
EMPTY = "two_frames_of_4_the_first_at_0"
EQUAL = "two_equal_frames_of_4"
GAPS = "two_frames_of_6_with_empty_places"
# The current frame, then the previous frame
FRAMES = {
    RISE: ["0.6", "-0.4", "2.3", "0.15", "1.1", "0.9", "0.45", "3.2"]
    + ["0.5", "0.2", "-0.2", "0.3", "1.1", "2.7", "0.05", "1.6"],
    ABOVE: ["1.2", "0.4", "2.5", "0.7", "0.9", "3.1"] + ["0.6", "0.8", "2.5", "0.35", "1.8", "0.2"],
    EMPTY: ["0", "0", "0", "0"] + ["0.5", "1.2", "0", "0.3"],
    EQUAL: ["0.7", "1.9", "0.25", "3.2"] * 2,
    GAPS: ["0.9", "0", "1.6", "-0.3", "2.4", "0.5"] + ["1.8", "0.7", "0.4", "0.2", "2.4", "1.5"],
}
# The offset of the modified Kullback-Leibler divergence that a pair has a record for
OFFSET = {RISE: "1e-6", ABOVE: "0", EMPTY: "0"}
# The pairs that the Itakura-Saito divergence has a record for
ALL_ABOVE = [ABOVE, EQUAL]
# The pairs that the Kullback-Leibler divergence has a record for
COVERED = [ABOVE, EQUAL, GAPS]
LOG = (
    "a call of log is taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
    "hal-03141101, are 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 for Microsoft's, and no "
    "library promises a bound)"
)


def modified_kullback_leibler(out, series, xs):
    offset = Fraction(float(OFFSET[series]))
    half = len(xs) // 2
    pairs = [(current, previous) for current, previous in zip(xs[:half], xs[half:]) if current > 0]
    # The library gives a result where no coefficient above 0 is over 0
    assert all(max(previous, 0) + offset > 0 for _, previous in pairs)
    ratios = [1 + current / (max(previous, 0) + offset) for current, previous in pairs]
    assert (len(ratios) == 0) == (series == EMPTY)
    assert any(previous < 0 for _, previous in pairs) == (series == RISE)
    call = f"modifiedKullbackLeibler {cast(offset)} ({series}.map (↑) : List ℝ)"
    arguments = {"offset": float(offset)}
    proofs, bounds = [], []
    for place, ratio in enumerate(ratios):
        proof, pair = out.logarithm(f"modified_kullback_leibler_{place}_{series}", ratio)
        proofs.append(proof)
        bounds.append(pair)
    low, high = Bounds.sum(bounds)
    with localcontext() as context:
        context.prec = 60
        value = sum((Decimal(r.numerator) / Decimal(r.denominator)).ln() for r in ratios) + Decimal(0)
    expected = float(value)
    bound = Fraction(0) if low == high else half_unit(expected)
    assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
    # The library's expressions, in its order
    library = Carried(0)
    for current, previous in pairs:
        library = library + logarithm_of(1 + Carried(current) / (Carried(max(previous, 0)) + offset))
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    if ratios:
        roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(expected)))
        reason = (
            f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
            f"coefficients, through each sum, quotient and logarithm; {LOG}"
        )
    else:
        roundings = 0
        reason = "no coefficient of the current frame is above 0, and the library adds nothing to 0"
    gathered = " ".join(f"(.cons {proof}" for proof in proofs) + " .nil" + ")" * len(proofs)
    theorem = (
        f"|{call} - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  modifiedKullbackLeibler_within\n"
        f"    (ratios := [{', '.join(lean(ratio) for ratio in ratios)}])\n"
        f"    (bounds := [{', '.join(Bounds.lean(pair) for pair in bounds)}])\n"
        f"    {DECIDE}\n    {gathered}\n    {DECIDE}"
    )
    out.add("modified_kullback_leibler", series, theorem, expected, True, arguments, roundings, reason, bound == 0)


def itakura_saito(out, series, xs):
    half = len(xs) // 2
    # The library gives a result where every coefficient is above 0
    assert all(x > 0 for x in xs)
    ratios = [current / previous for current, previous in zip(xs[:half], xs[half:])]
    assert all(ratio == 1 for ratio in ratios) == (series == EQUAL)
    proofs, bounds, named = [], [], {}
    for ratio in ratios:
        # Equal quotients have one theorem
        if ratio not in named:
            named[ratio] = out.logarithm(f"itakura_saito_{len(named)}_{series}", ratio)
        proof, pair = named[ratio]
        proofs.append(proof)
        bounds.append(pair)
    low, high = Bounds.sum(Bounds.sub(Bounds.exactly(ratio - 1), pair) for ratio, pair in zip(ratios, bounds))
    with localcontext() as context:
        context.prec = 60
        value = sum(
            Decimal(r.numerator) / Decimal(r.denominator) - (Decimal(r.numerator) / Decimal(r.denominator)).ln() - 1
            for r in ratios
        ) + Decimal(0)
    expected = float(value)
    bound = Fraction(0) if low == high else half_unit(expected)
    assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
    # The library's expressions, in its order
    library = Carried(0)
    for current, previous in zip(xs[:half], xs[half:]):
        ratio = Carried(current) / previous
        library = library + (ratio - logarithm_of(ratio) - 1)
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    if series == EQUAL:
        assert library.bound == 0 and expected == 0
        roundings = 0
        reason = (
            "the frames are equal: each quotient is 1, whose logarithm is 0, and each term is the difference of 1 "
            "from 1"
        )
    else:
        roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(expected)))
        reason = (
            f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
            f"coefficients, through each quotient, logarithm, difference and sum; {LOG}"
        )
    gathered = " ".join(f"(.cons {proof}" for proof in proofs) + " .nil" + ")" * len(proofs)
    theorem = (
        f"|itakuraSaitoDivergence ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  itakuraSaitoDivergence_within\n"
        f"    (ratios := [{', '.join(lean(ratio) for ratio in ratios)}])\n"
        f"    (bounds := [{', '.join(Bounds.lean(pair) for pair in bounds)}])\n"
        f"    {DECIDE}\n    {gathered}\n    {DECIDE}"
    )
    out.add("itakura_saito_divergence", series, theorem, expected, True, None, roundings, reason, bound == 0)


def kullback_leibler(out, series, xs):
    half = len(xs) // 2
    pairs = [(max(current, 0), max(previous, 0)) for current, previous in zip(xs[:half], xs[half:])]
    current_sum = sum((current for current, _ in pairs), Fraction(0))
    previous_sum = sum((previous for _, previous in pairs), Fraction(0))
    # The library gives a result where the current frame has a coefficient above 0 and the
    # previous frame has one wherever the current frame does
    assert current_sum > 0 and all(previous > 0 for current, previous in pairs if current > 0)
    terms = [
        (current / current_sum, current / current_sum / (previous / previous_sum))
        for current, previous in pairs
        if current > 0
    ]
    assert (len(terms) < half) == (series == GAPS)
    proofs, bounds, named = [], [], {}
    for _, ratio in terms:
        # Equal quotients have one theorem
        if ratio not in named:
            named[ratio] = out.logarithm(f"kullback_leibler_{len(named)}_{series}", ratio)
        proof, pair = named[ratio]
        proofs.append(proof)
        bounds.append(pair)
    low, high = Bounds.sum(Bounds.mul(Bounds.exactly(share), pair) for (share, _), pair in zip(terms, bounds))
    with localcontext() as context:
        context.prec = 60
        value = sum(
            Decimal(share.numerator) / Decimal(share.denominator) * (Decimal(r.numerator) / Decimal(r.denominator)).ln()
            for share, r in terms
        ) + Decimal(0)
    expected = float(value)
    bound = Fraction(0) if low == high else half_unit(expected)
    assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
    # The library's expressions, in its order
    current_total = previous_total = weighted = Carried(0)
    for current, previous in zip(xs[:half], xs[half:]):
        if previous > 0:
            previous_total = previous_total + previous
        if current > 0:
            current_total = current_total + current
            weighted = weighted + Carried(current) * logarithm_of(Carried(current) / previous)
    library = weighted / current_total + logarithm_of(previous_total / current_total)
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    if series == EQUAL:
        # The two sums are the same additions in the same order, which the bounds do not know
        assert xs[:half] == xs[half:] and expected == 0
        roundings = 0
        reason = (
            "the frames are equal: each quotient of two coefficients is 1 and so is the quotient of the two "
            "sums, which the library adds in the same order, the logarithm of 1 is 0, and the result is a sum "
            "of products by 0"
        )
    else:
        roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(expected)))
        reason = (
            f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
            f"coefficients, through each sum, quotient, logarithm and product; {LOG}"
        )
    gathered = " ".join(f"(.cons {proof}" for proof in proofs) + " .nil" + ")" * len(proofs)
    listed = ", ".join(f"({lean(share)}, {lean(ratio)})" for share, ratio in terms)
    theorem = (
        f"|kullbackLeiblerDivergence ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  kullbackLeiblerDivergence_within\n"
        f"    (terms := [{listed}])\n"
        f"    (bounds := [{', '.join(Bounds.lean(pair) for pair in bounds)}])\n"
        f"    {DECIDE}\n    {gathered}\n    {DECIDE}"
    )
    out.add("kullback_leibler_divergence", series, theorem, expected, True, None, roundings, reason, bound == 0)


def main():
    out = Certificates()
    for series, values in FRAMES.items():
        xs = out.series(series, values, [], 0)
        if series in OFFSET:
            modified_kullback_leibler(out, series, xs)
        if series in ALL_ABOVE:
            itakura_saito(out, series, xs)
        if series in COVERED:
            kullback_leibler(out, series, xs)
    out.store(
        "divergence",
        "Divergence",
        ["Divergence", "Interval"],
        "the modified Kullback-Leibler, the Itakura-Saito and the Kullback-Leibler divergence of two frames",
    )


if __name__ == "__main__":
    main()
