# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two series with the sample entropy and the approximate entropy of
each, three spectra with the spectral entropy of each, three series with
the permutation entropy of each, and a theorem for each that Lean checks.

usage: lean_entropy.py

The series and the spectra go to ../series, the values to
../values/lean_entropy.json and the theorems to
spec/XtractSpec/Records/Entropy.lean. Each is stored in decimal, and an
entropy is that of the doubles nearest the stored values and nearest the
tolerance, which is what the library is given: the theorems state each
double as a fraction. This script only proposes the values; run `lake
build` in spec to have them checked.

The first series has 20 values, for a template length of 2 and a tolerance
of 0.25. The second has 12 quarters, for a template length of 1 and a
tolerance of a half, which 13 pairs of its values are exactly apart: those
match.

The sample entropy is the opposite of the logarithm of the count of the
pairs of templates that match at one value more than the template length,
over the count of those that match at the template length. The script
proposes the double nearest it, and the kernel counts the pairs and compares
the bounds that it computes for the logarithm with the double: the script
asserts that two fractions which those bounds are between are within half a
unit of the double.

The approximate entropy is the mean, over the templates, of the logarithm
of the fraction of the templates that match each, less the same mean at one
value more. The script writes a theorem for the logarithm of each fraction
that occurs, which the kernel places between two decimals of 25 places. The
kernel counts the matches, carries the decimals through the two means and
their difference, and compares the result with the double that the script
proposes.

The spectral entropy is that of the shares of the coefficients above 0,
over the logarithm of the count of the coefficients. The script writes a
theorem for the logarithm of each share and of the count, and the kernel
carries their decimals through the products, the sum and the quotient. The
first spectrum has 8 coefficients of which two are 0. The second has 6
equal coefficients, whose entropy is 1. The third has one coefficient above
0, the double 2, whose entropy is 0: the library's products and quotients
by 2 round nothing, and its result is 0.

The permutation entropy is that of the shares of the windows that each
ordinal pattern has, over the logarithm of the count of the patterns of the
order. The kernel finds the patterns and counts them, and the script writes
a theorem for the logarithm of each share and of the count of the patterns,
as for the spectral entropy. The first series of 20 values has a record at
the default order of 3 and delay of 1. The second, of 12 quarters, has one
at an order of 4 and a delay of 2, where a window has two equal values,
which are ordered by their places. The third only rises: every window has
one pattern, whose share is 1, and the entropy is 0.

The library compares each rounded difference of two values with the
tolerance. The script asserts that every such comparison agrees with the
exact one.

