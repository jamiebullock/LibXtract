# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes two spectra, the chroma of each, and a theorem for each list of
those values that Lean checks.

usage: lean_chroma.py

The spectra go to ../series, the values to ../values/lean_chroma.json and the
theorems to spec/XtractSpec/Records/Chroma.lean. Each spectrum is stored in
decimal, its coefficients and then their frequencies, and the chroma is that
of the doubles nearest its values, which is what the library is given: the
theorems state each double as a fraction. A theorem says of each expected
value of a record that it is the value of the feature's definition at its
place, or within half a unit in its last place of it. This script only
proposes the values; run `lake build` in spec to have them checked.

The first spectrum has eight bins with coefficients that are multiples of
1/4, and a range from 110 Hz to 880 Hz. Its bin at 0 Hz and its bin at
1760 Hz have the largest coefficients and are not counted, the bins at the
two limits are, and four bins an octave apart are in one class. The second
has 64 bins 172.265625 Hz apart from 0 Hz, a tuning frequency of 442 Hz and
no limit.
"""

import math
from fractions import Fraction

from certificates import DECIDE, ROUNDING, Certificates, cast, pairs, stated

SHORT = "eight_bins_with_four_an_octave_apart"
LONG = "sixty_four_bins_from_0_hz"
SPACING = Fraction(44100, 256)
# A spectrum is its coefficients and then their frequencies, and with it the
# tuning frequency and the lowest and the highest frequency counted
SERIES = {
    SHORT: (
        ["3", "0.5", "1.25", "2", "0.75", "1", "0.25", "5"]
        + ["0", "110", "220", "261.63", "329.63", "440", "880", "1760"],
        (440, 110, 880),
    ),
    LONG: (
        [str(Fraction((7 * k + 3) % 20 + 1, 20).limit_denominator()) for k in range(64)]
        + [str(float(k * SPACING)) for k in range(64)],
        (442, 0, 0),
    ),
}
# The power of a ratio of frequencies that a semitone multiplies by 4
SEMITONE_POWER = 24


def decimal(text):
    """A fraction such as 7/20 as the decimal it is."""
    return str(float(Fraction(text))) if "/" in text else text


def semitone(ratio):
    """The semitone nearest a ratio of frequencies, with the check that the
    ratio is further than a thousandth of a semitone from the boundary on
    either side: the power 12000 of the ratio is between the powers of 2
    that those two places give."""
    n = math.floor(12 * math.log2(ratio) + 0.5)
    assert Fraction(2) ** (500 * (2 * n - 1) + 1) < ratio**12000 < Fraction(2) ** (500 * (2 * n + 1) - 1)
    # Logarithms that are right to six digits move the place of a bin by
    # less than a thousandth of a semitone
    assert 2 * 12 * abs(math.log2(ratio)) / 10**6 < Fraction(1, 1000)
    return n


def main():
    out = Certificates()

    for series, (values, (tuning, lowest, highest)) in SERIES.items():
        xs = out.series(series, [decimal(value) for value in values], [], 0)
        half = len(xs) // 2
        coefficients, frequencies = xs[:half], xs[half:]
        exact = series == SHORT
        assert all(coefficient > 0 for coefficient in coefficients)
        counted = [f > 0 and f >= lowest and (highest == 0 or f <= highest) for f in frequencies]
        semitones = [semitone(f / tuning) if included else 0 for f, included in zip(frequencies, counted)]
        classes = [(n - 3) % 12 if included else None for n, included in zip(semitones, counted)]
        members = [[c for c, cls in zip(coefficients, classes) if cls == p] for p in range(12)]
        sums = [sum(group, Fraction(0)) for group in members]
        largest = max(sums)
        shares = [value / largest for value in sums]
        if exact:
            assert all((4 * c).denominator == 1 for c in coefficients)
            # The bins that are left out have the largest coefficients, the
            # bins at the limits are counted, and one class has four bins
            assert [f for f, included in zip(frequencies, counted) if not included] == [0, 1760]
            assert sorted(coefficients)[-2:] == sorted(c for c, included in zip(coefficients, counted) if not included)
            assert lowest in frequencies and highest in frequencies and len(members[9]) == 4
            roundings = 1
            reason = "every coefficient is a multiple of 1/4, so each sum is exact; the division by the largest sum"
        else:
            assert not counted[0] and all(counted[1:]) and all(len(group) > 1 for group in members)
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
        arguments = f"{cast(tuning)} {cast(lowest)} {cast(highest)}"
        out.add(
            "chroma",
            series,
            f"EachWithin (chroma ({series}.map (↑) : List ℝ) {arguments})\n    {pairs(expected, bounds)} :=\n"
            f"  eachWithin_of_rat (chroma_eq_of_semitones (q := {SEMITONE_POWER}) (ns := {placed}) rfl {DECIDE}\n"
            f"    {DECIDE}) {DECIDE}",
            expected,
            True,
            {"tuning": tuning, "lowest": lowest, "highest": highest},
            roundings,
            reason + "; every bin is further than a thousandth of a semitone from the boundary of its class, where "
            "logarithms that are right to six digits place it",
            not any(bounds),
        )
        assert ROUNDING * roundings < Fraction(1, 10**12)

    out.store("chroma", "Chroma", ["Chroma"], "the chroma of a spectrum")


if __name__ == "__main__":
    main()
