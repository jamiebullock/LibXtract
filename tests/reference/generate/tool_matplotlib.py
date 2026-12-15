# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes matplotlib's values of the features it computes, on the series
that series.py writes, to tests/reference/values/tool_matplotlib.json.

usage: tool_matplotlib.py

matplotlib.mlab.cohere is given the periodic Hann window of the segment
length as an array, and the segment means are removed by its own detrend.
"""

from fractions import Fraction
from importlib.metadata import version

import numpy as np
import scipy.signal as signal
from matplotlib import mlab

import series as stored
import tools
from lean_coherence import exact_coherence

SEGMENT_LENGTHS = [32, 128]
COHERENCE = 1e-10
COHERENCE_REASON = ("measured at most 9.2e-11 on macOS and on Linux: in the bins where the sines leave only leakage, the "
                    "sums over segments are near the roundings of the transform, which another implementation makes in "
                    "another order")
OFFSET_CAUSE = ("matplotlib subtracts the mean of each segment rounded to a double at the magnitude of the values, so "
                "every deviation carries that rounding, which the window adds up at bin 0")


def cohere(x, length):
    half = len(x) // 2
    result = mlab.cohere(x[:half], x[half:], NFFT=length, Fs=1.0, detrend=mlab.detrend_mean,
                         window=signal.get_window("hann", length), noverlap=length // 2)[0]
    call = (f"matplotlib.mlab.cohere(x[:len(x) // 2], x[len(x) // 2:], NFFT={length}, Fs=1.0, "
            f"detrend=matplotlib.mlab.detrend_mean, window=scipy.signal.get_window('hann', {length}), "
            f"noverlap={length // 2})[0][:{length // 2}]")
    return result[: length // 2], call


def main():
    out = tools.Values("tool_matplotlib", "matplotlib", f"matplotlib {version('matplotlib')}, numpy {np.__version__}",
                       "https://matplotlib.org", "Matplotlib License Agreement", "tool_matplotlib.py")
    for name in stored.PAIRED:
        x = tools.series(name)
        for length in SEGMENT_LENGTHS:
            result, call = cohere(x, length)
            out.add("coherence", name, result, call, COHERENCE, COHERENCE_REASON, arguments={"segment_length": length})

    x = tools.series(stored.OFFSET)
    for length in SEGMENT_LENGTHS:
        result, call = cohere(x, length)
        exact = exact_coherence([Fraction(float(value)) for value in x], length)
        out.add("coherence", stored.OFFSET, result, call,
                *tools.exact_tolerance("matplotlib", tools.distance(result, exact),
                                       "the exact coherence of the stored series, computed in decimal arithmetic to 70 "
                                       "digits", OFFSET_CAUSE),
                arguments={"segment_length": length})
    out.write()


if __name__ == "__main__":
    main()
