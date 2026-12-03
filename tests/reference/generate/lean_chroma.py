# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes spectra, the chroma of each, and a theorem for each list of those
values that Lean checks.

usage: lean_chroma.py

The spectra of this script go to ../series, the values to
../values/lean_chroma.json and the theorems to
spec/XtractSpec/Records/Chroma.lean. Each spectrum is stored in decimal, its
coefficients and then their frequencies, and the chroma is that of the
doubles nearest its values, which is what the library is given: the theorems
state each double as a fraction. A theorem says of each expected value of a
record that it is the value of the feature's definition at its place, or
within half a unit in its last place of it. This script only proposes the
values; run `lake build` in spec to have them checked.

With its default arguments, a tuning frequency of 440 Hz and no limit, the
feature has a record at each spectrum that lean_series.py writes for the
purpose: the record that varies nothing, one at 2048 bins, one of equal
coefficients, one at each level, one of a single bin, and one whose largest
sum is the least positive double, which states the threshold of a result.

The spectra of this script are short. The first has eight bins with
coefficients that are multiples of 1/4. With the default arguments its bin
at 0 Hz alone is not counted. With a range from 110 Hz to 880 Hz its bin at
0 Hz and its bin at 1760 Hz, which have the largest coefficients, are not
counted, the bins at the two limits are, and four bins an octave apart are
in one class: that record states the threshold of a limit. It has a record
with each limit alone as well, which leaves out a bin and counts the bin at
the limit, and one with the least tuning frequency, the least positive
normal double. The second has 64 bins 172.265625 Hz apart
from 0 Hz and a tuning frequency of 442 Hz.

