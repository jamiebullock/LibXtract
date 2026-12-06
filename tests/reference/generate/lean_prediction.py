# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes four autocorrelations, the linear prediction coefficients of each
and of six autocorrelations of lean_series.py, seven predictors, the
cepstral coefficients of each, and a theorem for every list of those values
that Lean checks.

usage: lean_prediction.py

The series go to ../series, the values to ../values/lean_prediction.json and
the theorems to spec/XtractSpec/Records/Prediction.lean. An autocorrelation
is from a lag of zero. A series is stored in decimal, as a prefix and a
cycle that follows it a number of times, and the results are those of the
doubles nearest its values, which is what the library is given: the theorems
state each double as a fraction. A theorem says of each expected value of a
record that it is the value of the feature's definition at its place, or
within half a unit in its last place of it. This script only proposes the
values; run `lake build` in spec to have them checked.

`lpc` has the autocorrelations of lean_series.py: 32 lags that are all above
0, which is the record that varies nothing, those times and over 2^16, where
the coefficients are the same by the level law, 32 lags of both signs, 16
lags and 128 lags. No reflection coefficient of them is above 0.1 in
magnitude: the rounding that this script carries through the recursion grows
with them, and at 32 lags of an autocorrelation with a reflection
coefficient of 0.36 it is over 10^9 roundings of the largest coefficient.
The first autocorrelation of this script has four lags, on which the
library's arithmetic is exact. The second has eight lags in decimal, and
every reflection coefficient of it is above 0.1 in magnitude. The third has
two lags, the least count. The fourth is the least double that a series
states at both of its two lags: the library gives a result while the
prediction error is above 0, and the error at the first order is the
autocorrelation at a lag of zero, which states the threshold.

