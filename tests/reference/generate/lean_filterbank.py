# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes a power spectrum, the log energies that the filterbank of each
record passes of it, and a theorem for every list of those values that Lean
checks.

usage: lean_filterbank.py

The spectrum goes to ../series, the values to ../values/lean_filterbank.json
and the theorems to spec/XtractSpec/Records/Filterbank.lean. The spectrum is
stored in decimal, and the log energies are those of the doubles nearest its
values, which is what the library is given: the theorems state each
double as a fraction. A record gives the numbers that the builder of its
filterbank, xtract_init_mel_filterbank or xtract_init_gammatone_filterbank,
builds the filterbank from, and the test has the library build it. A theorem
says of each expected value of a record that it is within half a unit in its
last place of the value of the feature's definition at its place. This script
only proposes the values; run `lake build` in spec to have them checked.

log_filterbank_energies and filterbank_cepstrum have a record at each series
of positive values that lean_series.py writes, taken as the bins of a
transform of twice their count at 44100 Hz through the default mel
filterbank: the record that varies nothing, one at 4096 bins, one of a
constant and one at each level. The record at a level takes the integers
either side of each log energy of the series that it is a level of, and adds
those either side of the logarithm of the level, by the law of the level
that `Filterbank.lean` proves. Two of the series also have a record through
40 filters. The values of these records go to
../values/lean_mel_filterbank.json and their theorems to
spec/XtractSpec/Records/MelFilterbank.lean.

log_filterbank_energies and filterbank_cepstrum have the same records
through the default gammatone filterbank, and one of a transform of 2
points, the least count: every filter passes its one bin. Their values go to
../values/lean_gammatone_filterbank.json and their theorems to
spec/XtractSpec/Records/GammatoneFilterbank.lean.

filterbank_energies has a record beside each record of
log_filterbank_energies that states no threshold, through the same
filterbank, with its values and its theorem in the same files, and one of
a transform of 2 points through the default mel filterbank, the least count,
whose one bin no filter passes. Its theorem is about the integers either
side of each energy, which the theorems of the log energies start from. The
record at a level gives the level in the place of its expected values, and
its theorem follows from that of the record that varies nothing by the law
of the level.

spectral_subband_centroids has a record at each spectrum of lean_series.py,
amplitudes then the frequencies of the bins of a transform at 44100 Hz,
through the default filterbank: the record that varies nothing, one at 2048
bins, one of equal amplitudes and one at each level. No filter passes the
one bin of a transform of 2 points, the least count, and the library has no
result there. The record at a level is that of the spectrum whose amplitudes it has times the level, since
the centroids do not change with the level. Their values go to
../values/lean_spectral_subband_centroids.json and their theorems to
spec/XtractSpec/Records/SpectralSubbandCentroids.lean.

filterbank_entropies has a record at each of three series of lean_series.py,
taken as the real parts then the imaginary parts of the bins of a transform
of as many points as the series has values, through the default filterbank:
the record that varies nothing, one of 4096 values and one of values of both
signs, and one at each level of the first. The record at a level takes the
bounds of each band entropy of the series that it is a level of, and adds
twice those of the logarithm of the level where the filter passes a bin.
Their values go to ../values/lean_filterbank_entropies.json and their
theorems to spec/XtractSpec/Records/FilterbankEntropies.lean.

A point of the filterbank is 700 times one less than a root of a product of
powers of two rationals. The script writes two decimals of 40 places for
each root, whose powers the kernel compares with the product, and repeats
the arithmetic of `Filterbank.lean` that the kernel carries from those to
the bounds of each gain and energy, so that it can assert that the bounds of
every log energy are within half a unit of its expected double. The kernel
takes the logarithm of a fraction as that of its numerator less that of its
denominator, each between the two natural numbers at the scale that `logNat`
of `FixedLogarithm.lean` gives, which the script computes by the same steps.

That arithmetic is over natural numbers at the scale of `Fixed.lean`. The
script writes the integers either side of each energy, centroid or
determinant and of each logarithm, with a theorem for each filter that the
value is between them, and the theorem of a record cites those. A filter of
the mel filterbank takes the gains of the bins from the first whose
frequency can be above its lower point to the last whose frequency can be
below its upper point, and one of the gammatone filterbank takes every bin.
The cosine transform of filterbank_cepstrum is over the integers either side
of each log energy and of each cosine.

Two records have the default settings for a transform of 64 points at 44100
Hz, one of each style: its bins are 689 Hz apart, so the first filter passes
no bin and takes the floor, 2 to the power -52 of the largest energy. The
third has six filters from 0 Hz to 8000 Hz at 16000 Hz, where the first
filter starts at bin 0, and the fourth two filters, the fewest the builder
takes, from 300 Hz to 8000 Hz at 16000 Hz. For log_filterbank_energies and
filterbank_cepstrum through a mel filterbank the record of equal gain states
a count of bins below the typical one, and two spectra of the same transform
state a threshold. The first has one power above 0, 1 at bin 20, which two
filters pass, so that the other eleven take the floor. The second is the
first at 2 to the power -1020, the least power of two at which each of the
two energies is a normal double: its record is the record of a level of the
first. For log_filterbank_energies through a gammatone filterbank and for
filterbank_cepstrum through one the record of 13 filters at 44100 Hz states
a count below the typical one, and the first spectrum states a threshold:
every filter passes its power, five of them less than the floor. So does
that spectrum at 2 to the power -950, the least power of two at which each
of the thirteen energies is a normal double. For spectral_subband_centroids
the record of equal gain states a count below the typical one, and the two
spectra of one power, as amplitudes with the frequencies of the bins, state
a threshold: eleven filters have a denominator of 0 and are empty, and at 2 to the power
-1020 each product of the amplitude and a gain is a normal double. For
filterbank_entropies the record of equal gain states a count below the
typical one, and two complex spectra of the same transform state a
threshold. The first has two parts above 0, the real part of bin 20 and the
imaginary part of bin 21, both 1: two filters pass both, and the determinant
of every other is 0. The second is the first at 2 to the power -507, the
least power of two at which each second moment that the library forms is a
normal double.

