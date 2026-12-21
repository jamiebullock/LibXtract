# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the sample entropy and the approximate entropy of ten series each,
the spectral entropy of nine lists of coefficients, the permutation entropy
of ten series and of five more records at other settings, and a theorem for
each that Lean checks.

usage: lean_entropy.py

The series and the spectra go to ../series. The values of the sample entropy
and of the approximate entropy go to ../values/lean_entropy.json and their
theorems to spec/XtractSpec/Records/Entropy.lean. Those of the spectral
entropy go to ../values/lean_spectral_entropy.json and to
SpectralEntropy.lean beside it, and those of the permutation entropy to
../values/lean_permutation_entropy.json and to PermutationEntropy.lean. Each
is stored in decimal, and an entropy is that of the doubles nearest the
stored values and nearest the tolerance, which is what the library is given:
the theorems state each double as a fraction. This script only proposes the
values; run `lake build` in spec to have them checked.

The sample entropy and the approximate entropy have the records of
TEMPLATE_RECORDS, which gives what each varies. Those at the default
template length of 2 and tolerance of 0.2 take the seeded series of steps of
0.03 from lean_series.py, of 256 values of one sign and of both and of 64
values, 256 values of one value, and four values, the least count. The first
of those series is there at two levels, a power of two up and down, with the
tolerance at the same level, where the feature's level law gives what the
definition does for the first. The sample entropy has a result at four
values only where its two templates match, and is then 0; the approximate
entropy has four values of its own there. The settings have records of their
own: template lengths of 1 and of 3, a tolerance of 0 at a series whose runs
of values repeat, one of 0.25 at 20 tenths, and one of a half at 12
quarters, which 13 pairs of its values are exactly apart: those match.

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

The kernel counts the matches of both entropies from whole numbers: the
values and the tolerance times a power of two that leaves no fraction. The
counts of the approximate entropy at each template length have a theorem of
their own.

The spectral entropy is that of the shares of the coefficients above 0,
over the logarithm of the count of the coefficients. The script writes a
theorem for the logarithm of each share and of the count, and the kernel
carries their decimals through the products, the sum and the quotient. Its
records are those of SPECTRAL_RECORDS, which gives what each varies: the
seeded series of 64 values and of 256 values from lean_series.py, 64 equal
coefficients and 6 equal ones, whose entropy is 1, 8 coefficients of which
two are 0, two coefficients, the least count, and 8 coefficients of which
one is above 0, the double 2, whose entropy is 0: the library's products and
quotients by 2 round nothing, and its result is 0. The first series times a
power of two up and down has the entropy of the first by the level law of
the definition, and a tolerance of its own, since the library takes the
logarithms of other values there.

The permutation entropy is that of the shares of the windows that each
ordinal pattern has, over the logarithm of the count of the patterns of the
order. A double is a whole number over a power of two: the kernel orders the
whole numbers of each window, compares the rank of each with a list that the
script writes, and counts the windows of each pattern in that list. The
script writes a theorem for the logarithm of each share and of the count of
the patterns, as for the spectral entropy. Its records are those of
PATTERN_RECORDS, which gives what each varies. At the default order of 3 and
delay of 1 they take the seeded series of 1024 values of one sign and of
both, of 4096 values and of 64 values, 1024 values of one value, six values
that only rise, twelve values with equal ones, and three values, the least
count. Equal values are ordered by their places. Every window of the series
of one value, of the rising one and of the three values has one pattern,
whose share is 1, and the entropy is 0. The orders of 2 and of 4 and the
delay of 2 have records at the first series, the order of 8 at the series
of 64 values, and the delay of 3 at the twelve values. The first series
times a power of two up and down has the entropy of the first by the level
law of the definition, and the library counts the same windows there.

The library compares each rounded difference of two values with the
tolerance. The script asserts that every such comparison agrees with the
exact one.

