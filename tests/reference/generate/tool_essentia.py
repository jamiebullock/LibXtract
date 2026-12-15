# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes Essentia's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_essentia.json.

usage: tool_essentia.py

Essentia takes its data in single precision, where the noise on the offset of
1e7 is lost, so that series is given to it only as a spectrum. Its spectral
moments treat a spectrum of K bins as a distribution over K points from 0 to
the range it is given, so a stored spectrum is given to it with the frequency
of its last bin as the range.

Its HPCP with no weighting and no harmonics adds the squared magnitude of
each peak to the pitch class nearest its frequency, which is the chroma's
binning, so it is given the magnitudes and the library the powers of the same
spectrum. Its classes start at the reference A and the library's at C, so
the record takes its elements from the fourth on. A bin whose place among the
semitones is near the edge of a class could fall on either side in single
precision, so the script asserts that every bin counted is at least
CHROMA_MARGIN of a semitone from an edge.
"""

from importlib.metadata import version

import essentia.standard as es
import numpy as np

import series as stored
import tools

THRESHOLDS = [95.0, 85.0, 50.0]
# (order, filter, norm, halfRectify) of the flux
FLUX = [(1.0, 1, "L1", True), (2.0, 0, "L2", False), (2.0, 1, "L2", True)]
SINGLE = "Essentia takes its data in single precision and computes in single precision"
# The tolerance, and the largest relative difference measured on macOS and on
# Linux that it is rounded up from
MEASURED = {"mean": (1e-4, 8.7e-5), "median": (1e-6, 1.1e-7), "rms_amplitude": (1e-6, 4.3e-7),
            "skewness": (1e-4, 1.2e-5), "kurtosis": (1e-5, 1.6e-6), "temporal_centroid": (1e-5, 6.5e-6),
            "spectral_centroid": (1e-5, 1.4e-6), "spectral_variance": (1e-7, 5.3e-8),
            "spectral_skewness": (1e-6, 1.4e-7), "spectral_kurtosis": (1e-5, 1.3e-6), "tristimulus_1": (1e-5, 1.5e-6),
            "tristimulus_2": (1e-5, 1.5e-6), "tristimulus_3": (1e-5, 1.3e-6), "flatness": (1e-5, 8.7e-6),
            "flux": (1e-6, 3.3e-7), "chroma": (1e-6, 2.2e-7)}
CHROMA_TUNINGS = [440.0, 415.3]
CHROMA_MARGIN = 1e-4
CHROMA_ORDER = [(index + 3) % 12 for index in range(12)]
HISTOGRAM_REASON = "a count divided by the length of the data, a power of two, exact in single precision"


def single(values):
    return np.asarray(values, dtype=np.float32)


def time_domain(add, name, x):
    on = "on x in single precision"
    add("mean", name, es.Mean()(single(x)), f"essentia.standard.Mean()(x) {on}")
    add("median", name, es.Median()(single(x)), f"essentia.standard.Median()(x) {on}")
    add("rms_amplitude", name, es.RMS()(single(x)), f"essentia.standard.RMS()(x) {on}")
    shape = es.DistributionShape()(es.CentralMoments(mode="sample")(single(x)))
    moments = {"mean": np.mean(x), "standard_deviation": np.std(x)}
    made = "essentia.standard.DistributionShape()(essentia.standard.CentralMoments(mode='sample')(x))"
    add("skewness", name, shape[1], f"{made}[1] {on}", arguments=moments)
    add("kurtosis", name, shape[2], f"{made}[2] {on}", arguments=moments)
    if x.sum() > 0:
        add("temporal_centroid", name, es.TCToTotal()(single(x)), f"essentia.standard.TCToTotal()(x) {on}")


def chroma(add, name):
    data = stored.power_spectrum_name(name)
    given = stored.magnitudes_name(name)
    layout = tools.series(given)
    half = len(layout) // 2
    magnitudes, frequencies = layout[:half], layout[half:]
    assert np.array_equal(frequencies, tools.series(data)[half:])
    for tuning in CHROMA_TUNINGS:
        for lowest, highest in ((float(frequencies[1]), float(frequencies[-1])), (100.0, 4000.0)):
            counted = frequencies[(frequencies >= lowest) & (frequencies <= highest)]
            place = 12 * np.log2(counted / tuning)
            assert np.min(np.abs(place - np.floor(place) - 0.5)) >= CHROMA_MARGIN
            hpcp = es.HPCP(size=12, referenceFrequency=tuning, harmonics=0, bandPreset=False, minFrequency=lowest,
                           maxFrequency=highest, weightType="none", normalized="unitMax")
            call = (f"essentia.standard.HPCP(size=12, referenceFrequency={tuning!r}, harmonics=0, bandPreset=False, "
                    f"minFrequency={lowest!r}, maxFrequency={highest!r}, weightType='none', normalized='unitMax')"
                    f"(x[len(x) // 2:], x[:len(x) // 2])[[(p + 3) % 12 for p in range(12)]] in single precision, "
                    f"x the series {given}")
            add("chroma", data, np.asarray(hpcp(single(frequencies), single(magnitudes)))[CHROMA_ORDER], call,
                arguments={"tuning": tuning, "lowest": lowest, "highest": highest})


def main():
    out = tools.Values("tool_essentia", "Essentia", f"essentia {version('essentia')}, numpy {np.__version__}",
                       "https://essentia.upf.edu", "AGPL-3.0-only", "tool_essentia.py")

    def add(feature, data, value, call, arguments=None):
        if feature == "histogram":
            out.add(feature, data, value, call, tools.EXACT, HISTOGRAM_REASON, arguments=arguments)
            return
        tolerance, measured = MEASURED[feature]
        out.add(feature, data, value, call, tolerance, f"measured at most {measured:g}: {SINGLE}", arguments=arguments)

    for name in stored.SYNTHETIC:
        x = tools.series(name)
        if name != stored.OFFSET:
            time_domain(add, name, x)

        data = stored.magnitudes_name(name)
        layout = tools.series(data)
        half = len(layout) // 2
        magnitudes, frequencies = layout[:half], layout[half:]
        on = "on x[:len(x) // 2] in single precision"
        centroid = es.Centroid(range=float(frequencies[-1]))(single(magnitudes))
        call = f"essentia.standard.Centroid(range=x[-1])(x[:len(x) // 2]) {on}"
        add("spectral_centroid", data, centroid, call)
        mean = np.sum(frequencies * magnitudes) / np.sum(magnitudes)
        deviation = np.sqrt(np.sum((frequencies - mean) ** 2 * magnitudes) / np.sum(magnitudes))
        shape = es.DistributionShape()(es.CentralMoments(range=float(frequencies[-1]))(single(magnitudes)))
        made = "essentia.standard.DistributionShape()(essentia.standard.CentralMoments(range=x[-1])(x[:len(x) // 2]))"
        add("spectral_variance", data, shape[0], f"{made}[0] {on}", arguments={"mean": mean})
        add("spectral_skewness", data, shape[1], f"{made}[1] {on}",
            arguments={"mean": mean, "standard_deviation": deviation})
        add("spectral_kurtosis", data, shape[2], f"{made}[2] {on}",
            arguments={"mean": mean, "standard_deviation": deviation})
        tristimulus = es.Tristimulus()(single(frequencies), single(magnitudes))
        for index in range(3):
            add(f"tristimulus_{index + 1}", data, tristimulus[index],
                f"essentia.standard.Tristimulus()(x[len(x) // 2:], x[:len(x) // 2])[{index}] in single precision")

        chroma(add, name)

        data = stored.powers_name(name)
        add("flatness", data, es.Flatness()(single(tools.series(data))), "essentia.standard.Flatness()(x) in single precision")

        for levels in stored.QUANTISE_LEVELS:
            data = stored.quantised_name(name, levels)
            add("histogram", data,
                es.Histogram(normalize="unit_sum", minValue=0, maxValue=levels, numberBins=levels)(
                    single(tools.series(data)))[0],
                f"essentia.standard.Histogram(normalize='unit_sum', minValue=0, maxValue={levels}, "
                f"numberBins={levels})(x)[0] in single precision", arguments={"levels": levels})

    for name in stored.PAIRED:
        x = tools.series(name)
        half = len(x) // 2
        for order, kind, norm, rectify in FLUX:
            # The library has no result where no bin rises
            if kind == 1 and not np.any(x[:half] > x[half:]):
                continue
            flux = es.Flux(norm=norm, halfRectify=rectify)
            flux(single(x[half:]))
            add("flux", name, flux(single(x[:half])),
                f"flux = essentia.standard.Flux(norm='{norm}', halfRectify={rectify}), flux(x[len(x) // 2:]), "
                "then flux(x[:len(x) // 2]), in single precision", arguments={"order": order, "filter": kind})
    out.write()


if __name__ == "__main__":
    main()
