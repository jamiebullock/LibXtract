# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes a power spectrum, the log energies that the mel filterbank of
each of three records passes of it, and a theorem for every list of those
values that Lean checks.

usage: lean_filterbank.py

The spectrum goes to ../series, the values to ../values/lean_filterbank.json
and the theorems to spec/XtractSpec/Records/Filterbank.lean. The spectrum is
stored in decimal, and the log energies are those of the doubles nearest its
values, which is what the library is given: the theorems state each
double as a fraction. A record gives the six numbers that xtract_init_mfcc
builds the filterbank from, and the test has the library build it. A theorem
says of each expected value of a record that it is within half a unit in its
last place of the value of the feature's definition at its place. This
script only proposes the values; run `lake build` in spec to have them
checked.

A point of the filterbank is 700 times one less than a root of a product of
powers of two rationals. The script writes two decimals of 40 places for
each root, whose powers the kernel compares with the product, and repeats
the arithmetic of `Filterbank.lean` that the kernel carries from those to
the bounds of each gain and energy, so that it can assert that the bounds of
every log energy are within half a unit of its expected double. The kernel
takes the logarithm of a fraction from the Taylor enclosures of degree 70 of
the logarithm of the fraction divided by 2 to a power k into the range from
1/2 to 2, and of the logarithm of 2 times k, each within twice 3 to the
power -70 of its value, which the script allows for.

Two records have the default settings for a transform of 64 points at
44100 Hz, one of each style: its bins are 689 Hz apart, so the first filter
passes no bin and takes the floor, 2 to the power -52 of the largest
energy. The third has six filters from 0 Hz to 8000 Hz at 16000 Hz, where
the first filter starts at bin 0.

