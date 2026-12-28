# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the synthetic series that other implementations are compared on,
and the inputs derived from them in the library's layouts, to
tests/reference/series.

usage: series.py

The series are drawn once from a generator with a fixed seed and stored, so
that the C test and every script read the same doubles. Each derived input is
computed from a stored series with numpy.
"""

import numpy as np

import tools

N = 1024
SAMPLE_RATE = 44100.0
SEED = 20261213

WHITE = "white_noise_1024"
AUTOREGRESSIVE = "autoregressive_1024"
SINES = "sines_on_and_between_bins_1024"
HARMONIC = "harmonic_tone_1024"
STEP = "noisy_step_1024"
SPIKE = "noisy_spike_1024"
OFFSET = "noise_on_an_offset_of_1e7_1024"
RAMP = "noisy_ramp_1024"
ENVELOPE = "noisy_envelope_1024"
ONES = "ones_1024"
ONES_OF_ODD_COUNT = "ones_1023"

SYNTHETIC = [WHITE, AUTOREGRESSIVE, SINES, HARMONIC, STEP, SPIKE, OFFSET, RAMP, ENVELOPE]
TWO_PEAKS = "two_peaks_40_by_33"
# The grids, row after row, and their widths: each is at least 0, so its
# moments can be normalised by its total
GRIDS = [(TWO_PEAKS, 33), (ENVELOPE, 32), ("powers_of_" + WHITE, 32), ("powers_of_" + HARMONIC, 16)]
GRID_LEVELS = 8
# (column offset, row offset) of the co-occurrence matrices
OFFSETS = [(1, 0), (0, 1), (1, 1), (-1, 1), (2, 0), (0, 3)]
# The series whose halves are two signals that differ, for the features of
# two subframes
# The segment lengths of the coherence at which each paired series is also
# stored with the mean of every block of half a segment subtracted
CENTRED_SEGMENTS = [32, 128]
PAIRED = [WHITE, AUTOREGRESSIVE, SINES, HARMONIC, STEP, RAMP]
# The counts of series that a stored series is split into, for the matrices
CHANNELS = [2, 4, 8]
QUANTISE_LEVELS = [8, 256]
# The orders of the linear prediction of the autocorrelations
LPC_ORDERS = [4, 12, 32]


# Tones whose period is a whole number of samples, for the fundamental
# frequency: near 82.41, 110, 196, 261.63, 440, 659.26, 880, 1318.51 and
# 1760 Hz at SAMPLE_RATE, at lengths that are multiples of 64
PERIODS = [535, 401, 225, 169, 100, 67, 50, 33, 25]
PITCH_LENGTHS = [2048, 4096]
HARMONICS = 10
# The shortest periods of the tones of harmonics and of those without their
# fundamental: at shorter ones wavePitch.m finds no pitch
HARMONICS_FROM = 33
MISSING_FROM = 100


def tones():
    """One period of each tone: a sine, the first HARMONICS harmonics with
    amplitudes 1/h, and the same without the first, each harmonic below
    half SAMPLE_RATE, at phases drawn from a generator with a fixed seed."""
    rng = np.random.default_rng(SEED + 1)
    made = {}
    for period in PERIODS:
        n = np.arange(period)
        phases = rng.uniform(0.0, 2 * np.pi, HARMONICS)
        partials = [np.sin(2 * np.pi * h * n / period + phases[h - 1]) / h
                    for h in range(1, HARMONICS + 1) if 2 * h < period]
        made[("sine", period)] = np.sin(2 * np.pi * n / period + 0.3)
        if period >= HARMONICS_FROM:
            made[("harmonics", period)] = sum(partials)
        if period >= MISSING_FROM:
            made[("harmonics_without_the_fundamental", period)] = sum(partials[1:])
    return made


def tone_name(kind, period, length):
    return f"{kind}_of_period_{period}_{length}"


# Sets of harmonics: (fundamental, amplitudes, stretch), the frequency of
# harmonic h being h f0 sqrt(1 + stretch h^2)
HARMONIC_SETS = {
    "falling_from_220": (220.0, [1.0 / h for h in range(1, 13)], 0.0),
    "odd_heavy_from_330": (330.0, [1.0 if h % 2 else 0.2 for h in range(1, 11)], 0.0),
    "stretched_from_110": (110.0, [0.9**h for h in range(1, 16)], 4e-4),
    "bright_from_440": (440.0, [0.3, 0.6, 1.0, 0.8, 0.5, 0.4, 0.3, 0.2], 0.0),
}


def harmonic_set(name):
    """The amplitudes and frequencies of a set of harmonics."""
    fundamental, amplitudes, stretch = HARMONIC_SETS[name]
    h = np.arange(1, len(amplitudes) + 1)
    return np.array(amplitudes), h * fundamental * np.sqrt(1 + stretch * h * h)


def harmonics_name(name):
    return f"harmonics_{name}"


def harmonic_powers_name(name):
    return f"harmonic_powers_{name}"


def synthetic():
    """The synthetic series, in the order their values are drawn."""
    rng = np.random.default_rng(SEED)
    n = np.arange(N)
    made = {WHITE: rng.standard_normal(N)}
    # AR(1) at 0.9, past its first 200 values
    noise = rng.standard_normal(N + 200)
    ar = np.zeros(N + 200)
    for i in range(1, N + 200):
        ar[i] = 0.9 * ar[i - 1] + noise[i]
    made[AUTOREGRESSIVE] = ar[200:]
    # Three sines on the centres of bins 20, 47 and 113, and one between bins
    made[SINES] = (
        np.sin(2 * np.pi * 20 * n / N + 0.3)
        + 0.5 * np.sin(2 * np.pi * 47 * n / N + 1.1)
        + 0.25 * np.sin(2 * np.pi * 113 * n / N + 2.0)
        + 0.1 * np.sin(2 * np.pi * 200.37 * n / N)
    )
    # Ten harmonics of 220 Hz, the h-th of amplitude 1/h, and a little noise
    t = n / SAMPLE_RATE
    made[HARMONIC] = sum(np.sin(2 * np.pi * h * 220.0 * t + 0.7 * h) / h for h in range(1, 11)) + 0.01 * rng.standard_normal(N)
    made[STEP] = np.where(n < 400, 0.0, 1.0) + 0.05 * rng.standard_normal(N)
    spike = np.zeros(N)
    spike[300] = 1.0
    made[SPIKE] = spike + 0.01 * rng.standard_normal(N)
    made[OFFSET] = 1e7 + rng.standard_normal(N)
    made[RAMP] = np.linspace(-1.0, 3.0, N) + 0.1 * rng.standard_normal(N)
    envelope = np.concatenate([np.linspace(0.0, 1.0, 100), np.exp(-np.arange(N - 100) / 200.0)])
    envelope = envelope * (1.0 + 0.02 * rng.standard_normal(N))
    made[ENVELOPE] = np.maximum(envelope, 0.0)
    return made


def spectrum_name(name):
    return f"spectrum_of_{name}"


def powers_name(name):
    return f"powers_of_{name}"


def magnitudes_name(name):
    return f"magnitudes_of_{name}"


def power_spectrum_name(name):
    return f"power_spectrum_of_{name}"


def centred_blocks_name(name, segment):
    return f"{name}_in_blocks_of_{segment // 2}_about_0"


def covariances_name(name, channels):
    return f"covariances_of_{name}_in_{channels}_series"


def correlations_name(name, channels):
    return f"correlations_of_{name}_in_{channels}_series"


def cooccurrence_name(name, column_offset, row_offset, symmetric):
    def signed(offset):
        return f"minus_{-offset}" if offset < 0 else str(offset)
    kind = "symmetric_" if symmetric else ""
    return f"{kind}cooccurrence_of_{name}_at_{signed(column_offset)}_{signed(row_offset)}"


def central_moments_name(name):
    return f"central_moments_of_{name}"


def normalised_moments_name(name):
    return f"normalised_moments_of_{name}"


def autocorrelation_name(name, order):
    return f"autocorrelation_of_{name}_to_lag_{order}"


def quantised_name(name, levels):
    return f"{name}_quantised_to_{levels}_levels"


def spectrum(values):
    """The real parts of the first N/2 bins of the transform divided by N,
    then their imaginary parts."""
    transform = np.fft.rfft(values, norm="forward")[: len(values) // 2]
    return np.concatenate([transform.real, transform.imag])


def magnitudes(values):
    """The magnitudes of the first N/2 bins of the transform divided by N,
    then the frequencies of those bins."""
    transform = np.fft.rfft(values, norm="forward")[: len(values) // 2]
    frequencies = np.fft.rfftfreq(len(values), 1.0 / SAMPLE_RATE)[: len(values) // 2]
    return np.concatenate([np.abs(transform), frequencies])


def power_spectrum(values):
    """The squared magnitudes of the first N/2 bins of the transform divided
    by N, then the frequencies of those bins."""
    transform = np.fft.rfft(values, norm="forward")[: len(values) // 2]
    frequencies = np.fft.rfftfreq(len(values), 1.0 / SAMPLE_RATE)[: len(values) // 2]
    return np.concatenate([np.abs(transform) ** 2, frequencies])


def centred_blocks(values, segment):
    """Each half of a paired series with the mean of each block of half a
    segment subtracted, so that each segment of the coherence at that
    length, two such blocks, has a mean within rounding of 0."""
    halves = np.array(values, dtype=np.float64).reshape(2, -1, segment // 2)
    return (halves - halves.mean(axis=2, keepdims=True)).ravel()


def autocorrelation(values, order):
    """The sums of the products of the values and the values the lag after
    them, divided by the number of values, for the lags 0 to the order."""
    return np.correlate(values, values, "full")[len(values) - 1:len(values) + order] / len(values)


def quantised(values, levels):
    """Each value's level among `levels` equal parts of the range of the
    values."""
    edges = np.linspace(values.min(), values.max(), levels + 1)[1:-1]
    return np.digitize(values, edges).astype(np.float64)


def two_peaks():
    """Two Gaussian peaks of unequal height on a grid of 40 rows and 33
    columns."""
    rows, columns = np.arange(40)[:, None], np.arange(33)[None, :]
    return (np.exp(-(((columns - 20) / 6.0) ** 2 + ((rows - 12) / 9.0) ** 2))
            + 0.3 * np.exp(-(((columns - 8) / 3.0) ** 2 + ((rows - 30) / 4.0) ** 2)))


def cooccurrence(levels, width, column_offset, row_offset, symmetric):
    """The share of the pairs of a level and the level at the offset from it,
    the second level along the rows of the result."""
    grid = levels.reshape(-1, width).astype(int)
    count = np.zeros((GRID_LEVELS, GRID_LEVELS))
    height = grid.shape[0]
    for row in range(height):
        for column in range(width):
            other_row, other_column = row + row_offset, column + column_offset
            if 0 <= other_row < height and 0 <= other_column < width:
                count[grid[row, column], grid[other_row, other_column]] += 1
                if symmetric:
                    count[grid[other_row, other_column], grid[row, column]] += 1
    return (count / count.sum()).ravel()


CENTRAL_ORDERS = [(2, 0), (1, 1), (0, 2), (3, 0), (2, 1), (1, 2), (0, 3)]


def central_moments(values, width):
    """The total, then the central moments mu_pq of the orders in
    CENTRAL_ORDERS, p the power of the column and q of the row."""
    grid = values.reshape(-1, width)
    rows, columns = np.indices(grid.shape)
    total = grid.sum()
    column_centre = (columns * grid).sum() / total
    row_centre = (rows * grid).sum() / total
    return np.array([total] + [((columns - column_centre) ** p * (rows - row_centre) ** q * grid).sum()
                               for p, q in CENTRAL_ORDERS])


def normalised_moments(central):
    """The central moments of the orders in CENTRAL_ORDERS divided by the
    total to the power 1 + (p + q) / 2."""
    return np.array([moment / central[0] ** (1 + (p + q) / 2) for moment, (p, q) in zip(central[1:], CENTRAL_ORDERS)])


def main():
    made = synthetic()
    for name, values in made.items():
        tools.write_series(name, values)
    tools.write_series(ONES, np.ones(N))
    tools.write_series(ONES_OF_ODD_COUNT, np.ones(N - 1))
    for name in SYNTHETIC:
        values = made[name]
        tools.write_series(spectrum_name(name), spectrum(values))
        tools.write_series(powers_name(name), np.abs(np.fft.rfft(values, norm="forward")[: N // 2]) ** 2)
        tools.write_series(magnitudes_name(name), magnitudes(values))
        tools.write_series(power_spectrum_name(name), power_spectrum(values))
        for channels in CHANNELS:
            rows = values.reshape(channels, N // channels)
            tools.write_series(covariances_name(name, channels), np.cov(rows).ravel())
            tools.write_series(correlations_name(name, channels), np.corrcoef(rows).ravel())
        for levels in QUANTISE_LEVELS:
            tools.write_series(quantised_name(name, levels), quantised(values, levels))
        for order in LPC_ORDERS:
            tools.write_series(autocorrelation_name(name, order), autocorrelation(values, order))
    for name in PAIRED:
        for segment in CENTRED_SEGMENTS:
            tools.write_series(centred_blocks_name(name, segment), centred_blocks(made[name], segment))
    for (kind, period), values in tones().items():
        for length in PITCH_LENGTHS:
            tools.write_periodic(tone_name(kind, period, length), values, length)
    for name in HARMONIC_SETS:
        amplitudes, frequencies = harmonic_set(name)
        tools.write_series(harmonics_name(name), np.concatenate([amplitudes, frequencies]))
        tools.write_series(harmonic_powers_name(name), np.concatenate([amplitudes**2, frequencies]))
    tools.write_series(TWO_PEAKS, two_peaks().ravel())
    for name, width in GRIDS:
        values = tools.series(name)
        levels = quantised(values, GRID_LEVELS)
        tools.write_series(quantised_name(name, GRID_LEVELS), levels)
        for column_offset, row_offset in OFFSETS:
            for symmetric in (False, True):
                tools.write_series(cooccurrence_name(name, column_offset, row_offset, symmetric),
                                   cooccurrence(levels, width, column_offset, row_offset, symmetric))
        central = central_moments(values, width)
        tools.write_series(central_moments_name(name), central)
        tools.write_series(normalised_moments_name(name), normalised_moments(central))


if __name__ == "__main__":
    main()