A predictor for `lpcc` is a value that the feature does not read and then
its coefficients. Three are the coefficients, to six decimal places, that
`lpc` has of the autocorrelations of 32 lags and of 128, after a value of 1:
31 coefficients below 0, 31 of both signs and 127. One has a coefficient of
1/2 in every place and one has a single coefficient, the least count. Each
of those has a record that asks for twelve cepstral coefficients, the
default, and the first has one that asks for one, the least, and one that
asks for forty. The predictor of three coefficients has a record that asks
for four cepstral coefficients, on which the library's arithmetic is exact,
and the one of seven coefficients in decimal a record that asks for twelve.
A record that asks for more cepstral coefficients than the predictor has
coefficients has the sum of the definition start above 1 for the last of
them.
"""

import math
import sys
from fractions import Fraction

from certificates import ROUNDING, Carried, Certificates
from lean_series import (
    AUTOCORRELATION,
    AUTOCORRELATION_DOWN,
    AUTOCORRELATION_UP,
    LARGE_AUTOCORRELATION,
    SCALE,
    SIGNED_AUTOCORRELATION,
    SMALL_AUTOCORRELATION,
)
from lean_series import SERIES as SHARED

SHORT = "four_lags_in_binary"
LONG = "eight_lags_in_decimal"
TWO_LAGS = "two_lags_in_binary"
LEAST_LAGS = "two_lags_of_the_least_value"
# An autocorrelation of this script and what its record varies. A series is a prefix, then a cycle taken a
# number of times
SERIES = {
    SHORT: ((["4", "2", "2.5", "1.0625"], [], 0), "count_small"),
    LONG: ((["1", "0.45", "0.3", "-0.1", "0.15", "-0.2", "0.05", "0.1"], [], 0), "count_small"),
    TWO_LAGS: ((["1", "0.5"], [], 0), "count_least"),
    LEAST_LAGS: (([], [repr(sys.float_info.min)], 2), "threshold"),
}
# What the record of `lpc` at an autocorrelation of lean_series.py varies
AUTOCORRELATIONS = {
    AUTOCORRELATION: "nothing",
    SIGNED_AUTOCORRELATION: "sign",
    SMALL_AUTOCORRELATION: "count_small",
    LARGE_AUTOCORRELATION: "count_large",
}
# What the record of `lpc` at the first autocorrelation times a level varies, and the level
LEVELS = {
    AUTOCORRELATION_UP: ("level_up", Fraction(2) ** SCALE),
    AUTOCORRELATION_DOWN: ("level_down", Fraction(1, 2**SCALE)),
}
# The count of cepstral coefficients that a record asks for where it does not state another
ORDER = 12
# The predictor that the coefficients of an autocorrelation of lean_series.py give, and what its record varies
FROM_AUTOCORRELATIONS = {
    AUTOCORRELATION: ("predictor_of_31_seed_32", "nothing"),
    SIGNED_AUTOCORRELATION: ("predictor_of_31_seed_33", "sign"),
    LARGE_AUTOCORRELATION: ("predictor_of_127_seed_34", "count_large"),
}
# A predictor of this script, the count of cepstral coefficients its record asks for, and what the record
# varies
PREDICTORS = {
    "predictor_of_31_halves": (([], ["0.5"], 32), ORDER, "constant"),
    "predictor_of_1_in_binary": ((["1", "0.5"], [], 0), ORDER, "count_least"),
    "predictor_of_3_in_binary": ((["3", "-1.5", "0.5", "0.25"], [], 0), 4, "setting"),
    "predictor_of_7_in_decimal": (
        (["1", "-0.9", "0.64", "-0.31", "0.22", "-0.12", "0.05", "0.02"], [], 0),
        ORDER,
        "count_small",
    ),
}
# The counts of cepstral coefficients that the records of the first predictor ask for besides the default: the
# least, and one above the count of its coefficients
ORDERS = (1, 40)
# The decimal places of a coefficient of a predictor that an autocorrelation gives
PLACES = 6


def places(value):
    """The fraction as a decimal of that many places."""
    whole = round(value * 10**PLACES)
    return f"{'-' if whole < 0 else ''}{abs(whole) // 10**PLACES}.{abs(whole) % 10**PLACES:0{PLACES}d}"


def levinson(r):
    """The reflection coefficients of every order, then the coefficients of
    the predictor of the highest order, by the recursion of the definition."""
    reflections = []
    a = []
    error = r[0]
    for order in range(1, len(r)):
        # The library gives a result while the prediction error that an order divides by is above zero
        assert error > 0
        k = -(r[order] + sum(a[j] * r[order - 1 - j] for j in range(len(a)))) / error
        a = [x + k * y for x, y in zip(a, a[::-1])] + [k]
        reflections.append(k)
        error = (1 - k * k) * error
    return reflections + a


def lpc_as_the_library(data):
    """The same by the library's operations in its order."""
    order = len(data) - 1
    error = data[0]
    reflections = []
    lpc = [None] * order
    for i in range(order):
        r = -data[i + 1]
        for j in range(i):
            r = r - lpc[j] * data[i - j]
        r = r / error
        reflections.append(r)
        lpc[i] = r
        for j in range(i // 2):
            first = lpc[j]
            lpc[j] = lpc[j] + r * lpc[i - 1 - j]
            lpc[i - 1 - j] = lpc[i - 1 - j] + r * first
        if i % 2:
            lpc[i // 2] = lpc[i // 2] + lpc[i // 2] * r
        error = error * (1 - r * r)
    return reflections + lpc


def cepstrum(data, order):
    """The cepstral coefficients by the recursion of the definition."""
    p = len(data) - 1
    a = data + [Fraction(0)] * order
    c = [None]
    for n in range(1, order + 1):
        c.append(-a[n] - sum((k * c[k] * a[n - k] for k in range(max(1, n - p), n)), Fraction(0)) / n)
    return c[1:]


def lpcc_as_the_library(data, order):
    """The same by the library's operations in its order."""
    p = len(data) - 1
    result = []
    for n in range(1, min(p, order) + 1):
        total = Carried(0)
        for k in range(1, n):
            total = total + k * result[k - 1] * data[n - k]
        result.append(-data[n] - total / n)
    for n in range(p + 1, order + 1):
        total = Carried(0)
        for k in range(n - p, n):
            total = total + k * result[k - 1] * data[n - k]
        result.append(-(total / n))
    return result


def main():
    out = Certificates()

    def data(series):
        return f"({series}.map (↑) : List ℝ)"

    def lpc(series, r, exact, named=False):
        """Adds the record of the coefficients of the autocorrelation, and
        returns its reflection coefficients and its predictor."""
        coefficients = levinson(r)
        carried = lpc_as_the_library([Carried(value) for value in r])
        assert [value.exact for value in carried] == coefficients
        largest = max(abs(value) for value in coefficients)
        roundings = math.ceil(max(value.bound for value in carried) / (ROUNDING * largest))
        assert (roundings == 0) == exact
        out.vector(
            "lpc",
            series,
            f"lpc {data(series)}",
            "lpc_cast _",
            coefficients,
            roundings,
            "the exact result of each of the library's operations is a double"
            if roundings == 0
            else "the rounding of each of the library's operations, carried through the recursion from the exact "
            f"values, moves a coefficient by at most {roundings} times the rounding of the largest coefficient",
            None,
            None,
            False,
            named,
        )
        return coefficients[: len(r) - 1], coefficients[len(r) - 1 :]

    def lpcc(series, predictor, order, exact=False):
        coefficients = cepstrum(predictor, order)
        carried = lpcc_as_the_library([Carried(value) for value in predictor], order)
        assert [value.exact for value in carried] == coefficients
        largest = max(abs(value) for value in coefficients)
        roundings = math.ceil(max(value.bound for value in carried) / (ROUNDING * largest))
        assert (roundings == 0) == exact
        out.vector(
            "lpcc",
            series,
            f"lpcc {data(series)} {order}",
            "lpcc_cast _ _",
            coefficients,
            roundings,
            "the exact result of each of the library's operations is a double"
            if roundings == 0
            else "the rounding of each of the library's operations, carried through the recursion from the exact "
            f"values, moves a coefficient by at most {roundings} times the rounding of the largest coefficient",
            {"order": order},
            f"lpcc_{series}_of_{order}",
        )

    predictors = {}
    for series, varies in AUTOCORRELATIONS.items():
        r = out.shared(series, *SHARED[series])
        assert (min(r) < 0) == (varies == "sign") or varies == "count_large"
        with out.varying(varies):
            reflections, predictors[series] = lpc(series, r, False, series == AUTOCORRELATION)
        assert all(abs(k) < Fraction(1, 10) for k in reflections)
    for series, (varies, level) in LEVELS.items():
        out.shared(series, *SHARED[series])
        with out.varying(varies):
            out.level("lpc", series, f"lpc {data(series)}", "lpc_level _ (by norm_num)", f"lpc_{AUTOCORRELATION}", level, 0)
    for series, ((prefix, cycle, repeats), varies) in SERIES.items():
        r = out.series(series, prefix, cycle, repeats)
        with out.varying(varies):
            reflections, _ = lpc(series, r, series != LONG)
        # No reflection coefficient is near zero, so every order changes the predictor
        assert all(abs(k) > Fraction(1, 10) for k in reflections)

    for of, (series, varies) in FROM_AUTOCORRELATIONS.items():
        predictor = out.series(series, ["1"] + [places(value) for value in predictors[of]], [], 0)
        assert (min(predictor[1:]) < 0 < max(predictor[1:])) == (varies != "nothing")
        with out.varying(varies):
            lpcc(series, predictor, ORDER)
        if varies == "nothing":
            for order in ORDERS:
                assert (order > len(predictor) - 1) == (order == ORDERS[-1])
                with out.varying("setting", "order"):
                    lpcc(series, predictor, order, order == 1)
    for series, ((prefix, cycle, repeats), order, varies) in PREDICTORS.items():
        predictor = out.series(series, prefix, cycle, repeats)
        assert order > len(predictor) - 1 or varies in ("constant", "count_small")
        with out.varying(varies, "order" if varies == "setting" else None):
            lpcc(series, predictor, order, series == "predictor_of_3_in_binary")

    out.store(
        "prediction", "Prediction", ["Prediction"], "the coefficients of linear prediction and their cepstrum"
    )


if __name__ == "__main__":
    main()
