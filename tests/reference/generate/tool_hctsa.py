# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the values of the hctsa operations that compute a feature of the
library in code of their own, on the series that series.py writes, to
tests/reference/values/tool_hctsa.json.

usage: tool_hctsa.py <hctsa>

The argument is a checkout of hctsa, with its MEX files compiled. hctsa is
not in this repository: the record states the commit of the checkout, and
the generator stops when a tracked file of the checkout differs from that
commit or when MATLAB would run an operation, or a file it calls, from
elsewhere. The operations that only call a MATLAB function, such as
DN_Mean(x, 'norm'), have no record: MATLAB's own values are in
tool_matlab.json.
"""

import pathlib
import subprocess
import sys

import complexity
import tool_matlab
import tools

OPERATIONS = ["DN_Moments", "DN_Mean", "EN_SampEn", "EN_ApEn", "EN_PermEn"]
FOLDERS = ["Operations", "PeripheryFunctions", "Toolboxes/Physionet"]


def commit_of(checkout):
    def git(*arguments):
        return subprocess.run(["git", "-C", str(checkout), *arguments], capture_output=True, text=True, check=False)

    if git("diff", "--quiet", "HEAD").returncode != 0:
        raise SystemExit(f"{checkout}: a tracked file differs from the commit")
    return git("rev-parse", "HEAD").stdout.strip()


def main():
    if len(sys.argv) != 2:
        raise SystemExit("usage: tool_hctsa.py <hctsa>")
    checkout = pathlib.Path(sys.argv[1]).resolve()
    commit = commit_of(checkout)
    session = tool_matlab.Matlab()
    for folder in FOLDERS:
        session.engine.addpath(session.engine.genpath(str(checkout / folder)), nargout=0)
    files = session.engine.matlab.codetools.requiredFilesAndProducts(OPERATIONS)
    for file in [pathlib.Path(file).resolve() for file in files]:
        if checkout not in file.parents:
            raise SystemExit(f"MATLAB runs {file}, outside {checkout}")
    out = tools.Values("tool_hctsa", "hctsa", f"hctsa at commit {commit}, run under MATLAB {session.text('version')}",
                       "https://github.com/benfulcher/hctsa",
                       "GPL-3.0 for the operations, CC BY-NC-SA 4.0 for the rest of hctsa", "tool_hctsa.py",
                       tool_matlab.libraries(session))
    for name, x in complexity.synthetic():
        session.put(x)

        def add(feature, code, arguments=None):
            out.add(feature, name, session.value(code), code, arguments=arguments)

        skewness = "DN_Moments(x, 3, true)"
        deviation = session.value("std(x, 1)")[0]
        out.add("skewness", name, session.value(skewness), skewness,
                *tools.about_the_mean_tolerance("hctsa", "skewness", x, session.value(skewness)[0], deviation),
                arguments={"standard_deviation": deviation})
        add("rms_amplitude", "DN_Mean(x, 'rms')")
        for (length, tolerance), (_, fraction) in zip(complexity.templates(x), complexity.TEMPLATES):
            tolerance = float(tolerance)
            add("sample_entropy", f"o = EN_SampEn(x, {length}, {tolerance!r}); o.sampen{length}",
                {"template_length": length, "tolerance": tolerance})
            add("approximate_entropy", f"EN_ApEn(x, {length}, {fraction!r})",
                {"template_length": length, "tolerance": session.value(f"{fraction!r} * std(x)")[0]})
        for order, delay in complexity.PERMUTATION:
            add("permutation_entropy", f"o = EN_PermEn(x, {order}, {delay}); o.normPermEn",
                {"order": order, "delay": delay})
    out.write()


if __name__ == "__main__":
    main()
