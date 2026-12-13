# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes pyACA's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_pyaca.json.

usage: tool_pyaca.py

pyACA places the bins of a spectrum of K bins at k / (K - 1) of half the
sample rate, so a stored spectrum is given to it with a sample rate of twice
the frequency of its last bin.
"""

from importlib.metadata import version

import numpy as np
import pyACA

import series as stored
import tools

THRESHOLDS = [95.0, 85.0, 50.0]
BIN_SPACING = stored.SAMPLE_RATE / stored.N
ROLLOFF_REASON = ("measured 0 on macOS and on Linux: a frequency of the bins, chosen by a running sum of the powers "
                  "that reaches the same bin")


def main():
    out = tools.Values("tool_pyaca", "pyACA", f"pyACA {version('pyACA')}, numpy {np.__version__}",
                       "https://github.com/alexanderlerch/pyACA", "MIT", "tool_pyaca.py")
    for name in stored.SYNTHETIC:
        layout = tools.series(stored.magnitudes_name(name))
        half = len(layout) // 2
        out.add("spectral_centroid", stored.magnitudes_name(name),
                pyACA.FeatureSpectralCentroid(layout[:half], 2 * layout[-1]),
                "pyACA.FeatureSpectralCentroid(x[:len(x) // 2], 2 * x[-1])")

        powers = tools.series(stored.powers_name(name))
        rate = 2 * (len(powers) - 1) * BIN_SPACING
        for threshold in THRESHOLDS:
            out.add("rolloff", stored.powers_name(name),
                    pyACA.FeatureSpectralRolloff(powers[:, None], rate, kappa=threshold / 100)[0],
                    f"pyACA.FeatureSpectralRolloff(x[:, None], 2 * (len(x) - 1) * {stored.SAMPLE_RATE:g} / {stored.N}, "
                    f"kappa={threshold / 100:g})[0]", tools.EXACT, ROLLOFF_REASON,
                    arguments={"bin_spacing": BIN_SPACING, "threshold": threshold})
        out.add("flatness", stored.powers_name(name), pyACA.FeatureSpectralFlatness(powers[:, None], rate)[0],
                f"pyACA.FeatureSpectralFlatness(x[:, None], 2 * (len(x) - 1) * {stored.SAMPLE_RATE:g} / {stored.N})[0]")
    out.write()


if __name__ == "__main__":
    main()