The tolerance carries the library's expressions from the exact values: each
call of log and of exp is taken as within two units in the last place of its
value (an assumption: the largest known errors in table 3 of Gladman,
Innocente, Mather, Ozaki and Zimmermann, hal-03141101, are 0.520 units for
log and 0.511 for exp in GNU libc, 0.508 and 0.521 in Apple's library and
0.577 and 1.50 in Microsoft's, and no library promises a bound). The script
asserts that every comparison the library makes, of a bin's frequency with a
point of a filter, of the largest energy with the others and of a log energy
with the floor, is decided by the bounds.
"""

import functools
import math
import re
from decimal import ROUND_CEILING, ROUND_FLOOR, Decimal, localcontext
from fractions import Fraction

from certificates import (
    DECIDE,
    EMPTY_FREQUENCY,
    FIXED_BITS,
    ROUNDING,
    SPEC,
    Bounds,
    Carried,
    Certificates,
    cast,
    constant,
    decimal_pi,
    exponential_of,
    fixed_bounds,
    fixed_product,
    fixed_logarithm,
    lean,
    logarithm_of,
    natural_bounds,
    natural_difference,
    natural_product,
    natural_reciprocal,
    pairs,
    square_root_of,
)
from lean_dct import exact_cosines, library_cosine
from lean_fourier import stated_bounds
from lean_series import (
    CONSTANT,
    FLAT_SPECTRUM,
    LARGE,
    LARGE_SPECTRUM,
    ONE_VALUE,
    POSITIVE,
    SCALE,
    SCALED_DOWN,
    SCALED_UP,
    SIGNED,
    SPECTRUM,
    SPECTRUM_DOWN,
    SPECTRUM_UP,
)
from lean_series import SERIES as SHARED

POWERS = "thirty_two_powers_for_the_mel_filterbank"
BINS_AT_44100 = "thirty_two_amplitudes_and_bins_at_44100_hz"
BINS_AT_16000 = "thirty_two_amplitudes_and_bins_at_16000_hz"
COMPLEX = "thirty_two_complex_bins_for_the_mel_filterbank"
ONE_POWER = "thirty_two_powers_with_one_above_0"
LEAST_POWER = "thirty_two_powers_with_one_at_2_to_the_minus_1020"
# The level of LEAST_POWER, the least power of two at which each energy above
# 0 that a filter of the default mel filterbank passes of it is a normal
# double, and the bin of the one power above 0
LEAST_LEVEL = Fraction(1, 2**1020)
POWER_BIN = 20
# The same for the default gammatone filterbank, of which every filter passes
# the bin
LEAST_GAMMATONE_POWER = "thirty_two_powers_with_one_at_2_to_the_minus_950"
LEAST_GAMMATONE_LEVEL = Fraction(1, 2**950)
# The two spectra of powers, as amplitudes then the frequencies of the bins of
# a transform of 64 points at 44100 Hz
ONE_AMPLITUDE = "thirty_two_bins_with_one_amplitude_above_0"
LEAST_AMPLITUDE = "thirty_two_bins_with_one_amplitude_at_2_to_the_minus_1020"
# A complex spectrum with two parts above 0, the real part of one bin and the
# imaginary part of the next, both 1, and the same at the least power of two
# at which each second moment of a filter that the library forms is a normal
# double
TWO_PARTS = "thirty_two_complex_bins_with_two_parts_above_0"
LEAST_PARTS = "thirty_two_complex_bins_with_two_parts_at_2_to_the_minus_507"
LEAST_PARTS_LEVEL = Fraction(1, 2**507)
PART_BINS = (POWER_BIN, POWER_BIN + 1)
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
    ONE_POWER: (["1" if n == POWER_BIN else "0" for n in range(32)], [], 0),
    LEAST_POWER: ([repr(float(LEAST_LEVEL)) if n == POWER_BIN else "0" for n in range(32)], [], 0),
    LEAST_GAMMATONE_POWER: (
        [repr(float(LEAST_GAMMATONE_LEVEL)) if n == POWER_BIN else "0" for n in range(32)],
        [],
        0,
    ),
    TWO_PARTS: (
        ["1" if n == PART_BINS[0] else "0" for n in range(32)]
        + ["1" if n == PART_BINS[1] else "0" for n in range(32)],
        [],
        0,
    ),
    LEAST_PARTS: (
        [repr(float(LEAST_PARTS_LEVEL)) if n == PART_BINS[0] else "0" for n in range(32)]
        + [repr(float(LEAST_PARTS_LEVEL)) if n == PART_BINS[1] else "0" for n in range(32)],
        [],
        0,
    ),
    ONE_AMPLITUDE: (
        ["1" if n == POWER_BIN else "0" for n in range(32)] + [f"{44100 * k / 64}" for k in range(32)],
        [],
        0,
    ),
    LEAST_AMPLITUDE: (
        [repr(float(LEAST_LEVEL)) if n == POWER_BIN else "0" for n in range(32)]
        + [f"{44100 * k / 64}" for k in range(32)],
        [],
        0,
    ),
}
# What the name of a record of filterbank_energies, of
# log_filterbank_energies and of filterbank_cepstrum starts with, for each
# filterbank: the three features have records of the same filterbanks and
# series, whose names end alike
MEL_NAME = "filterbank_energies_of_mel_filters"
GAMMATONE_NAME = "filterbank_energies_of_gammatone_filters"
MEL_LOG_NAME = f"log_{MEL_NAME}"
GAMMATONE_LOG_NAME = f"log_{GAMMATONE_NAME}"
MEL_CEPSTRUM_NAME = "filterbank_cepstrum_of_mel_filters"
GAMMATONE_CEPSTRUM_NAME = "filterbank_cepstrum_of_gammatone_filters"
# The name of each record of log_filterbank_energies through a mel
# filterbank: its series, and the transform size, sample rate, style, lowest
# and highest frequency and count of filters of its filterbank
RECORDS = {
    f"{MEL_LOG_NAME}_of_equal_gain_at_44100_hz": (POWERS, 64, 44100, 0, 20, 20000, 13),
    f"{MEL_LOG_NAME}_of_equal_area_at_44100_hz": (POWERS, 64, 44100, 1, 20, 20000, 13),
    f"{MEL_LOG_NAME}_of_six_filters_at_16000_hz": (POWERS, 64, 16000, 1, 0, 8000, 6),
    f"{MEL_LOG_NAME}_of_two_filters_from_300_hz_at_16000_hz": (POWERS, 64, 16000, 0, 300, 8000, 2),
}
# The name of each record of log_filterbank_energies through a gammatone
# filterbank: its series, and the transform size, sample rate, lowest and
# highest frequency and count of filters of its filterbank
GAMMATONES = {
    f"{GAMMATONE_LOG_NAME}_at_44100_hz": (POWERS, 64, 44100, 20, 20000, 13),
    f"{GAMMATONE_LOG_NAME}_of_six_filters_at_16000_hz": (POWERS, 64, 16000, 0, 8000, 6),
    f"{GAMMATONE_LOG_NAME}_of_two_filters_from_300_hz_at_16000_hz": (POWERS, 64, 16000, 300, 8000, 2),
}
# The records of filterbank_cepstrum through a gammatone filterbank, as
# those of GAMMATONES
GAMMATONE_CEPSTRA = {
    f"{GAMMATONE_CEPSTRUM_NAME}_at_44100_hz": (POWERS, 64, 44100, 20, 20000, 13),
    f"{GAMMATONE_CEPSTRUM_NAME}_of_six_filters_at_16000_hz": (POWERS, 64, 16000, 0, 8000, 6),
    f"{GAMMATONE_CEPSTRUM_NAME}_of_two_filters_from_300_hz_at_16000_hz": (POWERS, 64, 16000, 300, 8000, 2),
}
# The records of filterbank_cepstrum through a mel filterbank, as those of
# RECORDS
CEPSTRA = {
    f"{MEL_CEPSTRUM_NAME}_of_equal_gain_at_44100_hz": (POWERS, 64, 44100, 0, 20, 20000, 13),
    f"{MEL_CEPSTRUM_NAME}_of_six_filters_at_16000_hz": (POWERS, 64, 16000, 1, 0, 8000, 6),
    f"{MEL_CEPSTRUM_NAME}_of_two_filters_from_300_hz_at_16000_hz": (POWERS, 64, 16000, 0, 300, 8000, 2),
}
# What a record in RECORDS, CEPSTRA, GAMMATONES, GAMMATONE_CEPSTRA, SUBBANDS or
# ENTROPIES varies from the record of its feature that varies nothing
VARIES = {
    f"{MEL_LOG_NAME}_of_equal_gain_at_44100_hz": "count_small",
    f"{MEL_CEPSTRUM_NAME}_of_equal_gain_at_44100_hz": "count_small",
    f"{GAMMATONE_LOG_NAME}_at_44100_hz": "count_small",
    f"{GAMMATONE_CEPSTRUM_NAME}_at_44100_hz": "count_small",
    "spectral_subband_centroids_of_equal_gain_at_44100_hz": "count_small",
    "filterbank_entropies_of_equal_gain_at_44100_hz": "count_small",
}
# The style, the lowest and the highest frequency and the count of filters
# that xtract_init_mel_filterbank takes by default
DEFAULT = (0, 20, 20000, 13)
# The series of lean_series.py that log_filterbank_energies and
# filterbank_cepstrum have a record at with the default mel filterbank, as
# the bins of a transform of twice their count at this sample rate, and what
# each record varies
SIZED_RATE = 44100
# What the name of a table of cosines of these records starts with
SIZED_TABLES = "mel"
GRID = {POSITIVE: "nothing", LARGE: "count_large", CONSTANT: "constant"}
# The series that are another at a level, a power of two: the other, the
# level, the rewriting of the series as the other times the level, and what
# the record varies
LEVELS = {
    SCALED_UP: (POSITIVE, Fraction(2**SCALE), f"{SCALED_UP}, map_cast_times", "level_up"),
    SCALED_DOWN: (POSITIVE, Fraction(1, 2**SCALE), f"{SCALED_DOWN}, map_cast_over", "level_down"),
}
# The lowest and the highest frequency and the count of filters that
# xtract_init_gammatone_filterbank takes by default, the series of
# lean_series.py that log_filterbank_energies and filterbank_cepstrum have a
# record at with that filterbank, as GRID has them, and what the name of a
# table of cosines of those records starts with
GAMMATONE_DEFAULT = (20, 20000, 13)
GAMMATONE_GRID = {POSITIVE: "nothing", LARGE: "count_large", CONSTANT: "constant", ONE_VALUE: "count_least"}
GAMMATONE_TABLES = "gammatone"
# The spectra of lean_series.py, amplitudes then the frequencies of the bins
# of a transform at 44100 Hz, that spectral_subband_centroids has a record at
# with the default filterbank, and what each record varies. A spectrum at a
# level is the spectrum whose amplitudes it has times the level, which the
# theorem of `Filterbank.lean` that it gives writes it as
# The series of lean_series.py that filterbank_entropies has a record at with
# the default filterbank, each taken as the real parts then the imaginary
# parts of the bins of a transform of as many points as it has values, and
# what each record varies
ENTROPY_GRID = {POSITIVE: "nothing", LARGE: "count_large", SIGNED: "sign"}
CENTROID_GRID = {SPECTRUM: "nothing", LARGE_SPECTRUM: "count_large", FLAT_SPECTRUM: "constant"}
CENTROID_LEVELS = {
    SPECTRUM_UP: (SPECTRUM, Fraction(2**SCALE), "amplitudes_times", "level_up"),
    SPECTRUM_DOWN: (SPECTRUM, Fraction(1, 2**SCALE), "amplitudes_over", "level_down"),
}
# The series of lean_series.py that log_filterbank_energies and
# filterbank_cepstrum have a record at with a mel filterbank of this style,
# lowest and highest frequency and count of filters, which the name of each
# record ends with
SIZED = (POSITIVE, LARGE)
SIZED_FILTERS = (0, 20, 20000, 40)
SIZED_NAME = "through_40_filters"
# The records of spectral_subband_centroids, as those of RECORDS
SUBBANDS = {
    "spectral_subband_centroids_of_equal_gain_at_44100_hz": (BINS_AT_44100, 64, 44100, 0, 20, 20000, 13),
    "spectral_subband_centroids_of_six_filters_at_16000_hz": (BINS_AT_16000, 64, 16000, 1, 0, 8000, 6),
    "spectral_subband_centroids_of_two_filters_from_300_hz_at_16000_hz": (BINS_AT_16000, 64, 16000, 0, 300, 8000, 2),
}
# The records of filterbank_entropies, as those of RECORDS
ENTROPIES = {
    "filterbank_entropies_of_equal_gain_at_44100_hz": (COMPLEX, 64, 44100, 0, 20, 20000, 13),
    "filterbank_entropies_of_six_filters_at_16000_hz": (COMPLEX, 64, 16000, 1, 0, 8000, 6),
    "filterbank_entropies_of_two_filters_from_300_hz_at_16000_hz": (COMPLEX, 64, 16000, 0, 300, 8000, 2),
}
# The decimal places of the bounds of a root, and of each gain and energy
PLACES = 40
PAPER = "table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, hal-03141101"
TRANSFORM = (
    "the cosine transform with the table of the filterbank, each angle moved by the rounding of M_PI and of its "
    "three operations and each call of cos taken as within two units in the last place of the cosine of its rounded "
    f"angle (the largest known errors of cos in {PAPER} are below one unit for GNU libc, Apple's library and "
    "Microsoft's), then the products and the sums in the library's order"
)
CALLS = (
    "each call of log and of exp taken as within two units in the last place of its value (an assumption: the "
    f"largest known errors in {PAPER}, are 0.520 units for log and 0.511 for exp in GNU libc, 0.508 and 0.521 in "
    "Apple's library and 0.577 and 1.50 in Microsoft's, and no library promises a bound)"
)
GAMMATONE = (
    "the centres of the filterbank on the ERB-rate scale, the bandwidths, the gains, the sums, the logarithms and the "
    f"floor, with the constants 4.37, 24.7 and 1.019 as the doubles nearest them, {CALLS}, and every comparison of "
    "two energies and of a log energy with the floor decided by the bounds"
)
GAMMATONE_ENERGIES = (
    "the centres of the filterbank on the ERB-rate scale, the bandwidths, the gains and the sums, with the constants "
    f"4.37, 24.7 and 1.019 as the doubles nearest them, and {CALLS}"
)
MEL = (
    f"the points of the filterbank on the mel scale, the gains, the sums, the logarithms and the floor, {CALLS}, and "
    "every comparison of a bin's frequency with a point, of two energies and of a log energy with the floor decided "
    "by the bounds"
)
MEL_ENERGIES = (
    f"the points of the filterbank on the mel scale, the gains and the sums, {CALLS}, and every comparison of a "
    "bin's frequency with a point decided by the bounds"
)


def log_two_pi_bounds():
    """The two rationals that the logarithm of 2π is between,
    `logTwoPiBounds` of spec/XtractSpec/Filterbank.lean."""
    text = (SPEC / "XtractSpec" / "Filterbank.lean").read_text(encoding="utf-8")
    found = re.search(r"def logTwoPiBounds : ℚ × ℚ :=\s*\((\d+) / 10 \^ (\d+),\s*(\d+) / 10 \^ (\d+)\)", text)
    assert found is not None
    below, below_places, above, above_places = (int(group) for group in found.groups())
    return Fraction(below, 10**below_places), Fraction(above, 10**above_places)


def largest_of(a, b):
    return (max(a[0], b[0]), max(a[1], b[1]))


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


def passed(gains, values):
    """`passedNat` of spec/XtractSpec/Filterbank.lean: the bounds of the sum
    of each gain times the larger of its value and 0."""
    below, above = 0, 0
    for gain, value in zip(gains, values):
        if gain != (0, 0):
            term = natural_product(gain, natural_bounds(value))
            below, above = below + term[0], above + term[1]
    return below, above


def triangle_rows(points, style, size, rate, count):
    """For each filter, the natural numbers either side of its gain at each
    bin from the first bin whose gain the kernel takes to the bin before the
    last, and those two bins: `triangleRowNat` of
    spec/XtractSpec/Filterbank.lean, by the same arithmetic. The bins before
    the first are at most the lower point of the filter and those from the
    last are at least its upper point, which `TriangleRowCertificate`
    checks."""
    half = size // 2
    fixed = [fixed_bounds(point) for point in points]
    # `pointNat` takes the integers as natural numbers
    assert all(below >= 0 for below, _ in fixed)
    assert fixed[0][1] <= fixed[2][0]
    frequencies = [natural_bounds(Fraction(k) * rate / size) for k in range(half)]
    result = []
    for n in range(count):
        lower, centre, upper = fixed[n], fixed[n + 1], fixed[n + 2]
        assert lower[1] < centre[0] and centre[1] < upper[0]
        first = 0
        while first < half and frequencies[first][1] <= lower[0]:
            first += 1
        last = first
        while last < half and upper[1] > frequencies[last][0]:
            last += 1
        height = natural_bounds(Fraction(1))
        if style == 1:
            height = natural_product(
                natural_difference(fixed[2], fixed[0]), natural_reciprocal(natural_difference(upper, lower))
            )
        rise = natural_reciprocal(natural_difference(centre, lower))
        fall = natural_reciprocal(natural_difference(upper, centre))
        gains = []
        for k in range(first, last):
            rising = natural_product(natural_difference(frequencies[k], lower), rise)
            falling = natural_product(natural_difference(upper, frequencies[k]), fall)
            gains.append(natural_product(height, (min(rising[0], falling[0]), min(rising[1], falling[1]))))
        result.append((gains, first, last))
    return result


def energy_of(gains, values):
    """`energyFixed` of spec/XtractSpec/Filterbank.lean: the integers either
    side of what the gains pass of the values, as what they pass of those
    above 0 less what they pass of the opposites of those below."""
    above_zero = passed(gains, values)
    below_zero = passed(gains, [-x for x in values])
    return (above_zero[0] - below_zero[1], above_zero[1] - below_zero[0])


def rational(bounds):
    """`FixedBounds.toRat`: two integers at the scale as fractions."""
    return (Fraction(bounds[0], 2**FIXED_BITS), Fraction(bounds[1], 2**FIXED_BITS))


def every(name, count, statement):
    """The theorem that what each theorem `name_n` says of filter `n` is
    true of every filter."""
    proof = "below_zero"
    for n in range(count):
        proof = f"(below_succ {proof}\n    {name}_{n})"
    return f"theorem {name}_fixed :\n    ∀ n < {count}, {statement('n')} :=\n  {proof[1:-1]}\n"


def integers(bounds):
    """A list of pairs of integers in Lean."""
    return ",\n    ".join(f"({below}, {above})" for below, above in bounds)


def whole(value):
    """A whole number as part of a Lean name."""
    assert value.denominator == 1 and value >= 0
    return f"{value.numerator}"


def mel_bank(out, written, low, high, count):
    """Writes, once for a filterbank, the bounds of the roots of its points
    with the theorem that they are, both private to the module, since two
    modules have records through one filterbank. Returns the name of the
    filterbank and the bounds of its points."""
    bank = f"{count}_mel_filters_from_{whole(low)}_hz_to_{whole(high)}_hz"
    roots = roots_of(low, high, count + 1)
    if bank not in written:
        written[bank] = True
        out.blocks.append(
            f"/-- Two rationals either side of the root that each point of {count} mel filters from {lean(low)} Hz\n"
            f"to {lean(high)} Hz is 700 times one less than. -/\n"
            f"private def roots_of_{bank} : List (ℚ × ℚ) :=\n  {pairs_of(roots)}\n"
        )
        out.blocks.append(
            f"private theorem points_of_{bank} :\n"
            f"    ∀ i < {count} + 2, FixedNat (melPoint {cast(low)} {cast(high)} ({count} + 1) i)\n"
            f"      (pointNat roots_of_{bank} i) :=\n"
            f"  fixedNat_melPoints {DECIDE} {DECIDE} {DECIDE} {DECIDE}\n"
        )
    return bank, [(700 * (lo - 1), 700 * (hi - 1)) for lo, hi in roots]


def setting_of(series, bank, size, rate, style):
    """The part of a Lean name that a series, a filterbank, a transform
    size, a sample rate and a style give."""
    return f"{series}_through_{bank}_of_style_{style}_at_{size}_points_and_{whole(rate)}_hz"


def mel_energy_bounds(out, written, series, xs, size, rate, style, low, high, count):
    """Writes, once for a series and a filterbank, the integers either side
    of each energy, a theorem for each filter that its energy is between
    them and one for them all. Returns the name of the list of the energies
    and those integers."""
    key = ("energies", series, size, rate, style, low, high, count)
    if key in written:
        return written[key]
    bank, points = mel_bank(out, written, low, high, count)
    assert len(xs) == size // 2
    rows = triangle_rows(points, style, size, rate, count)
    energies = [energy_of(gains, xs[first:last]) for gains, first, last in rows]
    # The first filter of the transform of 64 points at 44100 Hz passes no
    # bin, and two of its filters pass the bin of the one power above 0. No
    # filter passes the one bin of a transform of 2 points
    empty = rate == 44100 and size in (2, 64)
    assert (rows[0][1] == rows[0][2]) == empty
    zeros = count if size == 2 else count - 2 if series == ONE_POWER else empty
    assert sum(energy == (0, 0) for energy in energies) == zeros
    name = f"energies_of_{setting_of(series, bank, size, rate, style)}"
    out.blocks.append(
        f"/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of {count} mel\n"
        f"filters of style {style} from {lean(low)} Hz to {lean(high)} Hz passes of `{series}`, for a transform\n"
        f"of {size} points at {lean(rate)} Hz. -/\n"
        f"def {name} : List FixedBounds :=\n  [{integers(energies)}]\n"
    )
    filterbank = f"{size} {cast(rate)} {style} {cast(low)} {cast(high)} {count}"

    def energy(n):
        return (
            f"Fixed (melEnergy {filterbank} {n}\n"
            f"      ({series}.map (↑) : List ℝ))\n    ({name}.getD {n} (0, 0))"
        )

    limit = out.limits.get(series, "")
    for n, (_, first, last) in enumerate(rows):
        out.blocks.append(
            f"{limit}theorem {name}_{n} :\n    {energy(n)} :=\n"
            f"  fixed_eq (melEnergy_fixed (first := {first}) (last := {last}) points_of_{bank} {DECIDE})\n"
            f"    {DECIDE}\n"
        )
    out.blocks.append(every(name, count, energy))
    written[key] = name, energies
    return written[key]


def mel_energies(out, written, series, xs, size, rate, style, low, high, count):
    """Writes, once for a series and a filterbank, what `mel_energy_bounds`
    does, then the integers either side of each log energy with a theorem
    for each filter and one for them all. Returns the name of the list of
    the energies and the integers of each log energy."""
    key = (series, size, rate, style, low, high, count)
    if key in written:
        return written[key]
    name, energies = mel_energy_bounds(out, written, series, xs, size, rate, style, low, high, count)
    filterbank = f"{size} {cast(rate)} {style} {cast(low)} {cast(high)} {count}"
    logs = log_bounds([rational(energy) for energy in energies])
    out.blocks.append(
        f"/-- The integers either side of each log energy of `{series}` through the same filters. -/\n"
        f"def log_{name} : List FixedBounds :=\n  [{integers(logs)}]\n"
    )

    def log_energy(n):
        return (
            f"Fixed ((logEnergies (melFilterbank {filterbank})\n"
            f"      ({series}.map (↑) : List ℝ)).getD {n} 0)\n    (log_{name}.getD {n} (0, 0))"
        )

    for n in range(count):
        out.blocks.append(
            f"theorem log_{name}_{n} :\n    {log_energy(n)} :=\n"
            f"  melLogEnergies_fixed_at (bounds := {name}) rfl {name}_fixed {DECIDE} {DECIDE}\n"
        )
    out.blocks.append(every(f"log_{name}", count, log_energy))
    written[key] = name, logs
    return written[key]


def mel_centroids(out, written, series, qs, size, rate, style, low, high, count):
    """Writes the integers either side of the centroid of each filter of a
    spectrum of amplitudes then frequencies, a theorem for each filter that
    its centroid is between them and one for them all, once for a spectrum
    and a filterbank. Returns the name of the list and the bounds of each
    centroid."""
    key = ("centroids", series, size, rate, style, low, high, count)
    if key in written:
        return written[key]
    half = size // 2
    amplitudes, frequencies = qs[:half], qs[half:]
    bank, points = mel_bank(out, written, low, high, count)
    rows = triangle_rows(points, style, size, rate, count)
    centroids = []
    for gains, first, last in rows:
        window = list(zip(amplitudes[first:last], frequencies[first:last]))
        weights = rational(energy_of(gains, [a for a, _ in window]))
        weighted = rational(energy_of(gains, [f * a for a, f in window]))
        # `CentroidCertificate`: no amplitude passes, or the least that can is above 0
        assert weights == (0, 0) or weights[0] > 0
        centroids.append(fixed_bounds((EMPTY_FREQUENCY, EMPTY_FREQUENCY) if weights == (0, 0) else Bounds.div(weighted, weights)))
    name = f"centroids_of_{setting_of(series, bank, size, rate, style)}"
    out.blocks.append(
        f"/-- The integers either side of the centroid, at the scale of `Fixed.lean`, of what each of {count}\n"
        f"mel filters of style {style} from {lean(low)} Hz to {lean(high)} Hz passes of `{series}`, for a\n"
        f"transform of {size} points at {lean(rate)} Hz. -/\n"
        f"def {name} : List FixedBounds :=\n  [{integers(centroids)}]\n"
    )

    def centroid(n):
        return (
            f"Fixed (melCentroid {size} {cast(rate)} {style} {cast(low)} {cast(high)} {count} {n}\n"
            f"      ({series}.map (↑) : List ℝ))\n    ({name}.getD {n} (0, 0))"
        )

    limit = out.limits.get(series, "")
    for n, (_, first, last) in enumerate(rows):
        out.blocks.append(
            f"{limit}theorem {name}_{n} :\n    {centroid(n)} :=\n"
            f"  melCentroid_fixed (first := {first}) (last := {last}) points_of_{bank} {DECIDE}\n"
            f"    {DECIDE}\n"
        )
    out.blocks.append(every(name, count, centroid))
    written[key] = name, [rational(c) for c in centroids]
    return written[key]


def mel_entropies(out, written, series, qs, size, rate, style, low, high, count):
    """Writes the count of the bins that each filter passes of a complex
    spectrum of real parts then imaginary parts and the integers either
    side of its determinant, with a theorem for each filter and one for
    them all, then the same for the integers either side of each log
    determinant, once for a spectrum and a filterbank. Returns what the
    names of the three lists end with, the bounds of each band entropy and
    the count of the bins that each filter passes."""
    key = ("entropies", series, size, rate, style, low, high, count)
    if key in written:
        return written[key]
    half = size // 2
    parts = list(zip(qs[:half], qs[half:]))
    bank, points = mel_bank(out, written, low, high, count)
    rows = triangle_rows(points, style, size, rate, count)
    counts, determinants = [], []
    for gains, first, last in rows:
        # `DeterminantCertificate`: each gain is 0 or the least it can be is above 0
        assert all(gain == (0, 0) or gain[0] > 0 for gain in gains)
        passing = sum(gain != (0, 0) for gain in gains)
        squares = [natural_product(gain, gain) for gain in gains]
        window = parts[first:last]
        determinant = Bounds.exactly(0)
        if passing:
            xx, yy, xy = (
                Bounds.div(rational(energy_of(squares, [a * b for a, b in pairs])), Bounds.exactly(passing))
                for pairs in (
                    [(re, re) for re, _ in window],
                    [(im, im) for _, im in window],
                    window,
                )
            )
            determinant = Bounds.sub(Bounds.mul(xx, yy), Bounds.mul(xy, xy))
        counts.append(passing)
        determinants.append(fixed_bounds(determinant))
    setting = setting_of(series, bank, size, rate, style)
    name = f"determinants_of_{setting}"
    out.blocks.append(
        f"/-- The count of the bins that each of {count} mel filters of style {style} from {lean(low)} Hz to\n"
        f"{lean(high)} Hz passes, for a transform of {size} points at {lean(rate)} Hz. -/\n"
        f"def passed_of_{setting} : List ℕ :=\n  {counts}\n"
    )
    out.blocks.append(
        f"/-- The integers either side of the determinant, at the scale of `Fixed.lean`, of what each of\n"
        f"those filters passes of `{series}`. -/\n"
        f"def {name} : List FixedBounds :=\n  [{integers(determinants)}]\n"
    )
    filterbank = f"{size} {cast(rate)} {style} {cast(low)} {cast(high)} {count}"

    def determinant_of(n):
        return (
            f"melPassed {filterbank} {n} =\n"
            f"        passed_of_{setting}.getD {n} 0 ∧\n"
            f"      Fixed (melDeterminant {filterbank} {n}\n"
            f"        ({series}.map (↑) : List ℝ))\n      ({name}.getD {n} (0, 0))"
        )

    limit = out.limits.get(series, "")
    for n, (_, first, last) in enumerate(rows):
        out.blocks.append(
            f"{limit}theorem {name}_{n} :\n    {determinant_of(n)} :=\n"
            f"  melDeterminant_fixed (first := {first}) (last := {last}) points_of_{bank} {DECIDE}\n"
            f"    {DECIDE}\n"
        )
    out.blocks.append(every(name, count, determinant_of))
    logs = log_bounds([rational(d) for d in determinants])
    out.blocks.append(
        f"/-- The integers either side of the logarithm of each of those determinants, taken as at least\n"
        f"2 to the power -52 of the largest. -/\n"
        f"def log_{name} : List FixedBounds :=\n  [{integers(logs)}]\n"
    )

    def log_determinant(n):
        return (
            f"Fixed (melLogDeterminant {filterbank} {n}\n"
            f"      ({series}.map (↑) : List ℝ))\n    (log_{name}.getD {n} (0, 0))"
        )

    for n in range(count):
        out.blocks.append(
            f"theorem log_{name}_{n} :\n    {log_determinant(n)} :=\n"
            f"  melLogDeterminant_fixed_at (cs := passed_of_{setting}) (ds := {name}) rfl\n"
            f"    {name}_fixed {DECIDE} {DECIDE}\n"
        )
    out.blocks.append(every(f"log_{name}", count, log_determinant))
    constant = Bounds.add(log_two_pi_bounds(), Bounds.exactly(1))
    entropies = [
        Bounds.add(constant, Bounds.mul(Bounds.exactly(Fraction(1, 2)), rational(log))) if passing else Bounds.exactly(0)
        for passing, log in zip(counts, logs)
    ]
    written[key] = setting, entropies, counts
    return written[key]


def log_bounds(energies):
    """The integers either side of the logarithm of each energy, taken as at
    least 2 to the power -52 of the largest, as the kernel has them."""
    top = (Fraction(0), Fraction(0))
    for energy in energies:
        top = largest_of(energy, top)
    floor = Bounds.div(top, Bounds.exactly(2**52))
    result = []
    for energy in energies:
        argument = largest_of(energy, floor)
        assert argument[0] > 0
        result.append(fixed_logarithm(argument))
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


@functools.cache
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


def library_energies(xs, rows):
    """The library's energies for the library's gains, carried from the
    exact values."""
    energies = []
    for row in rows:
        energy = Carried(0)
        for gain, x in zip(row, xs):
            if gain is not None:
                energy = energy + Carried(x) * gain
        energies.append(energy)
    return energies


def library_log_energies(xs, rows):
    """The library's log energies for the library's gains, carried from the
    exact values."""
    energies = library_energies(xs, rows)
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
            "built_by": "init_mel_filterbank",
            "parameters": {
                "transform_size": size,
                "sample_rate": float(rate),
                "style": style,
                "freq_min": float(low),
                "freq_max": float(high),
                "n_filters": count,
            },
        }
    }


def mel_parts(out, written, series, xs, size, rate, style, low, high, count):
    """The name of the list of the bounds of the energies, the integers
    either side of each log energy and the rationals that they stand for,
    and the library's log energies."""
    name, logs = mel_energies(out, written, series, xs, size, rate, style, low, high, count)
    scale = 2**FIXED_BITS
    bounds = [(Fraction(below, scale), Fraction(above, scale)) for below, above in logs]
    library = library_log_energies(xs, library_gains(size, rate, style, low, high, count))
    # The exact log energies to 50 digits are between the bounds that the kernel computes
    assert all(lo - Fraction(1, 10**45) <= c.exact <= hi + Fraction(1, 10**45) for c, (lo, hi) in zip(library, bounds))
    return name, logs, bounds, library


def roundings_of(library, expected):
    """The bound of the library's values that are furthest from the exact
    ones, in roundings of the largest expected value."""
    largest = max(abs(Fraction(d)) for d in expected)
    return math.ceil(max(c.bound + Fraction(1, 10**45) for c in library) / (ROUNDING * largest))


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
        if sxx.exact == sxx.bound == 0 or syy.exact == syy.bound == 0:
            # Every real part or every imaginary part that the filter passes is 0
            logs.append("rank")
            continue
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


@functools.cache
def library_gammatone_gains(size, rate, low, high, count):
    """The gain of each filter of the library's gammatone filterbank at each
    of the size / 2 bins, carried from the exact values."""
    factor = constant("4.37")

    def erb_rate(hz):
        return logarithm_of(1 + factor * (hz / 1000))

    def hertz(value):
        return (exponential_of(value) - 1) / factor * 1000

    lowest = erb_rate(Carried(low))
    step = (erb_rate(Carried(high)) - lowest) / (count - 1)
    rows = []
    for n in range(count):
        # The library takes the least of this and the highest frequency, which moves its value no
        # further from the exact centre, as that is at most the highest frequency
        centre = hertz(lowest + n * step)
        bandwidth = constant("24.7") * (factor * (centre / 1000) + 1)
        row = []
        for k in range(size // 2):
            hz = Carried(k) / size * rate
            ratio = (hz - centre) / (constant("1.019") * bandwidth)
            gain = (Carried(1) / (1 + ratio * ratio)).trimmed()
            row.append(((gain * gain) * (gain * gain)).trimmed())
        rows.append(row)
    return rows


def gammatone_rows(centres, size, rate, count):
    """For each filter, the natural numbers either side of its gain at each
    bin: `gammatoneRowNat` of spec/XtractSpec/Filterbank.lean, by the same
    arithmetic."""
    one = natural_bounds(Fraction(1))
    rows = []
    for n in range(count):
        centre = fixed_bounds(centres[n])
        # `centreNat` takes the integers as natural numbers
        assert centre[0] >= 0
        scaled = natural_product(natural_bounds(Fraction(437, 100000)), centre)
        width = natural_product(
            natural_bounds(Fraction(1019, 1000)),
            natural_product(natural_bounds(Fraction(247, 10)), (scaled[0] + one[0], scaled[1] + one[1])),
        )
        # `GammatoneRowCertificate`
        assert width[0] > 0
        inverse = natural_reciprocal(width)
        row = []
        for k in range(size // 2):
            f = natural_bounds(Fraction(k) * rate / size)
            above, below = natural_difference(f, centre), natural_difference(centre, f)
            ratio = natural_product((above[0] + below[0], above[1] + below[1]), inverse)
            square = natural_product(ratio, ratio)
            spread = (one[0] + square[0], one[1] + square[1])
            second = natural_product(spread, spread)
            row.append(natural_reciprocal(natural_product(second, second)))
        rows.append(row)
    return rows


def gammatone_energy_bounds(out, written, series, xs, size, rate, low, high, count):
    """Writes, once for a filterbank, the bounds of the roots of its centres
    with the theorem that they are, and once for a series and a filterbank
    the integers either side of each energy, with a theorem for each filter
    and one for them all. Returns the name of the list of the energies and
    those integers."""
    key = ("energies", series, size, rate, low, high, count)
    if key in written:
        return written[key]
    assert len(xs) == size // 2
    bank = f"{count}_gammatone_filters_from_{whole(low)}_hz_to_{whole(high)}_hz"
    roots = roots_of(low, high, count - 1, Fraction(100000, 437))
    if bank not in written:
        written[bank] = True
        out.blocks.append(
            f"/-- Two rationals either side of the root that each centre of {count} gammatone filters from\n"
            f"{lean(low)} Hz to {lean(high)} Hz is 100000 / 437 times one less than. -/\n"
            f"private def roots_of_{bank} : List (ℚ × ℚ) :=\n  {pairs_of(roots)}\n"
        )
        out.blocks.append(
            f"private theorem centres_of_{bank} :\n"
            f"    ∀ i < {count}, FixedNat (gammatoneCentre {cast(low)} {cast(high)} ({count} - 1) i)\n"
            f"      (centreNat roots_of_{bank} i) :=\n"
            f"  fixedNat_gammatoneCentres {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}\n"
        )
    centres = [((lo - 1) * Fraction(100000, 437), (hi - 1) * Fraction(100000, 437)) for lo, hi in roots]
    energies = [energy_of(gains, xs) for gains in gammatone_rows(centres, size, rate, count)]
    name = f"energies_of_{series}_through_{bank}_at_{size}_points_and_{whole(rate)}_hz"
    out.blocks.append(
        f"/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of {count}\n"
        f"gammatone filters from {lean(low)} Hz to {lean(high)} Hz passes of `{series}`, for a transform of\n"
        f"{size} points at {lean(rate)} Hz. -/\n"
        f"def {name} : List FixedBounds :=\n  [{integers(energies)}]\n"
    )
    filterbank = f"{size} {cast(rate)} {cast(low)} {cast(high)} {count}"

    def energy(n):
        return (
            f"Fixed (gammatoneEnergy {filterbank} {n}\n"
            f"      ({series}.map (↑) : List ℝ))\n    ({name}.getD {n} (0, 0))"
        )

    limit = out.limits.get(series, "")
    for n in range(count):
        out.blocks.append(
            f"{limit}theorem {name}_{n} :\n    {energy(n)} :=\n"
            f"  fixed_eq (gammatoneEnergy_fixed centres_of_{bank} {DECIDE})\n    {DECIDE}\n"
        )
    out.blocks.append(every(name, count, energy))
    written[key] = name, energies
    return written[key]


def gammatone_parts(out, written, series, xs, size, rate, low, high, count):
    """Writes, once for a series and a filterbank, what
    `gammatone_energy_bounds` does, then the integers either side of each
    log energy with a theorem for each filter and one for them all. Returns
    the name of the list of the energies, the integers of each log energy,
    their bounds and the library's log energies."""
    key = (series, size, rate, low, high, count)
    if key in written:
        return written[key]
    name, energies = gammatone_energy_bounds(out, written, series, xs, size, rate, low, high, count)
    filterbank = f"{size} {cast(rate)} {cast(low)} {cast(high)} {count}"
    logs = log_bounds([rational(energy) for energy in energies])
    out.blocks.append(
        f"/-- The integers either side of each log energy of `{series}` through the same filters. -/\n"
        f"def log_{name} : List FixedBounds :=\n  [{integers(logs)}]\n"
    )

    def log_energy(n):
        return (
            f"Fixed ((logEnergies (gammatoneFilterbank {filterbank})\n"
            f"      ({series}.map (↑) : List ℝ)).getD {n} 0)\n    (log_{name}.getD {n} (0, 0))"
        )

    for n in range(count):
        out.blocks.append(
            f"theorem log_{name}_{n} :\n    {log_energy(n)} :=\n"
            f"  gammatoneLogEnergies_fixed_at (bounds := {name}) rfl {name}_fixed {DECIDE} {DECIDE}\n"
        )
    out.blocks.append(every(f"log_{name}", count, log_energy))
    bounds = [rational(log) for log in logs]
    library = library_log_energies(xs, library_gammatone_gains(size, rate, low, high, count))
    assert all(lo - Fraction(1, 10**45) <= c.exact <= hi + Fraction(1, 10**45) for c, (lo, hi) in zip(library, bounds))
    written[key] = name, logs, bounds, library
    return written[key]


def fixed_cepstral_parts(logs, library, table, cosines, count):
    """The two rationals either side of each coefficient of the cosine
    transform of the log energies that the kernel computes from the
    integers either side of each, `dctFixedOf` of spec/XtractSpec/Dct.lean
    by the same arithmetic, its exact value and the library's."""
    turns = 4 * count
    scale = 2**FIXED_BITS
    coefficients = []
    for k in range(count):
        terms = [fixed_product(b, table[k * (2 * n + 1) % turns]) for n, b in enumerate(logs)]
        coefficients.append((Fraction(sum(t[0] for t in terms), scale), Fraction(sum(t[1] for t in terms), scale)))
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
            "built_by": "init_gammatone_filterbank",
            "parameters": {
                "transform_size": size,
                "sample_rate": float(rate),
                "freq_min": float(low),
                "freq_max": float(high),
                "n_filters": count,
            },
        }
    }


def shift_of(level):
    """Two integers that the integers either side of the kernel's bounds of
    the logarithm of the level are between: `LevelCertificate` of
    spec/XtractSpec/Filterbank.lean."""
    return fixed_logarithm((level, level))


def at_level(logs, shift):
    """The integers either side of each log energy plus those of the
    logarithm of a level: `FixedBounds.add`."""
    return [(shift[0] + below, shift[1] + above) for below, above in logs]


def mel_level_parts(out, written, xs, of, of_xs, level, size, rate, style, low, high, count):
    """For a series that is the series `of` times a level: the name of the
    list of the bounds of the energies of `of`, the integers either side of
    the logarithm of the level, those either side of each log energy of the
    series and the rationals that they stand for, and the library's log
    energies of the series."""
    assert xs == [level * x for x in of_xs]
    energies, logs, _, _ = mel_parts(out, written, of, of_xs, size, rate, style, low, high, count)
    shift = shift_of(level)
    moved = at_level(logs, shift)
    bounds = [rational(log) for log in moved]
    library = library_log_energies(xs, library_gains(size, rate, style, low, high, count))
    assert all(lo - Fraction(1, 10**45) <= c.exact <= hi + Fraction(1, 10**45) for c, (lo, hi) in zip(library, bounds))
    return energies, shift, moved, bounds, library


def mel_log_energies_level_record(out, written, series, xs, of, of_xs, level, rewriting, *filterbank):
    """Adds the record of the log energies of a series that is the series
    `of` times a level, through the mel filterbank, by the law of the
    level."""
    size, rate, style, low, high, count = filterbank
    rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
    energies, shift, _, bounds, library = mel_level_parts(
        out, written, xs, of, of_xs, level, size, rate, style, low, high, count
    )
    expected, errors = stated_bounds([c.exact for c in library], bounds)
    roundings = roundings_of(library, expected)
    reason = (
        f"at most {roundings} times the rounding of the largest log energy: the library's expressions carried "
        f"from the exact values, through {MEL}"
    )
    theorem = (
        f"EachWithin (logEnergies (melFilterbank {size} {cast(rate)} {style} {cast(low)} {cast(high)} {count})\n"
        f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} := by\n"
        f"  rw [{rewriting}]\n"
        f"  exact melLogEnergies_within_at_level (bounds := {energies}) (ls := log_{energies})\n"
        f"    (shift := ({shift[0]}, {shift[1]})) rfl\n    {energies}_fixed rfl\n"
        f"    log_{energies}_fixed\n    {DECIDE}"
    )
    arguments = arguments_of(size, rate, style, low, high, count)
    name = f"{MEL_LOG_NAME}_{series}"
    out.add("log_filterbank_energies", series, theorem, expected, True, arguments, roundings, reason, False, name)


