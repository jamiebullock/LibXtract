# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the series that the records of several features share, and their
definitions for Lean.

usage: lean_series.py

The series go to ../series and the definition of each to a module of its
name in spec/XtractSpec/Records/Series, so that a records module imports
the series it takes and no other. The script of each family of features
takes a series from SERIES by its name, and its records name it as their
data.

A seeded series has values of two decimal places from a recurrence that is
written out here, so that it depends on no library's random numbers: the
name of a series gives its length and its seed. The others are the first
seeded series times a power of two up and down, which is exact in doubles, a
series of one value repeated, and series of one value and of two. A feature
whose cost grows as the square of the count takes the seeded series of 256
values, the first of which is also there times a power of two up and down,
and a series of 256 values of one value repeated. The entropies that count
matching templates take seeded series of whole numbers of steps of 0.03,
where many values are within their default tolerance of 0.2 of each other
and no two are that far apart: 256 values from 0 to 1.2, the same times a
power of two up and down, 256 values from -0.6 to 0.6, and 64 values from 0
to 1.2. A feature whose record has a
theorem for the logarithm of each of its values takes a seeded series of 64
values, which is also there times a power of two up and down, and a series of
64 values of one value repeated. A feature of two frames with such
theorems takes a seeded series of 128 values, two frames of 64, which is
also there times a power of two up and down, 128 values of one value
repeated, and a seeded series of 400 values. A feature of a complex spectrum
takes a series as the real parts of its bins and then the imaginary parts,
and has also a seeded series of 128 values of both signs and 40 values that
are a cycle of eight. A feature that has a result only where the last value
is the largest takes seeded series of 1023 values from 0.01 to 9.98, and
from -9.99 to 9.98, with 9.99 after them, the first of those times a power
of two up and down, and one of 4095 values with 9.99 after them. A feature
that searches a series for a period has a wave on which the search of `f0`
by lags finds none, since its period is above half the count: 0.9 times a
sine of 160/123 periods in the count, 0.2 times a sine of three times as
many and 0.03 times a sine of 10.4 periods, to two places. It is there at
256 values and at 1024, and at 256 values plus 2, where every value is above
0, with that series times a power of two up and down.
A feature of the period that reads a series through its normalised square
difference, which has no result at a series of one sign, has a tone of 22
periods in 1024 values: 0.9 times a sine of a period of 46.5 values, 0.3
times a sine of half that period and 0.05 times a sine of a period of 170/13
values, to two places. It is there at 1024 values, times a power of two up
and down, and at 4096 values. A feature that counts the pairs of the levels
of a grid takes seeded grids of 1024 and of 4096 whole numbers from 0 to 7.
A feature of two frames that reads each in segments of 256 values takes
seeded series of 768 values, the least count it accepts, of 896 and of 2048,
and the first seeded series over the power of two that leaves its least value
in the range of the least normal doubles, where the square of every value is
below the least double.

A spectrum is the amplitudes of its bins, then the frequencies of the same
bins, which are those of a transform at 44100 Hz from 0 Hz. The seeded
spectra have seeded amplitudes, and the others are the first of them with
its amplitudes times a power of two up and down, one amplitude in every bin,
a spectrum of one bin, one of two bins whose amplitudes sum to the least
double above 0 that the script that reads a series accepts, and one of two
bins 128 Hz apart with an amplitude of 1 in the first and of 2^-740 in the
second, whose standard deviation is 2^-363, one of two bins 2^-200 Hz apart
with amplitudes of 2^240 and of 2^-240, whose third and fourth moments about
the first are below the least double, one of two bins whose frequencies are
100 Hz and the next double above it, and one of two bins at 0 Hz and 2^-536
Hz, whose squared deviations from their mean sum to 2^-1073, the least sum
above 0 that two frequencies have.

A harmonic spectrum is the amplitudes of its bins, then their frequencies,
and a bin that holds no harmonic is empty, with an amplitude of 0 and a
frequency of -1. Harmonic h of a seeded one is in bin 4h, at the frequency
of that bin, with a seeded amplitude. The others are the first of them with
its amplitudes times a power of two up and down, one amplitude in every
harmonic, five harmonics of which the first, the second and the fifth have
the least amplitude that the script that reads a series accepts and the
others an amplitude of 0, and one harmonic whose amplitude has the least
square above 0.

A matrix is square and stored by rows. A seeded matrix of covariances has a
seeded value between 0.01 and 0.99 in each place, or between -0.99 and 0.99,
and 2 more than that on its diagonal, so that the square of each covariance
is below the product of the two variances. Its values below the diagonal are
not those above it. The others are the first of them times a power of two up
and down. A seeded matrix of correlations is symmetric, with a seeded value
in the same ranges for each pair of rows and 1 on its diagonal, and one more
has a correlation of 1 for every pair.

