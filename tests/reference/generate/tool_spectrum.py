# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the values of the spectrum package for the features it computes,
on the series that series.py writes, to tests/reference/values/tool_spectrum.json.

usage: tool_spectrum.py
"""

from importlib.metadata import version

import numpy as np
import spectrum

import series as stored
import tools


def main():
    out = tools.Values("tool_spectrum", "spectrum", f"spectrum {version('spectrum')}, numpy {np.__version__}",
                       "https://github.com/cokelaer/spectrum", "BSD-3-Clause", "tool_spectrum.py")
    for name in stored.SYNTHETIC:
        for order in stored.LPC_ORDERS:
            data = stored.autocorrelation_name(name, order)
            prediction, _, reflection = spectrum.LEVINSON(tools.series(data), order)
            out.add("lpc", data, np.concatenate([reflection, prediction]),
                    f"a, e, k = spectrum.LEVINSON(x, {order}): k, then a")
    out.write()


if __name__ == "__main__":
    main()