A tolerance of a record is the most that the library's own operations can
move the result: each quotient, sum and difference, and each logarithm are
carried with their bounds. The library takes the logarithm from the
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
    kernel_logarithm,
    lean,
    log1p_of,
    logarithm_of,
)
from lean_series import (
    CONSTANT,
    CONSTANT_64,
    CONSTANT_256,
    FEW_STEPS,
    LARGE,
    POSITIVE,
    POSITIVE_64,
    POSITIVE_256,
    SCALE,
    SCALED_DOWN,
    SCALED_DOWN_64,
    SCALED_UP,
    SCALED_UP_64,
    SIGNED,
    SIGNED_STEPS,
    STEPS,
    STEPS_DOWN,
    STEPS_UP,
)
from lean_series import SERIES as SHARED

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
TWO = "two_powers"
# A spectrum is a prefix, then a cycle taken a number of times
SPECTRA = {
    MIXED: (["0.6", "0", "2.3", "0.15", "1.1", "0", "0.45", "3.2"], [], 0),
    FLAT: ([], ["0.7"], 6),
    SINGLE: (["0", "0", "2", "0", "0", "0", "0", "0"], [], 0),
    TWO: (["0.6", "2.3"], [], 0),
}
# What each record of the spectral entropy varies, with its coefficients
SPECTRAL_RECORDS = [
    ("nothing", POSITIVE_64),
    ("constant", CONSTANT_64),
    ("count_small", MIXED),
    ("count_small", FLAT),
    ("count_least", TWO),
    ("count_large", POSITIVE_256),
    ("threshold", SINGLE),
]
# The coefficients of the first record times a power of two, with what the
# record of each varies
SPECTRAL_LEVELS = {SCALED_UP_64: "level_up", SCALED_DOWN_64: "level_down"}
REPEATS = "sixteen_tenths_with_repeated_runs"
WITHIN = "four_values_within_the_tolerance"
FOUR = "four_values_for_templates"
TEMPLATE_SERIES = {
    REPEATS: ["0.3", "0.9", "0.4", "0.3", "0.9", "0.4", "0.3", "0.9", "1.1", "0.6", "0.3", "0.9", "0.4", "1.1"]
    + ["0.6", "0.3"],
    WITHIN: ["0.21", "0.36", "0.3", "0.45"],
    FOUR: ["0.21", "0.36", "0.3", "0.6"],
}
DEFAULT_LENGTH, DEFAULT_TOLERANCE = 2, "0.2"
# What each record of the sample entropy and of the approximate entropy
# varies, with its setting, its series, its template length and its tolerance
TEMPLATE_RECORDS = [
    ("nothing", None, STEPS, DEFAULT_LENGTH, DEFAULT_TOLERANCE),
    ("sign", None, SIGNED_STEPS, DEFAULT_LENGTH, DEFAULT_TOLERANCE),
    ("constant", None, CONSTANT_256, DEFAULT_LENGTH, DEFAULT_TOLERANCE),
    ("count_small", None, FEW_STEPS, DEFAULT_LENGTH, DEFAULT_TOLERANCE),
    ("count_least", None, None, DEFAULT_LENGTH, DEFAULT_TOLERANCE),
    ("setting", "template_length", FEW_STEPS, 1, DEFAULT_TOLERANCE),
    ("setting", "template_length", FEW_STEPS, 3, DEFAULT_TOLERANCE),
    ("setting", "tolerance", REPEATS, DEFAULT_LENGTH, "0"),
    ("setting", "tolerance", TENTHS, DEFAULT_LENGTH, "0.25"),
    ("setting", "tolerance", QUARTERS, DEFAULT_LENGTH, "0.5"),
]
# The series of the least count: the sample entropy has a result there only
# where its two templates match, and the approximate entropy is 0 there
LEAST = {"sample_entropy": WITHIN, "approximate_entropy": FOUR}
# The series that have values exactly the tolerance of a record apart
AT_THE_TOLERANCE = (QUARTERS, REPEATS)
# What the series of each level varies, the level as Lean writes it, and
# the lemma that states the series from the one it is a level of
LEVELS = {
    STEPS_UP: ("level_up", Fraction(2) ** SCALE, f"2 ^ {SCALE}", "map_cast_times"),
    STEPS_DOWN: ("level_down", Fraction(1, 2**SCALE), f"1 / 2 ^ {SCALE}", "map_cast_over"),
}
RISING = "six_rising_values_for_patterns"
TIES = "twelve_values_with_equal_ones_for_patterns"
THREE = "three_values_for_patterns"
PATTERN_SERIES = {
    RISING: ["0.1", "0.2", "0.4", "0.7", "1.1", "1.6"],
    TIES: ["0.5", "0.5", "0.2", "0.9", "0.5", "0.9", "0.4", "0.2", "0.7", "0.7", "0.1", "0.5"],
    THREE: ["0.4", "0.1", "0.7"],
}
DEFAULT_ORDER, DEFAULT_DELAY = 3, 1
GREATEST_ORDER = 8
# What each record of the permutation entropy varies, with its setting, its
# series, its order and its delay
PATTERN_RECORDS = [
    ("nothing", None, POSITIVE, DEFAULT_ORDER, DEFAULT_DELAY),
    ("sign", None, SIGNED, DEFAULT_ORDER, DEFAULT_DELAY),
    ("constant", None, CONSTANT, DEFAULT_ORDER, DEFAULT_DELAY),
    ("count_small", None, POSITIVE_64, DEFAULT_ORDER, DEFAULT_DELAY),
    ("count_small", None, RISING, DEFAULT_ORDER, DEFAULT_DELAY),
    ("count_small", None, TIES, DEFAULT_ORDER, DEFAULT_DELAY),
    ("count_least", None, THREE, DEFAULT_ORDER, DEFAULT_DELAY),
    ("count_large", None, LARGE, DEFAULT_ORDER, DEFAULT_DELAY),
    ("setting", "order", POSITIVE, 2, DEFAULT_DELAY),
    ("setting", "order", POSITIVE, 4, DEFAULT_DELAY),
    ("setting", "order", POSITIVE_64, GREATEST_ORDER, DEFAULT_DELAY),
    ("setting", "delay", POSITIVE, DEFAULT_ORDER, 2),
    ("setting", "delay", TIES, DEFAULT_ORDER, 3),
]
# The series of the first record times a power of two, with what the record
# of each varies
PATTERN_LEVELS = {SCALED_UP: "level_up", SCALED_DOWN: "level_down"}
# The series made to have equal values in a window, and those whose windows
# have one pattern
WITH_EQUAL_VALUES = (TIES, CONSTANT)
OF_ONE_PATTERN = (RISING, THREE, CONSTANT)
LOG = (
    "a call of log is taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
    "hal-03141101, are 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 for Microsoft's, and no "
    "library promises a bound)"
)
LOG_AND_LOG1P = (
    "each call of log and of log1p is taken as within two units in the last place of its value, which is 4 "
    "roundings (an assumption: the largest known errors in table 3 of Gladman, Innocente, Mather, Ozaki and "
    "Zimmermann, hal-03141101, are 0.520 units for log and 0.899 for log1p in GNU libc, 0.508 and 0.667 in "
    "Apple's library and 0.577 and 1.44 in Microsoft's, and no library promises a bound)"
)


