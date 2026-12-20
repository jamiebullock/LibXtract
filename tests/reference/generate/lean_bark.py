# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes spectra, the Bark coefficients of each for the band limits of a
transform size and a sample rate, and a theorem for each that Lean checks.

usage: lean_bark.py

The spectra of this script go to ../series, the values to
../values/lean_bark.json and the theorems to
spec/XtractSpec/Records/Bark.lean. Each spectrum is stored in decimal, as a
prefix and a cycle that follows it a number of times, and the coefficients
are the sums of the doubles nearest its values, which is what the library is
given: the theorems state each double as a fraction. A record gives the
transform size and the sample rate, and the test has the library build the
band limits from them. A theorem says of each expected value of a record
that it is the value of the feature's definition at its place, or within
half a unit in its last place of it. This script only proposes the values;
run `lake build` in spec to have them checked.

The feature has a record at each series of positive values that
lean_series.py writes, taken as the bins of a transform of twice their count
at 44100 Hz: the record that varies nothing, one at 4096 bins, one of a
constant, one at each level, and one of a single bin, where every band but
one is empty. The spectra of this script are short. The first has the 32
bins of a transform of 64 points at 44100 Hz, where the first four bands
start at bin 0 and three of them are empty. The second has the same count at
12800 Hz, where the edges of nine bands are half way between two bins and
the last six bands start past the last bin: it states the threshold of a
limit. The third has the 256 bins of a transform of 512 points at 44100 Hz.

A limit is the floor of a quotient, a product and a sum that the library
rounds. Each is carried with its bound, and the script asserts that the
bound leaves the floor as it is.
"""

import math
from fractions import Fraction

from certificates import DECIDE, Carried, Certificates, adds_exactly, cast
from lean_series import CONSTANT, LARGE, ONE_VALUE, POSITIVE, SCALED_DOWN, SCALED_UP
from lean_series import SERIES as SHARED

# The lower edge of each band in hertz, as xtract_init_bark() has them
EDGES = [0, 100, 200, 300, 400, 510, 630, 770, 920, 1080, 1270, 1480, 1720, 2000, 2320, 2700, 3150]
EDGES += [3700, 4400, 5300, 6400, 7700, 9500, 12000, 15500, 20500]

SHORT = "thirty_two_bins_at_44100_hz"
HALVES = "thirty_two_bins_at_12800_hz"
LONG = "bins_cycle_of_256_at_44100_hz"
# A spectrum is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (
        ["0.6", "1.9", "0.25", "3.1", "0.8", "2.4", "0.05", "1.3", "0.7", "2.2", "0.45", "1.6", "0.9", "0.15", "2.8"]
        + ["1.1", "0.35", "1.7", "0.55", "2.6", "0.2", "1.4", "0.95", "0.65", "3.3", "0.4", "1.2", "0.85", "2.1"]
        + ["0.3", "1.5", "0.75"],
        [],
        0,
    ),
    HALVES: (
        ["1.4", "0.2", "2.7", "0.9", "0.35", "1.8", "0.6", "3.2", "0.15", "1.1", "0.75", "2.3", "0.5", "1.6", "0.05"]
        + ["2.9", "0.85", "1.3", "0.4", "2", "0.65", "1.7", "0.25", "3.4", "0.95", "1.2", "0.55", "2.5", "0.1"]
        + ["1.9", "0.7", "0.45"],
        [],
        0,
    ),
    LONG: ([], ["0.4", "0.9", "0.05", "0.3", "0.7", "0.2", "0.6", "0.1"], 32),
}
# The transform size and the sample rate that the band limits are built for
BUILT_FOR = {SHORT: (64, "44100"), HALVES: (64, "12800"), LONG: (512, "44100")}
VARIES = {SHORT: "count_small", HALVES: "threshold", LONG: "count_small"}
# What a record at a series of lean_series.py varies, with the band limits
# of a transform of twice its count at this sample rate
RATE = "44100"
VARIATIONS = {
    POSITIVE: "nothing",
    LARGE: "count_large",
    CONSTANT: "constant",
    SCALED_UP: "level_up",
    SCALED_DOWN: "level_down",
    ONE_VALUE: "count_least",
}


def limits_for(size, rate):
    """The bin at which each band starts, and the count of the edges that
    are half way between two bins."""
    limits = []
    halves = 0
    for edge in EDGES:
        library = Carried(edge) / Carried(rate) * size + Fraction(1, 2)
        limit = math.floor(library.exact)
        assert limit <= library.exact - library.bound and library.exact + library.bound < limit + 1
        halves += library.exact == limit
        limits.append(limit)
    return limits, halves


def record(out, series, xs, size, rate):
    """Adds the record of the bins with the band limits of the transform
    size and the sample rate, and returns the limits and the count of the
    edges that are half way between two bins."""
    rate = Fraction(float(rate))
    assert len(xs) == size // 2
    # The bound on a sum holds for terms of one sign
    assert all(x > 0 for x in xs)
    limits, halves = limits_for(size, rate)
    ends = limits[1:] + [len(xs)]
    bands = [xs[first:last] for first, last in zip(limits, ends)]
    widest = max(len(band) for band in bands)
    if all(adds_exactly(band) for band in bands if band):
        roundings, reason = 0, "the coefficients of every band add without rounding in any order"
    else:
        roundings = widest - 1
        reason = f"the additions of the {widest} coefficients of the widest band, of one sign, after the first"
    out.vector(
        "bark_coefficients",
        series,
        f"barkCoefficients (barkLimits {size} {cast(rate)}) ({series}.map (↑) : List ℝ)",
        f"barkCoefficients_of_limits (limits := {limits}) _ {DECIDE}",
        [sum(band, Fraction(0)) for band in bands],
        roundings,
        reason,
        {"band_limits": {"built_by": "init_bark", "parameters": {"transform_size": size, "sample_rate": float(rate)}}},
    )
    return limits, halves


def main():
    out = Certificates()

    for series, varies in VARIATIONS.items():
        xs = out.shared(series, *SHARED[series])
        with out.varying(varies):
            limits, _ = record(out, series, xs, 2 * len(xs), RATE)
        # One band alone has the single bin
        assert (sum(limit == 0 for limit in limits) == 23) == (series == ONE_VALUE)
    for series, (prefix, cycle, repeats) in SERIES.items():
        xs = out.series(series, prefix, cycle, repeats)
        with out.varying(VARIES[series]):
            limits, halves = record(out, series, xs, *BUILT_FOR[series])
        assert (halves == 9 and sum(limit >= len(xs) for limit in limits) == 6) == (series == HALVES)
        assert (limits[:4] == [0, 0, 0, 0]) == (series == SHORT)

    out.store("bark", "Bark", ["Bark"], "the Bark coefficients of a spectrum")


if __name__ == "__main__":
    main()
