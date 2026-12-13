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

SYNTHETIC = [WHITE, AUTOREGRESSIVE, SINES, HARMONIC, STEP, SPIKE, OFFSET, RAMP, ENVELOPE]
# The series whose halves are two signals that differ, for the features of
# two subframes
PAIRED = [WHITE, AUTOREGRESSIVE, SINES, HARMONIC, STEP, RAMP]
# The counts of series that a stored series is split into, for the matrices
CHANNELS = [2, 4, 8]
QUANTISE_LEVELS = [8, 256]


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


def covariances_name(name, channels):
    return f"covariances_of_{name}_in_{channels}_series"


def correlations_name(name, channels):
    return f"correlations_of_{name}_in_{channels}_series"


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


def quantised(values, levels):
    """Each value's level among `levels` equal parts of the range of the
    values."""
    edges = np.linspace(values.min(), values.max(), levels + 1)[1:-1]
    return np.digitize(values, edges).astype(np.float64)


def main():
    made = synthetic()
    for name, values in made.items():
        tools.write_series(name, values)
    tools.write_series(ONES, np.ones(N))
    for name in SYNTHETIC:
        values = made[name]
        tools.write_series(spectrum_name(name), spectrum(values))
        tools.write_series(powers_name(name), np.abs(np.fft.rfft(values, norm="forward")[: N // 2]) ** 2)
        tools.write_series(magnitudes_name(name), magnitudes(values))
        for channels in CHANNELS:
            rows = values.reshape(channels, N // channels)
            tools.write_series(covariances_name(name, channels), np.cov(rows).ravel())
            tools.write_series(correlations_name(name, channels), np.corrcoef(rows).ravel())
        for levels in QUANTISE_LEVELS:
            tools.write_series(quantised_name(name, levels), quantised(values, levels))


if __name__ == "__main__":
    main()
