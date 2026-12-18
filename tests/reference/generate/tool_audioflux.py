# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes audioflux's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_audioflux.json.

usage: tool_audioflux.py

audioflux takes its spectra and frequencies in single precision, and a
spectrum as a column of an array of bins by frames. Each call is on a Spectral
object of its own, given the number of frames with set_time_length, since one
keeps the sums of the first spectrum it is given.
"""

from decimal import Decimal

import audioflux
import numpy as np

import series as stored
import tools

THRESHOLDS = [95.0, 85.0, 50.0]
BIN_SPACING = stored.SAMPLE_RATE / stored.N
# (order, filter, is_positive, is_exp) of the flux
FLUX = [(1.0, 1, True, False), (2.0, 0, False, True), (2.0, 1, True, True)]
SINGLE = "audioflux takes its data in single precision and sums in single precision"
# The largest relative difference measured on macOS and on Linux, rounded up
# to a power of ten
MEASURED = {"spectral_centroid": (1e-5, 1.3e-6), "spectral_skewness": (1e-4, 2.8e-5), "flatness": (1e-5, 3.6e-6),
            "flux": (1e-6, 3.3e-7)}
OWN_CENTROID = (SINGLE + ", and takes the skewness about its own centroid, which on {} is {} of its value from the exact one "
                "and moves a skewness of {} by {} of its value")
# The cause of a distance that single precision alone does not give
CAUSES = {"spectral_skewness": OWN_CENTROID.format("the white noise", "1.3e-07", "-0.024", "2.9e-05")}
# A spectrum further from audioflux than the others of its feature: its
# tolerance, the difference measured and the cause
APART = {("spectral_skewness", stored.magnitudes_name(stored.SPIKE)):
         (1e-3, 2.2e-4, OWN_CENTROID.format("this spectrum", "5.7e-07", "-0.012", "2.5e-04"))}
ROLLOFF_REASON = ("measured 0 on macOS and on Linux: a frequency of the bins, exact in single precision, chosen by a running sum of the powers "
                  "that reaches the same bin")
ENTROPY_CAUSE = ("audioflux sums in single precision and adds 1e-16 to each share before its logarithm, which changes "
                 "the logarithm of a share below about 1e-14")


def spectral(frequencies, frames=1):
    made = audioflux.Spectral(num=len(frequencies), fre_band_arr=frequencies)
    made.set_time_length(frames)
    return made


def single(values):
    return np.asarray(values, dtype=np.float32)


def main():
    out = tools.Values("tool_audioflux", "audioflux", f"audioflux {audioflux.__version__}, numpy {np.__version__}",
                       "https://github.com/libAudioFlux/audioFlux", "MIT", "tool_audioflux.py")

    def add(feature, data, value, call, arguments=None):
        if (feature, data) in APART:
            tolerance, measured, cause = APART[feature, data]
            reason = f"measured {measured:g}: {cause}"
        else:
            tolerance, measured = MEASURED[feature]
            reason = f"measured at most {measured:g}: {CAUSES.get(feature, SINGLE)}"
        out.add(feature, data, value, call, tolerance, reason, arguments=arguments)

    for name in stored.SYNTHETIC:
        layout = tools.series(stored.magnitudes_name(name))
        half = len(layout) // 2
        magnitudes, frequencies = single(layout[:half])[:, None], single(layout[half:])
        on = "on x[:len(x) // 2][:, None] in single precision"
        made = "audioflux.Spectral(num=len(x) // 2, fre_band_arr=x[len(x) // 2:]), set_time_length(1),"
        centroid = spectral(frequencies).centroid(magnitudes)[0]
        spread = spectral(frequencies).spread(magnitudes)[0]
        add("spectral_centroid", stored.magnitudes_name(name), centroid, f"{made}.centroid {on}")
        add("spectral_skewness", stored.magnitudes_name(name), spectral(frequencies).skewness(magnitudes)[0],
            f"{made}.skewness {on}", arguments={"standard_deviation": spread})

        powers = single(tools.series(stored.powers_name(name)))[:, None]
        grid = single(np.arange(len(powers)) * BIN_SPACING)
        made = (f"audioflux.Spectral(num=len(x), fre_band_arr=np.arange(len(x)) * {stored.SAMPLE_RATE:g} / {stored.N}), "
                "set_time_length(1),")
        on = "on x[:, None] in single precision"
        for threshold in THRESHOLDS:
            out.add("rolloff", stored.powers_name(name), spectral(grid).rolloff(powers, threshold=threshold / 100)[0],
                    f"{made}.rolloff(threshold={threshold / 100:g}) {on}", tools.EXACT, ROLLOFF_REASON,
                    arguments={"bin_spacing": BIN_SPACING, "threshold": threshold})
        add("flatness", stored.powers_name(name), spectral(grid).flatness(powers)[0], f"{made}.flatness {on}")
        entropy = spectral(grid).entropy(powers, is_norm=True)[0]
        exact = tools.exact_entropy(tools.series(stored.powers_name(name)))
        out.add("spectral_entropy", stored.powers_name(name), entropy, f"{made}.entropy(is_norm=True) {on}",
                *tools.exact_tolerance("audioflux", float(abs(Decimal(float(entropy)) - exact) / exact),
                                       tools.EXACT_ENTROPY, ENTROPY_CAUSE))

    for name in stored.PAIRED:
        x = tools.series(name)
        half = len(x) // 2
        frames = single(np.column_stack([x[half:], x[:half]]))
        made = (f"audioflux.Spectral(num=len(x) // 2, fre_band_arr=np.arange(len(x) // 2) * {stored.SAMPLE_RATE:g} / "
                f"{stored.N}), set_time_length(2),")
        for order, kind, positive, root in FLUX:
            # The library has no result where no bin rises
            if positive and not np.any(x[:half] > x[half:]):
                continue
            add("flux", name, spectral(single(np.arange(half) * BIN_SPACING), 2).flux(
                    frames, step=1, p=order, is_positive=positive, is_exp=root)[1],
                f"{made}.flux(step=1, p={order:g}, is_positive={positive}, is_exp={root}) on "
                "np.column_stack([x[len(x) // 2:], x[:len(x) // 2]]) in single precision, its second element",
                arguments={"order": order, "filter": kind})
    out.write()


if __name__ == "__main__":
    main()
