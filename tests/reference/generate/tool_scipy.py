# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes scipy's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_scipy.json.

usage: tool_scipy.py
"""

import math
from decimal import Decimal, localcontext
from fractions import Fraction

import numpy as np
import scipy
import scipy.signal as signal
import scipy.stats as stats

import series as stored
import tools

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
COHERENCE_REASON = ("measured at most 5.8e-11 on macOS and on Linux: in the bins where the sines leave only leakage, the sums over "
                    "segments are near the roundings of the transform, which another implementation makes in "
                    "another order")
WEIGHTS = [0.1, 0.5]


def exact_entropy(values):
    """The spectral entropy of the doubles, in rational arithmetic with
    logarithms to 60 digits."""
    positive = [Fraction(float(value)) for value in values if value > 0]
    total = sum(positive, Fraction(0))
    with localcontext() as context:
        context.prec = 60
        entropy = Decimal(0)
        for value in positive:
            share = Decimal((value / total).numerator) / Decimal((value / total).denominator)
            entropy -= share * share.ln()
        return entropy / Decimal(len(values)).ln()


def entropy_tolerance(values, result):
    """The distance of SciPy's value from the exact entropy, relatively,
    rounded up to a power of ten and at least 1e-12, and the reason."""
    exact = exact_entropy(values)
    distance = float(abs(Decimal(result) - exact) / exact)
    reason = (
        f"SciPy's value is {distance:.1e} from the exact entropy of the stored powers, computed in rational "
        "arithmetic with logarithms to 60 digits"
    )
    if distance <= tools.SAME_FORM:
        return tools.SAME_FORM, reason
    return 10.0 ** math.ceil(math.log10(distance)), reason + (
        ": one bin holds nearly all the power, and SciPy rounds its share to a double before taking its logarithm"
    )


def window(name, length):
    if name == "gaussian":
        return signal.windows.gaussian(length, std=0.4 * (length - 1) / 2, sym=True), \
            f"scipy.signal.windows.gaussian({length}, std=0.4 * ({length} - 1) / 2, sym=True)"
    if name == "kaiser":
        return signal.windows.kaiser(length, beta=3 * np.pi, sym=True), \
            f"scipy.signal.windows.kaiser({length}, beta=3 * np.pi, sym=True)"
    return getattr(signal.windows, name)(length, sym=True), f"scipy.signal.windows.{name}({length}, sym=True)"


def main():
    out = tools.Values("tool_scipy", "SciPy", f"scipy {scipy.__version__}, numpy {np.__version__}",
                       "https://scipy.org", "BSD-3-Clause", "tool_scipy.py")
    for name in stored.SYNTHETIC:
        x = tools.series(name)
        moments = {"mean": np.mean(x), "standard_deviation": np.std(x)}
        out.add("skewness", name, stats.skew(x, bias=True), "scipy.stats.skew(x, bias=True)", arguments=moments)
        out.add("kurtosis", name, stats.kurtosis(x, fisher=True, bias=True),
                "scipy.stats.kurtosis(x, fisher=True, bias=True)", arguments=moments)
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

    for name in stored.PAIRED:
        x = tools.series(name)
        half = len(x) // 2
        out.add("pearson_correlation", name, stats.pearsonr(x[:half], x[half:]).statistic,
                "scipy.stats.pearsonr(x[:len(x) // 2], x[len(x) // 2:]).statistic")
        for length in SEGMENT_LENGTHS:
            coherence = signal.coherence(x[:half], x[half:], fs=1.0, window="hann", nperseg=length,
                                         noverlap=length // 2, detrend="constant")[1]
            out.add("coherence", name, coherence[: length // 2],
                    f"scipy.signal.coherence(x[:len(x) // 2], x[len(x) // 2:], window='hann', nperseg={length}, "
                    f"noverlap={length // 2}, detrend='constant')[1][:{length // 2}]",
                    COHERENCE, COHERENCE_REASON, arguments={"segment_length": length})

    length = len(tools.series(stored.ONES))
    for kind, name in WINDOWS:
        values, call = window(name, length)
        out.add("windowed", stored.ONES, values, call, arguments={"window": {"length": length, "type": kind}})
    out.write()


if __name__ == "__main__":
    main()