The tolerance carries the library's expressions from the exact values: each
call of log and of exp is taken as within two units in the last place of its
value (an assumption: the largest known errors in table 3 of Gladman,
Innocente, Mather, Ozaki and Zimmermann, hal-03141101, are 0.577 units for
log and 1.50 for exp, and no library promises a bound). The script asserts
that every comparison the library makes, of a bin's frequency with a point
of a filter, of the largest energy with the others and of a log energy with
the floor, is decided by the bounds.
"""

import math
from decimal import ROUND_CEILING, ROUND_FLOOR, Decimal, localcontext
from fractions import Fraction

from certificates import DECIDE, ROUNDING, Bounds, Carried, Certificates, cast, exponential_of, lean, logarithm_of, pairs
from lean_dct import exact_cosines, library_cosine
from lean_fourier import stated_bounds, turn_tables

POWERS = "thirty_two_powers_for_the_mel_filterbank"
BINS_AT_44100 = "thirty_two_amplitudes_and_bins_at_44100_hz"
BINS_AT_16000 = "thirty_two_amplitudes_and_bins_at_16000_hz"
AMPLITUDES = [f"{((n * 13 + 4) % 19 + 1) / 20:.2f}" for n in range(32)]
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    POWERS: ([f"{((n * 29 + 7) % 37 + 2) / 10:.1f}" for n in range(32)], [], 0),
    BINS_AT_44100: (AMPLITUDES + [f"{44100 * k / 64}" for k in range(32)], [], 0),
    BINS_AT_16000: (AMPLITUDES + [f"{16000 * k / 64}" for k in range(32)], [], 0),
}
# The name of each record: its series, and the transform size, sample rate,
# style, lowest and highest frequency and count of filters of its filterbank
RECORDS = {
    "mel_spectrogram_of_equal_gain_at_44100_hz": (POWERS, 64, 44100, 0, 20, 20000, 13),
    "mel_spectrogram_of_equal_area_at_44100_hz": (POWERS, 64, 44100, 1, 20, 20000, 13),
    "mel_spectrogram_of_six_filters_at_16000_hz": (POWERS, 64, 16000, 1, 0, 8000, 6),
}
# The records of mfcc, as those of mel_spectrogram
CEPSTRA = {
    "mfcc_of_equal_gain_at_44100_hz": (POWERS, 64, 44100, 0, 20, 20000, 13),
    "mfcc_of_six_filters_at_16000_hz": (POWERS, 64, 16000, 1, 0, 8000, 6),
}
# The records of spectral_subband_centroids, as those of mel_spectrogram
SUBBANDS = {
    "spectral_subband_centroids_of_equal_gain_at_44100_hz": (BINS_AT_44100, 64, 44100, 0, 20, 20000, 13),
    "spectral_subband_centroids_of_six_filters_at_16000_hz": (BINS_AT_16000, 64, 16000, 1, 0, 8000, 6),
}
# The decimal places of the bounds of a root, and of each gain and energy
PLACES = 40
# The degree of the kernel's Taylor sums of a logarithm
LOG_DEGREE = 70
PAPER = "table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, hal-03141101"
MEL = (
    "the points of the filterbank on the mel scale, the gains, the sums, the logarithms and the floor, each call of "
    f"log and of exp taken as within two units in the last place of its value (an assumption: the largest known "
    f"errors in {PAPER}, are 0.577 units for log and 1.50 for exp, and no library promises a bound), and every "
    "comparison of a bin's frequency with a point, of two energies and of a log energy with the floor decided by "
    "the bounds"
)


def outward(bounds):
    """The bounds widened outward to 40 decimal places, as `Bounds.outward`."""
    scale = 10**PLACES
    return (Fraction(math.floor(bounds[0] * scale), scale), Fraction(math.ceil(bounds[1] * scale), scale))


def largest_of(a, b):
    return (max(a[0], b[0]), max(a[1], b[1]))


def least_of(a, b):
    return (min(a[0], b[0]), min(a[1], b[1]))


def roots_of(low, high, steps):
    """For each point, two decimals of 40 places either side of the root of
    a ^ (steps - i) * b ^ i, checked by comparing their powers."""
    a, b = 1 + low / 700, 1 + high / 700
    roots = []
    with localcontext() as context:
        context.prec = 80
        place = Decimal(1).scaleb(-PLACES)
        for i in range(steps + 1):
            product = a ** (steps - i) * b**i
            root = (Decimal(product.numerator) / Decimal(product.denominator)) ** (Decimal(1) / steps)
            lo = Fraction(root.quantize(place, rounding=ROUND_FLOOR))
            hi = Fraction(root.quantize(place, rounding=ROUND_CEILING))
            if lo**steps > product:
                lo -= Fraction(1, 10**PLACES)
            if hi**steps < product:
                hi += Fraction(1, 10**PLACES)
            assert 0 <= lo and lo**steps <= product <= hi**steps
            roots.append((lo, hi))
    return roots


def gain_bounds(points, style, size, rate, count):
    """The bounds of every gain, as `trianglesBounds` computes them."""
    rows = []
    for n in range(count):
        lower, centre, upper = points[n], points[n + 1], points[n + 2]
        if style == 1:
            height = Bounds.div(Bounds.sub(points[2], points[0]), Bounds.sub(upper, lower))
        else:
            height = Bounds.exactly(1)
        row = []
        for k in range(size // 2):
            f = Bounds.exactly(Fraction(k) * rate / size)
            rising = Bounds.div(Bounds.sub(f, lower), Bounds.sub(centre, lower))
            falling = Bounds.div(Bounds.sub(upper, f), Bounds.sub(upper, centre))
            row.append(outward(Bounds.mul(height, largest_of(Bounds.exactly(0), least_of(rising, falling)))))
        rows.append(row)
    return rows


def enclosure(value):
    """The most the kernel's enclosure of the logarithm of a fraction above 0
    is from the logarithm: twice 3 to the power -70 for the logarithm of the
    fraction divided by 2 to the power k into the range from 1/2 to 2, as
    many times that as k for the logarithm of 2, and 10 to the power -60
    for the 70 digits of the script's logarithm."""
    k = 0
    while value > 2:
        value /= 2
        k += 1
    while value < Fraction(1, 2):
        value *= 2
        k -= 1
    return 2 * (1 + abs(k)) * Fraction(1, 3**LOG_DEGREE) + Fraction(1, 10**60)