The place of a bin among the semitones is the floor of a difference of two
logarithms, a product and a sum that the library rounds. Each is carried with
its bound, and the script asserts that the bound leaves the floor as it is.
"""

import math
from fractions import Fraction
from functools import cache

from certificates import DECIDE, ROUNDING, Carried, Certificates, adds_exactly, cast, logarithm_of
from certificates import pairs, stated
from lean_series import FLAT_SPECTRUM, LARGE_SPECTRUM, LEAST_AMPLITUDE, ONE_BIN, SPECTRUM, SPECTRUM_DOWN, SPECTRUM_UP
from lean_series import SERIES as SHARED

SHORT = "eight_bins_with_four_an_octave_apart"
LONG = "sixty_four_bins_from_0_hz"
SPACING = Fraction(44100, 256)
# A spectrum is its coefficients and then their frequencies
SERIES = {
    SHORT: ["3", "0.5", "1.25", "2", "0.75", "1", "0.25", "5"]
    + ["0", "110", "220", "261.63", "329.63", "440", "880", "1760"],
    LONG: [str(Fraction((7 * k + 3) % 20 + 1, 20).limit_denominator()) for k in range(64)]
    + [str(float(k * SPACING)) for k in range(64)],
}
# The default arguments: the tuning frequency, and the lowest and the
# highest frequency counted
DEFAULTS = (440, 0, 0)
LEAST_TUNING = float.fromhex("0x1p-1022")
# What a record at a spectrum of lean_series.py varies, with the default
# arguments
VARIATIONS = {
    SPECTRUM: "nothing",
    LARGE_SPECTRUM: "count_large",
    FLAT_SPECTRUM: "constant",
    SPECTRUM_UP: "level_up",
    SPECTRUM_DOWN: "level_down",
    ONE_BIN: "count_least",
    LEAST_AMPLITUDE: "threshold",
}
# The records with one argument off its default: the name of the argument,
# the spectrum, the arguments, and what the name of the theorem ends with
# where the spectrum has another record
SETTINGS = [
    ("tuning", LONG, (442, 0, 0), None),
    ("tuning", SHORT, (LEAST_TUNING, 0, 0), "at_the_least_tuning"),
    ("lowest", SHORT, (440, 220, 0), "from_220_hz"),
    ("highest", SHORT, (440, 0, 880), "to_880_hz"),
]
LIMITS = (440, 110, 880)
# The power of a ratio of frequencies that a semitone multiplies by 4
SEMITONE_POWER = 24


def decimal(text):
    """A fraction such as 7/20 as the decimal it is."""
    return str(float(Fraction(text))) if "/" in text else text


@cache
def semitone(frequency, tuning):
    """The semitone nearest the ratio of a frequency to the tuning
    frequency. The library takes the floor of a difference of two
    logarithms, a product and a sum that it rounds: each is carried with its
    bound, with the check that the bound leaves the floor as it is."""
    octaves = logarithm_of(frequency) - logarithm_of(tuning)
    place = octaves * (Carried(12) / logarithm_of(2)) + Fraction(1, 2)
    n = math.floor(place.exact)
    assert n <= place.exact - place.bound and place.exact + place.bound < n + 1
    return n


def record(out, series, xs, arguments=DEFAULTS, suffix=None):
    """Adds the record of the chroma of the spectrum with the arguments, and
    returns whether each bin is counted and the coefficients of each class.
    `suffix` ends the name of its theorem where the spectrum has another
    record."""
    tuning, lowest, highest = (Fraction(argument) for argument in arguments)
    half = len(xs) // 2
    coefficients, frequencies = xs[:half], xs[half:]
    # The bound on a sum holds for terms of one sign
    assert all(coefficient >= 0 for coefficient in coefficients)
    counted = [f > 0 and f >= lowest and (highest == 0 or f <= highest) for f in frequencies]
    semitones = [semitone(f, tuning) if included else 0 for f, included in zip(frequencies, counted)]
    classes = [(n - 3) % 12 if included else None for n, included in zip(semitones, counted)]
    members = [[c for c, cls in zip(coefficients, classes) if cls == p] for p in range(12)]
    sums = [sum(group, Fraction(0)) for group in members]
    largest = max(sums)
    assert largest > 0
    shares = [value / largest for value in sums]
    if all(adds_exactly(group) for group in members if group):
        roundings = 1
        reason = "the coefficients of every class add without rounding in any order; the division by the largest sum"
    else:
        # The additions of each sum, of the largest sum, and the division,
        # counted against the largest share, which is 1
        most = len(members[sums.index(largest)])
        roundings = math.ceil(max(share * (len(group) + most - 1) for share, group in zip(shares, members)))
        reason = (
            "the additions of the coefficients of a class, of one sign, in any order, those of the largest sum, "
            "and the division, each in proportion to its share"
        )
    expected, bounds = stated(shares)
    placed = "[" + ", ".join(str(n) for n in semitones) + "]"
    given = f"{cast(tuning)} {cast(lowest)} {cast(highest)}"
    out.add(
        "chroma",
        series,
        f"EachWithin (chroma ({series}.map (↑) : List ℝ) {given})\n    {pairs(expected, bounds)} :=\n"
        f"  eachWithin_of_rat (chroma_eq_of_semitones (q := {SEMITONE_POWER}) (ns := {placed}) rfl {DECIDE}\n"
        f"    {DECIDE}) {DECIDE}",
        expected,
        True,
        dict(zip(("tuning", "lowest", "highest"), arguments)),
        roundings,
        f"{reason}; the roundings of the place of a bin among the semitones leave every bin in its class",
        not any(bounds),
        f"chroma_{series}_{suffix}" if suffix else None,
    )
    assert ROUNDING * roundings < Fraction(1, 10**12)
    return counted, members


def main():
    out = Certificates()

    for series, varies in VARIATIONS.items():
        xs = out.shared(series, *SHARED[series])
        with out.varying(varies):
            _, members = record(out, series, xs)
        # The largest sum is the least positive normal double
        largest = max(sum(group, Fraction(0)) for group in members)
        assert (largest == Fraction(LEAST_TUNING)) == (series == LEAST_AMPLITUDE)

    doubles = {}
    for series, values in SERIES.items():
        doubles[series] = out.series(series, [decimal(value) for value in values], [], 0)
    short = doubles[SHORT]
    coefficients, frequencies = short[:8], short[8:]
    assert all((4 * c).denominator == 1 for c in coefficients)
    with out.varying("count_small"):
        counted, members = record(out, SHORT, short, suffix="with_no_limit")
    assert counted == [False] + [True] * 7
    unlimited = members
    for setting, series, arguments, suffix in SETTINGS:
        with out.varying("setting", setting):
            counted, members = record(out, series, doubles[series], arguments, suffix)
        if series == LONG:
            assert not counted[0] and all(counted[1:]) and all(len(group) > 1 for group in members)
        if setting != "tuning":
            # The limit leaves out a bin that is counted without it, and a
            # bin at the limit is counted
            assert members != unlimited and arguments[1] + arguments[2] in frequencies
        if arguments[0] == LEAST_TUNING:
            assert counted == [False] + [True] * 7 and members != unlimited
    # The bins that are left out have the largest coefficients, the bins at
    # the limits are counted, and one class has four bins
    with out.varying("threshold"):
        counted, members = record(out, SHORT, short, LIMITS)
    assert [f for f, included in zip(frequencies, counted) if not included] == [0, 1760]
    assert sorted(coefficients)[-2:] == sorted(c for c, included in zip(coefficients, counted) if not included)
    assert LIMITS[1] in frequencies and LIMITS[2] in frequencies and len(members[9]) == 4

    out.store("chroma", "Chroma", ["Chroma"], "the chroma of a spectrum")


if __name__ == "__main__":
    main()
