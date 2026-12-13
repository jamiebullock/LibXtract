# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes pandas's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_pandas.json.

usage: tool_pandas.py
"""

from decimal import Decimal, localcontext
from importlib.metadata import version

import numpy as np
import pandas as pd

import series as stored
import tools

WINDOWS = [1, 2, 5, 32]
WEIGHTS = [0.1, 0.5]
MOVING = [("moving_sum", "sum"), ("moving_average", "mean"), ("moving_variance", "var"),
          ("moving_standard_deviation", "std"), ("moving_max", "max"), ("moving_min", "min")]
# The features whose window is at least 2
TWO_OR_MORE = {"moving_variance", "moving_standard_deviation"}
# The features whose every element is an element of the data
SELECTIONS = {"moving_max", "moving_min"}


EXACT_HOW = "computed in decimal arithmetic to 60 digits"
MOVING_CAUSE = ("pandas adds each value to a running mean and sum of squared deviations of the window and removes it "
                "again as the window moves")
EWMA_CAUSE = "pandas forms each mean as a weighted sum of the mean before and the value"


def exact_moving_variance(x, window, root):
    """The variance of each window of the doubles, divided by one less than
    the window, or its square root when `root` is true, to 60 digits."""
    with localcontext() as context:
        context.prec = 60
        values = [Decimal(float(value)) for value in x]
        result = []
        for start in range(len(values) - window + 1):
            part = values[start:start + window]
            mean = sum(part) / window
            variance = sum((value - mean) ** 2 for value in part) / (window - 1)
            result.append(variance.sqrt() if root else variance)
        return result


def exact_ewma_variance(x, weight):
    """The exponentially weighted variance of the doubles by the library's
    recursion, to 60 digits."""
    with localcontext() as context:
        context.prec = 60
        weight = Decimal(weight)
        mean = Decimal(float(x[0]))
        variance = Decimal(0)
        result = [variance]
        for value in x[1:]:
            deviation = Decimal(float(value)) - mean
            mean += weight * deviation
            variance = (1 - weight) * (variance + weight * deviation * deviation)
            result.append(variance)
        return result


def distance(result, exact):
    """The largest distance of the result from the exact values, relative to
    the largest exact value."""
    with localcontext() as context:
        context.prec = 60
        largest = max(abs(value) for value in exact)
        return float(max(abs(Decimal(float(value)) - truth) for value, truth in zip(result, exact)) / largest)


def tolerance(result, exact, what, cause):
    return tools.exact_tolerance("pandas", distance(result, exact), f"the exact {what}, {EXACT_HOW}", cause)


def main():
    out = tools.Values("tool_pandas", "pandas", f"pandas {version('pandas')}, numpy {np.__version__}",
                       "https://pandas.pydata.org", "BSD-3-Clause", "tool_pandas.py")
    for name in stored.SYNTHETIC:
        x = tools.series(name)
        series = pd.Series(x)
        mean = series.mean()
        variance = series.var()
        out.add("mean", name, mean, "pd.Series(x).mean()")
        out.add("variance", name, variance, "pd.Series(x).var()", arguments={"mean": mean})
        out.add("standard_deviation", None, series.std(), f"pd.Series(x).std(), x the series {name}",
                arguments={"variance": variance})
        out.add("median", name, series.median(), "pd.Series(x).median()")
        for feature, method in MOVING:
            for window in WINDOWS:
                if window < 2 and feature in TWO_OR_MORE:
                    continue
                result = getattr(series.rolling(window), method)().to_numpy()[window - 1:]
                limits = ()
                if feature in SELECTIONS:
                    limits = (tools.EXACT, "elements of the data")
                if feature in TWO_OR_MORE:
                    exact = exact_moving_variance(x, window, feature == "moving_standard_deviation")
                    limits = tolerance(result, exact, f"{feature.replace('_', ' ')} of the series", MOVING_CAUSE)
                out.add(feature, name, result, f"pd.Series(x).rolling({window}).{method}().to_numpy()[{window - 1}:]",
                        *limits, arguments={"window": window})
        for weight in WEIGHTS:
            smoothed = series.ewm(alpha=weight, adjust=False)
            out.add("ewma_average", name, smoothed.mean(),
                    f"pd.Series(x).ewm(alpha={weight}, adjust=False).mean()", arguments={"weight": weight})
            variance = smoothed.var(bias=True).to_numpy()
            out.add("ewma_variance", name, variance,
                    f"pd.Series(x).ewm(alpha={weight}, adjust=False).var(bias=True)",
                    *tolerance(variance, exact_ewma_variance(x, weight), "variance of the series by the recursion",
                               EWMA_CAUSE),
                    arguments={"weight": weight})
        for channels in stored.CHANNELS:
            out.add("covariance_matrix", name, pd.DataFrame(x.reshape(channels, -1).T).cov().to_numpy().ravel(),
                    f"pd.DataFrame(x.reshape({channels}, -1).T).cov().to_numpy().ravel()",
                    arguments={"series": channels})
    for name in stored.PAIRED:
        x = tools.series(name)
        half = len(x) // 2
        out.add("pearson_correlation", name, pd.Series(x[:half]).corr(pd.Series(x[half:])),
                "pd.Series(x[:len(x) // 2]).corr(pd.Series(x[len(x) // 2:]))")
    out.write()


if __name__ == "__main__":
    main()
