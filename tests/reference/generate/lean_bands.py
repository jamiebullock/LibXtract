# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes series, a feature of each band of each, and a theorem for every
list of those values that Lean checks.

usage: lean_bands.py

The series of this script go to ../series, the values to
../values/lean_bands.json and the theorems to
spec/XtractSpec/Records/Bands.lean. Each series is stored in decimal, as a
prefix and a cycle that follows it a number of times, and the features are
those of the doubles nearest its values, which is what the library is given:
the theorems state each double as a fraction. A theorem says of each expected
value of a record that it is the value of the feature's definition at its
place, or within half a unit in its last place of it. This script only
proposes the values; run `lake build` in spec to have them checked.

`subbands` reduces each band with one of four features. With its default
arguments, the mean of four linear bands from the second element, it has a
record at each series of positive values that lean_series.py writes: the
record that varies nothing, one at 4096 values, one of a constant and one at
each level. The series of this script are short. One has sixteen multiples
of 1/4, with a record at the default arguments, one for each other feature
but the root mean square, one of a single band, one from the first element
and one from the third, and one of four octave bands, the last of which ends
with the series. Its first five values are the least count that the default
arguments accept. Two have twelve multiples of 1/4: the mean of five linear
bands of two elements, which leaves the first and the last element in no
band, and the highest value and the mean of four octave bands, the last of
which would end after the series and is zero. Two repeat eight values
between 0.05 and 0.9, 1000 values in all: the sum of nine octave bands from
the fourth element, the last of which is zero, and the root mean square of
the four linear bands of 249 elements.
"""

import json
from fractions import Fraction

from certificates import ROOT, Certificates, adds_exactly, mean_is_exact, stated_roots
from lean_series import CONSTANT, LARGE, POSITIVE, SCALED_DOWN, SCALED_UP
from lean_series import SERIES as SHARED

LINEAR, OCTAVE = 1, 0
SIXTEEN = "sixteen_quarters"
FIVE = "five_quarters"
IN_FIVE_BANDS = "twelve_quarters_in_five_bands"
IN_OCTAVES = "twelve_quarters_in_octaves"
LONG_IN_OCTAVES = "tenths_in_octaves_cycle"
LONG_IN_FOUR_BANDS = "tenths_in_four_bands_cycle"
QUARTERS = ["2.75", "1.25", "3.25", "5.25", "0.5", "0.75", "4.5", "1", "3", "2.5", "0.25", "2.25"]
QUARTERS += ["4.25", "3.5", "5", "1.75"]
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SIXTEEN: (QUARTERS, [], 0),
    FIVE: (QUARTERS[:5], [], 0),
    IN_FIVE_BANDS: (["0.5", "2.25", "1.75", "3.5", "0.75", "4", "1.25", "2", "0.25", "5", "1.5", "2.75"], [], 0),
    IN_OCTAVES: (["3", "0.75", "2.5", "1", "0.25", "4.5", "1.75", "2", "6", "0.5", "3.25", "1.5"], [], 0),
    LONG_IN_OCTAVES: ([], ["0.3", "0.8", "0.1", "0.5", "0.9", "0.2", "0.6", "0.05"], 125),
    LONG_IN_FOUR_BANDS: ([], ["0.7", "0.2", "0.9", "0.05", "0.4", "0.6", "0.1", "0.3"], 125),
}
DEFINITION = {"mean": "mean", "highest_value": "highestValue", "sum": "sum", "rms_amplitude": "rmsAmplitude"}
# The default arguments: the feature of a band, the count of the bands, the
# scale and the start
DEFAULTS = ("mean", 4, LINEAR, 1)
# What a record at a series of lean_series.py varies, with the default
# arguments
VARIATIONS = {
    POSITIVE: "nothing",
    LARGE: "count_large",
    CONSTANT: "constant",
    SCALED_UP: "level_up",
    SCALED_DOWN: "level_down",
}
# The records with one argument off its default: the name of the argument,
# the series, the arguments, and what the name of the theorem ends with
# where the series has another record
SETTINGS = [
    ("feature", SIXTEEN, ("highest_value", 4, LINEAR, 1), "highest_value"),
    ("feature", SIXTEEN, ("sum", 4, LINEAR, 1), "sum"),
    ("feature", LONG_IN_FOUR_BANDS, ("rms_amplitude", 4, LINEAR, 1), None),
    ("bands", SIXTEEN, ("mean", 1, LINEAR, 1), "in_one_band"),
    ("bands", IN_FIVE_BANDS, ("mean", 5, LINEAR, 1), None),
    ("scale", IN_OCTAVES, ("mean", 4, OCTAVE, 1), "mean"),
    ("start", SIXTEEN, ("mean", 4, LINEAR, 0), "from_the_first"),
    ("start", SIXTEEN, ("mean", 4, LINEAR, 2), "from_the_third"),
]
# The records with more than one argument off its default
COMBINED = [(IN_OCTAVES, ("highest_value", 4, OCTAVE, 1)), (LONG_IN_OCTAVES, ("sum", 9, OCTAVE, 3))]


def layout(count, bands, scale, start):
    """The first element and the count of the elements of each band."""
    if scale == LINEAR:
        width = (count - start) // bands
        return [(start + b * width, width) for b in range(bands)]
    return [(2**b * start, 2**b * start) for b in range(bands)]


def bands_of(xs, count, scale, start):
    """The elements of each band, none for a band that ends after the
    series."""
    placed = layout(len(xs), count, scale, start)
    return [xs[first : first + width] if first + width <= len(xs) else [] for first, width in placed]


def record(out, number, series, xs, arguments=DEFAULTS, suffix=None):
    """Adds the record of the feature at the series with the arguments.
    `suffix` ends the name of its theorem where the series has another
    record. The roundings of a band are relative to its own value, and so
    count against the largest value of a band."""
    feature, count, scale, start = arguments
    bands = bands_of(xs, count, scale, start)
    kept = [band for band in bands if band]
    widest = max(len(band) for band in kept)
    shape = f"linearBands {series}.length {count} {start}" if scale == LINEAR else f"octaveBands {count} {start}"
    call = f"subbands {DEFINITION[feature]} ({series}.map (↑) : List ℝ) ({shape})"
    given = {"feature": number[feature], "bands": count, "scale": scale, "start": start}
    name = f"subbands_{series}_{suffix}" if suffix else None

    if feature == "rms_amplitude":
        squares = [sum(x**2 for x in band) / len(band) if band else Fraction(0) for band in bands]
        if all(mean_is_exact([x**2 for x in band]) for band in kept):
            roundings, reason = 0, (
                "the squares of the values of every band add without rounding in any order, and their sum over the "
                "count of the band is a double, which its product with the reciprocal of the count rounds to as well"
            )
            if any(stated_roots(squares)[1]):
                roundings, reason = 1, f"the square root; {reason}"
        else:
            roundings, reason = widest + 2, (
                "of the widest band, of w values, the square of every value; the w - 1 additions, in any order; "
                "the division; the square root"
            )
        assert name is None
        out.roots("subbands", series, call, "subbands_rmsAmplitude_cast _ _", squares, roundings, reason, given)
        return

    if feature == "mean":
        results = [sum(band) / len(band) if band else Fraction(0) for band in bands]
        if all(mean_is_exact(band) for band in kept):
            roundings, reason = 0, (
                "the values of every band add without rounding in any order, and their sum over the count of the "
                "band is a double, which its product with the reciprocal of the count rounds to as well"
            )
        else:
            roundings, reason = widest + 1, (
                "of the widest band, of w values, the w - 1 additions of values of one sign, in any order; the "
                "division, or a reciprocal and a multiplication"
            )
    elif feature == "highest_value":
        results = [max(band) if band else Fraction(0) for band in bands]
        roundings, reason = 0, "the result of a band is one of its values, and of a band that is left out, 0"
    else:
        results = [sum(band, Fraction(0)) for band in bands]
        if all(adds_exactly(band) for band in kept):
            roundings, reason = 0, "the values of every band add without rounding in any order"
        else:
            roundings, reason = widest - 1, (
                "of the widest band, of w values, the w - 1 additions of values of one sign, in any order"
            )
    # A result at the place of another band's would not pass
    assert series not in (SIXTEEN, FIVE) or len(set(results)) == count
    lemma = f"subbands_cast {DEFINITION[feature]} {DEFINITION[feature]} {DEFINITION[feature]}_cast _ _"
    out.vector("subbands", series, call, lemma, results, roundings, reason, given, name)


def main():
    out = Certificates()
    features = json.loads((ROOT / "src" / "features.json").read_text(encoding="utf-8"))["features"]
    number = {feature["name"]: index for index, feature in enumerate(features)}
    doubles = {series: out.series(series, *SERIES[series]) for series in SERIES}
    # The bound on a sum holds for terms of one sign
    assert all(x > 0 for xs in doubles.values() for x in xs)
    quarters = (SIXTEEN, FIVE, IN_FIVE_BANDS, IN_OCTAVES)
    assert all((4 * x).denominator == 1 for series in quarters for x in doubles[series])

    for series, varies in VARIATIONS.items():
        xs = out.shared(series, *SHARED[series])
        assert all(x > 0 for x in xs)
        with out.varying(varies):
            record(out, number, series, xs)
    with out.varying("count_least"):
        record(out, number, FIVE, doubles[FIVE])
    with out.varying("count_small"):
        record(out, number, SIXTEEN, doubles[SIXTEEN])

    # The last of the four octave bands ends with the series
    octaves = bands_of(doubles[SIXTEEN], 4, OCTAVE, 1)
    assert all(octaves) and sum(len(band) for band in octaves) + 1 == len(doubles[SIXTEEN])
    with out.varying("threshold"):
        record(out, number, SIXTEEN, doubles[SIXTEEN], ("mean", 4, OCTAVE, 1), "in_octaves")

    for setting, series, arguments, suffix in SETTINGS:
        with out.varying("setting", setting):
            record(out, number, series, doubles[series], arguments, suffix)
    for series, arguments in COMBINED:
        with out.varying(None):
            record(out, number, series, doubles[series], arguments)
    # Elements at both ends of the series are in no band
    first, width = layout(12, 5, LINEAR, 1)[-1]
    assert first + width < 12
    # The last band alone would end after the series
    for series, (_, count, scale, start) in COMBINED:
        inside = [bool(band) for band in bands_of(doubles[series], count, scale, start)]
        assert inside == [True] * (count - 1) + [False]

    out.store("bands", "Bands", ["Bands"], "the features of the bands of a series")


if __name__ == "__main__":
    main()