A tolerance of a record is the most that the library's own operations can
move the result: each quotient, sum and difference, and each logarithm are
carried with their bounds. The library takes the logarithm from the
mathematics library, which the C standard gives no accuracy for. A call is
taken as within two units in the last place of the logarithm of its
argument, which is above every largest known error of `log` in Gladman,
Innocente, Mather, Ozaki and Zimmermann, "Accuracy of Mathematical Functions
in Single, Double, Double Extended, and Quadruple Precision" (hal-03141101,
table 3): 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 for
Microsoft's. Those are the largest errors a search found and no library
promises a bound, so the figure is an assumption that the tests on the three
platforms check.
"""

import math
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    Bounds,
    Carried,
    Certificates,
    cast,
    half_unit,
    kernel_logarithm,
    lean,
    logarithm_of,
)

TENTHS = "twenty_tenths_for_templates"
QUARTERS = "twelve_quarters_for_templates"
SERIES = {
    TENTHS: ["0.3", "0.5", "0.9", "0.4", "0.6", "1.0", "0.2", "0.5", "0.8", "0.3", "0.7", "1.1", "0.4", "0.6"]
    + ["0.9", "0.2", "0.5", "1.0", "0.3", "0.6"],
    QUARTERS: ["1.25", "0.5", "2.0", "1.75", "0.75", "1.5", "2.25", "1.0", "0.5", "1.75", "1.25", "2.0"],
}
MIXED = "eight_powers_two_of_0"
FLAT = "six_equal_powers"
SINGLE = "eight_powers_one_above_0"
# A spectrum is a prefix, then a cycle taken a number of times
SPECTRA = {
    MIXED: (["0.6", "0", "2.3", "0.15", "1.1", "0", "0.45", "3.2"], [], 0),
    FLAT: ([], ["0.7"], 6),
    SINGLE: (["0", "0", "2", "0", "0", "0", "0", "0"], [], 0),
}
# The template length and the tolerance that each series has a record for
ARGUMENTS = {TENTHS: (2, "0.25"), QUARTERS: (1, "0.5")}
RISING = "six_rising_values_for_patterns"
PATTERN_SERIES = {RISING: ["0.1", "0.2", "0.4", "0.7", "1.1", "1.6"]}
# The order and the delay of the permutation entropy that each series has a record for
WINDOWS = {TENTHS: (3, 1), QUARTERS: (4, 2), RISING: (3, 1)}
LOG = (
    "a call of log is taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
    "hal-03141101, are 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 for Microsoft's, and no "
    "library promises a bound)"
)


def templates_match(xs, tolerance, length, i, j):
    return all(abs(xs[i + k] - xs[j + k]) <= tolerance for k in range(length))


def matching_pairs(xs, tolerance, templates, length):
    """The count of the pairs of two of the first `templates` places whose
    templates of `length` values match."""
    return sum(templates_match(xs, tolerance, length, i, j) for j in range(templates) for i in range(j))


def sample_entropy(out, series, xs):
    length, tolerance = ARGUMENTS[series]
    tolerance = Fraction(float(tolerance))
    # The library's comparison of a rounded difference agrees with the exact one
    assert all(
        (abs(float(a) - float(b)) <= float(tolerance)) == (abs(a - b) <= tolerance) for a in xs for b in xs
    )
    assert (sum(abs(a - b) == tolerance for a in xs for b in xs) == 26) == (series == QUARTERS)
    templates = len(xs) - length
    longer = matching_pairs(xs, tolerance, templates, length + 1)
    shorter = matching_pairs(xs, tolerance, templates, length)
    assert 0 < longer < shorter
    quotient = Fraction(longer, shorter)
    with localcontext() as context:
        context.prec = 60
        value = -(Decimal(quotient.numerator) / Decimal(quotient.denominator)).ln()
    library = -logarithm_of(Carried(longer) / shorter)
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(float(value))))
    out.enclosed(
        "sample_entropy",
        series,
        f"sampleEntropy {length} {cast(tolerance)} ({series}.map (↑) : List ℝ)",
        f"sampleEntropy_within (longer := {longer}) (shorter := {shorter}) (q := {lean(quotient)}) "
        f"{DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}",
        Bounds.neg(kernel_logarithm(quotient)),
        value,
        roundings,
        f"at most {roundings} times the rounding of the result: the quotient of the two counts, whose rounding "
        f"moves the logarithm by as much, and the logarithm; {LOG}",
        {"template_length": float(length), "tolerance": float(tolerance)},
        takes_data=True,
    )


def mean_bounds(bounds):
    """The bounds of the mean of numbers from those of each, as `meanBounds`
    has them."""
    return Bounds.mul(Bounds.exactly(Fraction(1, len(bounds))), Bounds.sum(bounds))


def approximate_entropy(out, series, xs, logarithms):
    length, tolerance = ARGUMENTS[series]
    tolerance = Fraction(float(tolerance))
    means, library_means, exact_means, lists = [], [], [], []
    for template in (length, length + 1):
        templates = len(xs) - template + 1
        counts = [
            sum(templates_match(xs, tolerance, template, i, j) for j in range(templates)) for i in range(templates)
        ]
        fractions = [Fraction(count, templates) for count in counts]
        proofs, bounds = [], []
        for fraction in fractions:
            # The logarithm of a fraction has one theorem, however often it occurs
            if fraction not in logarithms:
                name = f"logarithm_of_{fraction.numerator}_over_{fraction.denominator}"
                logarithms[fraction] = out.logarithm(name, fraction)
            proof, pair = logarithms[fraction]
            proofs.append(proof)
            bounds.append(pair)
        means.append(mean_bounds(bounds))
        lists.append((fractions, bounds, proofs))
        with localcontext() as context:
            context.prec = 60
            exact_means.append(
                sum((Decimal(f.numerator) / Decimal(f.denominator)).ln() for f in fractions) / templates
            )
        # The library's expressions, in its order
        total = Carried(0)
        for count in counts:
            total = total + logarithm_of(Carried(count) / templates)
        library_means.append(total / templates)
    with localcontext() as context:
        context.prec = 60
        value = exact_means[0] - exact_means[1]
    expected = float(value)
    bound = half_unit(expected)
    low, high = Bounds.sub(means[0], means[1])
    assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
    library = library_means[0] - library_means[1]
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * abs(Fraction(expected))))

    def listed(values):
        return "[" + ", ".join(values) + "]"

    def gathered(proofs):
        return " ".join(f"(.cons {proof}" for proof in proofs) + " .nil" + ")" * len(proofs)

    (shorter, shorter_bounds, shorter_proofs), (longer, longer_bounds, longer_proofs) = lists
    theorem = (
        f"|approximateEntropy {length} {cast(tolerance)} ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ "
        f"{cast(bound)} :=\n"
        f"  approximateEntropy_within\n"
        f"    (shorter := {listed(lean(f) for f in shorter)})\n"
        f"    (longer := {listed(lean(f) for f in longer)})\n"
        f"    (shorterBounds := {listed(Bounds.lean(pair) for pair in shorter_bounds)})\n"
        f"    (longerBounds := {listed(Bounds.lean(pair) for pair in longer_bounds)})\n"
        f"    {DECIDE} {DECIDE}\n    {gathered(shorter_proofs)}\n    {gathered(longer_proofs)}\n    {DECIDE}"
    )
    reason = (
        f"at most {roundings} times the rounding of the result: the library's expressions carried from the counts "
        f"of the matches, through each quotient, logarithm, sum and the difference of the two means; {LOG}"
    )
    arguments = {"template_length": float(length), "tolerance": float(tolerance)}
    out.add("approximate_entropy", series, theorem, expected, True, arguments, roundings, reason, False)


def spectral_entropy(out, series, xs, logarithms):
    positive = [x for x in xs if x > 0]
    total = sum(positive, Fraction(0))
    shares = [x / total for x in positive]
    n = len(xs)
    proofs, bounds = [], []
    named = {}
    for share in shares:
        # Equal shares have one theorem
        if share not in named:
            named[share] = out.logarithm(f"spectral_entropy_share_{len(named)}_{series}", share)
        proof, pair = named[share]
        proofs.append(proof)
        bounds.append(pair)
    if Fraction(n) not in logarithms:
        logarithms[Fraction(n)] = out.logarithm(f"logarithm_of_{n}_over_1", Fraction(n))
    count_proof, count_bounds = logarithms[Fraction(n)]
    weighted = Bounds.sum(Bounds.mul(Bounds.exactly(share), pair) for share, pair in zip(shares, bounds))
    low, high = Bounds.unit(Bounds.div(Bounds.neg(weighted), count_bounds))
    with localcontext() as context:
        context.prec = 60
        value = -sum(
            (Decimal(p.numerator) / Decimal(p.denominator)) * (Decimal(p.numerator) / Decimal(p.denominator)).ln()
            for p in shares
        ) / Decimal(n).ln()
    expected = float(value)
    bound = Fraction(0) if low == high else half_unit(expected)
    assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
    # The library's expressions, in its order
    total_carried = Carried(0)
    weighted_log = Carried(0)
    for x in positive:
        total_carried = total_carried + x
        weighted_log = weighted_log + Carried(x) * logarithm_of(x)
    library = (logarithm_of(total_carried) - weighted_log / total_carried) / logarithm_of(n)
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    assert (len(positive) == 1) == (series == SINGLE) and (len(set(xs)) == 1) == (series == FLAT)
    if series == SINGLE:
        # One coefficient of 2: its logarithm times 2, over 2, is that logarithm again
        assert positive == [2] and expected == 0
        roundings = 0
        reason = (
            "the one coefficient above 0 is 2: the product of its logarithm by 2 and the quotient of that by 2 "
            "are exact, and the difference of the logarithm from itself is 0"
        )
    else:
        roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(expected)))
        reason = (
            f"at most {roundings} times the rounding of the result, which the library limits to the range from 0 "
            f"to 1: its expressions carried from the coefficients, through each logarithm, product, sum, "
            f"quotient and difference; {LOG}"
        )

    def listed(values):
        return "[" + ", ".join(values) + "]"

    gathered = " ".join(f"(.cons {proof}" for proof in proofs) + " .nil" + ")" * len(proofs)
    theorem = (
        f"|spectralEntropy ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  spectralEntropy_within (n := {n})\n"
        f"    (fractions := {listed(lean(share) for share in shares)})\n"
        f"    (bounds := {listed(Bounds.lean(pair) for pair in bounds)})\n"
        f"    (count := {Bounds.lean(count_bounds)})\n"
        f"    {DECIDE} {DECIDE}\n    {gathered}\n    {count_proof} {DECIDE} {DECIDE}"
    )
    out.add("spectral_entropy", series, theorem, expected, True, None, roundings, reason, bound == 0)


def sorted_places(window):
    """The places of the values of the window in ascending order of the
    values, equal values in the order of their places."""
    return sorted(range(len(window)), key=lambda place: (window[place], place))


def library_code(places):
    """The whole number that the library gives the pattern, by which it
    sorts the windows."""
    order = len(places)
    code = 0
    weight = 1
    for i in range(order - 1, -1, -1):
        code += sum(places[j] < places[i] for j in range(i + 1, order)) * weight
        weight *= order - i
    return code


def permutation_entropy(out, series, xs, logarithms):
    order, delay = WINDOWS[series]
    count = len(xs) - (order - 1) * delay
    windows = [[xs[t + k * delay] for k in range(order)] for t in range(count)]
    # The windows of each pattern, the patterns in the order in which they first occur
    occurrences = {}
    for window in windows:
        places = tuple(sorted_places(window))
        occurrences[places] = occurrences.get(places, 0) + 1
    assert any(len(set(window)) < order for window in windows) == (series == QUARTERS)
    assert (len(occurrences) == 1) == (series == RISING)
    shares = [Fraction(occurrence, count) for occurrence in occurrences.values()]
    patterns = math.factorial(order)
    proofs, bounds = [], []
    named = {}
    for share in shares:
        # Equal shares have one theorem
        if share not in named:
            named[share] = out.logarithm(f"permutation_entropy_share_{len(named)}_{series}", share)
        proof, pair = named[share]
        proofs.append(proof)
        bounds.append(pair)
    if Fraction(patterns) not in logarithms:
        logarithms[Fraction(patterns)] = out.logarithm(f"logarithm_of_{patterns}_over_1", Fraction(patterns))
    count_proof, count_bounds = logarithms[Fraction(patterns)]
    weighted = Bounds.sum(Bounds.mul(Bounds.exactly(share), pair) for share, pair in zip(shares, bounds))
    low, high = Bounds.unit(Bounds.div(Bounds.neg(weighted), count_bounds))
    with localcontext() as context:
        context.prec = 60
        value = -sum(
            (Decimal(p.numerator) / Decimal(p.denominator)) * (Decimal(p.numerator) / Decimal(p.denominator)).ln()
            for p in shares
        ) / Decimal(patterns).ln()
    expected = float(value)
    bound = Fraction(0) if low == high else half_unit(expected)
    assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
    # The library's expressions, in its order: the patterns in the order of their whole numbers
    entropy = Carried(0)
    for places in sorted(occurrences, key=library_code):
        share = Carried(occurrences[places]) / count
        entropy = entropy - share * logarithm_of(share)
    library = entropy / logarithm_of(patterns)
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    if series == RISING:
        assert expected == 0
        roundings = 0
        reason = (
            "every window has one pattern, whose share is 1: its logarithm is 0, and the product, the "
            "difference from 0 and the quotient give 0"
        )
    else:
        roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(expected)))
        reason = (
            f"at most {roundings} times the rounding of the result, which the library limits to the range from 0 "
            f"to 1: its expressions carried from the counts of the windows of each pattern, through each "
            f"quotient, logarithm, product and difference; {LOG}"
        )

    def listed(values):
        return "[" + ", ".join(values) + "]"

    gathered = " ".join(f"(.cons {proof}" for proof in proofs) + " .nil" + ")" * len(proofs)
    theorem = (
        f"|permutationEntropy {order} {delay} ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  permutationEntropy_within (n := {patterns})\n"
        f"    (fractions := {listed(lean(share) for share in shares)})\n"
        f"    (bounds := {listed(Bounds.lean(pair) for pair in bounds)})\n"
        f"    (count := {Bounds.lean(count_bounds)})\n"
        f"    {DECIDE} {DECIDE}\n    {gathered}\n    {count_proof} {DECIDE} {DECIDE}"
    )
    arguments = {"order": order, "delay": delay}
    out.add("permutation_entropy", series, theorem, expected, True, arguments, roundings, reason, bound == 0)


def main():
    out = Certificates()
    logarithms = {}
    for series, values in SERIES.items():
        xs = out.series(series, values, [], 0)
        sample_entropy(out, series, xs)
        approximate_entropy(out, series, xs, logarithms)
        permutation_entropy(out, series, xs, logarithms)
    for series, values in PATTERN_SERIES.items():
        permutation_entropy(out, series, out.series(series, values, [], 0), logarithms)
    for series, (prefix, cycle, repeats) in SPECTRA.items():
        xs = out.series(series, prefix, cycle, repeats)
        spectral_entropy(out, series, xs, logarithms)
    out.store(
        "entropy",
        "Entropy",
        ["Entropy", "Interval"],
        "the sample entropy, the approximate entropy, the spectral entropy and the permutation entropy",
    )


if __name__ == "__main__":
    main()
