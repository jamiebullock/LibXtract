# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes numpy's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_numpy.json.

usage: tool_numpy.py
"""

from fractions import Fraction

import numpy as np

import series as stored
import tools
from tools import EXACT

TRANSFORM = 1e-15
TRANSFORM_REASON = ("measured at most 4.3e-16 with the library's transforms on macOS and on Linux: the transform of "
                    "another implementation, whose roundings differ in order from the library's")
EIGENVALUES = 1e-14
EIGENVALUES_REASON = ("measured at most 1.3e-15 on macOS and on Linux: the eigenvalues of another implementation, "
                      "found by another iteration")

NYQUIST_CAUSE = ("the transform rounds at the size of the values of the series, and the coefficient is far smaller "
                 "than they are")

WINDOWS = [(2, "hanning"), (1, "hamming"), (6, "blackman"), (3, "bartlett"), (7, "kaiser")]
KAISER_BETA = 3 * np.pi


def window(name, length):
    """One period of numpy's window: its window of one value more, which
    reads the same from either end, without the last value."""
    if name == "kaiser":
        return np.kaiser(length + 1, KAISER_BETA)[:-1]
    return getattr(np, name)(length + 1)[:-1]


def nyquist_tolerance(x, result):
    """The tolerance and the reason of numpy's Nyquist bin of the doubles:
    its distance from the exact coefficient."""
    values = [Fraction(float(value)) for value in x]
    exact = (sum(values[0::2]) - sum(values[1::2])) / len(values)
    distance = float(abs(Fraction(float(result)) - exact) / abs(exact))
    what = "the exact coefficient of the series, computed in rational arithmetic"
    return tools.exact_tolerance("numpy", distance, what, NYQUIST_CAUSE)


def main():
    out = tools.Values("tool_numpy", "numpy", f"numpy {np.__version__}", "https://numpy.org",
                       "BSD-3-Clause", "tool_numpy.py")
    for name in stored.SYNTHETIC:
        x = tools.series(name)
        mean = np.mean(x)
        variance = np.var(x, ddof=1)
        median = np.median(x)
        out.add("mean", name, mean, "np.mean(x)")
        out.add("variance", name, variance, "np.var(x, ddof=1)",
                *tools.about_the_mean_tolerance("numpy", "variance", x, variance))
        out.add("standard_deviation", None, np.std(x, ddof=1), f"np.std(x, ddof=1), x the series {name}",
                arguments={"variance": variance})
        out.add("median", name, median, "np.median(x)")
        out.add("sum", name, np.sum(x), "np.sum(x)")
        out.add("highest_value", name, np.max(x), "np.max(x)", EXACT, "an element of the data")
        out.add("lowest_value", name, np.min(x), "np.min(x)", EXACT, "an element of the data")
        out.add("lowest_value", name, np.min(x[x > median]), "np.min(x[x > t]), t = np.median(x)", EXACT,
                "an element of the data", arguments={"threshold": median})
        out.add("nonzero_count", name, np.count_nonzero(x), "np.count_nonzero(x)", EXACT, "a count")
        out.add("hjorth_activity", name, np.var(x), "np.var(x)")
        for order in (1, 2, 3):
            out.add("lnorm", name, np.linalg.norm(x, ord=order), f"np.linalg.norm(x, ord={order})",
                    arguments={"order": order, "filter": 0})
        for selected, kind, call in ((x[x > 0], 1, "x[x > 0]"), (x[x < 0], 2, "x[x < 0]")):
            if selected.size:
                out.add("lnorm", name, np.linalg.norm(selected, ord=2), f"np.linalg.norm({call}, ord=2)",
                        arguments={"order": 2, "filter": kind})
        for levels in stored.QUANTISE_LEVELS:
            edges = np.linspace(x.min(), x.max(), levels + 1)[1:-1]
            out.add("quantise", name, np.digitize(x, edges),
                    f"np.digitize(x, np.linspace(a, b, {levels} + 1)[1:-1]), a and b the least and the greatest x",
                    EXACT, "a level", arguments={"lower": x.min(), "upper": x.max(), "levels": levels})
            levelled = tools.series(stored.quantised_name(name, levels))
            out.add("histogram", stored.quantised_name(name, levels),
                    np.histogram(levelled, bins=levels, range=(0, levels), density=True)[0],
                    f"np.histogram(x, bins={levels}, range=(0, {levels}), density=True)[0]", EXACT,
                    "a count divided by a power of two", arguments={"levels": levels})
        powers = tools.series(stored.powers_name(name))
        for scale in (1.0, 1000.0):
            out.add("log", stored.powers_name(name), np.log1p(scale * powers), f"np.log1p({scale:g} * x)",
                    arguments={"lambda": scale})

        out.add("spectrum", name, stored.spectrum(x),
                "z = np.fft.rfft(x, norm='forward')[:len(x) // 2]: z.real, then z.imag", TRANSFORM, TRANSFORM_REASON)
        nyquist = np.fft.rfft(x, norm="forward")[len(x) // 2].real
        out.add("nyquist_coefficient", name, nyquist, "np.fft.rfft(x, norm='forward')[len(x) // 2].real",
                *nyquist_tolerance(x, nyquist))
        spectrum = tools.series(stored.spectrum_name(name))
        half = len(spectrum) // 2
        bins = spectrum[:half] + 1j * spectrum[half:]
        frequencies = np.fft.rfftfreq(len(spectrum), 1.0 / stored.SAMPLE_RATE)[:half]
        spacing = stored.SAMPLE_RATE / len(spectrum)
        out.add("magnitude_spectrum", stored.spectrum_name(name), np.concatenate([np.abs(bins), frequencies]),
                "np.abs(z), then np.fft.rfftfreq(len(x), 1 / 44100)[:len(x) // 2], z = x[:len(x) // 2] + 1j * x[len(x) // 2:]",
                arguments={"bin_spacing": spacing})
        out.add("phase_spectrum", stored.spectrum_name(name), np.concatenate([np.angle(bins), frequencies]),
                "np.angle(z), then np.fft.rfftfreq(len(x), 1 / 44100)[:len(x) // 2], z = x[:len(x) // 2] + 1j * x[len(x) // 2:]",
                arguments={"bin_spacing": spacing})

        for channels in stored.CHANNELS:
            rows = x.reshape(channels, len(x) // channels)
            out.add("covariance_matrix", name, np.cov(rows).ravel(),
                    f"np.cov(x.reshape({channels}, -1)).ravel()", arguments={"series": channels})
            for matrix in (stored.covariances_name(name, channels), stored.correlations_name(name, channels)):
                values = tools.series(matrix).reshape(channels, channels)
                out.add("principal_variances", matrix, np.linalg.eigvalsh(values, UPLO="U")[::-1],
                        "np.linalg.eigvalsh(x.reshape(n, n), UPLO='U')[::-1], n * n = len(x)", EIGENVALUES, EIGENVALUES_REASON)

    for name in stored.PAIRED:
        x = tools.series(name)
        half = len(x) // 2
        out.add("pearson_correlation", name, np.corrcoef(x[:half], x[half:])[0, 1],
                "np.corrcoef(x[:len(x) // 2], x[len(x) // 2:])[0, 1]")

    length = len(tools.series(stored.ONES))
    for kind, name in WINDOWS:
        beta = f", {KAISER_BETA!r}" if name == "kaiser" else ""
        out.add("windowed", stored.ONES, window(name, length), f"np.{name}({length + 1}{beta})[:-1]",
                arguments={"window": {"built_by": "init_window", "parameters": {"length": length, "type": kind}}})
    out.write()


if __name__ == "__main__":
    main()
