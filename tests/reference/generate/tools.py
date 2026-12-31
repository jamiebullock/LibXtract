# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""What the scripts that write the values of another implementation have in
common: the stored series as arrays, the source of a file of values, and its
records.

A record's expected value is the implementation's own result, or a selection
of its elements, from a call whose inputs are the record's data and arguments
arranged as the implementation takes them. Nothing is computed from the
result: where the implementation has no option for the library's convention,
it has no record.
"""

import json
import math
from decimal import Decimal, localcontext
from fractions import Fraction
import pathlib
import platform
import subprocess

import numpy as np

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent.parent
REFERENCE = ROOT / "tests" / "reference"
FEATURES = {feature["name"]: feature for feature in json.loads((ROOT / "src" / "features.json").read_text(encoding="utf-8"))["features"]}

# The same closed form evaluated in double by another implementation, in an
# order of its own
SAME_FORM = 1e-12
SAME_FORM_REASON = "the same closed form evaluated in double by another implementation, in an order of its own"
# The result is an element of the data, a count, or a value that the
# implementation and the library both round once from the same operands
EXACT = 0.0


def exact_tolerance(tool, distance, exact, cause):
    """The tool's distance from the exact value, relatively, rounded up to a
    power of ten and at least SAME_FORM, and the reason. The exact value is
    described by `exact`, and `cause` explains a distance above SAME_FORM."""
    reason = f"{tool}'s value is {distance:.1e} from {exact}"
    if distance <= SAME_FORM:
        return SAME_FORM, reason
    return 10.0 ** math.ceil(math.log10(distance)), f"{reason}: {cause}"


EXACT_ENTROPY = "the exact entropy of the stored powers, computed in rational arithmetic with logarithms to 60 digits"


def exact_entropy(values):
    """The spectral entropy of the doubles, in rational arithmetic with
    logarithms to 60 digits."""
    positive = [Fraction(float(value)) for value in values if value > 0]
    total = sum(positive, Fraction(0))
    with localcontext() as context:
        context.prec = 60
        entropy = Decimal(0)
        for value in positive:
            share = Decimal((value / total).numerator) / Decimal((value / total).denominator)
            entropy -= share * share.ln()
        return entropy / Decimal(len(values)).ln()


EXACT_HOW = "computed in decimal arithmetic to 60 digits"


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


OFFSET_CAUSE = "the noise on an offset of 1e7 has deviations from its mean 1e7 times smaller than its values"


def exact_about_the_mean(feature, x, deviation=None):
    """The variance, average deviation, skewness or kurtosis of the doubles
    about their mean, the last two at the standard deviation given, to 60
    digits."""
    with localcontext() as context:
        context.prec = 60
        values = [Decimal(float(value)) for value in x]
        count = len(values)
        mean = sum(values) / count
        if feature == "variance":
            return sum((value - mean) ** 2 for value in values) / (count - 1)
        if feature == "average_deviation":
            return sum(abs(value - mean) for value in values) / count
        power = {"skewness": 3, "kurtosis": 4}[feature]
        moment = sum(((value - mean) / Decimal(float(deviation))) ** power for value in values) / count
        return moment if power == 3 else moment - 3


def about_the_mean_tolerance(tool, feature, x, result, deviation=None):
    """The tolerance and the reason of the tool's variance, average
    deviation, skewness or kurtosis of the doubles: its distance from the
    exact value."""
    exact = exact_about_the_mean(feature, x, deviation)
    what = f"the exact {feature.replace('_', ' ')} of the series, {EXACT_HOW}"
    return exact_tolerance(tool, distance([result], [exact]), what, OFFSET_CAUSE)


def exact_flatness(values):
    """The spectral flatness of the doubles, the geometric mean of the
    powers over their arithmetic mean, with logarithms to 60 digits, and 0
    when some power is not above 0."""
    powers = [Fraction(float(value)) for value in values]
    if any(power <= 0 for power in powers):
        return Decimal(0)
    with localcontext() as context:
        context.prec = 60
        logarithm = sum((Decimal(power.numerator).ln() - Decimal(power.denominator).ln() for power in powers), Decimal(0))
        mean = sum(powers, Fraction(0)) / len(powers)
        return (logarithm / len(powers)).exp() / (Decimal(mean.numerator) / Decimal(mean.denominator))


EXACT_POWER_MEAN = "the exact power mean of the stored powers, computed in decimal arithmetic to 60 digits"


def exact_power_mean(values, order):
    """The power mean of the doubles, each above 0, at the order, a double,
    with logarithms and exponentials to 60 digits: the geometric mean at an
    order of 0."""
    with localcontext() as context:
        context.prec = 60
        logarithms = [Decimal(float(value)).ln() for value in values]
        if order == 0:
            return (sum(logarithms) / len(logarithms)).exp()
        order = Decimal(order)
        extreme = max(logarithms) if order > 0 else min(logarithms)
        total = sum(((logarithm - extreme) * order).exp() for logarithm in logarithms)
        return (extreme + (total / len(logarithms)).ln() / order).exp()


def distance(result, exact):
    """The largest distance of the result from the exact values, relative to
    the largest exact value."""
    with localcontext() as context:
        context.prec = 60
        largest = max(abs(value) for value in exact)
        return float(max(abs(Decimal(float(value)) - truth) for value, truth in zip(result, exact)) / largest)


def series(name):
    """The stored series as an array of doubles."""
    document = json.loads((REFERENCE / "series" / f"{name}.json").read_text(encoding="ascii"))
    values = list(document.get("prefix", []))
    if "cycle" in document:
        values += list(document["cycle"]) * document["repeats"]
    return np.array(values, dtype=np.float64)


def write_series(name, values):
    """Writes a series to tests/reference/series as the C test reads it."""
    path = REFERENCE / "series" / f"{name}.json"
    document = {"prefix": [float(value) for value in np.asarray(values, dtype=np.float64)]}
    with open(path, "w", encoding="ascii", newline="\n") as file:
        file.write(json.dumps(document, indent=2) + "\n")


def write_periodic(name, period, length):
    """Writes a series of the given length that repeats the values of
    `period` from its first, stored as the values that the whole periods
    leave over, then one period and the count of its repeats."""
    period = [float(value) for value in np.asarray(period, dtype=np.float64)]
    spare = length % len(period)
    cycle = period[spare:] + period[:spare]
    document = {"prefix": period[:spare], "cycle": cycle, "repeats": length // len(period)}
    with open(REFERENCE / "series" / f"{name}.json", "w", encoding="ascii", newline="\n") as file:
        file.write(json.dumps(document, indent=2) + "\n")


def _command(*words):
    return subprocess.run(words, check=True, capture_output=True, text=True).stdout.strip()


def _system():
    if platform.system() == "Darwin":
        return f"macOS {platform.mac_ver()[0]} (build {_command('sw_vers', '-buildVersion')})"
    return platform.platform()


def _processor():
    if platform.system() == "Darwin":
        name = _command("sysctl", "-n", "machdep.cpu.brand_string")
    elif platform.system() == "Linux":
        with open("/proc/cpuinfo", encoding="utf-8") as file:
            name = next((line.partition(":")[2].strip() for line in file if line.startswith("model name")), "")
    else:
        name = platform.processor()
    if not name:
        raise SystemExit("this system does not name its processor, which a file of values states")
    return name


def numpy_libraries():
    """The linear algebra libraries numpy was built against, which compute
    its dot products and its decompositions."""
    found = np.show_config(mode="dicts")["Build Dependencies"]
    names = [found[kind]["name"] if found[kind]["version"] == "unknown" else f"{found[kind]['name']} {found[kind]['version']}"
             for kind in ("blas", "lapack")]
    if names[0] == names[1]:
        return f"numpy built against {names[0]} for BLAS and LAPACK"
    return f"numpy built against {names[0]} for BLAS and {names[1]} for LAPACK"


class Values:
    """The records of one implementation, written to
    tests/reference/values/<name>.json, with the environment of the run that
    computed them: the last digits of a value depend on the processor and on
    the linear algebra libraries."""

    def __init__(self, name, title, version, url, licence, script, libraries=None):
        self.name = name
        self.source = {
            "name": title,
            "version": f"{version}, under Python {platform.python_version()}",
            "environment": f"{_system()} on {_processor()} ({platform.machine()}); {libraries or numpy_libraries()}",
            "url": url,
            "licence": licence,
            "how": f"each expected value is the result of the call its record gives, on the stored series and "
            f"arguments of the record; written by tests/reference/generate/{script}",
            "level": 1,
        }
        self.records = []

    def add(self, feature, data, expected, call, tolerance=SAME_FORM, reason=SAME_FORM_REASON, arguments=None):
        expected = np.atleast_1d(np.asarray(expected, dtype=np.float64))
        if not np.all(np.isfinite(expected)):
            raise ValueError(f"{feature} on {data}: the result is not finite")
        record = {"feature": feature}
        if data is not None:
            record["data"] = data
        arguments = _with_defaults(feature, arguments or {})
        if arguments:
            record["arguments"] = {key: _number(value) for key, value in arguments.items()}
        record["expected"] = [float(value) for value in expected]
        record["tolerance"] = {"relative": tolerance, "reason": reason}
        record["call"] = call
        self.records.append(record)

    def write(self):
        document = {"source": self.source, "records": self.records}
        path = REFERENCE / "values" / f"{self.name}.json"
        with open(path, "w", encoding="ascii", newline="\n") as file:
            file.write(json.dumps(document, indent=2) + "\n")


def _with_defaults(feature, given):
    """The arguments given, and each setting of the feature that is not given
    at its default."""
    arguments = {}
    for argument in FEATURES[feature].get("arguments", []):
        name = argument["name"]
        if name in given:
            arguments[name] = given[name]
        elif argument["kind"] == "setting":
            arguments[name] = argument["default"]
        else:
            raise ValueError(f"{feature}: the argument '{name}' is not given")
    return arguments


def _number(value):
    if isinstance(value, dict):
        return {key: _number(item) for key, item in value.items()}
    if isinstance(value, str):
        return value
    if isinstance(value, (int, np.integer)):
        return int(value)
    return float(value)
