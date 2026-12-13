# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes aubio's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_aubio.json, and the spectra
it is given, with the number of each bin as its frequency, to
tests/reference/series.

usage: tool_aubio.py

aubio takes a spectrum in single precision as the magnitudes of a cvec, and
places each bin at its number. A cvec for a frame of 2 (K - 1) values holds K
bins, so the stored magnitudes of K bins are given to it in a cvec of that
frame.
"""

import json
from importlib.metadata import distribution, version

import aubio
import numpy as np

import series as stored
import tools

SINGLE = "aubio takes its data in single precision and computes in single precision"
# The tolerance, and the largest relative difference measured on macOS and on
# Linux that it is rounded up from
MEASURED = {"spectral_centroid": (1e-5, 1.4e-6), "spectral_mean": (1e-5, 1.4e-6), "spectral_variance": (1e-5, 2.0e-6),
            "spectral_skewness": (1e-4, 4.4e-5), "spectral_slope": (1e-3, 4.2e-4)}
ROLLOFF_REASON = ("measured 0 on macOS and on Linux: the number of a bin, chosen by a running sum of the squares of "
                  "the magnitudes that reaches the same bin")


def by_bin_name(name):
    return f"magnitudes_by_bin_of_{name}"


def describe(method, magnitudes):
    spectrum = aubio.cvec(2 * (len(magnitudes) - 1))
    spectrum.norm = np.asarray(magnitudes, dtype=np.float32)
    return aubio.specdesc(method, 2 * (len(magnitudes) - 1))(spectrum)[0]


def main():
    commit = json.loads(distribution("aubio").read_text("direct_url.json"))["vcs_info"]["commit_id"]
    out = tools.Values("tool_aubio", "aubio", f"aubio {version('aubio')} at commit {commit}, numpy {np.__version__}",
                       "https://aubio.org", "GPL-3.0-or-later", "tool_aubio.py")

    def add(feature, data, value, call, arguments=None):
        tolerance, measured = MEASURED[feature]
        out.add(feature, data, value, call, tolerance, f"measured at most {measured:g}: {SINGLE}", arguments=arguments)

    for name in stored.SYNTHETIC:
        layout = tools.series(stored.magnitudes_name(name))
        magnitudes = layout[:len(layout) // 2]
        bins = np.arange(len(magnitudes), dtype=np.float64)
        data = by_bin_name(name)
        tools.write_series(data, np.concatenate([magnitudes, bins]))
        made = ("spectrum = aubio.cvec(2 * (len(x) // 2 - 1)), spectrum.norm = x[:len(x) // 2] in single precision, "
                "aubio.specdesc('{0}', 2 * (len(x) // 2 - 1))(spectrum)[0]")
        mean = np.sum(bins * magnitudes) / np.sum(magnitudes)
        deviation = np.sqrt(np.sum((bins - mean) ** 2 * magnitudes) / np.sum(magnitudes))
        centroid = describe("centroid", magnitudes)
        add("spectral_centroid", data, centroid, made.format("centroid"))
        add("spectral_mean", data, centroid, made.format("centroid"))
        add("spectral_variance", data, describe("spread", magnitudes), made.format("spread"), arguments={"mean": mean})
        add("spectral_skewness", data, describe("skewness", magnitudes), made.format("skewness"),
            arguments={"mean": mean, "standard_deviation": deviation})
        add("spectral_slope", data, describe("slope", magnitudes), made.format("slope"))

        data = stored.powers_name(name)
        out.add("rolloff", data, describe("rolloff", np.sqrt(tools.series(data))),
                "spectrum = aubio.cvec(2 * (len(x) - 1)), spectrum.norm = np.sqrt(x) in single precision, "
                "aubio.specdesc('rolloff', 2 * (len(x) - 1))(spectrum)[0]", tools.EXACT, ROLLOFF_REASON,
                arguments={"bin_spacing": 1.0, "threshold": 95.0})
    out.write()


if __name__ == "__main__":
    main()
