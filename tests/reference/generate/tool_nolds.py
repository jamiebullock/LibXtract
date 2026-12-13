# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes nolds's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_nolds.json.

usage: tool_nolds.py
"""

from importlib.metadata import version

import nolds
import numpy as np

import complexity
import tools


def main():
    out = tools.Values("tool_nolds", "nolds", f"nolds {version('nolds')}, numpy {np.__version__}",
                       "https://github.com/CSchoel/nolds", "MIT", "tool_nolds.py")
    for name, x in complexity.synthetic():
        for (length, tolerance), (_, fraction) in zip(complexity.templates(x), complexity.TEMPLATES):
            out.add("sample_entropy", name, nolds.sampen(x, emb_dim=length, tolerance=tolerance),
                    f"nolds.sampen(x, emb_dim={length}, tolerance={fraction} * np.std(x))",
                    arguments={"template_length": length, "tolerance": tolerance})
    out.write()


if __name__ == "__main__":
    main()
