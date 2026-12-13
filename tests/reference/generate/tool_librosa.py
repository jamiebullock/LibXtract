# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes librosa's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_librosa.json.

usage: tool_librosa.py
"""

import librosa
import numpy as np

import series as stored
import tools

THRESHOLDS = [95.0, 85.0, 50.0]
BIN_SPACING = stored.SAMPLE_RATE / stored.N
ROLLOFF_REASON = ("a frequency of the bins, a whole multiple of a bin spacing that is exact in binary, chosen by the "
                  "same running sum of the same powers")


def main():
    out = tools.Values("tool_librosa", "librosa", f"librosa {librosa.__version__}, numpy {np.__version__}",
                       "https://librosa.org", "ISC", "tool_librosa.py")
    for name in stored.SYNTHETIC:
        x = tools.series(name)
        out.add("rms_amplitude", name,
                librosa.feature.rms(y=x, frame_length=len(x), hop_length=len(x), center=False, dtype=np.float64)[0, 0],
                "librosa.feature.rms(y=x, frame_length=len(x), hop_length=len(x), center=False, dtype=np.float64)[0, 0]")

        layout = tools.series(stored.magnitudes_name(name))
        half = len(layout) // 2
        centroid = librosa.feature.spectral_centroid(S=layout[:half, None], freq=layout[half:])[0, 0]
        call = "librosa.feature.spectral_centroid(S=x[:len(x) // 2, None], freq=x[len(x) // 2:])[0, 0]"
        out.add("spectral_centroid", stored.magnitudes_name(name), centroid, call)
        out.add("spectral_mean", stored.magnitudes_name(name), centroid, call)

        powers = tools.series(stored.powers_name(name))
        frequencies = np.arange(len(powers)) * BIN_SPACING
        for threshold in THRESHOLDS:
            out.add("rolloff", stored.powers_name(name),
                    librosa.feature.spectral_rolloff(S=powers[:, None], freq=frequencies,
                                                     roll_percent=threshold / 100)[0, 0],
                    f"librosa.feature.spectral_rolloff(S=x[:, None], freq=np.arange(len(x)) * {stored.SAMPLE_RATE:g} / "
                    f"{stored.N}, roll_percent={threshold / 100:g})[0, 0]",
                    tools.EXACT, ROLLOFF_REASON, arguments={"bin_spacing": BIN_SPACING, "threshold": threshold})
        out.add("flatness", stored.powers_name(name),
                librosa.feature.spectral_flatness(S=powers[:, None], power=1.0, amin=1e-300)[0, 0],
                "librosa.feature.spectral_flatness(S=x[:, None], power=1.0, amin=1e-300)[0, 0]")
    out.write()


if __name__ == "__main__":
    main()