def mel_cepstrum_level_record(out, written, series, xs, of, of_xs, level, rewriting, *filterbank, tables="cepstrum"):
    """Adds the record of the cepstral coefficients of a series that is the
    series `of` times a level, through the mel filterbank, by the law of the
    level. `tables` starts the name of the table of cosines, which differs
    between two modules that have a table of one size."""
    size, rate, style, low, high, count = filterbank
    rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
    energies, shift, logs, _, library = mel_level_parts(
        out, written, xs, of, of_xs, level, size, rate, style, low, high, count
    )
    turns = 4 * count
    cosines = exact_cosines(turns)
    table, proof = out.fixed_cosines(tables, turns)
    coefficients, exact, computed = fixed_cepstral_parts(logs, library, table, cosines, count)
    expected, errors = stated_bounds(exact, coefficients)
    roundings = roundings_of(computed, expected)
    reason = (
        f"at most {roundings} times the rounding of the largest coefficient: the library's expressions carried "
        f"from the exact values, through {MEL}; then {TRANSFORM}"
    )
    theorem = (
        f"EachWithin (cepstrum (melFilterbank {size} {cast(rate)} {style} {cast(low)} {cast(high)} {count})\n"
        f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} := by\n"
        f"  rw [{rewriting}]\n"
        f"  exact melCepstrum_within_at_level (bounds := {energies}) (ls := log_{energies})\n"
        f"    (shift := ({shift[0]}, {shift[1]})) rfl\n    {energies}_fixed rfl\n"
        f"    log_{energies}_fixed\n    {proof}\n    {DECIDE}"
    )
    arguments = arguments_of(size, rate, style, low, high, count)
    name = f"{MEL_CEPSTRUM_NAME}_{series}"
    out.add("filterbank_cepstrum", series, theorem, expected, True, arguments, roundings, reason, False, name)


