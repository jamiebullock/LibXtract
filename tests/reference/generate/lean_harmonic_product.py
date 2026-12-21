# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the fundamental that the harmonic product gives for the
spectra that RECORDS names, and a theorem for each that Lean checks.

usage: lean_harmonic_product.py

The spectra go to ../series, the values to
../values/lean_harmonic_product.json and the theorems to
spec/XtractSpec/Records/HarmonicProduct.lean. A spectrum is the magnitudes
of its bins and then their frequencies, stored in decimal, and the
fundamental is that of the doubles nearest its values, which is what the
library is given: the theorems state each double as a fraction. This script
only proposes the values; run `lake build` in spec to have them checked.

The kernel has the chosen bin from the products of the magnitudes at the
harmonics of each candidate, the peaks below it and the fundamental bin.
The frequency is moved from that bin to the vertex of a parabola through
three logarithms, and the script writes a theorem for each, which the
kernel places between two decimals of 25 places.

RECORDS gives what each record varies and the harmonics it counts. The
seeded spectra of lean_series.py have 512 bins, the same with each
magnitude times a power of two up and down, 2048 bins, and 512 equal
magnitudes, where every candidate has one product and bin 1, the first, is
chosen. The 512 bins have a record at 2 harmonics, at 5 and at 16, the most.

The spectra of this script are these. The first has 32 bins, with peaks at
bins 4, 8 and 12 and three harmonics counted: bin 4 is chosen, the peak at
bin 1 is not near half of it, and the frequency is moved towards bin 5. The
second has 32 bins and two harmonics counted: bin 8 is chosen, and the peak
at bin 4, with three tenths of its magnitude, is the fundamental. The third
has 8 bins, one of them with a magnitude of zero, which counts as 2 to the
power -52 of the largest: bin 1 is chosen, and the frequency of bin 1 is not
moved. The fourth has 8 bins and two harmonics counted: bin 3 is chosen, the
bins either side of it have one magnitude, and the vertex of the parabola is
at the bin. The fifth has 7 bins, the fewest that give three harmonics two
candidates, which a result needs. The sixth has 8 bins of which one is
DBL_MIN, the least double above 0 that is not subnormal, and the others are
0: the largest magnitude is just above the 0 that gives no result.

The bin spacing of each spectrum and its multiples are doubles, so the
frequencies are those of the definition. The library chooses a bin by sums
of rounded logarithms, and the script asserts that the sum of the chosen bin
is clear of the others by far more than the rounding.