def templates_match(xs, tolerance, length, i, j):
    return all(abs(xs[i + k] - xs[j + k]) <= tolerance for k in range(length))


def matching_pairs(xs, tolerance, templates, length):
    """The count of the pairs of two of the first `templates` places whose
    templates of `length` values match."""
    return sum(templates_match(xs, tolerance, length, i, j) for j in range(templates) for i in range(j))


def whole_power(xs, tolerance):
    """The power of two that the values and the tolerance times it are whole
    numbers."""
    return max(value.denominator.bit_length() - 1 for value in xs + [tolerance])


def compares_exactly(series, xs, tolerance):
    """Asserts that the library's comparison of each rounded difference
    with the tolerance agrees with the exact one, and that only the series
    made for it have values exactly the tolerance apart."""
    values = sorted(set(xs))
    assert all((abs(float(a) - float(b)) <= float(tolerance)) == (abs(a - b) <= tolerance) for a in values for b in values)
    apart = sum(abs(a - b) == tolerance for a in xs for b in xs)
    assert (apart > 0) == (series in AT_THE_TOLERANCE)
    assert series != QUARTERS or apart == 26


def sample_entropy(out, series, xs, length, tolerance, name):
    """Adds the record, and returns the expected value with its bound."""
    compares_exactly(series, xs, tolerance)
    templates = len(xs) - length
    longer = matching_pairs(xs, tolerance, templates, length + 1)
    shorter = matching_pairs(xs, tolerance, templates, length)
    assert 0 < longer <= shorter
    call = f"sampleEntropy {length} {cast(tolerance)} ({series}.map (↑) : List ℝ)"
    whole = f"(K := 2 ^ {whole_power(xs, tolerance)})"
    arguments = {"template_length": float(length), "tolerance": float(tolerance)}
    if longer == shorter:
        theorem = (
            f"{call} = {cast(0.0)} :=\n"
            f"  sampleEntropy_eq_zero_of_whole {whole} (count := {longer})\n"
            f"    {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}"
        )
        reason = "the two counts are equal: their quotient is 1, whose logarithm is 0"
        out.add("sample_entropy", series, theorem, 0.0, True, arguments, 0, reason, True, name)
        return 0.0, Fraction(0)
    quotient = Fraction(longer, shorter)
    with localcontext() as context:
        context.prec = 60
        value = -(Decimal(quotient.numerator) / Decimal(quotient.denominator)).ln()
    library = -logarithm_of(Carried(longer) / shorter)
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(float(value))))
    theorem, expected, bound = out.placed(
        call,
        f"sampleEntropy_within_of_whole {whole} (longer := {longer}) (shorter := {shorter}) "
        f"(q := {lean(quotient)})\n"
        f"    {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}",
        Bounds.neg(kernel_logarithm(quotient)),
        value,
    )
    reason = (
        f"at most {roundings} times the rounding of the result: the quotient of the two counts, whose rounding "
        f"moves the logarithm by as much, and the logarithm; {LOG}"
    )
    out.add("sample_entropy", series, theorem, expected, True, arguments, roundings, reason, False, name)
    return expected, bound