def mel_log_energies_record(out, written, name, series, xs, size, rate, style, low, high, count):
    """Adds the record of the log energies of the series through the mel
    filterbank."""
    rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
    energies, _, bounds, library = mel_parts(out, written, series, xs, size, rate, style, low, high, count)
    expected, errors = stated_bounds([c.exact for c in library], bounds)
    roundings = roundings_of(library, expected)
    reason = (
        f"at most {roundings} times the rounding of the largest log energy: the library's expressions carried "
        f"from the exact values, through {MEL}"
    )
    theorem = (
        f"EachWithin (logEnergies (melFilterbank {size} {cast(rate)} {style} {cast(low)} {cast(high)} {count})\n"
        f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} :=\n"
        f"  melLogEnergies_within (ls := log_{energies}) rfl\n    log_{energies}_fixed\n    {DECIDE}"
    )
    arguments = arguments_of(size, rate, style, low, high, count)
    name = name or f"{MEL_LOG_NAME}_{series}"
    out.add("log_filterbank_energies", series, theorem, expected, True, arguments, roundings, reason, False, name)


def mel_cepstrum_record(out, written, name, series, xs, size, rate, style, low, high, count, tables="cepstrum"):
    """Adds the record of the cepstral coefficients of the series through
    the mel filterbank. `tables` starts the name of the table of cosines."""
    rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
    energies, logs, _, library = mel_parts(out, written, series, xs, size, rate, style, low, high, count)
    turns = 4 * count
    cosines = exact_cosines(turns)
    table, proof = out.fixed_cosines(tables, turns)
    coefficients, exact, computed = fixed_cepstral_parts(logs, library, table, cosines, count)
    expected, errors = stated_bounds(exact, coefficients)
    roundings = roundings_of(computed, expected)
    reason = (
        f"at most {roundings} times the rounding of the largest coefficient: the library's expressions carried "
        f"from the exact values, through {MEL}; then {TRANSFORM}"
    )
    theorem = (
        f"EachWithin (cepstrum (melFilterbank {size} {cast(rate)} {style} {cast(low)} {cast(high)} {count})\n"
        f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} :=\n"
        f"  melCepstrum_within (bounds := {energies}) (ls := log_{energies}) rfl\n    {energies}_fixed rfl\n"
        f"    log_{energies}_fixed\n    {proof}\n    {DECIDE}"
    )
    arguments = arguments_of(size, rate, style, low, high, count)
    name = name or f"{MEL_CEPSTRUM_NAME}_{series}"
    out.add("filterbank_cepstrum", series, theorem, expected, True, arguments, roundings, reason, False, name)


