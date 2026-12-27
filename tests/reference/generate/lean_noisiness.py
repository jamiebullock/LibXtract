# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes spectra, the noisiness of each and of spectra that several features
share, and a theorem for every one of those values that Lean checks.

usage: lean_noisiness.py

The series of this script go to ../series, the values to
../values/lean_noisiness.json and the theorems to
spec/XtractSpec/Records/Noisiness.lean. A series is the powers of the
elements of a spectrum and then their frequencies. It is stored in decimal,
and the noisiness is that of the doubles nearest its values, which is what
the library is given: the theorems state each double as a fraction. A theorem
says that an expected value is the value of the feature's definition, or
within half a unit in its last place of it. This script only proposes the
values; run `lake build` in spec to have them checked.

The feature has a record at each spectrum that lean_series.py writes: the
record that varies nothing, at 512 bins, one at 2048 bins, one at each
level, one at a flat spectrum, whose noisiness is 1, and one at a single
bin, which no harmonic takes. Those at 512 and 2048 bins take a fundamental
of 440, which gives each harmonic several bins and leaves a dip between the
peak regions of every two harmonics, and the default threshold and
half-width.

The first spectrum of this script has sixteen elements 10 apart. Against a
fundamental of 70 it has a peak region between two dips and one that reaches
its end. Against a fundamental of 50 it has a record at a half-width of 0,
where each peak is a region, one at 1, where the last region reaches its
end, and one at 3, where the regions join and reach its end. The second has 20 elements in decimal and a
fundamental that no element is a multiple of. At a threshold of 0.25 each of
its two harmonics takes the largest element within the threshold, which is
not the nearest, at a threshold of 0 the nearest, and at a threshold of 1
the largest of all its elements. The third has eight elements and states
each limit of a harmonic: at a threshold of 0.25, its first harmonic has two
elements that are equally large and 0.25 of the fundamental from it, and
takes the lower, and the element nearest its second is half the distance to
the next from it.
"""

import math
from fractions import Fraction

from certificates import ROUNDING, UNLIMITED, Carried, Certificates, cast
from lean_series import FLAT_SPECTRUM, LARGE_SPECTRUM, ONE_BIN, SPECTRUM, SPECTRUM_DOWN, SPECTRUM_UP
from lean_series import SERIES as SHARED

SHORT = "sixteen_powers_10_apart"
LONG = "twenty_powers_in_decimal"
LIMITS = "eight_powers_at_the_limits_of_a_harmonic"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (
        ["1", "1", "1", "1", "3", "100", "3", "2", "4", "4", "50", "4", "5", "7", "2", "20"]
        + [str(10 * n) for n in range(16)],
        [],
        0,
    ),
    LONG: (
        ["0.3", "0.8", "0.1", "0.5", "0.95", "0.2", "0.6", "0.05", "0.7", "0.3"]
        + ["0.8", "0.9", "0.5", "0.15", "0.2", "0.6", "0.05", "0.3", "0.8", "0.1"]
        + [f"{n * 5 / 100:.2f}" for n in range(20)],
        [],
        0,
    ),
    LIMITS: (["1", "2", "9", "5", "9", "3", "1", "6"] + ["0", "100", "150", "200", "250", "300", "325", "375"], [], 0),
}
DEFAULT_THRESHOLD = 0.1
DEFAULT_HALF_WIDTH = 2
# The fundamental of the spectra of lean_series.py at 512 and 2048 bins and
# of the single bin, and what the record at each varies
FUNDAMENTAL = 440.0
OF_ONE_BIN = 80.0
VARIATIONS = {
    SPECTRUM: "nothing",
    LARGE_SPECTRUM: "count_large",
    SPECTRUM_UP: "level_up",
    SPECTRUM_DOWN: "level_down",
    FLAT_SPECTRUM: "constant",
}


def nearest_whole(ratio):
    """The whole number nearest the ratio, the higher of two equally near."""
    return math.floor(Fraction(ratio) + Fraction(1, 2))


def chosen(powers, frequencies, fundamental, threshold):
    """The peak of each harmonic that lies among the elements, by the
    library's operations in its order on numbers of the type of the powers,
    and every pair of values that a comparison on the way tells apart."""
    count = len(powers)
    ratios = [frequency / fundamental for frequency in frequencies]
    numbers = [nearest_whole(ratio) for ratio in ratios]
    compared = []
    peaks = []
    for h in sorted({number for number in numbers if number >= 1}):
        members = [n for n in range(count) if numbers[n] == h]
        distances = {n: abs(frequencies[n] - h * fundamental) for n in members}
        nearest = min(members, key=lambda n: distances[n])
        compared += [(distances[nearest], distances[n]) for n in members if n != nearest]
        if count < 2:
            spacing = 0
        elif (h * fundamental < frequencies[nearest] and nearest > 0) or nearest + 1 == count:
            spacing = frequencies[nearest] - frequencies[nearest - 1]
        else:
            spacing = frequencies[nearest + 1] - frequencies[nearest]
        compared.append((distances[nearest], spacing / 2))
        if distances[nearest] > spacing / 2:
            continue
        compared += [(abs(h - ratios[n]), threshold) for n in members]
        within = [n for n in members if abs(h - ratios[n]) <= threshold]
        best = within[0] if within else nearest
        for n in within[1:]:
            if powers[n] > powers[best]:
                best = n
        peaks.append(best)
    return numbers, peaks, compared


def runs_of(powers, peaks, half_width):
    """The runs of the spectrum: for each, whether its elements are in a
    peak region, and their powers."""
    runs = []
    for n, power in enumerate(powers):
        in_a_region = any(abs(n - peak) <= half_width for peak in peaks)
        if runs and runs[-1][0] == in_a_region:
            runs[-1][1].append(power)
        else:
            runs.append((in_a_region, [power]))
    return runs


def defined(powers, runs):
    """The noisiness by its definition."""
    means = [None if in_a_region else sum(run) / len(run) for in_a_region, run in runs]
    noise = Fraction(0)
    for i, (in_a_region, run) in enumerate(runs):
        if not in_a_region:
            noise += sum(run)
            continue
        beside = [means[j] for j in (i - 1, i + 1) if 0 <= j < len(runs)]
        # The library gives no result when every element is in a peak region
        assert beside
        noise += len(run) * sum(beside) / len(beside)
    return noise / sum(powers)


def as_the_library(powers, peaks, half_width):
    """The noisiness by the library's operations in its order, on values
    that carry the rounding of each."""
    count = len(powers)
    total = Carried(0)
    for power in powers:
        total = total + power
    state = {"noise": Carried(0), "below": None}

    def up_to_dip(start, end, regions):
        dip = Carried(0)
        for n in range(start, end):
            dip = dip + powers[n]
        mean = dip / (end - start)
        estimate = mean if state["below"] is None else (state["below"] + mean) / 2
        state["below"] = mean
        state["noise"] = state["noise"] + (dip + regions * estimate)

    run_from = run_end = 0
    for peak in peaks:
        start = max(peak - half_width, 0)
        if start > run_end:
            up_to_dip(run_end, start, run_end - run_from)
            run_from = start
        run_end = min(peak + half_width + 1, count)
    if run_end < count:
        up_to_dip(run_end, count, run_end - run_from)
    else:
        state["noise"] = state["noise"] + (run_end - run_from) * state["below"]
    return state["noise"] / total


def data(series):
    return f"({series}.map (↑) : List ℝ)"


def noisiness(out, series, xs, fundamental, threshold, half_width, name=None):
    """Adds the record of the noisiness of the spectrum. Returns the peaks
    of its harmonics, its runs, each as whether it is of peak regions and
    its length, its value, and whether the library's arithmetic is exact."""
    half = len(xs) // 2
    powers, frequencies = xs[:half], xs[half:]
    fundamental, threshold = Fraction(fundamental), Fraction(threshold)
    # The library is given frequencies that ascend from zero or above, and powers
    assert frequencies[0] >= 0 and all(a < b for a, b in zip(frequencies, frequencies[1:]))
    assert all(power >= 0 for power in powers)
    numbers, peaks, compared = chosen(powers, frequencies, fundamental, threshold)
    in_doubles = chosen(
        [float(power) for power in powers],
        [float(frequency) for frequency in frequencies],
        float(fundamental),
        float(threshold),
    )
    assert in_doubles[:2] == (numbers, peaks)
    ratios = [frequency / fundamental for frequency in frequencies]
    # Whether every value that the library compares is the exact one
    compares_exactly = all(
        Fraction(a) == c and Fraction(b) == d for (a, b), (c, d) in zip(in_doubles[2], compared)
    ) and all(Fraction(float(ratio)) == ratio for ratio in ratios)
    if not compares_exactly:
        # No two values that the library compares are within eight roundings of each other
        assert all(abs(a - b) > 8 * ROUNDING * max(abs(a), abs(b)) for a, b in compared)
        halves = [ratio + Fraction(1, 2) for ratio in ratios]
        assert all(abs(ratio - round(ratio)) > 8 * ROUNDING * ratio for ratio in halves)

    runs = runs_of(powers, peaks, half_width)
    value = defined(powers, runs)
    carried = as_the_library([Carried(power) for power in powers], peaks, half_width)
    assert carried.exact == value
    roundings = math.ceil(carried.bound / (ROUNDING * value))
    if compares_exactly:
        chooses = "every value that the library compares is the exact one, and "
    else:
        chooses = (
            "no two values that the library compares are within eight roundings of each other, so it places every "
            "peak as the definition does; "
        )
    if roundings == 0:
        moved = "the exact result of each of its operations is a double"
    else:
        moved = (
            "the rounding of each of its additions, products and divisions, carried through its expressions from "
            f"the exact values, moves the result by at most {roundings} times its rounding"
        )
    shared = series in SHARED
    out.rational(
        "noisiness",
        series,
        f"noisiness {data(series)} {cast(fundamental)} {cast(threshold)} {half_width}",
        # The definition takes each element by its index, which the walk of a long spectrum does not
        "noisiness_cast_walked _ _ _ _ (by decide +kernel)" if shared else "noisiness_cast _ _ _ _",
        value,
        roundings,
        chooses + moved,
        {"fundamental": float(fundamental), "threshold": float(threshold), "half_width": half_width},
        name=name,
        limit=UNLIMITED if half > 512 else "",
    )
    exact = compares_exactly and roundings == 0
    return peaks, [(in_a_region, len(run)) for in_a_region, run in runs], value, exact