def log_bounds(energies):
    """The bounds of the argument of each logarithm, each energy taken as at
    least 2 to the power -52 of the largest, and the bounds of the logarithm
    that the kernel's enclosures are within."""
    top = (Fraction(0), Fraction(0))
    for energy in energies:
        top = largest_of(energy, top)
    floor = Bounds.div(top, Bounds.exactly(2**52))
    result = []
    with localcontext() as context:
        context.prec = 70
        for energy in energies:
            argument = largest_of(energy, floor)
            assert argument[0] > 0
            ends = [Fraction((Decimal(e.numerator) / Decimal(e.denominator)).ln()) for e in argument]
            result.append((ends[0] - enclosure(argument[0]), ends[1] + enclosure(argument[1])))
    return result


def library_points(low, high, count):
    """The library's points of the filterbank, and the base of its first
    filter."""
    def mel(hz):
        return 1127 * logarithm_of(1 + Carried(hz) / 700)

    def hertz(m):
        return 700 * (exponential_of(m / 1127) - 1)

    mel_min = mel(low)
    step = (mel(high) - mel_min) / (count + 1)
    points = [Carried(low)] + [hertz(mel_min + i * step) for i in range(1, count + 1)] + [Carried(high)]
    return points, hertz(mel_min + 2 * step) - low


def decided(a, b):
    """The sign of a minus b, asserted the same for every value within the
    bounds."""
    difference = a.exact - b.exact
    assert abs(difference) > a.bound + b.bound or a.bound == b.bound == difference == 0
    return difference