def gammatone_log_energies_record(out, written, name, series, xs, size, rate, low, high, count):
    """Adds the record of the log energies of the series through the
    gammatone filterbank."""
    rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
    energies, _, bounds, library = gammatone_parts(out, written, series, xs, size, rate, low, high, count)
    expected, errors = stated_bounds([c.exact for c in library], bounds)
    roundings = roundings_of(library, expected)
    reason = (
        f"at most {roundings} times the rounding of the largest log energy: the library's expressions carried "
        f"from the exact values, through {GAMMATONE}"
    )
    theorem = (
        f"EachWithin (logEnergies (gammatoneFilterbank {size} {cast(rate)} {cast(low)} {cast(high)} {count})\n"
        f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} :=\n"
        f"  gammatoneLogEnergies_within (ls := log_{energies}) rfl\n    log_{energies}_fixed\n    {DECIDE}"
    )
    arguments = gammatone_arguments(size, rate, low, high, count)
    name = name or f"{GAMMATONE_LOG_NAME}_{series}"
    out.add("log_filterbank_energies", series, theorem, expected, True, arguments, roundings, reason, False, name)


def gammatone_cepstrum_record(out, written, name, series, xs, size, rate, low, high, count, tables="cepstrum"):
    """Adds the record of the cepstral coefficients of the series through
    the gammatone filterbank. `tables` starts the name of the table of
    cosines."""
    rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
    energies, logs, _, library = gammatone_parts(out, written, series, xs, size, rate, low, high, count)
    turns = 4 * count
    cosines = exact_cosines(turns)
    table, proof = out.fixed_cosines(tables, turns)
    coefficients, exact, computed = fixed_cepstral_parts(logs, library, table, cosines, count)
    expected, errors = stated_bounds(exact, coefficients)
    roundings = roundings_of(computed, expected)
    reason = (
        f"at most {roundings} times the rounding of the largest coefficient: the library's expressions carried "
        f"from the exact values, through {GAMMATONE}; then {TRANSFORM}"
    )
    theorem = (
        f"EachWithin (cepstrum (gammatoneFilterbank {size} {cast(rate)} {cast(low)} {cast(high)} {count})\n"
        f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} :=\n"
        f"  gammatoneCepstrum_within (bounds := {energies}) (ls := log_{energies}) rfl\n    {energies}_fixed rfl\n"
        f"    log_{energies}_fixed\n    {proof}\n    {DECIDE}"
    )
    arguments = gammatone_arguments(size, rate, low, high, count)
    name = name or f"{GAMMATONE_CEPSTRUM_NAME}_{series}"
    out.add("filterbank_cepstrum", series, theorem, expected, True, arguments, roundings, reason, False, name)