def mean_bounds(bounds):
    """The bounds of the mean of numbers from those of each, as `meanBounds`
    has them."""
    return Bounds.mul(Bounds.exactly(Fraction(1, len(bounds))), Bounds.sum(bounds))


def approximate_entropy(out, series, xs, length, tolerance, name, logarithms):
    """Adds the record, and returns the expected value with its bound."""
    compares_exactly(series, xs, tolerance)
    means, library_means, exact_means, lists = [], [], [], []
    whole = f"2 ^ {whole_power(xs, tolerance)}"
    for template, written in ((length, f"{length}"), (length + 1, f"({length} + 1)")):
        templates = len(xs) - template + 1
        counts = [
            sum(templates_match(xs, tolerance, template, i, j) for j in range(templates)) for i in range(templates)
        ]
        # The counts of a template length have a theorem of their own: the
        # kernel then keeps the steps of one length in memory at a time
        out.blocks.append(
            f"theorem {name}_counts_{template} :\n"
            f"    wholeMatchCounts ({series}.map fun x : ℚ => (x * (({whole} : ℕ) : ℚ)).num)\n"
            f"      ({lean(tolerance)} * (({whole} : ℕ) : ℚ)).num ({series}.length - {written} + 1) {written} =\n"
            f"      [{', '.join(str(count) for count in counts)}] := by\n  decide +kernel\n"
        )
        fractions = [Fraction(count, templates) for count in counts]
        proofs, bounds = [], []
        for fraction in fractions:
            # The logarithm of a fraction has one theorem, however often it occurs
            if fraction not in logarithms:
                logarithm = f"logarithm_of_{fraction.numerator}_over_{fraction.denominator}"
                logarithms[fraction] = out.logarithm(logarithm, fraction)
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
    low, high = Bounds.sub(means[0], means[1])
    bound = Fraction(0) if low == high else half_unit(expected)
    assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
    library = library_means[0] - library_means[1]
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    if expected == 0:
        assert library.bound == 0 and bound == 0 and len(set(xs)) == 1
        roundings = 0
        reason = "every template matches every other: each fraction is 1, whose logarithm is 0, and so is each mean"
    else:
        roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * abs(Fraction(expected))))
        reason = (
            f"at most {roundings} times the rounding of the result: the library's expressions carried from the "
            f"counts of the matches, through each quotient, logarithm, sum and the difference of the two means; {LOG}"
        )

    def fractions_of(template):
        return (
            f"matchFractions_of_whole (K := {whole}) {DECIDE} {DECIDE} {DECIDE}\n"
            f"      (Nat.succ_le_succ (Nat.sub_le _ _)) {name}_counts_{template} rfl"
        )

    # The fractions that occur, in the order of their first places, with the
    # theorem and the bounds of the logarithm of each
    table = {fraction: logarithms[fraction] for fractions, _, _ in lists for fraction in fractions}
    gathered = " ".join(f"(.cons {proof}" for proof, _ in table.values()) + " .nil" + ")" * len(table)
    out.blocks.append(
        f"theorem {name}_logarithms :\n"
        f"    List.Forall₂ (fun (q : ℚ) (b : ℚ × ℚ) => Between (Real.log (q : ℝ)) b)\n"
        f"      [{', '.join(lean(fraction) for fraction in table)}]\n"
        f"      [{', '.join(Bounds.lean(pair) for _, pair in table.values())}] :=\n"
        f"  {gathered}\n"
    )
    theorem = (
        f"|approximateEntropy {length} {cast(tolerance)} ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ "
        f"{cast(bound)} :=\n"
        f"  approximateEntropy_within\n"
        f"    ({fractions_of(length)})\n    ({fractions_of(length + 1)})\n"
        f"    (forall₂_boundsOf {name}_logarithms {DECIDE}) (forall₂_boundsOf {name}_logarithms {DECIDE})\n"
        f"    {DECIDE}"
    )
    arguments = {"template_length": float(length), "tolerance": float(tolerance)}
    # The fractions of 256 values are a longer list than Lean's default depth
    # of recursion allows it to take the bounds of
    limit = f"set_option maxRecDepth {16 * len(xs)} in\n" if len(xs) >= 256 else ""
    out.add(
        "approximate_entropy", series, theorem, expected, True, arguments, roundings, reason, bound == 0, name, limit
    )
    return expected, bound


