# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes MATLAB's values of the features it computes, on the series that
series.py writes, to tests/reference/values/tool_matlab.json.

usage: tool_matlab.py

mscohere and pwelch have no argument that removes the mean of each segment,
so each is given each paired series with the mean of every block of half a
segment subtracted, which the library is given too.

MATLAB runs through the MATLAB Engine for Python. Each series is put in
MATLAB's workspace as the column x, and each record's call is the MATLAB
code that gives its expected value there.

It needs MATLAB with the Signal Processing, Statistics and Machine Learning
and Audio Toolboxes, and the matlabengine package of the same release, which
installs only where MATLAB is and so is not in requirements.txt.
"""

from decimal import Decimal
from importlib.metadata import version

import matlab
import matlab.engine
import numpy as np

import series as stored
import tools
from lean_welch import exact_spectrum
from tools import EXACT

# (window type, the MATLAB code with n the length and m one more). One period of a window that MATLAB builds
# only to read the same from either end is that window of one value more without its last value
WINDOWS = [
    (0, "w = gausswin({m}, 2.5); w(1:{n})"),
    (1, "hamming({n}, 'periodic')"),
    (2, "hann({n}, 'periodic')"),
    (3, "w = bartlett({m}); w(1:{n})"),
    (5, "w = barthannwin({m}); w(1:{n})"),
    (6, "blackman({n}, 'periodic')"),
    (7, "w = kaiser({m}, 3 * pi); w(1:{n})"),
    (8, "blackmanharris({n}, 'periodic')"),
]
MOVING = [("moving_sum", "movsum"), ("moving_average", "movmean"), ("moving_variance", "movvar"),
          ("moving_standard_deviation", "movstd"), ("moving_max", "movmax"), ("moving_min", "movmin")]
MOVING_WINDOWS = [1, 2, 5, 32]
TWO_OR_MORE = {"moving_variance", "moving_standard_deviation"}
SELECTIONS = {"moving_max", "moving_min"}
THRESHOLDS = [95.0, 85.0, 50.0]
BIN_SPACING = stored.SAMPLE_RATE / stored.N
FREQUENCIES = f"f = (0:numel(x) - 1)' * {stored.SAMPLE_RATE:g} / {stored.N};"
ROLLOFF_REASON = ("a frequency of the bins, a whole multiple of a bin spacing that is exact in binary, chosen by the "
                  "same running sum of the same powers")
ZCR_REASON = "a count of the changes of sign divided by the number of values, a power of two"
LPC = 1e-11
LPC_REASON = ("measured at most 2.1e-12 on macOS and on Linux: the recursion of another implementation, in an order of "
              "its own, at order 32 on the autocorrelation of the noisy envelope, whose matrix is ill-conditioned")
MOVING_CAUSE = ("the noise on an offset of 1e7 has deviations from the mean of each window 1e7 times smaller than its "
                "values")
FLATNESS_CAUSE = "MATLAB adds eps, 2.2e-16, to each power before taking its logarithm, and some powers are of that order"
COHERENCE = 1e-14
COHERENCE_REASON = "measured at most 7.4e-15 on macOS and on Linux: another transform, FFTW, in an order of its own"
WELCH_EXACT = "the exact Welch spectrum of the stored series, its densities computed in decimal arithmetic to 70 digits"
WELCH_CAUSE = ("MATLAB leaves in each segment its mean, which is within rounding of 0 and which the window adds up at "
               "the first two frequencies")
ENTROPY_CAUSE = ("one bin holds nearly all the power, and MATLAB rounds its share to a double before taking its "
                 "logarithm")


def exact_tolerance(result, exact, what, cause):
    return tools.exact_tolerance("MATLAB", tools.distance(result, exact), f"the exact {what}, {tools.EXACT_HOW}", cause)


class Matlab:
    """A MATLAB session with a series in its workspace as the column x."""

    def __init__(self):
        self.engine = matlab.engine.start_matlab()

    def put(self, values):
        self.engine.workspace["x"] = matlab.double(np.asarray(values, dtype=np.float64).reshape(-1, 1).tolist())

    def value(self, code):
        """The value of the last expression of the code, as an array."""
        statements, _, expression = code.rpartition(";")
        if statements:
            self.engine.eval(statements + ";", nargout=0)
        return np.asarray(self.engine.eval(expression.strip()), dtype=np.float64).ravel()

    def text(self, expression):
        return self.engine.eval(expression)


def versions(session):
    def of(product):
        return session.text(f"ver('{product}').Version")

    return (f"MATLAB {session.text('version')}, Signal Processing Toolbox {of('signal')}, Statistics and Machine "
            f"Learning Toolbox {of('stats')}, Audio Toolbox {of('audio')}, MATLAB Engine for Python "
            f"{version('matlabengine')}")


def libraries(session):
    def of(kind):
        return " ".join(session.text(f"version('-{kind}')").split())

    return f"MATLAB's BLAS is {of('blas')} and its LAPACK is {of('lapack')}"


def time_domain(out, session, name):
    x = tools.series(name)
    session.put(x)

    def add(feature, code, tolerance=tools.SAME_FORM, reason=tools.SAME_FORM_REASON, arguments=None, data=name):
        result = session.value(code)
        out.add(feature, data, result, code if data else f"{code}, x the series {name}", tolerance, reason, arguments)
        return result[0]

    def about_the_mean(feature, code, deviation=None):
        return tools.about_the_mean_tolerance("MATLAB", feature, x, session.value(code)[0], deviation)

    add("mean", "mean(x)")
    variance = add("variance", "var(x)", *about_the_mean("variance", "var(x)"))
    add("standard_deviation", "std(x)", arguments={"variance": variance}, data=None)
    add("average_deviation", "mad(x, 0)", *about_the_mean("average_deviation", "mad(x, 0)"))
    deviation = session.value("std(x, 1)")[0]
    add("skewness", "skewness(x, 1)", *about_the_mean("skewness", "skewness(x, 1)", deviation),
        arguments={"standard_deviation": deviation})
    median = add("median", "median(x)")
    add("median_absolute_deviation", "mad(x, 1)", arguments={"median": median})
    add("sum", "sum(x)")
    add("highest_value", "max(x)", EXACT, "an element of the data")
    add("lowest_value", "min(x)", EXACT, "an element of the data")
    add("nonzero_count", "nnz(x)", EXACT, "a count")
    add("rms_amplitude", "rms(x)")
    add("zcr", "zerocrossrate(x, Method='comparison', ZeroPositive=false, InitialState=x(1))", EXACT, ZCR_REASON)
    add("autocorrelation", "r = xcorr(x, 'biased'); r(numel(x):end)")
    for feature, function in MOVING:
        for window in MOVING_WINDOWS:
            if window < 2 and feature in TWO_OR_MORE:
                continue
            code = f"{function}(x, [{window - 1} 0], Endpoints='discard')"
            if feature in SELECTIONS:
                tolerance = (EXACT, "elements of the data")
            elif feature in TWO_OR_MORE:
                exact = tools.exact_moving_variance(x, window, feature == "moving_standard_deviation")
                tolerance = exact_tolerance(session.value(code), exact, f"{feature.replace('_', ' ')} of the series",
                                            MOVING_CAUSE)
            else:
                tolerance = (tools.SAME_FORM, tools.SAME_FORM_REASON)
            add(feature, code, *tolerance, arguments={"window": window})
    for channels in stored.CHANNELS:
        add("covariance_matrix", f"reshape(cov(reshape(x, [], {channels})), [], 1)", arguments={"series": channels})


def spectral(out, session, name):
    magnitudes = stored.magnitudes_name(name)
    session.put(tools.series(magnitudes))
    centroid = session.value("spectralCentroid(x(1:end / 2), x(end / 2 + 1:end))")[0]
    out.add("spectral_centroid", magnitudes, centroid, "spectralCentroid(x(1:end / 2), x(end / 2 + 1:end))")
    spread = session.value("spectralSpread(x(1:end / 2), x(end / 2 + 1:end))")[0]
    out.add("spectral_skewness", magnitudes, session.value("spectralSkewness(x(1:end / 2), x(end / 2 + 1:end))"),
            "spectralSkewness(x(1:end / 2), x(end / 2 + 1:end))",
            arguments={"standard_deviation": spread})
    crest = "spectralCrest(x(1:end / 2), x(end / 2 + 1:end))"
    out.add("crest", None, session.value(crest), f"{crest}, x the series {magnitudes}",
            arguments={"maximum": session.value("max(x(1:end / 2))")[0], "mean": session.value("mean(x(1:end / 2))")[0]})

    powers = stored.powers_name(name)
    session.put(tools.series(powers))
    values = tools.series(powers)
    code = f"{FREQUENCIES} spectralEntropy(x, f)"
    entropy = session.value(code)
    out.add("spectral_entropy", powers, entropy, code,
            *tools.exact_tolerance("MATLAB", float(abs(Decimal(entropy[0]) - tools.exact_entropy(values)) /
                                                   tools.exact_entropy(values)), tools.EXACT_ENTROPY, ENTROPY_CAUSE))
    code = f"{FREQUENCIES} spectralFlatness(x, f)"
    flatness = session.value(code)
    out.add("flatness", powers, flatness, code,
            *exact_tolerance(flatness, [tools.exact_flatness(values)], "flatness of the stored powers", FLATNESS_CAUSE))
    for threshold in THRESHOLDS:
        code = f"{FREQUENCIES} spectralRolloffPoint(x, f, Threshold={threshold / 100:g})"
        out.add("rolloff", powers, session.value(code), code, EXACT, ROLLOFF_REASON,
                arguments={"bin_spacing": BIN_SPACING, "threshold": threshold})

    for order in stored.LPC_ORDERS:
        data = stored.autocorrelation_name(name, order)
        session.put(tools.series(data))
        code = f"[a, ~, k] = levinson(x, {order}); [k.', a(2:end)]"
        out.add("lpc", data, session.value(code), code, LPC, LPC_REASON)

    for channels in stored.CHANNELS:
        covariances = stored.covariances_name(name, channels)
        session.put(tools.series(covariances))
        code = f"reshape(corrcov(reshape(x, {channels}, {channels})), [], 1)"
        out.add("correlation_matrix", covariances, session.value(code), code)
        for matrix in (covariances, stored.correlations_name(name, channels)):
            session.put(tools.series(matrix))
            code = f"[~, latent] = pcacov(reshape(x, {channels}, {channels})); latent"
            out.add("principal_variances", matrix, session.value(code), code)


def main():
    session = Matlab()
    out = tools.Values("tool_matlab", "MATLAB", versions(session), "https://www.mathworks.com/products/matlab.html",
                       "proprietary, MathWorks Software License Agreement", "tool_matlab.py", libraries(session))
    for name in stored.SYNTHETIC:
        time_domain(out, session, name)
        spectral(out, session, name)
    for name in stored.PAIRED:
        session.put(tools.series(name))
        for feature, code in (("pearson_correlation", "corr(x(1:end / 2), x(end / 2 + 1:end))"),
                              ("cross_correlation", "xcorr(x(1:end / 2), x(end / 2 + 1:end), 'biased')")):
            out.add(feature, name, session.value(code), code)
        for segment in stored.CENTRED_SEGMENTS:
            data = stored.centred_blocks_name(name, segment)
            session.put(tools.series(data))
            code = (f"c = mscohere(x(1:end / 2), x(end / 2 + 1:end), hann({segment}, 'periodic'), {segment // 2}, "
                    f"{segment}); c(1:{segment // 2})")
            out.add("coherence", data, session.value(code),
                    f"{code}, x a series whose blocks of {segment // 2} values each have a mean within rounding of 0",
                    COHERENCE, COHERENCE_REASON, arguments={"segment_length": segment})
    for name in stored.PAIRED:
        for segment in stored.CENTRED_SEGMENTS:
            data = stored.centred_blocks_name(name, segment)
            x = tools.series(data)
            session.put(x)
            half = segment // 2
            code = (f"[p, f] = pwelch(x, hann({segment}, 'periodic'), {half}, {segment}, 1, 'twosided'); "
                    f"vertcat(p(1:{half}), f(1:{half}))")
            result = session.value(code)
            out.add("welch_spectrum", data, result,
                    f"{code}, x a series whose blocks of {half} values each have a mean within rounding of 0",
                    *tools.exact_tolerance("MATLAB", tools.distance(result, exact_spectrum(x, segment)), WELCH_EXACT,
                                           WELCH_CAUSE),
                    arguments={"segment_length": segment, "sample_rate": 1.0})
    length = len(tools.series(stored.ONES))
    for kind, call in WINDOWS:
        code = call.format(n=length, m=length + 1)
        built = {"built_by": "init_window", "parameters": {"length": length, "type": kind}}
        out.add("windowed", stored.ONES, session.value(code), code, arguments={"window": built})
    out.write()


if __name__ == "__main__":
    main()