def energies_record(out, name, series, call, proof, energies, library, through, arguments):
    """Adds the record of the energies of a series through a filterbank:
    `energies` are the integers either side of each, which `proof` shows
    them to be between, and `library` the library's energies. The record
    that varies nothing names its list, for the records at a level of it."""
    bounds = [rational(energy) for energy in energies]
    assert all(lo - Fraction(1, 10**45) <= c.exact <= hi + Fraction(1, 10**45) for c, (lo, hi) in zip(library, bounds))
    stated = stated_bounds([c.exact for c in library], bounds)
    if any(c.exact or c.bound for c in library):
        roundings = roundings_of(library, stated[0])
        reason = (
            f"at most {roundings} times the rounding of the largest energy: the library's expressions carried from "
            f"the exact values, through {through}"
        )
    else:
        roundings, reason = 0, "no filter passes a bin, so that every energy is a sum of no term"
    named = out.varies == "nothing"
    out.each("filterbank_energies", series, call, proof, stated, roundings, reason, arguments, name, False, named)


def mel_energies_record(out, written, name, series, xs, size, rate, style, low, high, count, of=None):
    """Adds the record of the energies of the series through the mel
    filterbank. `of` gives the series that this one is at a level of, its
    values and the level, for a record by the law of the level."""
    rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
    name = name or f"{MEL_NAME}_{series}"
    call = (
        f"energies (melFilterbank {size} {cast(rate)} {style} {cast(low)} {cast(high)} {count})\n"
        f"      ({series}.map (↑) : List ℝ)"
    )
    arguments = arguments_of(size, rate, style, low, high, count)
    if of is not None:
        base, base_xs, level = of
        assert xs == [level * x for x in base_xs]
        out.level(
            "filterbank_energies", series, call, "energies_level", f"{MEL_NAME}_{base}", level, arguments=arguments,
            name=name,
        )
        return
    energies, bounds = mel_energy_bounds(out, written, series, xs, size, rate, style, low, high, count)
    library = library_energies(xs, library_gains(size, rate, style, low, high, count))
    proof = f"melEnergies_within (bounds := {energies}) rfl\n    {energies}_fixed\n    {DECIDE}"
    energies_record(out, name, series, call, proof, bounds, library, MEL_ENERGIES, arguments)


def gammatone_energies_record(out, written, name, series, xs, size, rate, low, high, count, of=None):
    """Adds the record of the energies of the series through the gammatone
    filterbank, as `mel_energies_record` does for the mel filterbank."""
    rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
    name = name or f"{GAMMATONE_NAME}_{series}"
    call = (
        f"energies (gammatoneFilterbank {size} {cast(rate)} {cast(low)} {cast(high)} {count})\n"
        f"      ({series}.map (↑) : List ℝ)"
    )
    arguments = gammatone_arguments(size, rate, low, high, count)
    if of is not None:
        base, base_xs, level = of
        assert xs == [level * x for x in base_xs]
        out.level(
            "filterbank_energies", series, call, "energies_level", f"{GAMMATONE_NAME}_{base}", level,
            arguments=arguments, name=name,
        )
        return
    energies, bounds = gammatone_energy_bounds(out, written, series, xs, size, rate, low, high, count)
    library = library_energies(xs, library_gammatone_gains(size, rate, low, high, count))
    proof = f"gammatoneEnergies_within (bounds := {energies}) rfl\n    {energies}_fixed\n    {DECIDE}"
    energies_record(out, name, series, call, proof, bounds, library, GAMMATONE_ENERGIES, arguments)


def gammatone_level_parts(out, written, xs, of, of_xs, level, size, rate, low, high, count):
    """As `mel_level_parts`, for the gammatone filterbank."""
    assert xs == [level * x for x in of_xs]
    energies, logs, _, _ = gammatone_parts(out, written, of, of_xs, size, rate, low, high, count)
    shift = shift_of(level)
    moved = at_level(logs, shift)
    bounds = [rational(log) for log in moved]
    library = library_log_energies(xs, library_gammatone_gains(size, rate, low, high, count))
    assert all(lo - Fraction(1, 10**45) <= c.exact <= hi + Fraction(1, 10**45) for c, (lo, hi) in zip(library, bounds))
    return energies, shift, moved, bounds, library


def gammatone_log_energies_level_record(out, written, series, xs, of, of_xs, level, rewriting, *filterbank):
    """Adds the record of the log energies of a series that is the series
    `of` times a level, through the gammatone filterbank, by the law of the
    level."""
    size, rate, low, high, count = filterbank
    rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
    energies, shift, _, bounds, library = gammatone_level_parts(
        out, written, xs, of, of_xs, level, size, rate, low, high, count
    )
    expected, errors = stated_bounds([c.exact for c in library], bounds)
    roundings = roundings_of(library, expected)
    reason = (
        f"at most {roundings} times the rounding of the largest log energy: the library's expressions carried "
        f"from the exact values, through {GAMMATONE}"
    )
    theorem = (
        f"EachWithin (logEnergies (gammatoneFilterbank {size} {cast(rate)} {cast(low)} {cast(high)} {count})\n"
        f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} := by\n"
        f"  rw [{rewriting}]\n"
        f"  exact gammatoneLogEnergies_within_at_level (bounds := {energies}) (ls := log_{energies})\n"
        f"    (shift := ({shift[0]}, {shift[1]})) rfl\n    {energies}_fixed rfl\n"
        f"    log_{energies}_fixed\n    {DECIDE}"
    )
    arguments = gammatone_arguments(size, rate, low, high, count)
    name = f"{GAMMATONE_LOG_NAME}_{series}"
    out.add("log_filterbank_energies", series, theorem, expected, True, arguments, roundings, reason, False, name)


def gammatone_cepstrum_level_record(out, written, series, xs, of, of_xs, level, rewriting, *filterbank, tables="cepstrum"):
    """Adds the record of the cepstral coefficients of a series that is the
    series `of` times a level, through the gammatone filterbank, by the law
    of the level. `tables` starts the name of the table of cosines."""
    size, rate, low, high, count = filterbank
    rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
    energies, shift, logs, _, library = gammatone_level_parts(
        out, written, xs, of, of_xs, level, size, rate, low, high, count
    )
    turns = 4 * count
    cosines = exact_cosines(turns)
    table, proof = out.fixed_cosines(tables, turns)
    coefficients, exact, computed = fixed_cepstral_parts(logs, library, table, cosines, count)
    expected, errors = stated_bounds(exact, coefficients)
    roundings = roundings_of(computed, expected)
    reason = (
        f"at most {roundings} times the rounding of the largest coefficient: the library's expressions carried "
        f"from the exact values, through {GAMMATONE}; then {TRANSFORM}"
    )
    theorem = (
        f"EachWithin (cepstrum (gammatoneFilterbank {size} {cast(rate)} {cast(low)} {cast(high)} {count})\n"
        f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} := by\n"
        f"  rw [{rewriting}]\n"
        f"  exact gammatoneCepstrum_within_at_level (bounds := {energies}) (ls := log_{energies})\n"
        f"    (shift := ({shift[0]}, {shift[1]})) rfl\n    {energies}_fixed rfl\n"
        f"    log_{energies}_fixed\n    {proof}\n    {DECIDE}"
    )
    arguments = gammatone_arguments(size, rate, low, high, count)
    name = f"{GAMMATONE_CEPSTRUM_NAME}_{series}"
    out.add("filterbank_cepstrum", series, theorem, expected, True, arguments, roundings, reason, False, name)


def library_centroids(qs, size, rate, style, low, high, count):
    """The library's subband centroids of a spectrum of amplitudes then
    frequencies, carried from the exact values."""
    half = size // 2
    amplitudes, frequencies = qs[:half], qs[half:]
    library = []
    for row in library_gains(size, rate, style, low, high, count):
        weighted, weights = Carried(0), Carried(0)
        for gain, a, f in zip(row, amplitudes, frequencies):
            if gain is not None:
                product = Carried(a) * gain
                weighted = weighted + Carried(f) * product
                weights = weights + product
        library.append(Carried(EMPTY_FREQUENCY) if weights.exact == weights.bound == 0 else weighted / weights)
    return library


