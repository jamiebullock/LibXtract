# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the Timbre Toolbox's values of the features it computes, on the
series that series.py writes, to tests/reference/values/tool_timbre_toolbox.json.

usage: tool_timbre_toolbox.py <TimbreToolbox-R2021a>

The argument is a checkout of the Timbre Toolbox. It is not in this
repository: the record states the commit of the checkout, and the generator
stops when a tracked file of the checkout differs from that commit or when
MATLAB would run a file of the toolbox from elsewhere. The toolbox's
descriptors are methods of the classes cHarmDescs and cSpecDescs, whose
data are properties of a subclass; the generator writes the two subclasses
below to a temporary folder.
"""

import pathlib
import subprocess
import sys
import tempfile

import series as stored
import tool_matlab
import tools
from tools import EXACT

SUBCLASSES = {
    "HarmonicDescriptors": ("cHarmDescs", ["PartialsAmplitudes", "PartialsFrequencies", "HarmonicRank",
                                           "HarmonicFreqs", "HarmonicAmps", "TotalEnergy", "TimeStamps", "Pitch"]),
    "SpectralDescriptors": ("cSpecDescs", ["RepValues", "FrequencyBins", "TimeStamps"]),
}
HARMONICS = ("o = HarmonicDescriptors(); o.PartialsAmplitudes = x(1:end / 2); o.PartialsFrequencies = x(end / 2 + 1:end); "
             "o.HarmonicAmps = o.PartialsAmplitudes; o.HarmonicFreqs = o.PartialsFrequencies; ")
SPECTRUM = "o = SpectralDescriptors(); o.RepValues = x(1:end / 2); o.FrequencyBins = x(end / 2 + 1:end); "
POWERS = (f"o = SpectralDescriptors(); o.RepValues = x; o.FrequencyBins = (0:numel(x) - 1)' * {stored.SAMPLE_RATE:g} "
          f"/ {stored.N}; ")
ROLLOFF_REASON = ("a frequency of the bins, a whole multiple of a bin spacing that is exact in binary, chosen by the "
                  "same running sum of the same powers")
FLATNESS_CAUSE = ("the Timbre Toolbox adds eps, 2.2e-16, to each power before taking its logarithm, and some powers are "
                  "of that order")


def commit_of(checkout):
    def git(*arguments):
        return subprocess.run(["git", "-C", str(checkout), *arguments], capture_output=True, text=True, check=False)

    if git("diff", "--quiet", "HEAD").returncode != 0:
        raise SystemExit(f"{checkout}: a tracked file differs from the commit")
    return git("rev-parse", "HEAD").stdout.strip()


def write_subclasses(folder):
    for name, (parent, properties) in SUBCLASSES.items():
        lines = [f"classdef {name} < {parent}", "    properties", *(f"        {p}" for p in properties), "    end", "end"]
        (folder / f"{name}.m").write_text("\n".join(lines) + "\n", encoding="ascii")


def main():
    if len(sys.argv) != 2:
        raise SystemExit("usage: tool_timbre_toolbox.py <TimbreToolbox-R2021a>")
    checkout = pathlib.Path(sys.argv[1]).resolve()
    commit = commit_of(checkout)
    session = tool_matlab.Matlab()
    session.engine.addpath(session.engine.genpath(str(checkout / "Classes")), nargout=0)
    with tempfile.TemporaryDirectory() as folder:
        write_subclasses(pathlib.Path(folder))
        session.engine.addpath(folder, nargout=0)
        subclasses = pathlib.Path(folder).resolve()
        for file in session.engine.matlab.codetools.requiredFilesAndProducts(list(SUBCLASSES)):
            file = pathlib.Path(file).resolve()
            if checkout not in file.parents and file.parent != subclasses:
                raise SystemExit(f"MATLAB runs {file}, outside {checkout}")
        out = tools.Values("tool_timbre_toolbox", "Timbre Toolbox",
                           f"TimbreToolbox-R2021a at commit {commit}, run under MATLAB {session.text('version')}",
                           "https://github.com/MPCL-McGill/TimbreToolbox-R2021a", "none stated",
                           "tool_timbre_toolbox.py")
        record(out, session)
        out.write()


def record(out, session):
    def add(feature, data, setup, field, tolerance=(tools.SAME_FORM, tools.SAME_FORM_REASON), arguments=None, on=None):
        code = f"{setup}{field}"
        result = session.value(code)
        out.add(feature, data, result, f"{code}, x the series {on}" if on else code, *tolerance, arguments=arguments)
        return result[0]

    for name in stored.HARMONIC_SETS:
        fundamental = stored.HARMONIC_SETS[name][0]
        data = stored.harmonics_name(name)
        session.put(tools.series(data))
        for index in (1, 2, 3):
            add(f"tristimulus_{index}", data, HARMONICS, f"o = tristimulusValues(o); o.Tristimulus_{index}")
        add("spectral_inharmonicity", data, HARMONICS, f"o.Pitch = {fundamental:g}; o = inharmonicity(o); o.Inharmonicity",
            arguments={"fundamental": fundamental})
        add("odd_even_ratio", stored.harmonic_powers_name(name), HARMONICS,
            "o = harmonicOddToEvenRatio(o); o.HarmonicOddToEvenRatio", on=data)

    for name in stored.SYNTHETIC:
        data = stored.magnitudes_name(name)
        session.put(tools.series(data))
        centroid = add("spectral_centroid", data, SPECTRUM, "o = spectralCentroid(o); o.SpectralCentroid")
        add("spectral_mean", data, SPECTRUM, "o = spectralCentroid(o); o.SpectralCentroid")
        spread = session.value(f"{SPECTRUM}o = spectralSpread(o); o.SpectralSpread")[0]
        add("spectral_skewness", data, SPECTRUM, "o = spectralSkewness(o); o.SpectralSkewness",
            arguments={"mean": centroid, "standard_deviation": spread})

        data = stored.powers_name(name)
        powers = tools.series(data)
        session.put(powers)
        code = "o = spectralFlatness(o); o.SpectralFlatness"
        flatness = session.value(f"{POWERS}{code}")
        add("flatness", data, POWERS, code, tools.exact_tolerance(
            "the Timbre Toolbox", tools.distance(flatness, [tools.exact_flatness(powers)]),
            f"the exact flatness of the stored powers, {tools.EXACT_HOW}", FLATNESS_CAUSE))
        add("rolloff", data, POWERS, "o = spectralRollOff(o); o.SpectralRollOff", (EXACT, ROLLOFF_REASON),
            {"bin_spacing": stored.SAMPLE_RATE / stored.N, "threshold": 95.0})


if __name__ == "__main__":
    main()
