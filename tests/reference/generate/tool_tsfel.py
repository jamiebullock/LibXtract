# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes tsfel's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_tsfel.json, and the spectra
tsfel computes them from to tests/reference/series.

usage: tool_tsfel.py

tsfel's spectral features take a signal and compute its spectrum with
calc_fft. The library is given that spectrum: its magnitudes then its
frequencies, or its magnitudes alone.
"""

import numpy as np
import tsfel
from tsfel.feature_extraction.features_utils import calc_fft

import series as stored
import tools

SAMPLE_ENTROPY = [(2, 0.2), (3, 0.15)]
ROLLOFF_REASON = ("measured 0 on macOS and on Linux: a frequency of tsfel's bins, chosen by a running sum of the "
                  "magnitudes that reaches the same bin")


def spectrum_name(name):
    return f"tsfel_magnitudes_and_frequencies_of_{name}"


def magnitudes_name(name):
    return f"tsfel_magnitudes_of_{name}"


def main():
    out = tools.Values("tool_tsfel", "tsfel", f"tsfel {tsfel.__version__}, numpy {np.__version__}",
                       "https://github.com/fraunhoferportugal/tsfel", "BSD-3-Clause", "tool_tsfel.py")
    rate = stored.SAMPLE_RATE
    for name in stored.SYNTHETIC:
        x = tools.series(name)
        deviation = tsfel.mean_abs_deviation(x)
        out.add("average_deviation", name, deviation, "tsfel.mean_abs_deviation(x)",
                *tools.about_the_mean_tolerance("tsfel", "average_deviation", x, deviation))
        out.add("median_absolute_deviation", name, tsfel.median_abs_deviation(x), "tsfel.median_abs_deviation(x)",
                arguments={"median": np.median(x)})
        out.add("rms_amplitude", name, tsfel.rms(x), "tsfel.rms(x)")
        k_max = len(x) // 10 - 1
        out.add("higuchi_fractal_dimension", name, tsfel.higuchi_fractal_dimension(x),
                "tsfel.higuchi_fractal_dimension(x)", arguments={"k_max": k_max})
        for length, fraction in SAMPLE_ENTROPY:
            tolerance = fraction * np.std(x)
            out.add("sample_entropy", name, tsfel.sample_entropy(x, length, tolerance),
                    f"tsfel.sample_entropy(x, {length}, {fraction} * np.std(x))",
                    arguments={"template_length": length, "tolerance": tolerance})

        frequencies, magnitudes = calc_fft(x, rate)
        tools.write_series(spectrum_name(name), np.concatenate([magnitudes, frequencies]))
        tools.write_series(magnitudes_name(name), magnitudes)
        on = f"on x, the signal whose calc_fft(x, {rate:g}) the data is"
        centroid = tsfel.spectral_centroid(x, rate)
        spread = tsfel.spectral_spread(x, rate)
        out.add("spectral_centroid", spectrum_name(name), centroid, f"tsfel.spectral_centroid(x, {rate:g}) {on}")
        out.add("spectral_skewness", spectrum_name(name), tsfel.spectral_skewness(x, rate),
                f"tsfel.spectral_skewness(x, {rate:g}) {on}",
                arguments={"mean": centroid, "standard_deviation": spread})
        out.add("spectral_slope", spectrum_name(name), tsfel.spectral_slope(x, rate),
                f"tsfel.spectral_slope(x, {rate:g}) {on}")
        out.add("rolloff", magnitudes_name(name), tsfel.spectral_roll_off(x, rate),
                f"tsfel.spectral_roll_off(x, {rate:g}) {on}", tools.EXACT, ROLLOFF_REASON,
                arguments={"bin_spacing": frequencies[1], "threshold": 95.0})
    out.write()


if __name__ == "__main__":
    main()