def centroid_tolerance(library, expected):
    """The roundings of the largest expected centroid that the library's
    centroids are within, the reason, and whether every expected value is
    exact. Some filter passes an amplitude: the library has no result where
    none does."""
    assert any(Fraction(d) != EMPTY_FREQUENCY for d in expected)
    roundings = roundings_of(library, expected)
    reason = (
        f"at most {roundings} times the rounding of the largest centroid: the library's expressions carried "
        "from the exact values, through the points of the filterbank on the mel scale, the gains, the products, "
        f"the sums and the quotient, {CALLS}, and every comparison of a bin's frequency with a point decided "
        "by the bounds; a filter that passes no amplitude gives the frequency of an empty bin exactly"
    )
    return roundings, reason, False


def spectral_subband_centroids_record(out, written, name, series, qs, size, rate, style, low, high, count):
    """Adds the record of the subband centroids of a spectrum of amplitudes
    then frequencies. Returns the bounds of each centroid."""
    assert len(qs) == size
    rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
    # The one bin of a transform of 2 points is at 0 Hz, whatever frequency
    # the spectrum gives it
    assert size == 2 or qs[size // 2 :] == [Fraction(k) * rate / size for k in range(size // 2)]
    centroids, bounds = mel_centroids(out, written, series, qs, size, rate, style, low, high, count)
    library = library_centroids(qs, size, rate, style, low, high, count)
    assert all(lo - Fraction(1, 10**40) <= c.exact <= hi + Fraction(1, 10**40) for c, (lo, hi) in zip(library, bounds))
    expected, errors = stated_bounds([c.exact for c in library], bounds)
    roundings, reason, exact = centroid_tolerance(library, expected)
    theorem = (
        f"EachWithin (spectralSubbandCentroids {size} {cast(rate)} {style} {cast(low)} {cast(high)} {count}\n"
        f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} :=\n"
        f"  spectralSubbandCentroids_within (cs := {centroids}) rfl\n    {centroids}_fixed\n    {DECIDE}"
    )
    arguments = arguments_of(size, rate, style, low, high, count)
    out.add("spectral_subband_centroids", series, theorem, expected, True, arguments, roundings, reason, exact, name)
    return bounds


def spectral_subband_centroids_level_record(out, written, series, qs, of, of_qs, level, rewriting, *filterbank):
    """Adds the record of the subband centroids of a spectrum whose
    amplitudes are those of the spectrum `of` times a level, by the law of
    the level: the centroids are those of `of`."""
    size, rate, style, low, high, count = filterbank
    assert qs == [level * a for a in of_qs[: size // 2]] + of_qs[size // 2 :]
    rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
    centroids, bounds = mel_centroids(out, written, of, of_qs, size, rate, style, low, high, count)
    library = library_centroids(qs, size, rate, style, low, high, count)
    assert all(lo - Fraction(1, 10**40) <= c.exact <= hi + Fraction(1, 10**40) for c, (lo, hi) in zip(library, bounds))
    expected, errors = stated_bounds([c.exact for c in library], bounds)
    roundings, reason, exact = centroid_tolerance(library, expected)
    theorem = (
        f"EachWithin (spectralSubbandCentroids {size} {cast(rate)} {style} {cast(low)} {cast(high)} {count}\n"
        f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} := by\n"
        f"  rw [{rewriting}]\n"
        f"  exact spectralSubbandCentroids_within_at_level (cs := {centroids}) rfl\n"
        f"    {centroids}_fixed\n    {DECIDE}"
    )
    arguments = arguments_of(size, rate, style, low, high, count)
    out.add("spectral_subband_centroids", series, theorem, expected, True, arguments, roundings, reason, exact)


def filterbank_entropies_record(out, written, name, series, qs, size, rate, style, low, high, count):
    """Adds the record of the band entropies of a complex spectrum of real
    parts then imaginary parts. Returns what the library has for the log
    determinant of each filter, as `library_entropies` gives it."""
    assert len(qs) == size
    rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
    setting, bounds, _ = mel_entropies(out, written, series, qs, size, rate, style, low, high, count)
    library, logs = library_entropies(qs, size, rate, style, low, high, count)
    assert all(lo - Fraction(1, 10**40) <= c.exact <= hi + Fraction(1, 10**40) for c, (lo, hi) in zip(library, bounds))
    expected, errors = stated_bounds([c.exact for c in library], bounds)
    roundings = roundings_of(library, expected)
    theorem = (
        f"EachWithin (filterbankEntropies {size} {cast(rate)} {style} {cast(low)} {cast(high)} {count}\n"
        f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} :=\n"
        f"  filterbankEntropies_within (cs := passed_of_{setting}) (ds := determinants_of_{setting})\n"
        f"    (ls := log_determinants_of_{setting}) rfl rfl\n"
        f"    determinants_of_{setting}_fixed rfl\n"
        f"    log_determinants_of_{setting}_fixed\n    {DECIDE}"
    )
    arguments = arguments_of(size, rate, style, low, high, count)
    out.add("filterbank_entropies", series, theorem, expected, True, arguments, roundings, entropy_reason(roundings), False, name)
    return logs


def filterbank_entropies_level_record(out, written, series, qs, of, of_qs, level, rewriting, *filterbank):
    """Adds the record of the band entropies of a complex spectrum that is
    the spectrum `of` times a level, by the law of the level: twice the
    logarithm of the level more where the filter passes a bin."""
    size, rate, style, low, high, count = filterbank
    assert qs == [level * q for q in of_qs]
    rate, low, high = Fraction(rate), Fraction(low), Fraction(high)
    setting, entropies, counts = mel_entropies(out, written, of, of_qs, size, rate, style, low, high, count)
    shift = shift_of(level)
    twice = Bounds.mul(Bounds.exactly(2), rational(shift))
    bounds = [Bounds.add(entropy, twice) if passing else entropy for entropy, passing in zip(entropies, counts)]
    library, _ = library_entropies(qs, size, rate, style, low, high, count)
    assert all(lo - Fraction(1, 10**40) <= c.exact <= hi + Fraction(1, 10**40) for c, (lo, hi) in zip(library, bounds))
    expected, errors = stated_bounds([c.exact for c in library], bounds)
    roundings = roundings_of(library, expected)
    theorem = (
        f"EachWithin (filterbankEntropies {size} {cast(rate)} {style} {cast(low)} {cast(high)} {count}\n"
        f"      ({series}.map (↑) : List ℝ))\n    {pairs(expected, errors)} := by\n"
        f"  rw [{rewriting}]\n"
        f"  exact filterbankEntropies_within_at_level (cs := passed_of_{setting}) (ds := determinants_of_{setting})\n"
        f"    (ls := log_determinants_of_{setting}) (shift := ({shift[0]}, {shift[1]})) rfl rfl\n"
        f"    determinants_of_{setting}_fixed rfl\n"
        f"    log_determinants_of_{setting}_fixed\n    {DECIDE}"
    )
    arguments = arguments_of(size, rate, style, low, high, count)
    out.add("filterbank_entropies", series, theorem, expected, True, arguments, roundings, entropy_reason(roundings), False)


def entropy_reason(roundings):
    """Why the library's band entropies are within a number of roundings of
    the largest of the exact ones."""
    return (
        f"at most {roundings} times the rounding of the largest entropy: the library's expressions carried "
        "from the exact values, through the points of the filterbank on the mel scale, the gains, the products, "
        "the sums and the quotients by the count of the bins, the square roots, the correlation and one less "
        f"its square, the logarithms, the floor and the constant, {CALLS}, and every comparison of a bin's "
        "frequency with a point, of one less the square of a correlation with its threshold, of two log "
        "determinants and of a log determinant with the floor decided by the bounds"
    )