def library_gains(size, rate, style, low, high, count):
    """The library's gain of each filter at each of the size / 2 bins,
    carried from the exact values, or None where the gain is 0."""
    points, first_base = library_points(low, high, count)
    rows = []
    for n in range(count):
        lower, peak, upper = points[n], points[n + 1], points[n + 2]
        height = Carried(1) if style == 0 else first_base / (upper - lower)
        row = []
        for k in range(size // 2):
            hz = Carried(k) / size * rate
            if decided(hz, lower) <= 0 or decided(hz, upper) >= 0:
                row.append(None)
            elif decided(hz, peak) <= 0:
                row.append(height * ((hz - lower) / (peak - lower)))
            else:
                row.append(height * ((upper - hz) / (upper - peak)))
        rows.append(row)
    return rows


def library_log_energies(xs, size, rate, style, low, high, count):
    """The library's log energies, carried from the exact values."""
    energies = []
    for row in library_gains(size, rate, style, low, high, count):
        energy = Carried(0)
        for gain, x in zip(row, xs):
            if gain is not None:
                energy = energy + Carried(x) * gain
        energies.append(energy)
    ordered = sorted(energies, key=lambda e: e.exact)
    top = ordered[-1]
    decided(top, ordered[-2])
    assert top.exact > top.bound
    floor = logarithm_of(top) + logarithm_of(Fraction(1, 2**52))
    result = []
    for energy in energies:
        if energy.exact == 0 and energy.bound == 0:
            result.append(floor)
            continue
        logarithm = logarithm_of(energy)
        result.append(logarithm if decided(logarithm, floor) > 0 else floor)
    return result


def arguments_of(size, rate, style, low, high, count):
    return {
        "filterbank": {
            "transform_size": size,
            "sample_rate": float(rate),
            "style": style,
            "freq_min": float(low),
            "freq_max": float(high),
            "n_filters": count,
        }
    }


def mel_parts(xs, size, rate, style, low, high, count):
    """The bounds of each root, the bounds of each energy and of each log
    energy that the kernel computes, and the library's log energies."""
    assert len(xs) == size // 2
    roots = roots_of(low, high, count + 1)
    points = [(700 * (lo - 1), 700 * (hi - 1)) for lo, hi in roots]
    assert all(points[i][1] < points[i + 1][0] for i in range(count + 1))
    gains = gain_bounds(points, style, size, rate, count)
    energies = [outward(Bounds.sum([Bounds.mul(g, Bounds.exactly(x)) for g, x in zip(row, xs)])) for row in gains]
    bounds = log_bounds(energies)
    library = library_log_energies(xs, size, rate, style, low, high, count)
    # The exact log energies to 50 digits are between the bounds that the kernel computes
    assert all(lo - Fraction(1, 10**45) <= c.exact <= hi + Fraction(1, 10**45) for c, (lo, hi) in zip(library, bounds))
    assert (sum(energy == (0, 0) for energy in energies) == 1) == (rate == 44100)
    return roots, bounds, library


def roundings_of(library, expected):
    """The bound of the library's values that are furthest from the exact
    ones, in roundings of the largest expected value."""
    largest = max(abs(Fraction(d)) for d in expected)
    return math.ceil(max(c.bound + Fraction(1, 10**45) for c in library) / (ROUNDING * largest))


def cosine_theorems(out, turns, table):
    """A theorem for the cosine of each part of a turn of `turns`, and the
    list of their proofs."""
    names = []
    for j, bounds in enumerate(table):
        name = f"mfcc_cosine_of_{turns}_{j}"
        out.blocks.append(
            f"theorem {name} :\n"
            f"    Between (Real.cos (2 * Real.pi * ({j} : ℕ) / ({turns} : ℕ))) {Bounds.lean(bounds)} :=\n"
            f"  between_cos_turn {DECIDE}\n"
        )
        names.append(name)
    return " ".join(f"(.cons {name}" for name in names) + " .nil" + ")" * len(names)


def main():
    out = Certificates()
    stored = {series: out.series(series, *parts) for series, parts in SERIES.items()}

    for name, (series, size, rate, style, low, high, count) in RECORDS.items():
        rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
        roots, bounds, library = mel_parts(stored[series], size, rate, style, low, high, count)
        expected, errors = stated_bounds([c.exact for c in library], bounds)
        roundings = roundings_of(library, expected)
        reason = (
            f"at most {roundings} times the rounding of the largest log energy: the library's expressions carried "
            f"from the exact values, through {MEL}"
        )
        theorem = (
            f"EachWithin (melSpectrogram {size} {cast(rate)} {style} {cast(low)} {cast(high)} {count}\n"
            f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} :=\n"
            f"  melSpectrogram_within (roots := {pairs_of(roots)})\n"
            f"    {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}"
        )
        arguments = arguments_of(size, rate, style, low, high, count)
        out.add("mel_spectrogram", series, theorem, expected, True, arguments, roundings, reason, False, name)

    tables = {}
    for name, (series, size, rate, style, low, high, count) in CEPSTRA.items():
        rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
        roots, bounds, library = mel_parts(stored[series], size, rate, style, low, high, count)
        turns = 4 * count
        cosines = exact_cosines(turns)
        if turns not in tables:
            table, _ = turn_tables(turns)
            tables[turns] = (table, cosine_theorems(out, turns, table))
        table, proof = tables[turns]
        coefficients = [
            Bounds.sum([Bounds.mul(b, table[k * (2 * n + 1) % turns]) for n, b in enumerate(bounds)])
            for k in range(count)
        ]
        exact = [sum(c.exact * cosines[k * (2 * n + 1) % turns] for n, c in enumerate(library)) for k in range(count)]
        computed = []
        for k in range(count):
            total = Carried(0)
            for n, logarithm in enumerate(library):
                total = total + logarithm * library_cosine(k, n, count, cosines)
            computed.append(total)
        assert all(abs(c.exact - value) <= Fraction(1, 10**40) for c, value in zip(computed, exact))
        assert all(lo - Fraction(1, 10**40) <= value <= hi + Fraction(1, 10**40) for value, (lo, hi) in zip(exact, coefficients))
        expected, errors = stated_bounds(exact, coefficients)
        roundings = roundings_of(computed, expected)
        reason = (
            f"at most {roundings} times the rounding of the largest coefficient: the library's expressions carried "
            f"from the exact values, through {MEL}; then the cosine transform with the table of the filterbank, "
            "each angle moved by the rounding of M_PI and of its three operations and each call of cos taken as "
            "within two units in the last place of the cosine of its rounded angle (the largest known errors of cos "
            f"in {PAPER} are below one unit), then the products and the sums in the library's order"
        )
        theorem = (
            f"EachWithin (mfcc {size} {cast(rate)} {style} {cast(low)} {cast(high)} {count}\n"
            f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} :=\n"
            f"  mfcc_within (roots := {pairs_of(roots)})\n"
            f"    {DECIDE} {DECIDE} {DECIDE} {DECIDE}\n    {proof}\n    {DECIDE}"
        )
        arguments = arguments_of(size, rate, style, low, high, count)
        out.add("mfcc", series, theorem, expected, True, arguments, roundings, reason, False, name)

    for name, (series, size, rate, style, low, high, count) in SUBBANDS.items():
        qs = stored[series]
        assert len(qs) == size
        rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
        half = size // 2
        amplitudes, frequencies = qs[:half], qs[half:]
        assert frequencies == [Fraction(k) * rate / size for k in range(half)]
        roots = roots_of(low, high, count + 1)
        points = [(700 * (lo - 1), 700 * (hi - 1)) for lo, hi in roots]
        bounds = []
        for row in gain_bounds(points, style, size, rate, count):
            weighted = outward(
                Bounds.sum([Bounds.mul(Bounds.exactly(f), Bounds.mul(g, Bounds.exactly(a))) for g, a, f in zip(row, amplitudes, frequencies)])
            )
            weights = outward(Bounds.sum([Bounds.mul(g, Bounds.exactly(a)) for g, a in zip(row, amplitudes)]))
            assert weights == (0, 0) or weights[0] > 0
            bounds.append((0, 0) if weights == (0, 0) else Bounds.div(weighted, weights))
        library = []
        for row in library_gains(size, rate, style, low, high, count):
            weighted, weights = Carried(0), Carried(0)
            for gain, a, f in zip(row, amplitudes, frequencies):
                if gain is not None:
                    product = Carried(a) * gain
                    weighted = weighted + Carried(f) * product
                    weights = weights + product
            library.append(Carried(0) if weights.exact == weights.bound == 0 else weighted / weights)
        assert all(lo - Fraction(1, 10**40) <= c.exact <= hi + Fraction(1, 10**40) for c, (lo, hi) in zip(library, bounds))
        assert (sum(bound == (0, 0) for bound in bounds) == 1) == (rate == 44100)
        expected, errors = stated_bounds([c.exact for c in library], [tuple(map(Fraction, b)) for b in bounds])
        roundings = roundings_of(library, expected)
        reason = (
            f"at most {roundings} times the rounding of the largest centroid: the library's expressions carried "
            "from the exact values, through the points of the filterbank on the mel scale, the gains, the products, "
            "the sums and the quotient, each call of log and of exp taken as within two units in the last place of "
            f"its value (an assumption: the largest known errors in {PAPER}, are 0.577 units for log and 1.50 for "
            "exp, and no library promises a bound), and every comparison of a bin's frequency with a point decided "
            "by the bounds; a filter that passes no bin gives 0 exactly"
        )
        theorem = (
            f"EachWithin (spectralSubbandCentroids {size} {cast(rate)} {style} {cast(low)} {cast(high)} {count}\n"
            f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} :=\n"
            f"  spectralSubbandCentroids_within (roots := {pairs_of(roots)})\n"
            f"    {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}"
        )
        arguments = arguments_of(size, rate, style, low, high, count)
        out.add("spectral_subband_centroids", series, theorem, expected, True, arguments, roundings, reason, False, name)

    out.store("filterbank", "Filterbank", ["Filterbank"], "the features of a mel filterbank")


def pairs_of(roots):
    """The bounds of each root as a Lean list."""
    return "[" + ",\n      ".join(f"(({lean(lo)} : ℚ), ({lean(hi)} : ℚ))" for lo, hi in roots) + "]"


if __name__ == "__main__":
    main()
