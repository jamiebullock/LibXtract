# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes antropy's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_antropy.json.

usage: tool_antropy.py
"""

import math
from importlib.metadata import version

import antropy
import numpy as np

import complexity
import tools


# antropy divides the sums of its least-squares slope by their denominator
# plus this, from antropy/utils.py
REGRESSION_EPSILON = 1e-9


def higuchi_tolerance(k_max):
    """The relative change that the epsilon of antropy's slope makes, rounded
    up to a power of ten, and the reason."""
    logs = np.log(1.0 / np.arange(1, k_max + 1))
    denominator = k_max * np.sum(logs**2) - np.sum(logs) ** 2
    change = REGRESSION_EPSILON / denominator
    return 10.0 ** math.ceil(math.log10(change)), (
        f"antropy adds {REGRESSION_EPSILON:g} to the denominator of its least-squares slope, {denominator:.4g} at "
        f"this k_max, which makes the slope smaller by {change:.1e} of itself"
    )


def main():
    out = tools.Values("tool_antropy", "antropy", f"antropy {version('antropy')}, numpy {np.__version__}",
                       "https://github.com/raphaelvallat/antropy", "BSD-3-Clause", "tool_antropy.py")
    for name, x in complexity.synthetic():
        mobility, complexity_ = antropy.hjorth_params(x)
        out.add("hjorth_mobility", name, mobility, "antropy.hjorth_params(x)[0]")
        out.add("hjorth_complexity", name, complexity_, "antropy.hjorth_params(x)[1]")
        out.add("petrosian_fractal_dimension", name, antropy.petrosian_fd(x), "antropy.petrosian_fd(x)")
        out.add("katz_fractal_dimension", name, antropy.katz_fd(x), "antropy.katz_fd(x)")
        for k_max in complexity.K_MAX:
            out.add("higuchi_fractal_dimension", name, antropy.higuchi_fd(x, kmax=k_max),
                    f"antropy.higuchi_fd(x, kmax={k_max})", *higuchi_tolerance(k_max), arguments={"k_max": k_max})
        for order, delay in complexity.PERMUTATION:
            out.add("permutation_entropy", name, antropy.perm_entropy(x, order=order, delay=delay, normalize=True),
                    f"antropy.perm_entropy(x, order={order}, delay={delay}, normalize=True)",
                    arguments={"order": order, "delay": delay})
        mean = np.mean(x)
        out.add("lempel_ziv_complexity", name, antropy.lziv_complexity(x > mean, normalize=True),
                "antropy.lziv_complexity(x > np.mean(x), normalize=True)", arguments={"threshold": mean})
        for (length, tolerance), (_, fraction) in zip(complexity.templates(x), complexity.TEMPLATES):
            # antropy refuses a template of one value
            if length < 2:
                continue
            settings = {"template_length": length, "tolerance": tolerance}
            out.add("sample_entropy", name, antropy.sample_entropy(x, order=length, tolerance=tolerance),
                    f"antropy.sample_entropy(x, order={length}, tolerance={fraction} * np.std(x))", arguments=settings)
            out.add("approximate_entropy", name, antropy.app_entropy(x, order=length, tolerance=tolerance),
                    f"antropy.app_entropy(x, order={length}, tolerance={fraction} * np.std(x))", arguments=settings)
    out.write()


if __name__ == "__main__":
    main()