A tolerance is the most that the library's own operations can move the
frequency: the logarithms, the differences, the quotient and the sum with
the frequency of the bin are carried with their bounds. The library takes
the logarithm from the mathematics library, which the C standard gives no
accuracy for. A call is taken as within two units in the last place of the
logarithm of its argument, which is above the largest known errors of `log`
on the platforms the tests run on in Gladman, Innocente, Mather, Ozaki and
Zimmermann, "Accuracy of Mathematical Functions in Single, Double, Double
Extended, and Quadruple Precision" (hal-03141101, table 3): 0.520 units for
GNU libc, 0.508 for Apple's library and 0.577 for Microsoft's. Those are the
largest errors a search found and no library promises a bound, so the figure
is an assumption that the tests on the three platforms check.
"""

import math
from decimal import Decimal
from fractions import Fraction

from certificates import DECIDE, ROUNDING, UNLIMITED, Bounds, Carried, Certificates, cast, half_unit, lean, logarithm_of
from lean_series import FLAT_SPECTRUM, LARGE_SPECTRUM, SPECTRUM, SPECTRUM_DOWN, SPECTRUM_UP
from lean_series import SERIES as SHARED

SPACING = "43.06640625"
THIRD = "peaks_at_bins_4_8_and_12"
OCTAVE = "a_peak_at_half_the_chosen_bin"
FIRST = "eight_bins_falling_from_bin_1"
LEVEL = "a_peak_with_equal_neighbours"
TWO = "seven_bins_with_two_candidates"
LEAST = "eight_bins_one_at_the_least_magnitude"
MAGNITUDES = {
    THIRD: ["0.01", "0.05", "0.02", "0.3", "1", "0.5", "0.04", "0.25", "0.7", "0.2", "0.03", "0.1", "0.5", "0.15"]
    + ["0.012", "0.018", "0.011", "0.016", "0.013", "0.019", "0.014", "0.017", "0.0115", "0.0185", "0.0125"]
    + ["0.0175", "0.0135", "0.0165", "0.0145", "0.0155", "0.0105", "0.0195"],
    OCTAVE: ["0.01", "0.012", "0.02", "0.1", "0.3", "0.15", "0.03", "0.4", "1", "0.6", "0.025", "0.011", "0.019"]
    + ["0.013", "0.017", "0.3", "0.8", "0.35", "0.014", "0.016", "0.0115", "0.0185", "0.0125", "0.0175"]
    + ["0.0135", "0.0165", "0.0145", "0.0155", "0.0105", "0.0195", "0.0112", "0.0188"],
    FIRST: ["0.1", "1", "0.8", "0.6", "0.05", "0.05", "0", "0.01"],
    LEVEL: ["0.1", "0.05", "0.5", "1", "0.5", "0.05", "0.9", "0.05"],
    TWO: ["0.1", "0.4", "1", "0.3", "0.6", "0.05", "0.5"],
    LEAST: ["0", repr(float.fromhex("0x1p-1022")), "0", "0", "0", "0", "0", "0"],
}
# What each record varies, with its spectrum, the harmonics counted, and
# the chosen bin and the fundamental bin, which the script asserts
RECORDS = [
    ("nothing", SPECTRUM, 3, 6, 6),
    ("constant", FLAT_SPECTRUM, 3, 1, 1),
    ("count_small", THIRD, 3, 4, 4),
    ("count_small", FIRST, 3, 1, 1),
    ("count_large", LARGE_SPECTRUM, 3, 24, 24),
    ("level_up", SPECTRUM_UP, 3, 6, 6),
    ("level_down", SPECTRUM_DOWN, 3, 6, 6),
    ("setting", OCTAVE, 2, 8, 4),
    ("setting", LEVEL, 2, 3, 3),
    ("setting", SPECTRUM, 5, 13, 13),
    ("setting", SPECTRUM, 16, 13, 13),
    ("threshold", TWO, 3, 2, 2),
    ("threshold", LEAST, 3, 1, 1),
]
DEFAULT_HARMONICS = 3
EPSILON = Fraction(1, 2**52)
LOG = (
    "a call of log is taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
    "hal-03141101, are 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 for Microsoft's, and no "
    "library promises a bound)"
)


def run_start(magnitudes, i):
    """The first bin of the run of equal magnitudes that ends at bin `i`,
    bin 0 left out."""
    while i > 1 and magnitudes[i] == magnitudes[i - 1]:
        i -= 1
    return i


def fundamental_bin(magnitudes, harmonics):
    """The chosen bin and the fundamental bin, as the definition has them,
    with assertions that the library's rounded comparisons agree."""
    count = len(magnitudes)
    floor = EPSILON * max(magnitudes)
    counted = [max(a, floor) for a in magnitudes]
    candidates = range(1, (count - 1) // harmonics + 1)
    assert len(candidates) >= 2
    products = {k: math.prod(counted[r * k] for r in range(1, harmonics + 1)) for k in candidates}
    chosen = max(candidates, key=lambda k: (products[k], -k))
    if len(set(magnitudes)) == 1:
        # The library adds one logarithm as many times for each candidate, and keeps the first
        assert chosen == 1
    else:
        # The library's sums of logarithms differ by far more than their rounding
        assert all(k == chosen or products[chosen] > products[k] * Fraction(1001, 1000) for k in candidates)
    assert magnitudes[chosen] > 0
    peaks = [
        i
        for i in range(1, chosen)
        if magnitudes[run_start(magnitudes, i) - 1] < magnitudes[i] and magnitudes[i] > magnitudes[i + 1]
    ]
    if not peaks:
        return chosen, chosen, counted
    lower = max(peaks, key=lambda i: (magnitudes[i], -i))
    # The library compares with rounded products of 0.4, 0.6 and 0.1
    assert all(abs(lower - share * chosen) > Fraction(1, 1000) for share in (Fraction(2, 5), Fraction(3, 5)))
    assert abs(magnitudes[lower] - magnitudes[chosen] / 10) > Fraction(1, 1000) * magnitudes[chosen]
    near = Fraction(2, 5) * chosen < lower < Fraction(3, 5) * chosen and magnitudes[lower] > magnitudes[chosen] / 10
    return chosen, (lower if near else chosen), counted


def half(bounds):
    """The two of a number limited to half a bin either way."""
    return tuple(max(Fraction(-1, 2), min(Fraction(1, 2), bound)) for bound in bounds)


def main():
    out = Certificates()
    own = Fraction(SPACING)
    assert Fraction(float(SPACING)) == own
    stored = {}
    for varies, series, harmonics, expected_chosen, expected_bin in RECORDS:
        if series in stored:
            xs = stored[series]
        elif series in SHARED:
            xs = stored[series] = out.shared(series, *SHARED[series])
        else:
            values = MAGNITUDES[series]
            frequencies = [str(k * Decimal(SPACING)) for k in range(len(values))]
            xs = stored[series] = out.series(series, values + frequencies, [], 0)
        count = len(xs) // 2
        magnitudes = xs[:count]
        spacing = xs[count + 1] - xs[count]
        # The frequencies are the multiples of the spacing, which the library requires
        assert xs[count:] == [k * spacing for k in range(count)] and (series in SHARED or spacing == own)
        assert all(float(k * spacing) == k * float(spacing) for k in range(count))
        with out.varying(varies, "harmonics" if varies == "setting" else None):
            record(out, series, magnitudes, spacing, harmonics, expected_chosen, expected_bin)

    out.store(
        "harmonic_product",
        "HarmonicProduct",
        ["HarmonicProduct", "Interval"],
        "the fundamental of a spectrum by its harmonic product",
    )


def record(out, series, magnitudes, spacing, harmonics, expected_chosen, expected_bin):
    """Adds the record of the fundamental of the spectrum with the harmonics
    counted."""
    count = len(magnitudes)
    chosen, k, counted = fundamental_bin(magnitudes, harmonics)
    assert (chosen, k) == (expected_chosen, expected_bin), (series, harmonics, chosen, k)
    assert (min(magnitudes) == 0) == (series in (FIRST, LEAST))
    moved = 1 < k < count - 1 and magnitudes[k - 1] <= magnitudes[k] >= magnitudes[k + 1]
    assert (moved and counted[k - 1] == counted[k + 1]) == (series == LEVEL)
    # A spectrum of lean_series.py has a record for several counts of harmonics
    name = f"hps_{series}"
    if series in SHARED and harmonics != DEFAULT_HARMONICS:
        name += f"_of_{harmonics}_harmonics"
    limit = f"set_option maxRecDepth {64 * count} in\n" if count >= 256 else ""
    if count >= 2048:
        limit += UNLIMITED
    arguments = {"harmonics": float(harmonics)}
    call = f"hps ({series}.map (↑) : List ℝ) {harmonics}"
    if not moved:
        expected = float(spacing * k)
        assert Fraction(expected) == spacing * k
        theorem = (
            f"{call} = {cast(expected)} :=\n"
            f"  eq_of_rat (hps_of_bin (k := {k}) {DECIDE} {DECIDE} {DECIDE}) {DECIDE}"
        )
        reason = (
            f"bin {k} is chosen, whose frequency is not moved, and the library gives the frequency of the bin "
            f"as it is stored"
        )
        out.add("hps", series, theorem, expected, True, arguments, 0, reason, True, name, limit)
        return
    if counted[k - 1] == counted[k + 1]:
        assert series == LEVEL and magnitudes[k - 1] == magnitudes[k + 1] < magnitudes[k]
        expected = float(spacing * k)
        assert Fraction(expected) == spacing * k
        theorem = (
            f"{call} = {cast(expected)} :=\n"
            f"  eq_of_rat (hps_of_equal_neighbours (k := {k}) {DECIDE} {DECIDE} {DECIDE}) {DECIDE}"
        )
        reason = (
            f"the bins either side of bin {k} have one magnitude, so the library has one logarithm for both, "
            f"a difference of 0 and a shift of 0, and the product of 0 and the bin spacing added to the "
            f"frequency of bin {k} leaves the frequency as it is stored"
        )
        out.add("hps", series, theorem, expected, True, arguments, 0, reason, True, name, limit)
        return

    three = counted[k - 1 : k + 2]
    # Each of the three is the magnitude itself, well above the least that counts
    assert three == magnitudes[k - 1 : k + 2] and min(three) > 1000 * EPSILON * max(magnitudes)
    proofs, enclosed = [], []
    for place, value in zip(("below", "at", "above"), three):
        proof, bounds = out.logarithm(f"hps_logarithm_{place}_{name.removeprefix('hps_')}", value)
        proofs.append(proof)
        enclosed.append(bounds)
    below, middle, above = enclosed
    second = Bounds.add(Bounds.sub(below, Bounds.mul(Bounds.exactly(2), middle)), above)
    assert second[1] < 0
    vertex = Bounds.mul(
        Bounds.exactly(Fraction(1, 2)), Bounds.div(Bounds.neg(Bounds.sub(below, above)), Bounds.neg(second))
    )
    # The vertex is within half a bin, which the library's rounded comparisons agree on
    assert Fraction(-49, 100) < vertex[0] and vertex[1] < Fraction(49, 100) and vertex[0] * vertex[1] > 0
    low, high = Bounds.mul(Bounds.exactly(spacing), Bounds.add(Bounds.exactly(k), half(vertex)))
    expected = float((low + high) / 2)
    bound = half_unit(expected)
    assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
    # The library's expressions, in its order
    library_below, score, library_above = (logarithm_of(Carried(value)) for value in three)
    denominator = library_below - 2 * score + library_above
    delta = Fraction(1, 2) * (library_below - library_above) / denominator
    library = Carried(spacing * k) + delta * Carried(spacing)
    assert abs(library.exact - (low + high) / 2) < Fraction(1, 10**20)
    roundings = math.ceil((library.bound + Fraction(1, 10**20)) / (ROUNDING * low))
    theorem = (
        f"|{call} - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  hps_within (k := {k}) (lower := {lean(three[0])}) (centre := {lean(three[1])}) "
        f"(upper := {lean(three[2])})\n"
        f"    {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}\n"
        f"    {proofs[0]} {proofs[1]} {proofs[2]} {DECIDE} {DECIDE}"
    )
    reason = (
        f"at most {roundings} times the rounding of the frequency: the library's expressions carried from the "
        f"magnitudes of bins {k - 1}, {k} and {k + 1}, through their logarithms, the two differences, the "
        f"quotient, its product with the bin spacing and the sum with the frequency of bin {k}; the bin is "
        f"the one of the definition, since the sum of logarithms of the chosen bin is clear of the others by "
        f"far more than the rounding; {LOG}"
    )
    out.add("hps", series, theorem, expected, True, arguments, roundings, reason, False, name, limit)


if __name__ == "__main__":
    main()