def main():
    out = Certificates()

    for series, varies in VARIATIONS.items():
        xs = out.shared(series, *SHARED[series])
        with out.varying(varies):
            peaks, runs, value, exact = noisiness(
                out, series, xs, FUNDAMENTAL, DEFAULT_THRESHOLD, DEFAULT_HALF_WIDTH
            )
        # Every harmonic has a peak, and a dip lies between the peak regions of every two
        assert len(peaks) == 50 and sum(in_a_region for in_a_region, length in runs) == 50
        assert not exact and (value == 1) == (series == FLAT_SPECTRUM)
    with out.varying("count_least"):
        xs = out.shared(ONE_BIN, *SHARED[ONE_BIN])
        of_one_bin = noisiness(out, ONE_BIN, xs, OF_ONE_BIN, DEFAULT_THRESHOLD, DEFAULT_HALF_WIDTH)
        # The bin is a quarter of the fundamental above the first harmonic, which does not lie at it
        assert of_one_bin == ([], [(False, 1)], 1, True) and xs[1] == Fraction(5, 4) * Fraction(OF_ONE_BIN)

    doubles = {series: out.series(series, *of) for series, of in SERIES.items()}

    with out.varying("count_small"):
        peaks, runs, value, exact = noisiness(out, SHORT, doubles[SHORT], 70, DEFAULT_THRESHOLD, DEFAULT_HALF_WIDTH)
        # A peak region lies between two dips, and one reaches the end of the spectrum
        assert peaks == [7, 14] and runs == [(False, 5), (True, 5), (False, 2), (True, 4)] and not exact
    with out.varying("setting", "half_width"):
        peaks, runs, value, exact = noisiness(
            out, SHORT, doubles[SHORT], 50, DEFAULT_THRESHOLD, 0, f"noisiness_{SHORT}_at_a_half_width_of_0"
        )
        # Each peak is a region
        assert peaks == [5, 10, 15] and [length for in_a_region, length in runs if in_a_region] == [1, 1, 1]
        apart = runs
        peaks, runs, value, exact = noisiness(
            out, SHORT, doubles[SHORT], 50, DEFAULT_THRESHOLD, 1, f"noisiness_{SHORT}_at_a_half_width_of_1"
        )
        assert runs != apart and runs[-1] == (True, 2) and len(runs) == 6 and value == Fraction(107, 416)
        peaks, runs, value, exact = noisiness(
            out, SHORT, doubles[SHORT], 50, DEFAULT_THRESHOLD, 3, f"noisiness_{SHORT}_at_a_half_width_of_3"
        )
        # The regions join, and the run has a dip below it and none above
        assert runs == [(False, 2), (True, 14)] and value == Fraction(1, 13)
    with out.varying("setting", "threshold"):
        fundamental = 0.337
        peaks, runs, value, exact = noisiness(out, LONG, doubles[LONG], fundamental, 0.25, DEFAULT_HALF_WIDTH)
        assert peaks == [8, 15] and not exact
        within = peaks
        peaks, runs, value, exact = noisiness(
            out, LONG, doubles[LONG], fundamental, 0, DEFAULT_HALF_WIDTH, f"noisiness_{LONG}_at_a_threshold_of_0"
        )
        # No element is within the threshold, and each harmonic takes the element nearest it
        assert peaks == [7, 13] and all(doubles[LONG][a] > doubles[LONG][b] for a, b in zip(within, peaks))
        peaks, runs, value, exact = noisiness(
            out, LONG, doubles[LONG], fundamental, 1, DEFAULT_HALF_WIDTH, f"noisiness_{LONG}_at_a_threshold_of_1"
        )
        # Every element of a harmonic is within the threshold
        assert peaks == [4, 11]
    with out.varying("threshold"):
        xs = doubles[LIMITS]
        half = len(xs) // 2
        fundamental, threshold = Fraction(200), Fraction(1, 4)
        peaks, runs, value, exact = noisiness(out, LIMITS, xs, fundamental, threshold, 0)
        frequencies = xs[half:]
        assert peaks == [2, 7] and value == Fraction(19, 24)
        # Two elements of the first harmonic are at the threshold from it and equally large
        assert [abs(1 - frequencies[n] / fundamental) for n in (2, 4)] == [threshold] * 2 and xs[2] == xs[4] > xs[3]
        # The last element is the nearest to the second harmonic, and half the distance to the next from it
        assert 2 * fundamental - frequencies[7] == (frequencies[7] - frequencies[6]) / 2

    out.store("noisiness", "Noisiness", ["Noisiness"], "the noisiness of a spectrum")


if __name__ == "__main__":
    main()