def main():
    out = Certificates()
    stored = {series: out.series(series, *parts) for series, parts in SERIES.items()}
    written = {}

    for name, (series, *filterbank) in RECORDS.items():
        with out.varying(VARIES.get(name)):
            mel_log_energies_record(out, written, name, series, stored[series], *filterbank)
            energies_name = name.replace(MEL_LOG_NAME, MEL_NAME)
            mel_energies_record(out, written, energies_name, series, stored[series], *filterbank)

    for name, (series, *filterbank) in CEPSTRA.items():
        with out.varying(VARIES.get(name)):
            mel_cepstrum_record(out, written, name, series, stored[series], *filterbank)

    # One power above 0 leaves eleven filters at the floor, and at the least
    # level each of the two energies above 0 is a normal double
    filterbank = (64, SIZED_RATE, *DEFAULT)
    out.blocks.append(
        f"theorem {LEAST_POWER}_eq :\n    {LEAST_POWER} = {ONE_POWER}.map ({lean(LEAST_LEVEL)} * ·) :=\n  by decide +kernel\n"
    )
    least = (stored[LEAST_POWER], ONE_POWER, stored[ONE_POWER], LEAST_LEVEL, f"{LEAST_POWER}_eq, map_cast_times")
    gains = library_gains(64, Fraction(SIZED_RATE), DEFAULT[0], *(Fraction(value) for value in DEFAULT[1:3]), DEFAULT[3])
    passing = [row[POWER_BIN].exact for row in gains if row[POWER_BIN] is not None]
    assert len(passing) == 2
    assert min(passing) * LEAST_LEVEL >= Fraction(1, 2**1022) > min(passing) * LEAST_LEVEL / 2
    with out.varying("threshold"):
        mel_log_energies_record(out, written, None, ONE_POWER, stored[ONE_POWER], *filterbank)
        mel_cepstrum_record(out, written, None, ONE_POWER, stored[ONE_POWER], *filterbank)
        mel_log_energies_level_record(out, written, LEAST_POWER, *least, *filterbank)
        mel_cepstrum_level_record(out, written, LEAST_POWER, *least, *filterbank)

    sized = Certificates()
    sized_written = {}
    for series, varies in GRID.items():
        xs = sized.shared(series, *SHARED[series])
        filterbank = (2 * len(xs), SIZED_RATE, *DEFAULT)
        with sized.varying(varies):
            mel_log_energies_record(sized, sized_written, None, series, xs, *filterbank)
            mel_energies_record(sized, sized_written, None, series, xs, *filterbank)
            mel_cepstrum_record(sized, sized_written, None, series, xs, *filterbank, tables=SIZED_TABLES)
    # No mel filter passes the one bin of a transform of 2 points, at 0 Hz
    xs = sized.shared(ONE_VALUE, *SHARED[ONE_VALUE])
    with sized.varying("count_least"):
        mel_energies_record(sized, sized_written, None, ONE_VALUE, xs, 2, SIZED_RATE, *DEFAULT)
    for series, (of, level, rewriting, varies) in LEVELS.items():
        xs, of_xs = sized.shared(series, *SHARED[series]), sized.shared(of, *SHARED[of])
        filterbank = (2 * len(xs), SIZED_RATE, *DEFAULT)
        with sized.varying(varies):
            mel_log_energies_level_record(sized, sized_written, series, xs, of, of_xs, level, rewriting, *filterbank)
            mel_energies_record(sized, sized_written, None, series, xs, *filterbank, of=(of, of_xs, level))
            mel_cepstrum_level_record(
                sized, sized_written, series, xs, of, of_xs, level, rewriting, *filterbank, tables=SIZED_TABLES
            )
    for series in SIZED:
        xs = sized.shared(series, *SHARED[series])
        filterbank = (2 * len(xs), SIZED_RATE, *SIZED_FILTERS)
        mel_log_energies_record(sized, sized_written, f"{MEL_LOG_NAME}_{series}_{SIZED_NAME}", series, xs, *filterbank)
        mel_energies_record(sized, sized_written, f"{MEL_NAME}_{series}_{SIZED_NAME}", series, xs, *filterbank)
        mel_cepstrum_record(
            sized, sized_written, f"{MEL_CEPSTRUM_NAME}_{series}_{SIZED_NAME}", series, xs, *filterbank, tables=SIZED_TABLES
        )
    sized.store(
        "mel_filterbank",
        "MelFilterbank",
        ["Filterbank"],
        "the energies, the log energies and the cepstral coefficients of the mel filterbank at each count of bins "
        "and at each level",
        script="filterbank",
    )

    for name, (series, *filterbank) in SUBBANDS.items():
        with out.varying(VARIES.get(name)):
            bounds = spectral_subband_centroids_record(out, written, name, series, stored[series], *filterbank)
        assert (sum(bound == (EMPTY_FREQUENCY, EMPTY_FREQUENCY) for bound in bounds) == 1) == (filterbank[1] == 44100)

    # Two filters pass the one amplitude above 0, and the other eleven have
    # a denominator of 0. At the least level each product is a normal double
    filterbank = (64, SIZED_RATE, *DEFAULT)
    out.blocks.append(
        f"theorem {LEAST_AMPLITUDE}_eq :\n"
        f"    {LEAST_AMPLITUDE} = amplitudesTimes ({lean(LEAST_LEVEL)}) {ONE_AMPLITUDE} :=\n  by decide +kernel\n"
    )
    with out.varying("threshold"):
        bounds = spectral_subband_centroids_record(
            out, written, None, ONE_AMPLITUDE, stored[ONE_AMPLITUDE], *filterbank
        )
        assert sum(bound == (EMPTY_FREQUENCY, EMPTY_FREQUENCY) for bound in bounds) == 11
        spectral_subband_centroids_level_record(
            out,
            written,
            LEAST_AMPLITUDE,
            stored[LEAST_AMPLITUDE],
            ONE_AMPLITUDE,
            stored[ONE_AMPLITUDE],
            LEAST_LEVEL,
            f"{LEAST_AMPLITUDE}_eq",
            *filterbank,
        )

    bands = Certificates()
    bands_written = {}
    for series, varies in CENTROID_GRID.items():
        qs = bands.shared(series, *SHARED[series])
        with bands.varying(varies):
            spectral_subband_centroids_record(bands, bands_written, None, series, qs, len(qs), SIZED_RATE, *DEFAULT)
    for series, (of, level, law, varies) in CENTROID_LEVELS.items():
        qs, of_qs = bands.shared(series, *SHARED[series]), bands.shared(of, *SHARED[of])
        rewriting = f"{series}, {law} (xs := {of}) (half := {len(qs) // 2}) (by decide +kernel)"
        with bands.varying(varies):
            spectral_subband_centroids_level_record(
                bands, bands_written, series, qs, of, of_qs, level, rewriting, len(qs), SIZED_RATE, *DEFAULT
            )
    bands.store(
        "spectral_subband_centroids",
        "SpectralSubbandCentroids",
        ["Filterbank"],
        "the subband centroids of the mel filterbank at each count of bins and at each level",
        script="filterbank",
    )

    for name, (series, *filterbank) in ENTROPIES.items():
        with out.varying(VARIES.get(name)):
            logs = filterbank_entropies_record(out, written, name, series, stored[series], *filterbank)
        ranks = sum(value == "rank" for value in logs)
        assert (logs[0] is None and ranks == 3) == (filterbank[1] == 44100)

    # Two filters pass both parts above 0, and the determinant of every other
    # is 0. At the least level each second moment is a normal double
    filterbank = (64, SIZED_RATE, *DEFAULT)
    out.blocks.append(
        f"theorem {LEAST_PARTS}_eq :\n"
        f"    {LEAST_PARTS} = {TWO_PARTS}.map ({lean(LEAST_PARTS_LEVEL)} * ·) :=\n  by decide +kernel\n"
    )
    moments = []
    for row in library_gains(64, Fraction(SIZED_RATE), DEFAULT[0], Fraction(DEFAULT[1]), Fraction(DEFAULT[2]), 13):
        passing = sum(gain is not None for gain in row)
        moments += [row[k].exact ** 2 / passing for k in PART_BINS if row[k] is not None]
    least = min(moments) * LEAST_PARTS_LEVEL**2
    assert least >= Fraction(1, 2**1022) > least / 4
    with out.varying("threshold"):
        logs = filterbank_entropies_record(out, written, None, TWO_PARTS, stored[TWO_PARTS], *filterbank)
        assert sum(isinstance(value, Carried) for value in logs) == 2
        filterbank_entropies_level_record(
            out,
            written,
            LEAST_PARTS,
            stored[LEAST_PARTS],
            TWO_PARTS,
            stored[TWO_PARTS],
            LEAST_PARTS_LEVEL,
            f"{LEAST_PARTS}_eq, map_cast_times",
            *filterbank,
        )

    entropies = Certificates()
    entropies_written = {}
    for series, varies in ENTROPY_GRID.items():
        qs = entropies.shared(series, *SHARED[series])
        with entropies.varying(varies):
            filterbank_entropies_record(entropies, entropies_written, None, series, qs, len(qs), SIZED_RATE, *DEFAULT)
    for series, (of, level, rewriting, varies) in LEVELS.items():
        qs, of_qs = entropies.shared(series, *SHARED[series]), entropies.shared(of, *SHARED[of])
        with entropies.varying(varies):
            filterbank_entropies_level_record(
                entropies, entropies_written, series, qs, of, of_qs, level, rewriting, len(qs), SIZED_RATE, *DEFAULT
            )
    entropies.store(
        "filterbank_entropies",
        "FilterbankEntropies",
        ["Filterbank"],
        "the band entropies of the mel filterbank at each count of bins and at each level",
        script="filterbank",
    )

    for name, (series, *filterbank) in GAMMATONES.items():
        with out.varying(VARIES.get(name)):
            gammatone_log_energies_record(out, written, name, series, stored[series], *filterbank)
            energies_name = name.replace(GAMMATONE_LOG_NAME, GAMMATONE_NAME)
            gammatone_energies_record(out, written, energies_name, series, stored[series], *filterbank)

    for name, (series, *filterbank) in GAMMATONE_CEPSTRA.items():
        with out.varying(VARIES.get(name)):
            gammatone_cepstrum_record(out, written, name, series, stored[series], *filterbank)

    # Every gammatone filter passes the one power above 0, five of them less
    # than the floor, and at the least level each energy is a normal double
    filterbank = (64, SIZED_RATE, *GAMMATONE_DEFAULT)
    out.blocks.append(
        f"theorem {LEAST_GAMMATONE_POWER}_eq :\n"
        f"    {LEAST_GAMMATONE_POWER} = {ONE_POWER}.map ({lean(LEAST_GAMMATONE_LEVEL)} * ·) :=\n  by decide +kernel\n"
    )
    least = (
        stored[LEAST_GAMMATONE_POWER],
        ONE_POWER,
        stored[ONE_POWER],
        LEAST_GAMMATONE_LEVEL,
        f"{LEAST_GAMMATONE_POWER}_eq, map_cast_times",
    )
    gains = library_gammatone_gains(64, Fraction(SIZED_RATE), *(Fraction(value) for value in GAMMATONE_DEFAULT[:2]), 13)
    passing = [row[POWER_BIN].exact for row in gains]
    assert sum(2**52 * gain < max(passing) for gain in passing) == 5
    assert min(passing) * LEAST_GAMMATONE_LEVEL >= Fraction(1, 2**1022) > min(passing) * LEAST_GAMMATONE_LEVEL / 2
    with out.varying("threshold"):
        gammatone_log_energies_record(out, written, None, ONE_POWER, stored[ONE_POWER], *filterbank)
        gammatone_cepstrum_record(out, written, None, ONE_POWER, stored[ONE_POWER], *filterbank)
        gammatone_log_energies_level_record(out, written, LEAST_GAMMATONE_POWER, *least, *filterbank)
        gammatone_cepstrum_level_record(out, written, LEAST_GAMMATONE_POWER, *least, *filterbank)

    sized = Certificates()
    sized_written = {}
    for series, varies in GAMMATONE_GRID.items():
        xs = sized.shared(series, *SHARED[series])
        filterbank = (2 * len(xs), SIZED_RATE, *GAMMATONE_DEFAULT)
        with sized.varying(varies):
            gammatone_log_energies_record(sized, sized_written, None, series, xs, *filterbank)
            gammatone_energies_record(sized, sized_written, None, series, xs, *filterbank)
            gammatone_cepstrum_record(sized, sized_written, None, series, xs, *filterbank, tables=GAMMATONE_TABLES)
    for series, (of, level, rewriting, varies) in LEVELS.items():
        xs, of_xs = sized.shared(series, *SHARED[series]), sized.shared(of, *SHARED[of])
        filterbank = (2 * len(xs), SIZED_RATE, *GAMMATONE_DEFAULT)
        with sized.varying(varies):
            gammatone_log_energies_level_record(
                sized, sized_written, series, xs, of, of_xs, level, rewriting, *filterbank
            )
            gammatone_energies_record(sized, sized_written, None, series, xs, *filterbank, of=(of, of_xs, level))
            gammatone_cepstrum_level_record(
                sized, sized_written, series, xs, of, of_xs, level, rewriting, *filterbank, tables=GAMMATONE_TABLES
            )
    sized.store(
        "gammatone_filterbank",
        "GammatoneFilterbank",
        ["Filterbank"],
        "the energies, the log energies and the cepstral coefficients of the gammatone filterbank at each count of "
        "bins and at each level",
        script="filterbank",
    )

    out.store("filterbank", "Filterbank", ["Filterbank"], "the features of a filterbank")


def pairs_of(roots):
    """The bounds of each root as a Lean list."""
    return "[" + ",\n      ".join(f"(({lean(lo)} : ℚ), ({lean(hi)} : ℚ))" for lo, hi in roots) + "]"


if __name__ == "__main__":
    main()
