# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes statsmodels's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_statsmodels.json.

usage: tool_statsmodels.py
"""

from importlib.metadata import version

import numpy as np
from statsmodels.robust.scale import mad
from statsmodels.stats.moment_helpers import cov2corr
from statsmodels.tsa.stattools import ccovf

import series as stored
import tools


def main():
    out = tools.Values("tool_statsmodels", "statsmodels", f"statsmodels {version('statsmodels')}, numpy {np.__version__}",
                       "https://www.statsmodels.org", "BSD-3-Clause", "tool_statsmodels.py")
    for name in stored.SYNTHETIC:
        x = tools.series(name)
        out.add("autocorrelation", name, ccovf(x, x, adjusted=False, demean=False, fft=False),
                "statsmodels.tsa.stattools.ccovf(x, x, adjusted=False, demean=False, fft=False)")
        out.add("median_absolute_deviation", name, mad(x, c=1), "statsmodels.robust.scale.mad(x, c=1)",
                arguments={"median": np.median(x)})
        for channels in stored.CHANNELS:
            covariances = stored.covariances_name(name, channels)
            out.add("correlation_matrix", covariances,
                    cov2corr(tools.series(covariances).reshape(channels, channels)).ravel(),
                    f"statsmodels.stats.moment_helpers.cov2corr(x.reshape({channels}, {channels})).ravel()")
    out.write()


if __name__ == "__main__":
    main()
