# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes three streams, the last values that a state of a given capacity
holds after each of them and after each series that several features share,
and a theorem for each that Lean checks.

usage: lean_stream.py

The streams go to ../series, the values to ../values/lean_stream.json and
the theorems to spec/XtractSpec/Records/Stream.lean. Each stream is stored
in decimal, and the feature is given the doubles nearest its values one a
call, with one state built for the capacity that the record gives: the
theorems state each double as a fraction. A theorem says of each expected
value of a record that it is the value of the feature's definition at its
place after the last call. This script only proposes the values; run `lake
build` in spec to have them checked.

The feature has a record at each series that lean_series.py writes for data
of any sign, given as a stream to a state with a capacity of 100, which
neither count of values is a multiple of: the record that varies nothing,
one at 4096 values, one of both signs, one of a constant, which gives its
one expected value with its count, and one at each level, which gives the
power of two that the expected values of the first record are each times.
The series of one value is given to a state with a capacity of 1, the least.

The first stream of this script has fewer values than the capacity, so the
result begins with zeros. The second has more than twice the capacity, so
every place of the library's buffer has been written over. The third is
given to a state with a capacity of 1, whose result is the value of the
last call.
"""

from fractions import Fraction

from certificates import DECIDE, Certificates
from lean_series import CONSTANT, LARGE, ONE_VALUE, POSITIVE, SCALE, SCALED_DOWN, SCALED_UP, SIGNED
from lean_series import SERIES as SHARED

# A stream and the capacity of the state it is given to
STREAMS = {
    "stream_of_3_values": (["2.5", "-1", "0.1"], 5),
    "stream_of_11_values": (["0.3", "-0.7", "1.5", "0", "-2.25", "0.9", "4", "-0.05", "0.6", "-3", "0.2"], 4),
    "stream_of_2_values": (["0.7", "-0.4"], 1),
}
# The capacity of the state that a series of lean_series.py is given to
CAPACITY = 100
# What a record at a series of lean_series.py varies
VARIATIONS = {POSITIVE: "nothing", SIGNED: "sign", CONSTANT: "constant", LARGE: "count_large"}
LEVELS = {SCALED_UP: ("level_up", Fraction(2**SCALE)), SCALED_DOWN: ("level_down", Fraction(1, 2**SCALE))}


def call(series, capacity):
    return f"lastN {capacity} ({series}.map (↑) : List ℝ)"


def last(out, series, stream, capacity, **form):
    """Adds the record of the last values of the stream that a state of the
    capacity holds. The theorem of a stream that fills the state takes them
    as the stream less the values before them."""
    padded = [Fraction(0)] * capacity + stream
    results = padded[len(padded) - capacity :]
    out.vector(
        "last_n",
        series,
        call(series, capacity),
        f"lastN_cast_drop _ _ {DECIDE}" if capacity <= len(stream) else "lastN_cast _ _",
        results,
        0,
        "each element of the result is a value given or 0",
        {"state": {"built_by": "last_n_state_new", "parameters": {"capacity": capacity}}},
        **form,
    )


def main():
    out = Certificates()

    for series, varies in VARIATIONS.items():
        stream = out.shared(series, *SHARED[series])
        assert len(stream) > 2 * CAPACITY and len(stream) % CAPACITY
        with out.varying(varies):
            last(out, series, stream, CAPACITY, repeated=series == CONSTANT, named=series == POSITIVE)
    for series, (varies, level) in LEVELS.items():
        out.shared(series, *SHARED[series])
        with out.varying(varies):
            out.level(
                "last_n",
                series,
                call(series, CAPACITY),
                "lastN_level",
                f"last_n_{POSITIVE}",
                level,
                1,
                {"state": {"built_by": "last_n_state_new", "parameters": {"capacity": CAPACITY}}},
            )
    with out.varying("count_least"):
        last(out, ONE_VALUE, out.shared(ONE_VALUE, *SHARED[ONE_VALUE]), 1)

    for series, (values, capacity) in STREAMS.items():
        stream = out.series(series, values, [], 0)
        assert (len(stream) < capacity) == (series == "stream_of_3_values")
        assert len(stream) <= 2 * capacity or len(set(stream)) == len(stream)
        with out.varying("count_small"):
            last(out, series, stream, capacity)

    out.store("stream", "Stream", ["Stream"], "the last values of a stream")


if __name__ == "__main__":
    main()
