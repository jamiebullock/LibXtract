# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes NeuroKit2's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_neurokit2.json.

usage: tool_neurokit2.py
"""

from importlib.metadata import version

import neurokit2 as nk
import numpy as np

import complexity
import tools


def main():
    out = tools.Values("tool_neurokit2", "NeuroKit2", f"neurokit2 {version('neurokit2')}, numpy {np.__version__}",
                       "https://github.com/neuropsychology/NeuroKit", "MIT", "tool_neurokit2.py")
    for name, x in complexity.synthetic():
        complexity_, hjorth = nk.complexity_hjorth(x)
        out.add("hjorth_activity", name, hjorth["Activity"], "nk.complexity_hjorth(x)[1]['Activity']")
        out.add("hjorth_mobility", name, hjorth["Mobility"], "nk.complexity_hjorth(x)[1]['Mobility']")
        out.add("hjorth_complexity", name, complexity_, "nk.complexity_hjorth(x)[0]")
        out.add("katz_fractal_dimension", name, nk.fractal_katz(x)[0], "nk.fractal_katz(x)[0]")
        for k_max in complexity.K_MAX:
            out.add("higuchi_fractal_dimension", name, nk.fractal_higuchi(x, k_max=k_max)[0],
                    f"nk.fractal_higuchi(x, k_max={k_max})[0]", arguments={"k_max": k_max})
        for order, delay in complexity.PERMUTATION:
            out.add("permutation_entropy", name,
                    nk.entropy_permutation(x, delay=delay, dimension=order, corrected=True)[0],
                    f"nk.entropy_permutation(x, delay={delay}, dimension={order}, corrected=True)[0]",
                    arguments={"order": order, "delay": delay})
        out.add("lempel_ziv_complexity", name, nk.complexity_lempelziv(x, symbolize="mean")[0],
                "nk.complexity_lempelziv(x, symbolize='mean')[0]", arguments={"threshold": np.mean(x)})
        for (length, tolerance), (_, fraction) in zip(complexity.templates(x), complexity.TEMPLATES):
            settings = {"template_length": length, "tolerance": tolerance}
            out.add("sample_entropy", name, nk.entropy_sample(x, dimension=length, tolerance=tolerance)[0],
                    f"nk.entropy_sample(x, dimension={length}, tolerance={fraction} * np.std(x))[0]", arguments=settings)
            out.add("approximate_entropy", name, nk.entropy_approximate(x, dimension=length, tolerance=tolerance)[0],
                    f"nk.entropy_approximate(x, dimension={length}, tolerance={fraction} * np.std(x))[0]",
                    arguments=settings)
    out.write()


if __name__ == "__main__":
    main()
