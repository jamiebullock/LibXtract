# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two series, the sample entropy and the approximate entropy of each,
and a theorem for each that Lean checks.

usage: lean_entropy.py

The series go to ../series, the values to ../values/lean_entropy.json and
the theorems to spec/XtractSpec/Records/Entropy.lean. Each series is stored
in decimal, and an entropy is that of the doubles nearest its values and
nearest the tolerance, which is what the library is given: the theorems
state each double as a fraction. This script only proposes the values; run
`lake build` in spec to have them checked.

The first series has 20 values, for a template length of 2 and a tolerance
of 0.25. The second has 12 quarters, for a template length of 1 and a
tolerance of a half, which 13 pairs of its values are exactly apart: those
match.

The sample entropy is the opposite of the logarithm of the count of the
pairs of templates that match at one value more than the template length,
over the count of those that match at the template length. The script
proposes the double nearest it and two decimals of 20 places that enclose
it, the kernel counts the pairs, LeanCert proves that the logarithm lies
between the two decimals, and the kernel compares them with the double.

The approximate entropy is the mean, over the templates, of the logarithm
of the fraction of the templates that match each, less the same mean at one
value more. The script writes a theorem for the logarithm of each fraction
that occurs, which LeanCert places between two decimals of 25 places. The
kernel counts the matches, carries the decimals through the two means and
their difference, and compares the result with the double that the script
proposes.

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

from certificates import DECIDE, ROUNDING, Bounds, Carried, Certificates, cast, half_unit, lean, logarithm_of

TENTHS = "twenty_tenths_for_templates"
QUARTERS = "twelve_quarters_for_templates"
SERIES = {
    TENTHS: ["0.3", "0.5", "0.9", "0.4", "0.6", "1.0", "0.2", "0.5", "0.8", "0.3", "0.7", "1.1", "0.4", "0.6"]
    + ["0.9", "0.2", "0.5", "1.0", "0.3", "0.6"],
    QUARTERS: ["1.25", "0.5", "2.0", "1.75", "0.75", "1.5", "2.25", "1.0", "0.5", "1.75", "1.25", "2.0"],
}
# The template length and the tolerance that each series has a record for
ARGUMENTS = {TENTHS: (2, "0.25"), QUARTERS: (1, "0.5")}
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
        f"-Real.log ({lean(quotient)})",
        f"sampleEntropy_within (longer := {longer}) (shorter := {shorter}) (q := {lean(quotient)}) (lo := {{lo}}) "
        f"(hi := {{hi}}) {DECIDE} {DECIDE} {DECIDE} (by push_cast; exact lower) (by push_cast; exact upper) "
        f"{DECIDE}",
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


def main():
    out = Certificates()
    logarithms = {}
    for series, values in SERIES.items():
        xs = out.series(series, values, [], 0)
        sample_entropy(out, series, xs)
        approximate_entropy(out, series, xs, logarithms)
    out.store("entropy", "Entropy", ["Entropy", "Interval"], "the sample entropy and the approximate entropy")


if __name__ == "__main__":
    main()