def at_levels(out, feature, definition, expected, bound):
    """Adds the records of the feature at the series that are the first
    seeded one at two levels, with the tolerance at the same level: by the
    feature's level law its definition gives what it does for the first."""
    tolerance = Fraction(float(DEFAULT_TOLERANCE))
    base = next(record for record in out.records if record["call"] == f"theorem XtractSpec.Records.{feature}_{STEPS}")
    assert base["varies"] == "nothing"
    of = [Fraction(float(value)) for value in SHARED[STEPS][0]]
    for series, (varies, level, factor, rewrite) in LEVELS.items():
        moved = tolerance * level
        xs = out.shared(series, *SHARED[series])
        assert xs == [x * level for x in of] and Fraction(float(moved)) == moved
        name = f"{feature}_{series}"
        out.blocks.append(
            f"theorem {name} :\n"
            f"    |{definition} {DEFAULT_LENGTH} {cast(moved)} ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ "
            f"{cast(bound)} := by\n"
            f"  rw [{series}, {rewrite},\n"
            f"    show {cast(moved)} = ((({factor} : ℚ) : ℝ) * {cast(tolerance)} : ℝ) by norm_num,\n"
            f"    {definition}_level _ _ _ (by norm_num)]\n"
            f"  exact {feature}_{STEPS}\n"
        )
        arguments = {"template_length": float(DEFAULT_LENGTH), "tolerance": float(moved)}
        with out.varying(varies):
            out.record(feature, series, name, {"times": 1.0}, True, arguments, base["tolerance"])


def logarithm(out, logarithms, fraction, name):
    """The proof and the bounds of the logarithm of a share or of a count,
    which has one theorem under `name` however often it occurs."""
    if fraction not in logarithms:
        logarithms[fraction] = out.logarithm(name, fraction)
    return logarithms[fraction]


def gather(out, name, shares, proved):
    """Writes the theorem that the logarithm of each share is between its
    bounds, from the theorem of each."""
    chain = " ".join(f"(.cons {proof}" for proof, _ in proved) + " .nil" + ")" * len(proved)
    # A chain of the logarithms of 64 shares or more takes more than Lean's default steps and depth of recursion
    limit = f"set_option maxRecDepth {64 * len(shares)} in\n{UNLIMITED}" if len(shares) >= 64 else ""
    out.blocks.append(
        f"{limit}theorem {name}_logarithms :\n"
        f"    List.Forall₂ (fun (p : ℚ) (b : ℚ × ℚ) => Between (Real.log (p : ℝ)) b)\n"
        f"      [{', '.join(lean(share) for share in shares)}]\n"
        f"      [{', '.join(Bounds.lean(pair) for _, pair in proved)}] :=\n"
        f"  {chain}\n"
    )


