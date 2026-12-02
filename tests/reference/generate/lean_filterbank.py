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

from certificates import (
    DECIDE,
    ROUNDING,
    Bounds,
    Carried,
    Certificates,
    cast,
    constant,
    decimal_pi,
    exponential_of,
    lean,
    logarithm_of,
    pairs,
    square_root_of,
)
from lean_dct import exact_cosines, library_cosine
from lean_fourier import stated_bounds, turn_tables

POWERS = "thirty_two_powers_for_the_mel_filterbank"
BINS_AT_44100 = "thirty_two_amplitudes_and_bins_at_44100_hz"
BINS_AT_16000 = "thirty_two_amplitudes_and_bins_at_16000_hz"
COMPLEX = "thirty_two_complex_bins_for_the_mel_filterbank"
AMPLITUDES = [f"{((n * 13 + 4) % 19 + 1) / 20:.2f}" for n in range(32)]
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    POWERS: ([f"{((n * 29 + 7) % 37 + 2) / 10:.1f}" for n in range(32)], [], 0),
    BINS_AT_44100: (AMPLITUDES + [f"{44100 * k / 64}" for k in range(32)], [], 0),
    BINS_AT_16000: (AMPLITUDES + [f"{16000 * k / 64}" for k in range(32)], [], 0),
    COMPLEX: (
        [f"{((n * 11 + 3) % 29 - 14.5) / 8}" for n in range(32)]
        + [f"{((n * 17 + 9) % 31 - 15.5) / 8}" for n in range(32)],
        [],
        0,
    ),
}
# The name of each record: its series, and the transform size, sample rate,
# style, lowest and highest frequency and count of filters of its filterbank
RECORDS = {
    "mel_spectrogram_of_equal_gain_at_44100_hz": (POWERS, 64, 44100, 0, 20, 20000, 13),
    "mel_spectrogram_of_equal_area_at_44100_hz": (POWERS, 64, 44100, 1, 20, 20000, 13),
    "mel_spectrogram_of_six_filters_at_16000_hz": (POWERS, 64, 16000, 1, 0, 8000, 6),
}
# The name of each record of gammatone_spectrogram: its series, and the
# transform size, sample rate, lowest and highest frequency and count of
# filters of its filterbank
GAMMATONES = {
    "gammatone_spectrogram_at_44100_hz": (POWERS, 64, 44100, 20, 20000, 13),
    "gammatone_spectrogram_of_six_filters_at_16000_hz": (POWERS, 64, 16000, 0, 8000, 6),
}
# The records of gfcc, as those of gammatone_spectrogram
GAMMATONE_CEPSTRA = {
    "gfcc_at_44100_hz": (POWERS, 64, 44100, 20, 20000, 13),
    "gfcc_of_six_filters_at_16000_hz": (POWERS, 64, 16000, 0, 8000, 6),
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
# The records of mmbses, as those of mel_spectrogram
ENTROPIES = {
    "mmbses_of_equal_gain_at_44100_hz": (COMPLEX, 64, 44100, 0, 20, 20000, 13),
    "mmbses_of_six_filters_at_16000_hz": (COMPLEX, 64, 16000, 1, 0, 8000, 6),
}
# The bounds of pi of Trigonometry.lean
PI_BOUNDS = (6 * Fraction(5235987755982988730771072305465838140328, 10**40), 6 * Fraction(5235987755982988730771072305465838140329, 10**40))
# The decimal places of the bounds of a root, and of each gain and energy
PLACES = 40
# The degree of the kernel's Taylor sums of a logarithm
LOG_DEGREE = 70
PAPER = "table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, hal-03141101"
TRANSFORM = (
    "the cosine transform with the table of the filterbank, each angle moved by the rounding of M_PI and of its "
    "three operations and each call of cos taken as within two units in the last place of the cosine of its rounded "
    f"angle (the largest known errors of cos in {PAPER} are below one unit), then the products and the sums in the "
    "library's order"
)
GAMMATONE = (
    "the centres of the filterbank on the ERB-rate scale, the bandwidths, the gains, the sums, the logarithms and the "
    "floor, with the constants 4.37, 24.7 and 1.019 as the doubles nearest them, each call of log and of exp taken as "
    f"within two units in the last place of its value (an assumption: the largest known errors in {PAPER}, are 0.577 "
    "units for log and 1.50 for exp, and no library promises a bound), and every comparison of two energies and of a "
    "log energy with the floor decided by the bounds"
)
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


def roots_of(low, high, steps, scale=Fraction(700)):
    """For each point, two decimals of 40 places either side of the root of
    a ^ (steps - i) * b ^ i, for a and b one more than the lowest and the
    highest frequency over `scale`, checked by comparing their powers."""
    a, b = 1 + low / scale, 1 + high / scale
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


def library_log_energies(xs, rows):
    """The library's log energies for the library's gains, carried from the
    exact values."""
    energies = []
    for row in rows:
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
    library = library_log_energies(xs, library_gains(size, rate, style, low, high, count))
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


def logarithm_bounds(argument):
    """The bounds of the logarithm of a number between two fractions above
    0 that the kernel's enclosures are within."""
    assert argument[0] > 0
    with localcontext() as context:
        context.prec = 70
        ends = [Fraction((Decimal(e.numerator) / Decimal(e.denominator)).ln()) for e in argument]
    return (ends[0] - enclosure(argument[0]), ends[1] + enclosure(argument[1]))


def entropy_bounds(gains, pairs_of_bins):
    """The bounds of each band entropy, as `entropyBounds` computes them."""
    determinants, counts = [], []
    for row in gains:
        assert all(b == (0, 0) or b[0] > 0 for b in row)
        count = sum(b != (0, 0) for b in row)
        counts.append(count)
        if count == 0:
            determinants.append(Bounds.exactly(0))
            continue

        def moment(first, second):
            terms = [
                Bounds.mul(Bounds.mul(b, Bounds.exactly(first(p))), Bounds.mul(b, Bounds.exactly(second(p))))
                for b, p in zip(row, pairs_of_bins)
            ]
            return Bounds.div(outward(Bounds.sum(terms)), Bounds.exactly(count))

        xx = moment(lambda p: p[0], lambda p: p[0])
        yy = moment(lambda p: p[1], lambda p: p[1])
        xy = moment(lambda p: p[0], lambda p: p[1])
        determinants.append(Bounds.sub(Bounds.mul(xx, yy), Bounds.mul(xy, xy)))
    top = (Fraction(0), Fraction(0))
    for d in determinants:
        top = largest_of(d, top)
    assert top[0] > 0
    floor = Bounds.div(top, Bounds.exactly(2**52))
    constant_bounds = Bounds.add(logarithm_bounds(Bounds.mul(Bounds.exactly(2), PI_BOUNDS)), Bounds.exactly(1))
    result = []
    for d, count in zip(determinants, counts):
        if count == 0:
            result.append(Bounds.exactly(0))
        else:
            result.append(
                Bounds.add(constant_bounds, Bounds.mul(Bounds.exactly(Fraction(1, 2)), logarithm_bounds(largest_of(d, floor))))
            )
    return result


def library_entropies(data, size, rate, style, low, high, count):
    """The library's band entropies, carried from the exact values."""
    half = size // 2
    real, imaginary = data[:half], data[half:]
    gaussian = logarithm_of(2 * constant(str(decimal_pi()))) + 1
    logs, counts = [], []
    for row in library_gains(size, rate, style, low, high, count):
        sxx, syy, sxy, passing = Carried(0), Carried(0), Carried(0), 0
        for gain, re, im in zip(row, real, imaginary):
            if gain is None:
                continue
            weighted_re, weighted_im = Carried(re) * gain, Carried(im) * gain
            sxx = sxx + weighted_re * weighted_re
            syy = syy + weighted_im * weighted_im
            sxy = sxy + weighted_re * weighted_im
            passing += 1
        counts.append(passing)
        if passing == 0:
            logs.append(None)
            continue
        sxx, syy, sxy = sxx / passing, syy / passing, sxy / passing
        assert sxx.exact > sxx.bound and syy.exact > syy.bound
        threshold = Carried(4 * (passing + 2) * Fraction(1, 2**52))
        if passing == 1:
            # The correlation of one bin is the library's product of its two weighted parts over their
            # magnitudes, which is 1 or -1 to rounding whatever the gain: the gain is taken as exact here
            (gain, re, im), = [(g, r, i) for g, r, i in zip(row, real, imaginary) if g is not None]
            exact_gain = Carried(gain.exact)
            weighted_re, weighted_im = Carried(re) * exact_gain, Carried(im) * exact_gain
            rho = (weighted_re * weighted_im) / square_root_of(weighted_re * weighted_re)
            rho = rho / square_root_of(weighted_im * weighted_im)
            assert decided((1 - rho) * (1 + rho), threshold) < 0
            logs.append("rank")
            continue
        rho = sxy / square_root_of(sxx) / square_root_of(syy)
        one_less = (1 - rho) * (1 + rho)
        assert decided(one_less, threshold) > 0
        logs.append(logarithm_of(sxx) + logarithm_of(syy) + logarithm_of(one_less))
    finite = [value for value in logs if isinstance(value, Carried)]
    ordered = sorted(finite, key=lambda value: value.exact)
    largest = ordered[-1]
    decided(largest, ordered[-2])
    lowest = largest + logarithm_of(Fraction(1, 2**52))
    result = []
    for value in logs:
        if value is None:
            result.append(Carried(0))
        elif value == "rank" or decided(value, lowest) < 0:
            result.append(gaussian + Fraction(1, 2) * lowest)
        else:
            result.append(gaussian + Fraction(1, 2) * value)
    return result, logs


def library_gammatone_gains(size, rate, low, high, count):
    """The gain of each filter of the library's gammatone filterbank at each
    of the size / 2 bins, carried from the exact values."""
    factor = constant("4.37")

    def erb_rate(hz):
        return logarithm_of(1 + factor * hz / 1000)

    def hertz(value):
        return (exponential_of(value) - 1) * 1000 / factor

    lowest = erb_rate(Carried(low))
    step = (erb_rate(Carried(high)) - lowest) / (count - 1)
    rows = []
    for n in range(count):
        centre = hertz(lowest + n * step)
        bandwidth = constant("24.7") * (factor * centre / 1000 + 1)
        row = []
        for k in range(size // 2):
            hz = Carried(k) / size * rate
            ratio = (hz - centre) / (constant("1.019") * bandwidth)
            gain = Carried(1) / (1 + ratio * ratio)
            row.append((gain * gain) * (gain * gain))
        rows.append(row)
    return rows


def gammatone_bounds(centres, size, rate, count):
    """The bounds of every gain, as `gammatonesBounds` computes them."""
    rows = []
    for n in range(count):
        centre = centres[n]
        width = Bounds.mul(
            Bounds.exactly(Fraction(1019, 1000)),
            Bounds.mul(
                Bounds.exactly(Fraction(247, 10)),
                Bounds.add(Bounds.mul(Bounds.exactly(Fraction(437, 100000)), centre), Bounds.exactly(1)),
            ),
        )
        assert width[0] > 0
        row = []
        for k in range(size // 2):
            f = Fraction(k) * rate / size
            ratio = Bounds.div(Bounds.sub(Bounds.exactly(f), centre), width)
            square = Bounds.mul(ratio, ratio)
            spread = (max(Fraction(1), 1 + square[0]), 1 + square[1])
            power = Bounds.mul(Bounds.mul(spread, spread), Bounds.mul(spread, spread))
            assert power[0] > 0
            row.append(outward(Bounds.div(Bounds.exactly(1), power)))
        rows.append(row)
    return rows


def gammatone_parts(xs, size, rate, low, high, count):
    """The bounds of each root, the bounds of each energy and of each log
    energy that the kernel computes, the library's gains and its log
    energies."""
    assert len(xs) == size // 2
    roots = roots_of(low, high, count - 1, Fraction(100000, 437))
    centres = [((lo - 1) * Fraction(100000, 437), (hi - 1) * Fraction(100000, 437)) for lo, hi in roots]
    gains = gammatone_bounds(centres, size, rate, count)
    energies = [outward(Bounds.sum([Bounds.mul(g, Bounds.exactly(x)) for g, x in zip(row, xs)])) for row in gains]
    bounds = log_bounds(energies)
    rows = library_gammatone_gains(size, rate, low, high, count)
    library = library_log_energies(xs, rows)
    assert all(lo - Fraction(1, 10**45) <= c.exact <= hi + Fraction(1, 10**45) for c, (lo, hi) in zip(library, bounds))
    return roots, bounds, library


def cepstral_parts(bounds, library, table, cosines, count):
    """The bounds of each coefficient of the cosine transform of the log
    energies that the kernel computes, its exact value and the library's."""
    turns = 4 * count
    coefficients = [
        Bounds.sum([Bounds.mul(b, table[k * (2 * n + 1) % turns]) for n, b in enumerate(bounds)]) for k in range(count)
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
    return coefficients, exact, computed


def gammatone_arguments(size, rate, low, high, count):
    return {
        "filterbank": {
            "transform_size": size,
            "sample_rate": float(rate),
            "freq_min": float(low),
            "freq_max": float(high),
            "n_filters": count,
        }
    }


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
        coefficients, exact, computed = cepstral_parts(bounds, library, table, cosines, count)
        expected, errors = stated_bounds(exact, coefficients)
        roundings = roundings_of(computed, expected)
        reason = (
            f"at most {roundings} times the rounding of the largest coefficient: the library's expressions carried "
            f"from the exact values, through {MEL}; then {TRANSFORM}"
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

    for name, (series, size, rate, style, low, high, count) in ENTROPIES.items():
        qs = stored[series]
        assert len(qs) == size
        rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
        half = size // 2
        roots = roots_of(low, high, count + 1)
        points = [(700 * (lo - 1), 700 * (hi - 1)) for lo, hi in roots]
        bounds = entropy_bounds(gain_bounds(points, style, size, rate, count), list(zip(qs[:half], qs[half:])))
        library, logs = library_entropies(qs, size, rate, style, low, high, count)
        assert all(lo - Fraction(1, 10**40) <= c.exact <= hi + Fraction(1, 10**40) for c, (lo, hi) in zip(library, bounds))
        ranks = sum(value == "rank" for value in logs)
        assert (logs[0] is None and ranks == 3) == (rate == 44100)
        expected, errors = stated_bounds([c.exact for c in library], bounds)
        roundings = roundings_of(library, expected)
        reason = (
            f"at most {roundings} times the rounding of the largest entropy: the library's expressions carried "
            "from the exact values, through the points of the filterbank on the mel scale, the gains, the products, "
            "the sums and the quotients by the count of the bins, the square roots, the correlation and one less "
            "its square, the logarithms, the floor and the constant, each call of log and of exp taken as within two "
            f"units in the last place of its value (an assumption: the largest known errors in {PAPER}, are 0.577 "
            "units for log and 1.50 for exp, and no library promises a bound), and every comparison of a bin's "
            "frequency with a point, of one less the square of a correlation with its threshold, of two log "
            "determinants and of a log determinant with the floor decided by the bounds"
        )
        theorem = (
            f"EachWithin (mmbses {size} {cast(rate)} {style} {cast(low)} {cast(high)} {count}\n"
            f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} :=\n"
            f"  mmbses_within (roots := {pairs_of(roots)})\n"
            f"    {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}"
        )
        arguments = arguments_of(size, rate, style, low, high, count)
        out.add("mmbses", series, theorem, expected, True, arguments, roundings, reason, False, name)

    for name, (series, size, rate, low, high, count) in GAMMATONES.items():
        rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
        roots, bounds, library = gammatone_parts(stored[series], size, rate, low, high, count)
        expected, errors = stated_bounds([c.exact for c in library], bounds)
        roundings = roundings_of(library, expected)
        reason = (
            f"at most {roundings} times the rounding of the largest log energy: the library's expressions carried "
            f"from the exact values, through {GAMMATONE}"
        )
        theorem = (
            f"EachWithin (gammatoneSpectrogram {size} {cast(rate)} {cast(low)} {cast(high)} {count}\n"
            f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} :=\n"
            f"  gammatoneSpectrogram_within (roots := {pairs_of(roots)})\n"
            f"    {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}"
        )
        arguments = gammatone_arguments(size, rate, low, high, count)
        out.add("gammatone_spectrogram", series, theorem, expected, True, arguments, roundings, reason, False, name)

    for name, (series, size, rate, low, high, count) in GAMMATONE_CEPSTRA.items():
        rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
        roots, bounds, library = gammatone_parts(stored[series], size, rate, low, high, count)
        turns = 4 * count
        cosines = exact_cosines(turns)
        if turns not in tables:
            table, _ = turn_tables(turns)
            tables[turns] = (table, cosine_theorems(out, turns, table))
        table, proof = tables[turns]
        coefficients, exact, computed = cepstral_parts(bounds, library, table, cosines, count)
        expected, errors = stated_bounds(exact, coefficients)
        roundings = roundings_of(computed, expected)
        reason = (
            f"at most {roundings} times the rounding of the largest coefficient: the library's expressions carried "
            f"from the exact values, through {GAMMATONE}; then {TRANSFORM}"
        )
        theorem = (
            f"EachWithin (gfcc {size} {cast(rate)} {cast(low)} {cast(high)} {count}\n"
            f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} :=\n"
            f"  gfcc_within (roots := {pairs_of(roots)})\n"
            f"    {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}\n    {proof}\n    {DECIDE}"
        )
        out.add("gfcc", series, theorem, expected, True, gammatone_arguments(size, rate, low, high, count), roundings, reason, False, name)

    out.store("filterbank", "Filterbank", ["Filterbank"], "the features of a filterbank")


def pairs_of(roots):
    """The bounds of each root as a Lean list."""
    return "[" + ",\n      ".join(f"(({lean(lo)} : ℚ), ({lean(hi)} : ℚ))" for lo, hi in roots) + "]"


if __name__ == "__main__":
    main()
