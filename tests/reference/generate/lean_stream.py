# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes three streams, the last values of each that a state of a given
capacity holds after the stream, and a theorem for each that Lean checks.

usage: lean_stream.py

The streams go to ../series, the values to ../values/lean_stream.json and
the theorems to spec/XtractSpec/Records/Stream.lean. Each stream is stored
in decimal, and the feature is given the doubles nearest its values one a
call, with one state built for the capacity that the record gives: the
theorems state each double as a fraction. A theorem says of each expected
value of a record that it is the value of the feature's definition at its
place after the last call. This script only proposes the values; run `lake
build` in spec to have them checked.

The first stream has fewer values than the capacity, so the result begins
with zeros. The second has more than twice the capacity, so every place of
the library's buffer has been written over. The third is given to a state
with a capacity of 1, whose result is the value of the last call.
"""

from fractions import Fraction

from certificates import Certificates

# A stream and the capacity of the state it is given to
STREAMS = {
    "stream_of_3_values": (["2.5", "-1", "0.1"], 5),
    "stream_of_11_values": (["0.3", "-0.7", "1.5", "0", "-2.25", "0.9", "4", "-0.05", "0.6", "-3", "0.2"], 4),
    "stream_of_2_values": (["0.7", "-0.4"], 1),
}


def main():
    out = Certificates()

    for series, (values, capacity) in STREAMS.items():
        stream = out.series(series, values, [], 0)
        padded = [Fraction(0)] * capacity + stream
        results = padded[len(padded) - capacity :]
        assert (len(stream) < capacity) == (series == "stream_of_3_values")
        assert len(stream) <= 2 * capacity or len(set(stream)) == len(stream)
        out.vector(
            "last_n",
            series,
            f"lastN {capacity} ({series}.map (↑) : List ℝ)",
            "lastN_cast _ _",
            results,
            0,
            "each element of the result is a value given or 0",
            {"state": {"capacity": capacity}},
        )

    out.store("stream", "Stream", ["Stream"], "the last values of a stream")


if __name__ == "__main__":
    main()