def entropy_of_shares(shares, proved, count_bounds, count):
    """The entropy of the shares over the logarithm of the count to 50
    digits, the double nearest it, and the bound that the theorem states for
    that double, which the bounds of the logarithms are asserted to give."""
    weighted = Bounds.sum(Bounds.mul(Bounds.exactly(share), pair) for share, (_, pair) in zip(shares, proved))
    low, high = Bounds.unit(Bounds.div(Bounds.neg(weighted), count_bounds))
    with localcontext() as context:
        context.prec = 60
        value = -sum(
            (Decimal(p.numerator) / Decimal(p.denominator)) * (Decimal(p.numerator) / Decimal(p.denominator)).ln()
            for p in shares
        ) / Decimal(count).ln()
    expected = float(value)
    bound = Fraction(0) if low == high else half_unit(expected)
    assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
    return value, expected, bound


def spectral_tolerance(series, xs, value, expected):
    """The roundings of the library's spectral entropy of the coefficients,
    and the reason."""
    positive = [x for x in xs if x > 0]
    # The library's expressions, in its order: the first largest coefficient,
    # then the shares of the others in it
    largest = xs.index(max(positive))
    rest = Carried(0)
    weighted_log = Carried(0)
    for place, x in enumerate(xs):
        if place == largest or not x > 0:
            continue
        share = Carried(x) / xs[largest]
        rest = rest + share
        weighted_log = weighted_log + share * logarithm_of(share)
    library = (log1p_of(rest) - weighted_log / (1 + rest)) / logarithm_of(len(xs))
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    assert (len(positive) == 1) == (series == SINGLE) and (len(set(xs)) == 1) == (series in (FLAT, CONSTANT_64))
    if series == SINGLE:
        assert expected == 0
        return 0, (
            "the one coefficient above 0 is the largest, so the sums of the shares of the others and of their "
            "weighted logarithms are 0, and log1p of 0 is 0"
        )
    roundings = math.ceil((library.bound + Fraction(1, 10**40)) / (ROUNDING * Fraction(expected)))
    return roundings, (
        f"at most {roundings} times the rounding of the result, which the library limits to at most 1: its "
        f"expressions carried from the coefficients, through each share in the largest, logarithm, product, "
        f"sum, quotient and difference; {LOG_AND_LOG1P}"
    )


def positive_shares(xs):
    positive = [x for x in xs if x > 0]
    return [x / sum(positive, Fraction(0)) for x in positive]


def spectral_entropy(out, series, xs, logarithms):
    """Adds the record of the spectral entropy of the coefficients, and
    returns the double of the record and its bound."""
    shares = positive_shares(xs)
    n = len(xs)
    names = {share: f"spectral_entropy_{series}_share_{place}" for place, share in enumerate(dict.fromkeys(shares))}
    proved = [logarithm(out, logarithms, share, names[share]) for share in shares]
    count_proof, count_bounds = logarithm(out, logarithms, Fraction(n), f"spectral_entropy_logarithm_of_{n}")
    value, expected, bound = entropy_of_shares(shares, proved, count_bounds, n)
    roundings, reason = spectral_tolerance(series, xs, value, expected)
    gather(out, f"spectral_entropy_{series}", shares, proved)
    theorem = (
        f"|spectralEntropy ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  spectralEntropy_within (n := {n}) (count := {Bounds.lean(count_bounds)})\n"
        f"    {DECIDE} {DECIDE} spectral_entropy_{series}_logarithms\n"
        f"    {count_proof} {DECIDE} {DECIDE}"
    )
    limit = f"set_option maxRecDepth {64 * n} in\n" if n >= 64 else ""
    out.add("spectral_entropy", series, theorem, expected, True, None, roundings, reason, bound == 0, None, limit)
    return expected, bound