The energies of Bark bands are a list of 26, one for each band: energies
from 2e-7 to 900, the same times a power of two up and down, seeded energies
of both signs, and one energy in every band.

An autocorrelation is the sum, at each lag from 0, of the products of the
seeded whole numbers that lag apart: 32 lags of 16384 numbers from -45 to
55, whose mean leaves every lag above 0, the same times a power of two up
and down, 16 lags of as many such numbers, 32 lags of 1024 numbers from -99
to 99, with lags of both signs, and 128 lags of 4096 such numbers.
"""

import math
import sys
import textwrap
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import (
    REFERENCE,
    ROOT,
    SHARED_SERIES,
    decimal_pi,
    recursion_limit,
    series_definition,
    series_file,
    write,
)

# The multiplier and the increment of Knuth's MMIX generator
MULTIPLIER = 6364136223846793005
INCREMENT = 1442695040888963407


def hundredths(seed, count, least, greatest):
    """`count` whole numbers from `least` to `greatest`: the state of a
    linear congruential recurrence modulo 2^64 that starts at the seed, and
    after each step its upper 32 bits scaled to the range."""
    state = seed
    values = []
    for _ in range(count):
        state = (MULTIPLIER * state + INCREMENT) % 2**64
        values.append(least + ((state >> 32) * (greatest - least + 1) >> 32))
    return values


def decimal(value):
    """A whole number of hundredths as a decimal of two places."""
    return f"{'-' if value < 0 else ''}{abs(value) // 100}.{abs(value) % 100:02d}"


def seeded(seed, count, least, greatest, step=1):
    """Seeded whole numbers from `least` to `greatest`, each times `step`
    hundredths."""
    return [decimal(step * value) for value in hundredths(seed, count, least, greatest)]


def scaled(values, power):
    """The decimals whose nearest doubles are those of `values` times 2 to
    the power, which the multiplication gives exactly."""
    doubles = [float(value) * 2.0**power for value in values]
    for double, value in zip(doubles, values):
        assert Fraction(double) == Fraction(float(value)) * Fraction(2) ** power
    return [repr(double) for double in doubles]


def sine_of_turns(turns, pi):
    """The sine of a fraction of a turn to 45 digits, by its series."""
    turns %= 1
    if turns > Fraction(1, 2):
        turns -= 1
    angle = 2 * pi * turns.numerator / turns.denominator
    term, total, power = angle, angle, 1
    while abs(term) > Decimal(10) ** -45:
        term = -term * angle * angle / ((power + 1) * (power + 2))
        total += term
        power += 2
    return total


def wave(count, offset):
    """`count` values of two places: a whole number of hundredths, `offset`,
    and three sines, of 160/123 periods in the count from 1/20 of a turn, of
    three times as many from 1/10 of a turn, and of 10.4 periods, times 0.9,
    0.2 and 0.03."""
    values = []
    with localcontext() as context:
        context.prec = 50
        pi = +decimal_pi()
        for n in range(count):
            value = (
                offset
                + 90 * sine_of_turns(Fraction(160 * n, 123 * count) + Fraction(1, 20), pi)
                + 20 * sine_of_turns(Fraction(480 * n, 123 * count) + Fraction(1, 10), pi)
                + 3 * sine_of_turns(Fraction(52 * n, 5 * count), pi)
            )
            hundredths_of = value.to_integral_value()
            # Far enough from the middle of two hundredths that the digits decide the rounding
            assert abs(abs(value - hundredths_of) - Decimal("0.5")) > Decimal(10) ** -30
            values.append(decimal(int(hundredths_of)))
    return values


def tone(count):
    """`count` values of two places: three sines, of a period of 93/2 values
    from 1/20 of a turn, of half that period from 1/10 of a turn, and of a
    period of 170/13 values, times 0.9, 0.3 and 0.05."""
    values = []
    with localcontext() as context:
        context.prec = 50
        pi = +decimal_pi()
        for n in range(count):
            value = (
                90 * sine_of_turns(Fraction(2 * n, 93) + Fraction(1, 20), pi)
                + 30 * sine_of_turns(Fraction(4 * n, 93) + Fraction(1, 10), pi)
                + 5 * sine_of_turns(Fraction(13 * n, 170), pi)
            )
            hundredths_of = value.to_integral_value()
            # Far enough from the middle of two hundredths that the digits decide the rounding
            assert abs(abs(value - hundredths_of) - Decimal("0.5")) > Decimal(10) ** -30
            values.append(decimal(int(hundredths_of)))
    return values


POSITIVE = "positive_1024_seed_1"
SIGNED = "signed_1024_seed_2"
LARGE = "positive_4096_seed_3"
# The power of two that the first series is scaled by
SCALE = 16
SCALED_UP = f"{POSITIVE}_times_{2**SCALE}"
SCALED_DOWN = f"{POSITIVE}_over_{2**SCALE}"
CONSTANT = "constant_1024"
ONE_VALUE = "one_value"
TWO_VALUES = "two_values"
# The series of the features whose cost grows as the square of the count
POSITIVE_256 = "positive_256_seed_8"
SIGNED_256 = "signed_256_seed_9"
SCALED_UP_256 = f"{POSITIVE_256}_times_{2**SCALE}"
SCALED_DOWN_256 = f"{POSITIVE_256}_over_{2**SCALE}"
CONSTANT_256 = "constant_256"
# The series of the entropies that count matching templates
STEPS = "steps_256_seed_17"
SIGNED_STEPS = "signed_steps_256_seed_18"
STEPS_UP = f"{STEPS}_times_{2**SCALE}"
STEPS_DOWN = f"{STEPS}_over_{2**SCALE}"
FEW_STEPS = "steps_64_seed_19"
# The series of the features whose records bound a logarithm for each value
POSITIVE_64 = "positive_64_seed_22"
SCALED_UP_64 = f"{POSITIVE_64}_times_{2**SCALE}"
SCALED_DOWN_64 = f"{POSITIVE_64}_over_{2**SCALE}"
CONSTANT_64 = "constant_64"
# The same for the features of two frames: two frames of 64 values and of 200
POSITIVE_128 = "positive_128_seed_23"
SCALED_UP_128 = f"{POSITIVE_128}_times_{2**SCALE}"
SCALED_DOWN_128 = f"{POSITIVE_128}_over_{2**SCALE}"
CONSTANT_128 = "constant_128"
POSITIVE_400 = "positive_400_seed_24"
# Series that end at their largest value
PEAKED = "positive_1024_seed_26_ending_at_its_peak"
PEAKED_UP = f"{PEAKED}_times_{2**SCALE}"
PEAKED_DOWN = f"{PEAKED}_over_{2**SCALE}"
SIGNED_PEAKED = "signed_1024_seed_27_ending_at_its_peak"
LARGE_PEAKED = "positive_4096_seed_28_ending_at_its_peak"
# Complex spectra, the real parts of the bins and then the imaginary parts:
# 64 bins of both signs, and 20 bins whose parts are a cycle of eight values
SIGNED_128 = "signed_128_seed_25"
COMPLEX_CYCLE = "twenty_complex_bins_cycle"
# Waves on which a search by lags finds no period
WAVE = "wave_256_plus_2"
WAVE_UP = f"{WAVE}_times_{2**SCALE}"
WAVE_DOWN = f"{WAVE}_over_{2**SCALE}"
SIGNED_WAVE = "wave_256"
LARGE_WAVE = "wave_1024"
# A tone, whose normalised square difference has a key maximum at each period
TONE = "tone_1024"
TONE_UP = f"{TONE}_times_{2**SCALE}"
TONE_DOWN = f"{TONE}_over_{2**SCALE}"
LARGE_TONE = "tone_4096"
# Two frames that are read in segments of 256 values
POSITIVE_2048 = "positive_2048_seed_29"
POSITIVE_896 = "positive_896_seed_30"
POSITIVE_768 = "positive_768_seed_31"
# The power of two that the first series is over where its least value is below twice the least normal double
LEAST_SCALE = 1015
LEAST_LEVEL = f"{POSITIVE}_at_the_least_level"

# A series is a prefix, then a cycle taken a number of times
SERIES = {
    POSITIVE: (seeded(1, 1024, 1, 999), [], 0),
    SIGNED: (seeded(2, 1024, -999, 999), [], 0),
    LARGE: (seeded(3, 4096, 1, 999), [], 0),
}
SERIES[SCALED_UP] = (scaled(SERIES[POSITIVE][0], SCALE), [], 0)
SERIES[SCALED_DOWN] = (scaled(SERIES[POSITIVE][0], -SCALE), [], 0)
SERIES[CONSTANT] = ([], ["2.75"], 1024)
SERIES[ONE_VALUE] = (["1.25"], [], 0)
SERIES[TWO_VALUES] = (["1.25", "-0.5"], [], 0)
SERIES[POSITIVE_256] = (seeded(8, 256, 1, 999), [], 0)
SERIES[SIGNED_256] = (seeded(9, 256, -999, 999), [], 0)
SERIES[SCALED_UP_256] = (scaled(SERIES[POSITIVE_256][0], SCALE), [], 0)
SERIES[SCALED_DOWN_256] = (scaled(SERIES[POSITIVE_256][0], -SCALE), [], 0)
SERIES[CONSTANT_256] = ([], ["2.75"], 256)
SERIES[STEPS] = (seeded(17, 256, 0, 40, step=3), [], 0)
SERIES[SIGNED_STEPS] = (seeded(18, 256, -20, 20, step=3), [], 0)
SERIES[STEPS_UP] = (scaled(SERIES[STEPS][0], SCALE), [], 0)
SERIES[STEPS_DOWN] = (scaled(SERIES[STEPS][0], -SCALE), [], 0)
SERIES[FEW_STEPS] = (seeded(19, 64, 0, 40, step=3), [], 0)
SERIES[POSITIVE_64] = (seeded(22, 64, 1, 999), [], 0)
SERIES[SCALED_UP_64] = (scaled(SERIES[POSITIVE_64][0], SCALE), [], 0)
SERIES[SCALED_DOWN_64] = (scaled(SERIES[POSITIVE_64][0], -SCALE), [], 0)
SERIES[CONSTANT_64] = ([], ["2.75"], 64)
SERIES[POSITIVE_128] = (seeded(23, 128, 1, 999), [], 0)
SERIES[SCALED_UP_128] = (scaled(SERIES[POSITIVE_128][0], SCALE), [], 0)
SERIES[SCALED_DOWN_128] = (scaled(SERIES[POSITIVE_128][0], -SCALE), [], 0)
SERIES[CONSTANT_128] = ([], ["2.75"], 128)
SERIES[POSITIVE_400] = (seeded(24, 400, 1, 999), [], 0)
SERIES[SIGNED_128] = (seeded(25, 128, -999, 999), [], 0)
SERIES[PEAKED] = (seeded(26, 1023, 1, 998) + ["9.99"], [], 0)
SERIES[PEAKED_UP] = (scaled(SERIES[PEAKED][0], SCALE), [], 0)
SERIES[PEAKED_DOWN] = (scaled(SERIES[PEAKED][0], -SCALE), [], 0)
SERIES[SIGNED_PEAKED] = (seeded(27, 1023, -999, 998) + ["9.99"], [], 0)
SERIES[LARGE_PEAKED] = (seeded(28, 4095, 1, 998) + ["9.99"], [], 0)
SERIES[COMPLEX_CYCLE] = ([], ["0.6", "-0.1", "0.9", "-0.3", "0.05", "-0.7", "0.2", "-0.8"], 5)
SERIES[WAVE] = (wave(256, 200), [], 0)
SERIES[WAVE_UP] = (scaled(SERIES[WAVE][0], SCALE), [], 0)
SERIES[WAVE_DOWN] = (scaled(SERIES[WAVE][0], -SCALE), [], 0)
SERIES[SIGNED_WAVE] = (wave(256, 0), [], 0)
SERIES[LARGE_WAVE] = (wave(1024, 0), [], 0)
SERIES[TONE] = (tone(1024), [], 0)
SERIES[TONE_UP] = (scaled(SERIES[TONE][0], SCALE), [], 0)
SERIES[TONE_DOWN] = (scaled(SERIES[TONE][0], -SCALE), [], 0)
SERIES[LARGE_TONE] = (tone(4096), [], 0)
SERIES[POSITIVE_2048] = (seeded(29, 2048, 1, 999), [], 0)
SERIES[POSITIVE_896] = (seeded(30, 896, 1, 999), [], 0)
SERIES[POSITIVE_768] = (seeded(31, 768, 1, 999), [], 0)
SERIES[LEAST_LEVEL] = (scaled(SERIES[POSITIVE][0], -LEAST_SCALE), [], 0)
assert sys.float_info.min <= min(float(value) for value in SERIES[LEAST_LEVEL][0]) < 2 * sys.float_info.min

SAMPLE_RATE = 44100


def frequencies(bins):
    """The frequencies of the bins of a transform of twice as many samples,
    from 0 Hz, each of which is a double."""
    return [str(k * Decimal(SAMPLE_RATE) / (2 * bins)) for k in range(bins)]


SPECTRUM_BINS = 512
SPECTRUM = f"spectrum_{SPECTRUM_BINS}_bins_seed_4"
LARGE_SPECTRUM = "spectrum_2048_bins_seed_5"
SPECTRUM_UP = f"{SPECTRUM}_times_{2**SCALE}"
SPECTRUM_DOWN = f"{SPECTRUM}_over_{2**SCALE}"
FLAT_SPECTRUM = f"flat_spectrum_{SPECTRUM_BINS}_bins"
ONE_BIN = "spectrum_of_one_bin"
LEAST_AMPLITUDE = "spectrum_with_the_least_amplitude_sum"
SMALL_DEVIATION = "spectrum_with_a_small_standard_deviation"
SMALL_MOMENTS = "spectrum_with_small_third_and_fourth_moments"

AMPLITUDES = seeded(4, SPECTRUM_BINS, 1, 999)
SERIES[SPECTRUM] = (AMPLITUDES + frequencies(SPECTRUM_BINS), [], 0)
SERIES[LARGE_SPECTRUM] = (seeded(5, 2048, 1, 999) + frequencies(2048), [], 0)
SERIES[SPECTRUM_UP] = (scaled(AMPLITUDES, SCALE) + frequencies(SPECTRUM_BINS), [], 0)
SERIES[SPECTRUM_DOWN] = (scaled(AMPLITUDES, -SCALE) + frequencies(SPECTRUM_BINS), [], 0)
SERIES[FLAT_SPECTRUM] = (["2.75"] * SPECTRUM_BINS + frequencies(SPECTRUM_BINS), [], 0)
SERIES[ONE_BIN] = (["1.25", "100"], [], 0)
SERIES[LEAST_AMPLITUDE] = ([repr(float.fromhex("0x1p-1022")), "0", "100", "200"], [], 0)
SERIES[SMALL_DEVIATION] = (["1", repr(float.fromhex("0x1p-740")), "100", "228"], [], 0)
SERIES[SMALL_MOMENTS] = (
    [repr(float.fromhex("0x1p240")), repr(float.fromhex("0x1p-240")), "0", repr(float.fromhex("0x1p-200"))],
    [],
    0,
)

ADJACENT = "spectrum_of_two_bins_at_adjacent_frequencies"
LEAST_SPREAD = "spectrum_with_the_least_frequency_spread"
SERIES[ADJACENT] = (["1", "3", "100", repr(math.nextafter(100.0, math.inf))], [], 0)
SERIES[LEAST_SPREAD] = (["1", "3", "0", repr(float.fromhex("0x1p-536"))], [], 0)

# The bins from one harmonic to the next
HARMONIC_SPACING = 4


def harmonics(amplitudes, bins):
    """A harmonic spectrum of `bins` bins with the amplitude at place h - 1
    in harmonic h, which is in bin h times HARMONIC_SPACING at the frequency
    of that bin. Every other bin is empty."""
    values = ["0"] * bins
    places = ["-1"] * bins
    of_bins = frequencies(bins)
    for harmonic, amplitude in enumerate(amplitudes, start=1):
        values[harmonic * HARMONIC_SPACING] = amplitude
        places[harmonic * HARMONIC_SPACING] = of_bins[harmonic * HARMONIC_SPACING]
    return values + places


def harmonic_count(bins):
    return (bins - 1) // HARMONIC_SPACING


HARMONICS = f"harmonics_among_{SPECTRUM_BINS}_bins_seed_6"
LARGE_HARMONICS = "harmonics_among_2048_bins_seed_7"
HARMONICS_UP = f"{HARMONICS}_times_{2**SCALE}"
HARMONICS_DOWN = f"{HARMONICS}_over_{2**SCALE}"
FLAT_HARMONICS = f"flat_harmonics_among_{SPECTRUM_BINS}_bins"
LEAST_HARMONICS = "harmonics_with_the_least_amplitudes"
LEAST_SQUARE = "harmonic_with_the_least_square"

HARMONIC_AMPLITUDES = seeded(6, harmonic_count(SPECTRUM_BINS), 1, 999)
SERIES[HARMONICS] = (harmonics(HARMONIC_AMPLITUDES, SPECTRUM_BINS), [], 0)
SERIES[LARGE_HARMONICS] = (harmonics(seeded(7, harmonic_count(2048), 1, 999), 2048), [], 0)
SERIES[HARMONICS_UP] = (harmonics(scaled(HARMONIC_AMPLITUDES, SCALE), SPECTRUM_BINS), [], 0)
SERIES[HARMONICS_DOWN] = (harmonics(scaled(HARMONIC_AMPLITUDES, -SCALE), SPECTRUM_BINS), [], 0)
SERIES[FLAT_HARMONICS] = (harmonics(["2.75"] * harmonic_count(SPECTRUM_BINS), SPECTRUM_BINS), [], 0)
LEAST = repr(float.fromhex("0x1p-1022"))
SERIES[LEAST_HARMONICS] = ([LEAST, LEAST, "0", "0", LEAST, "100", "200", "300", "400", "500"], [], 0)
SERIES[LEAST_SQUARE] = ([repr(float.fromhex("0x1p-537")), "100"], [], 0)



def autocorrelation(seed, count, least, greatest, lags):
    """The sum, at each lag from 0, of the products of the seeded whole
    numbers that lag apart."""
    values = hundredths(seed, count, least, greatest)
    return [str(sum(a * b for a, b in zip(values, values[lag:]))) for lag in range(lags)]


def covariances(seed, rows, least):
    """A matrix of `rows` rows of seeded hundredths from `least` to 99, with
    2 more on its diagonal."""
    values = hundredths(seed, rows * rows, least, 99)
    return [decimal(value + 200 * (place % (rows + 1) == 0)) for place, value in enumerate(values)]


def correlations(seed, rows, least):
    """A symmetric matrix of `rows` rows whose value for two rows is the
    seeded hundredth from `least` to 99 at the place of the pair above the
    diagonal, with 1 on its diagonal."""
    values = hundredths(seed, rows * rows, least, 99)
    return [
        "1" if i == j else decimal(values[min(i, j) * rows + max(i, j)]) for i in range(rows) for j in range(rows)
    ]


MATRIX_ROWS = 32
COVARIANCES = f"covariances_{MATRIX_ROWS}_rows_seed_10"
SIGNED_COVARIANCES = f"signed_covariances_{MATRIX_ROWS}_rows_seed_11"
LARGE_COVARIANCES = "covariances_64_rows_seed_12"
COVARIANCES_UP = f"{COVARIANCES}_times_{2**SCALE}"
COVARIANCES_DOWN = f"{COVARIANCES}_over_{2**SCALE}"
CORRELATIONS = f"correlations_{MATRIX_ROWS}_rows_seed_13"
SIGNED_CORRELATIONS = f"signed_correlations_{MATRIX_ROWS}_rows_seed_14"
LARGE_CORRELATIONS = "correlations_64_rows_seed_15"
EQUAL_CORRELATIONS = f"correlations_of_1_in_{MATRIX_ROWS}_rows"

SERIES[COVARIANCES] = (covariances(10, MATRIX_ROWS, 1), [], 0)
SERIES[SIGNED_COVARIANCES] = (covariances(11, MATRIX_ROWS, -99), [], 0)
SERIES[LARGE_COVARIANCES] = (covariances(12, 64, 1), [], 0)
SERIES[COVARIANCES_UP] = (scaled(SERIES[COVARIANCES][0], SCALE), [], 0)
SERIES[COVARIANCES_DOWN] = (scaled(SERIES[COVARIANCES][0], -SCALE), [], 0)
SERIES[CORRELATIONS] = (correlations(13, MATRIX_ROWS, 1), [], 0)
SERIES[SIGNED_CORRELATIONS] = (correlations(14, MATRIX_ROWS, -99), [], 0)
SERIES[LARGE_CORRELATIONS] = (correlations(15, 64, 1), [], 0)
SERIES[EQUAL_CORRELATIONS] = ([], ["1"], MATRIX_ROWS * MATRIX_ROWS)

BANDS = "twenty_six_band_energies"
BANDS_UP = f"{BANDS}_times_{2**SCALE}"
BANDS_DOWN = f"{BANDS}_over_{2**SCALE}"
SIGNED_BANDS = "signed_band_energies_26_seed_16"
FLAT_BANDS = "flat_band_energies_26"

BAND_ENERGIES = (
    ["0.0000002", "0.00003", "0.0045", "0.12", "3.7", "58", "900", "410", "96", "22.5", "7.25", "2.1", "0.64"]
    + ["0.19", "0.052", "0.017", "0.0061", "0.0023", "0.00088", "0.00031", "0.00012", "0.000047", "0.000019"]
    + ["0.0000073", "0.0000026", "0.00000094"]
)
SERIES[BANDS] = (BAND_ENERGIES, [], 0)
SERIES[BANDS_UP] = (scaled(BAND_ENERGIES, SCALE), [], 0)
SERIES[BANDS_DOWN] = (scaled(BAND_ENERGIES, -SCALE), [], 0)
SERIES[SIGNED_BANDS] = (seeded(16, len(BAND_ENERGIES), -999, 999), [], 0)
SERIES[FLAT_BANDS] = ([], ["2.75"], len(BAND_ENERGIES))

AUTOCORRELATION = "autocorrelation_32_lags_seed_32"
AUTOCORRELATION_UP = f"{AUTOCORRELATION}_times_{2**SCALE}"
AUTOCORRELATION_DOWN = f"{AUTOCORRELATION}_over_{2**SCALE}"
SIGNED_AUTOCORRELATION = "signed_autocorrelation_32_lags_seed_33"
LARGE_AUTOCORRELATION = "autocorrelation_128_lags_seed_34"
SMALL_AUTOCORRELATION = "autocorrelation_16_lags_seed_35"
SERIES[AUTOCORRELATION] = (autocorrelation(32, 16384, -45, 55, 32), [], 0)
SERIES[AUTOCORRELATION_UP] = (scaled(SERIES[AUTOCORRELATION][0], SCALE), [], 0)
SERIES[AUTOCORRELATION_DOWN] = (scaled(SERIES[AUTOCORRELATION][0], -SCALE), [], 0)
SERIES[SIGNED_AUTOCORRELATION] = (autocorrelation(33, 1024, -99, 99, 32), [], 0)
SERIES[LARGE_AUTOCORRELATION] = (autocorrelation(34, 4096, -99, 99, 128), [], 0)
SERIES[SMALL_AUTOCORRELATION] = (autocorrelation(35, 16384, -45, 55, 16), [], 0)

# The count of the levels of the seeded grids of levels, which run from 0
GRID_LEVELS = 8
LEVELS_GRID = "levels_1024_seed_20"
LARGE_LEVELS_GRID = "levels_4096_seed_21"
SERIES[LEVELS_GRID] = (seeded(20, 1024, 0, GRID_LEVELS - 1, step=100), [], 0)
SERIES[LARGE_LEVELS_GRID] = (seeded(21, 4096, 0, GRID_LEVELS - 1, step=100), [], 0)

# A series whose Lean list is stated from another: the other series, the
# list, and what its values are
DERIVED = {
    LEAST_LEVEL: (
        POSITIVE,
        f"{POSITIVE}.map (· / 2 ^ {LEAST_SCALE})",
        f"Each is the value of `{POSITIVE}` at its place over 2 to the power {LEAST_SCALE}, which is that double.",
    ),
    AUTOCORRELATION_UP: (
        AUTOCORRELATION,
        f"{AUTOCORRELATION}.map (2 ^ {SCALE} * ·)",
        f"Each is the value of `{AUTOCORRELATION}` at its place times {2**SCALE}, which is that double.",
    ),
    AUTOCORRELATION_DOWN: (
        AUTOCORRELATION,
        f"{AUTOCORRELATION}.map (· / 2 ^ {SCALE})",
        f"Each is the value of `{AUTOCORRELATION}` at its place over {2**SCALE}, which is that double.",
    ),
    SCALED_UP: (
        POSITIVE,
        f"{POSITIVE}.map (2 ^ {SCALE} * ·)",
        f"Each is the value of `{POSITIVE}` at its place times {2**SCALE}, which is that double.",
    ),
    SCALED_DOWN: (
        POSITIVE,
        f"{POSITIVE}.map (· / 2 ^ {SCALE})",
        f"Each is the value of `{POSITIVE}` at its place over {2**SCALE}, which is that double.",
    ),
    SCALED_UP_256: (
        POSITIVE_256,
        f"{POSITIVE_256}.map (2 ^ {SCALE} * ·)",
        f"Each is the value of `{POSITIVE_256}` at its place times {2**SCALE}, which is that double.",
    ),
    SCALED_DOWN_256: (
        POSITIVE_256,
        f"{POSITIVE_256}.map (· / 2 ^ {SCALE})",
        f"Each is the value of `{POSITIVE_256}` at its place over {2**SCALE}, which is that double.",
    ),
    SCALED_UP_64: (
        POSITIVE_64,
        f"{POSITIVE_64}.map (2 ^ {SCALE} * ·)",
        f"Each is the value of `{POSITIVE_64}` at its place times {2**SCALE}, which is that double.",
    ),
    SCALED_DOWN_64: (
        POSITIVE_64,
        f"{POSITIVE_64}.map (· / 2 ^ {SCALE})",
        f"Each is the value of `{POSITIVE_64}` at its place over {2**SCALE}, which is that double.",
    ),
    SCALED_UP_128: (
        POSITIVE_128,
        f"{POSITIVE_128}.map (2 ^ {SCALE} * ·)",
        f"Each is the value of `{POSITIVE_128}` at its place times {2**SCALE}, which is that double.",
    ),
    SCALED_DOWN_128: (
        POSITIVE_128,
        f"{POSITIVE_128}.map (· / 2 ^ {SCALE})",
        f"Each is the value of `{POSITIVE_128}` at its place over {2**SCALE}, which is that double.",
    ),
    WAVE_UP: (
        WAVE,
        f"{WAVE}.map (2 ^ {SCALE} * ·)",
        f"Each is the value of `{WAVE}` at its place times {2**SCALE}, which is that double.",
    ),
    WAVE_DOWN: (
        WAVE,
        f"{WAVE}.map (· / 2 ^ {SCALE})",
        f"Each is the value of `{WAVE}` at its place over {2**SCALE}, which is that double.",
    ),
    TONE_UP: (
        TONE,
        f"{TONE}.map (2 ^ {SCALE} * ·)",
        f"Each is the value of `{TONE}` at its place times {2**SCALE}, which is that double.",
    ),
    TONE_DOWN: (
        TONE,
        f"{TONE}.map (· / 2 ^ {SCALE})",
        f"Each is the value of `{TONE}` at its place over {2**SCALE}, which is that double.",
    ),
    PEAKED_UP: (
        PEAKED,
        f"{PEAKED}.map (2 ^ {SCALE} * ·)",
        f"Each is the value of `{PEAKED}` at its place times {2**SCALE}, which is that double.",
    ),
    PEAKED_DOWN: (
        PEAKED,
        f"{PEAKED}.map (· / 2 ^ {SCALE})",
        f"Each is the value of `{PEAKED}` at its place over {2**SCALE}, which is that double.",
    ),
    STEPS_UP: (
        STEPS,
        f"{STEPS}.map (2 ^ {SCALE} * ·)",
        f"Each is the value of `{STEPS}` at its place times {2**SCALE}, which is that double.",
    ),
    STEPS_DOWN: (
        STEPS,
        f"{STEPS}.map (· / 2 ^ {SCALE})",
        f"Each is the value of `{STEPS}` at its place over {2**SCALE}, which is that double.",
    ),
    COVARIANCES_UP: (
        COVARIANCES,
        f"{COVARIANCES}.map (2 ^ {SCALE} * ·)",
        f"Each is the value of `{COVARIANCES}` at its place times {2**SCALE}, which is that double.",
    ),
    COVARIANCES_DOWN: (
        COVARIANCES,
        f"{COVARIANCES}.map (· / 2 ^ {SCALE})",
        f"Each is the value of `{COVARIANCES}` at its place over {2**SCALE}, which is that double.",
    ),
    SPECTRUM_UP: (
        SPECTRUM,
        f"({SPECTRUM}.take {SPECTRUM_BINS}).map (2 ^ {SCALE} * ·) ++ {SPECTRUM}.drop {SPECTRUM_BINS}",
        f"Each amplitude is that of `{SPECTRUM}` at its place times {2**SCALE}, which is that double, and each "
        "frequency is the one at its place.",
    ),
    SPECTRUM_DOWN: (
        SPECTRUM,
        f"({SPECTRUM}.take {SPECTRUM_BINS}).map (· / 2 ^ {SCALE}) ++ {SPECTRUM}.drop {SPECTRUM_BINS}",
        f"Each amplitude is that of `{SPECTRUM}` at its place over {2**SCALE}, which is that double, and each "
        "frequency is the one at its place.",
    ),
    HARMONICS_UP: (
        HARMONICS,
        f"({HARMONICS}.take {SPECTRUM_BINS}).map (2 ^ {SCALE} * ·) ++ {HARMONICS}.drop {SPECTRUM_BINS}",
        f"Each amplitude is that of `{HARMONICS}` at its place times {2**SCALE}, which is that double, and each "
        "frequency is the one at its place.",
    ),
    HARMONICS_DOWN: (
        HARMONICS,
        f"({HARMONICS}.take {SPECTRUM_BINS}).map (· / 2 ^ {SCALE}) ++ {HARMONICS}.drop {SPECTRUM_BINS}",
        f"Each amplitude is that of `{HARMONICS}` at its place over {2**SCALE}, which is that double, and each "
        "frequency is the one at its place.",
    ),
}

HEADER = """/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
{imports}

