# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes scipy's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_scipy.json.

usage: tool_scipy.py
"""

from decimal import Decimal
from fractions import Fraction

import numpy as np
import scipy
import scipy.signal as signal
import scipy.stats as stats

import series as stored
import tools
from lean_coherence import exact_coherence
from lean_welch import exact_spectrum

WINDOWS = [
    (0, "gaussian"),
    (1, "hamming"),
    (2, "hann"),
    (3, "bartlett"),
    (4, "triang"),
    (5, "barthann"),
    (6, "blackman"),
    (7, "kaiser"),
    (8, "blackmanharris"),
]
SEGMENT_LENGTHS = [32, 128]
COHERENCE = 1e-10
COHERENCE_REASON = ("measured at most 8.1e-11 on macOS and on Linux: in the bins where the sines leave only leakage, the sums over "
                    "segments are near the roundings of the transform, which another implementation makes in "
                    "another order")
OFFSET_CAUSE = ("SciPy subtracts the mean of each segment rounded to a double at the magnitude of the values, so every "
                "deviation carries that rounding, which the window adds up at bin 0")
WELCH_EXACT = "the exact Welch spectrum of the stored series, its densities computed in decimal arithmetic to 70 digits"
WELCH_CAUSE = ("SciPy subtracts the mean of each segment rounded to a double at the magnitude of the values, so every "
               "deviation carries that rounding, which the window adds up at the first two frequencies")
WEIGHTS = [0.1, 0.5]
# An order of 0 is the geometric mean
ORDERS = [3.0, 0.5, 0.0, -1.0]


def entropy_tolerance(values, result):
    """The distance of SciPy's value from the exact entropy, relatively,
    rounded up to a power of ten and at least 1e-12, and the reason."""
    exact = tools.exact_entropy(values)
    return tools.exact_tolerance(
        "SciPy", float(abs(Decimal(result) - exact) / exact), tools.EXACT_ENTROPY,
        "one bin holds nearly all the power, and SciPy rounds its share to a double before taking its logarithm")


def window(name, length):
    if name == "gaussian":
        return signal.windows.gaussian(length, std=0.4 * length / 2, sym=False), \
            f"scipy.signal.windows.gaussian({length}, std=0.4 * {length} / 2, sym=False)"
    if name == "kaiser":
        return signal.windows.kaiser(length, beta=3 * np.pi, sym=False), \
            f"scipy.signal.windows.kaiser({length}, beta=3 * np.pi, sym=False)"
    return getattr(signal.windows, name)(length, sym=False), f"scipy.signal.windows.{name}({length}, sym=False)"


def power_mean(x, order):
    if order == 0:
        return stats.gmean(x), "scipy.stats.gmean(x)"
    return stats.pmean(x, order), f"scipy.stats.pmean(x, {order})"


def coherence(x, length):
    half = len(x) // 2
    result = signal.coherence(x[:half], x[half:], fs=1.0, window="hann", nperseg=length, noverlap=length // 2,
                              detrend="constant")[1]
    call = (f"scipy.signal.coherence(x[:len(x) // 2], x[len(x) // 2:], window='hann', nperseg={length}, "
            f"noverlap={length // 2}, detrend='constant')[1][:{length // 2}]")
    return result[: length // 2], call


def welch(x, length):
    half = length // 2
    frequencies, densities = signal.welch(x, fs=1.0, window="hann", nperseg=length, noverlap=half, detrend="constant",
                                          return_onesided=False, scaling="density")
    call = (f"f, p = scipy.signal.welch(x, fs=1.0, window='hann', nperseg={length}, noverlap={half}, "
            f"detrend='constant', return_onesided=False, scaling='density'): p[:{half}], then f[:{half}]")
    return np.concatenate([densities[:half], frequencies[:half]]), call


def main():
    out = tools.Values("tool_scipy", "SciPy", f"scipy {scipy.__version__}, numpy {np.__version__}",
                       "https://scipy.org", "BSD-3-Clause", "tool_scipy.py")
    for name in stored.SYNTHETIC:
        x = tools.series(name)
        deviation = np.std(x)
        for feature, value, call in (
                ("skewness", stats.skew(x, bias=True), "scipy.stats.skew(x, bias=True)"),
                ("kurtosis", stats.kurtosis(x, fisher=True, bias=True),
                 "scipy.stats.kurtosis(x, fisher=True, bias=True)")):
            out.add(feature, name, value, call, *tools.about_the_mean_tolerance("SciPy", feature, x, value, deviation),
                    arguments={"standard_deviation": deviation})
        median = np.median(x)
        out.add("median_absolute_deviation", name, stats.median_abs_deviation(x, scale=1.0),
                "scipy.stats.median_abs_deviation(x, scale=1.0)", arguments={"median": median})
        for weight in WEIGHTS:
            out.add("ewma_average", name, signal.lfilter([weight], [1.0, weight - 1.0], x, zi=[(1.0 - weight) * x[0]])[0],
                    f"scipy.signal.lfilter([a], [1, a - 1], x, zi=[(1 - a) * x[0]])[0], a = {weight}",
                    arguments={"weight": weight})
        powers = tools.series(stored.powers_name(name))
        entropy = stats.entropy(powers, base=len(powers))
        out.add("spectral_entropy", stored.powers_name(name), entropy, "scipy.stats.entropy(x, base=len(x))",
                *entropy_tolerance(powers, entropy))
        for order in ORDERS:
            result, call = power_mean(powers, order)
            distance = tools.distance([result], [tools.exact_power_mean(powers, order)])
            assert distance <= tools.SAME_FORM
            out.add("power_mean", stored.powers_name(name), result, call,
                    *tools.exact_tolerance("SciPy", distance, tools.EXACT_POWER_MEAN, None), arguments={"order": order})

    for name in stored.PAIRED:
        x = tools.series(name)
        half = len(x) // 2
        out.add("pearson_correlation", name, stats.pearsonr(x[:half], x[half:]).statistic,
                "scipy.stats.pearsonr(x[:len(x) // 2], x[len(x) // 2:]).statistic")
        for length in SEGMENT_LENGTHS:
            out.add("coherence", name, *coherence(x, length), COHERENCE, COHERENCE_REASON,
                    arguments={"segment_length": length})

    x = tools.series(stored.OFFSET)
    for length in SEGMENT_LENGTHS:
        result, call = coherence(x, length)
        exact = exact_coherence([Fraction(float(value)) for value in x], length)
        out.add("coherence", stored.OFFSET, result, call,
                *tools.exact_tolerance("SciPy", tools.distance(result, exact),
                                       "the exact coherence of the stored series, computed in decimal arithmetic to 70 "
                                       "digits", OFFSET_CAUSE),
                arguments={"segment_length": length})

    for name in stored.SYNTHETIC:
        x = tools.series(name)
        for length in SEGMENT_LENGTHS:
            result, call = welch(x, length)
            out.add("welch_spectrum", name, result, call,
                    *tools.exact_tolerance("SciPy", tools.distance(result, exact_spectrum(x, length)), WELCH_EXACT,
                                           WELCH_CAUSE),
                    arguments={"segment_length": length, "sample_rate": 1.0})

    for kind, name in WINDOWS:
        # SciPy's periodic triangle is the library's at an odd count: at an even one its base is an interval longer
        ones = stored.ONES_OF_ODD_COUNT if name == "triang" else stored.ONES
        length = len(tools.series(ones))
        values, call = window(name, length)
        built = {"built_by": "init_window", "parameters": {"length": length, "type": kind}}
        out.add("windowed", ones, values, call, arguments={"window": built})
    out.write()


if __name__ == "__main__":
    main()
