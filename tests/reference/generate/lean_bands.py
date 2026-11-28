# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes four series, a feature of each band of each, and a theorem for
every list of those values that Lean checks.

usage: lean_bands.py

The series go to ../series, the values to ../values/lean_bands.json and the
theorems to spec/XtractSpec/Records/Bands.lean. Each series is stored in
decimal, as a prefix and a cycle that follows it a number of times, and the
features are those of the doubles nearest its values, which is what the
library is given: the theorems state each double as a fraction. A theorem
says of each expected value of a record that it is the value of the feature's
definition at its place, or within half a unit in its last place of it. This
script only proposes the values; run `lake build` in spec to have them
checked.

`subbands` reduces each band with one of four features, and there is a
record for each. The two short series have twelve multiples of 1/4: the mean
of five linear bands of two elements from the second element, which leaves
the first and the last element in no band, and the highest value of four
octave bands from the second element, the last of which would end after the
series and is zero. The two long series repeat eight values between 0.05 and
0.9, 1000 values in all: the sum of nine octave bands from the fourth
element, the last of which is zero, and the root mean square of the four
linear bands of 249 elements that the default arguments give.
"""

import json
from fractions import Fraction

from certificates import ROOT, Certificates

LINEAR, OCTAVE = 1, 0
# A series is a prefix, then a cycle taken a number of times, and with it
# the feature of a band, the count of the bands, the scale and the start
SERIES = {
    "twelve_quarters_in_five_bands": (
        (["0.5", "2.25", "1.75", "3.5", "0.75", "4", "1.25", "2", "0.25", "5", "1.5", "2.75"], [], 0),
        ("mean", 5, LINEAR, 1),
    ),
    "twelve_quarters_in_octaves": (
        (["3", "0.75", "2.5", "1", "0.25", "4.5", "1.75", "2", "6", "0.5", "3.25", "1.5"], [], 0),
        ("highest_value", 4, OCTAVE, 1),
    ),
    "tenths_in_octaves_cycle": (
        ([], ["0.3", "0.8", "0.1", "0.5", "0.9", "0.2", "0.6", "0.05"], 125),
        ("sum", 9, OCTAVE, 3),
    ),
    "tenths_in_four_bands_cycle": (
        ([], ["0.7", "0.2", "0.9", "0.05", "0.4", "0.6", "0.1", "0.3"], 125),
        ("rms_amplitude", 4, LINEAR, 1),
    ),
}
DEFINITION = {"mean": "mean", "highest_value": "highestValue", "sum": "sum", "rms_amplitude": "rmsAmplitude"}


def layout(count, bands, scale, start):
    """The first element and the count of the elements of each band."""
    if scale == LINEAR:
        width = (count - start) // bands
        return [(start + b * width, width) for b in range(bands)]
    return [(2**b * start, 2**b * start) for b in range(bands)]


def main():
    out = Certificates()
    features = json.loads((ROOT / "src" / "features.json").read_text(encoding="utf-8"))["features"]
    number = {feature["name"]: index for index, feature in enumerate(features)}

    for series, ((prefix, cycle, repeats), (feature, count, scale, start)) in SERIES.items():
        xs = out.series(series, prefix, cycle, repeats)
        n = len(xs)
        exact = n < 20
        # The bound on a sum holds for terms of one sign
        assert all(x > 0 for x in xs)
        assert not exact or all((4 * x).denominator == 1 for x in xs)
        bands = layout(n, count, scale, start)
        inside = [first + width <= n for first, width in bands]
        elements = [xs[first : first + width] if within else [] for (first, width), within in zip(bands, inside)]
        widest = max(len(band) for band in elements)
        if scale == OCTAVE:
            # The last band alone would end after the series
            assert inside == [True] * (count - 1) + [False]
            shape = f"octaveBands {count} {start}"
        else:
            # Elements at both ends of the series are in no band
            assert all(inside) and start > 0 and bands[-1][0] + bands[-1][1] < n
            shape = f"linearBands {series}.length {count} {start}"
        call = f"subbands {DEFINITION[feature]} ({series}.map (↑) : List ℝ) ({shape})"
        arguments = {"feature": number[feature], "bands": count, "scale": scale, "start": start}

        if feature == "rms_amplitude":
            out.roots(
                "subbands",
                series,
                call,
                "subbands_rmsAmplitude_cast _ _",
                [sum(x**2 for x in band) / len(band) for band in elements],
                widest + 2,
                "of a band of w values, the square of every value; the w - 1 additions, in any order; the "
                "division; the square root",
                arguments,
            )
            continue

        if feature == "mean":
            results = [sum(band) / len(band) for band in elements]
            # The bands have different means
            assert widest == 2 and len(set(results)) == count
            roundings, reason = 0, "every value is a multiple of 1/4, so each addition and the halving are exact"
        elif feature == "highest_value":
            results = [max(band) if band else Fraction(0) for band in elements]
            # The bands have different highest values
            assert len(set(results)) == count
            roundings, reason = 0, "the result of a band is one of its values, and of a band that is left out, 0"
        else:
            results = [sum(band, Fraction(0)) for band in elements]
            roundings = widest - 1
            reason = (
                "of the widest band, of w values, the w - 1 additions of values of one sign, in any order; it "
                "has the largest sum"
            )
            assert max(results) == sum(elements[-2])
        lemma = f"subbands_cast {DEFINITION[feature]} {DEFINITION[feature]} {DEFINITION[feature]}_cast _ _"
        out.vector("subbands", series, call, lemma, results, roundings, reason, arguments)

    out.store("bands", "Bands", ["Bands"], "the features of the bands of a series")


if __name__ == "__main__":
    main()