/-!
# The series `{name}`

{text}
-/

namespace XtractSpec.Records
"""


def main():
    for name, (prefix, cycle, repeats) in SERIES.items():
        write(REFERENCE / "series" / f"{name}.json", series_file(prefix, cycle, repeats))
        text = (
            "Written by `tests/reference/generate/lean_series.py`. The list is the series of this name in "
            "`tests/reference/series`: its prefix, then its cycle taken a number of times. Every value is the "
            "double nearest the stored decimal."
        )
        if name in DERIVED:
            other, values, what = DERIVED[name]
            imports = f"import XtractSpec.Records.{SHARED_SERIES}.{other}"
            block = f"def {name} : List ℚ :=\n  {values}\n"
            text += f" {what}"
        else:
            imports = "import Mathlib.Data.Rat.Defs"
            block = recursion_limit(len(prefix)) + series_definition(name, prefix, cycle, repeats)
        header = HEADER.format(
            imports=imports,
            name=name,
            text=textwrap.fill(text, width=78, break_long_words=False, break_on_hyphens=False),
        )
        write(
            ROOT / "spec" / "XtractSpec" / "Records" / SHARED_SERIES / f"{name}.lean",
            header + "\n" + block + "\nend XtractSpec.Records\n",
        )


if __name__ == "__main__":
    main()
