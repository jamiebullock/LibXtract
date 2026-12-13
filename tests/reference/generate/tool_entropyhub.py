# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes EntropyHub's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_entropyhub.json.

usage: tool_entropyhub.py
"""

import math
from importlib.metadata import version

import numpy as np

import complexity
import tools

# EntropyHub 2.0 calls np.math, which numpy 2 no longer has
np.math = math

import EntropyHub as EH  # noqa: E402


def main():
    out = tools.Values("tool_entropyhub", "EntropyHub",
                       f"EntropyHub {version('EntropyHub')}, numpy {np.__version__} with np.math set to math",
                       "https://github.com/MattWillFlood/EntropyHub", "Apache-2.0", "tool_entropyhub.py")
    for name, x in complexity.synthetic():
        for order, delay in complexity.PERMUTATION:
            out.add("permutation_entropy", name, EH.PermEn(x, m=order, tau=delay, Norm=True)[1][-1],
                    f"EH.PermEn(x, m={order}, tau={delay}, Norm=True)[1][-1]",
                    arguments={"order": order, "delay": delay})
        for (length, tolerance), (_, fraction) in zip(complexity.templates(x), complexity.TEMPLATES):
            settings = {"template_length": length, "tolerance": tolerance}
            out.add("sample_entropy", name, EH.SampEn(x, m=length, r=tolerance)[0][-1],
                    f"EH.SampEn(x, m={length}, r={fraction} * np.std(x))[0][-1]", arguments=settings)
            out.add("approximate_entropy", name, EH.ApEn(x, m=length, r=tolerance)[0][-1],
                    f"EH.ApEn(x, m={length}, r={fraction} * np.std(x))[0][-1]", arguments=settings)
    out.write()


if __name__ == "__main__":
    main()