def spectral_entropy_at_a_level(out, series, xs, base, of):
    """Adds the record of the spectral entropy of the coefficients of
    `base` times a power of two: by the level law it is the entropy of
    those coefficients, whose record states the double and the bound `of`."""
    expected, bound = of
    shares = positive_shares(xs)
    assert shares == positive_shares([Fraction(float(value)) for value in SHARED[base][0]])
    with localcontext() as context:
        context.prec = 60
        value = -sum(
            (Decimal(p.numerator) / Decimal(p.denominator)) * (Decimal(p.numerator) / Decimal(p.denominator)).ln()
            for p in shares
        ) / Decimal(len(xs)).ln()
    assert expected == float(value)
    roundings, reason = spectral_tolerance(series, xs, value, expected)
    rewrite = "map_cast_times" if xs[0] > 1 else "map_cast_over"
    theorem = (
        f"|spectralEntropy ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  by rw [{series}, {rewrite}, spectralEntropy_level _ (by norm_num)]; exact spectral_entropy_{base}"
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


def ranks_of(places):
    """The rank of the value at each place of a window from its places in
    ascending order of the values."""
    ranks = [0] * len(places)
    for rank, place in enumerate(places):
        ranks[place] = rank
    return ranks


def permutation_entropy(out, series, xs, order, delay, name, logarithms):
    """Adds the record of the permutation entropy of the series under
    `name`, and returns the double of the record, its bound, its roundings
    and the reason."""
    count = len(xs) - (order - 1) * delay
    windows = [[xs[t + k * delay] for k in range(order)] for t in range(count)]
    places = [tuple(sorted_places(window)) for window in windows]
    occurrences, last = {}, {}
    for t, pattern in enumerate(places):
        occurrences[pattern] = occurrences.get(pattern, 0) + 1
        last[pattern] = t
    assert series not in WITH_EQUAL_VALUES or any(len(set(window)) < order for window in windows)
    assert (len(occurrences) == 1) == (series in OF_ONE_PATTERN)
    # The definition lists the share of each pattern in the order of the last window of each
    shares = [Fraction(occurrences[pattern], count) for pattern in sorted(last, key=last.get)]
    patterns = math.factorial(order)
    proved = [
        logarithm(out, logarithms, share, f"permutation_entropy_logarithm_of_{share.numerator}_over_{share.denominator}")
        for share in shares
    ]
    count_proof, count_bounds = logarithm(
        out, logarithms, Fraction(patterns), f"permutation_entropy_logarithm_of_{patterns}"
    )
    value, expected, bound = entropy_of_shares(shares, proved, count_bounds, patterns)
    # The library's expressions, in its order: the patterns in the order of their whole numbers
    entropy = Carried(0)
    for pattern in sorted(occurrences, key=library_code):
        share = Carried(occurrences[pattern]) / count
        entropy = entropy - share * logarithm_of(share)
    library = entropy / logarithm_of(patterns)
    assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
    if len(occurrences) == 1:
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
    rows = ["[" + ", ".join(str(rank) for rank in ranks_of(pattern)) + "]" for pattern in places]
    listed = ",\n    ".join(", ".join(rows[at : at + 8]) for at in range(0, len(rows), 8))
    # The kernel takes more than Lean's default steps and depth of recursion for a series of 256 values or more
    limit = f"set_option maxRecDepth {16 * len(xs)} in\n{UNLIMITED}" if len(xs) >= 256 else ""
    power = max(x.denominator.bit_length() - 1 for x in xs)
    out.blocks.append(
        f"{UNLIMITED if len(xs) >= 256 else ''}def {name}_ranks : List (List ℕ) :=\n  [{listed}]\n"
    )
    out.blocks.append(
        f"{limit}theorem {name}_shares :\n"
        f"    ordinalShares (ordinalPatterns {order} {delay} {series}) =\n"
        f"      [{', '.join(lean(share) for share in shares)}] :=\n"
        f"  ordinalShares_listed (K := 2 ^ {power}) (listed := {name}_ranks) {DECIDE} {DECIDE}\n"
        f"    {DECIDE} {DECIDE}\n"
    )
    gather(out, name, shares, proved)
    theorem = (
        f"|permutationEntropy {order} {delay} ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  permutationEntropy_within (n := {patterns}) (count := {Bounds.lean(count_bounds)})\n"
        f"    {name}_shares {DECIDE} {name}_logarithms\n"
        f"    {count_proof} {DECIDE} {DECIDE}"
    )
    arguments = {"order": order, "delay": delay}
    out.add("permutation_entropy", series, theorem, expected, True, arguments, roundings, reason, bound == 0, name)
    return expected, bound, roundings, reason


def permutation_entropy_at_a_level(out, series, xs, base, of):
    """Adds the record of the permutation entropy of the series of `base`
    times a power of two, at the default order and delay: by the level law
    it is the entropy of that series, whose record states the double, the
    bound, the roundings and the reason `of`. The library counts the same
    windows of each pattern at both."""
    expected, bound, roundings, reason = of
    values = [Fraction(float(value)) for value in SHARED[base][0]]
    factor = xs[0] / values[0]
    assert factor > 0 and xs == [value * factor for value in values]
    rewrite = "map_cast_times" if factor > 1 else "map_cast_over"
    theorem = (
        f"|permutationEntropy {DEFAULT_ORDER} {DEFAULT_DELAY} ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ "
        f"{cast(bound)} :=\n"
        f"  by rw [{series}, {rewrite}, permutationEntropy_level _ _ _ (by norm_num)]; "
        f"exact permutation_entropy_{base}"
    )
    arguments = {"order": DEFAULT_ORDER, "delay": DEFAULT_DELAY}
    out.add("permutation_entropy", series, theorem, expected, True, arguments, roundings, reason, bound == 0)


def main():
    out, spectral, patterns = Certificates(), Certificates(), Certificates()
    logarithms, spectral_logarithms, pattern_logarithms = {}, {}, {}
    values_of = {}
    for series, values in (SERIES | TEMPLATE_SERIES).items():
        values_of[series] = out.series(series, values, [], 0)
    for feature, entropy, definition in (
        ("sample_entropy", sample_entropy, "sampleEntropy"),
        ("approximate_entropy", lambda *record: approximate_entropy(*record, logarithms), "approximateEntropy"),
    ):
        seen = set()
        for varies, setting, series, length, tolerance in TEMPLATE_RECORDS:
            series = series or LEAST[feature]
            if series not in values_of:
                values_of[series] = out.shared(series, *SHARED[series])
            name = f"{feature}_{series}" + (f"_at_length_{length}" if (feature, series) in seen else "")
            seen.add((feature, series))
            with out.varying(varies, setting):
                stated = entropy(out, series, values_of[series], length, Fraction(float(tolerance)), name)
            if varies == "nothing":
                at_levels(out, feature, definition, *stated)
    out.store("entropy", "Entropy", ["Entropy", "Interval"], "the sample entropy and the approximate entropy")


    def values(to, series, own):
        """The doubles of a series of lean_series.py, or of one of `own`, which the module of `to` defines."""
        if series in SHARED:
            return to.shared(series, *SHARED[series])
        if series not in to.series_files:
            values_of[series] = to.series(series, *own[series])
        return values_of[series]

    for varies, series in SPECTRAL_RECORDS:
        with spectral.varying(varies):
            stated = spectral_entropy(spectral, series, values(spectral, series, SPECTRA), spectral_logarithms)
        if varies == "nothing":
            of = stated
    for series, varies in SPECTRAL_LEVELS.items():
        with spectral.varying(varies):
            spectral_entropy_at_a_level(spectral, series, values(spectral, series, SPECTRA), POSITIVE_64, of)
    spectral.store(
        "spectral_entropy", "SpectralEntropy", ["Entropy", "Interval"], "the spectral entropy", script="entropy"
    )

    own = {series: (prefix, [], 0) for series, prefix in PATTERN_SERIES.items()}
    for varies, setting, series, order, delay in PATTERN_RECORDS:
        name = f"permutation_entropy_{series}"
        if setting:
            name += f"_at_{setting}_{order if setting == 'order' else delay}"
        xs = values(patterns, series, own)
        with patterns.varying(varies, setting):
            stated = permutation_entropy(patterns, series, xs, order, delay, name, pattern_logarithms)
        if varies == "nothing":
            of = stated
    for series, varies in PATTERN_LEVELS.items():
        with patterns.varying(varies):
            permutation_entropy_at_a_level(patterns, series, values(patterns, series, own), POSITIVE, of)
    patterns.store(
        "permutation_entropy",
        "PermutationEntropy",
        ["Entropy", "Interval"],
        "the permutation entropy",
        script="entropy",
    )
    # No theorem of a logarithm has one name in two modules
    named = [
        {proof for proof, _ in table.values()} - {"between_log_one"}
        for table in (logarithms, spectral_logarithms, pattern_logarithms)
    ]
    assert len(named[0] | named[1] | named[2]) == sum(len(names) for names in named)


if __name__ == "__main__":
    main()
