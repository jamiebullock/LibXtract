# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""What the scripts that write values for Lean to check have in common: a
series as its file and as a Lean list, a tolerance counted in roundings, and
the theorem and the record of an expected value.
"""

import functools
import json
import math
import pathlib
import re
import subprocess
import tempfile
import textwrap
from contextlib import contextmanager
from decimal import ROUND_CEILING, ROUND_FLOOR, Decimal, getcontext, localcontext
from fractions import Fraction

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent.parent
REFERENCE = ROOT / "tests" / "reference"
SPEC = ROOT / "spec"
TRANSFORM_TOOL = REFERENCE / "generate" / "transform_bound.cpp"

# The most a correctly rounded result differs from the exact one, relatively
ROUNDING = Fraction(1, 2**53)
# The significant bits of an exact value that stands for an irrational one,
# such as a square root, or that a long computation cuts to
SIGNIFICANT_BITS = 320
# XTRACT_EMPTY_FREQUENCY, the frequency of an empty element of a spectrum
EMPTY_FREQUENCY = Fraction(-1)
# The share of the largest coefficient of a spectrum that a coefficient
# counts as at least, where a parabola is through logarithms
LEAST_SHARE = Fraction(1, 2**52)
DECIDE = "(by decide +kernel)"
# Two units in the last place of a value, as a fraction of it at most
TWO_UNITS = 4 * ROUNDING
# The decimal places of the two rationals that a logarithm of a sum of
# logarithms is between, and of the two that a long rational is between
LOGARITHM_PLACES = 25
ARGUMENT_PLACES = 30
# The binary places of the kernel's bounds over integers, `fixedBits` of
# spec/XtractSpec/Fixed.lean, and the degree of its Taylor sums of an angle,
# `turnDegree` of spec/XtractSpec/Trigonometry.lean
FIXED_BITS = 150
TURN_DEGREE = 70
# A theorem whose proof needs more steps than Lean allows a declaration by
# default
UNLIMITED = "set_option maxHeartbeats 0 in\n"
# The directory of spec/XtractSpec/Records that has a module for each series
# of lean_series.py
SHARED_SERIES = "Series"

HEADER = """/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
{imports}

/-!
# Certified values of {title}

{text}
-/

namespace XtractSpec.Records
"""


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as file:
        file.write(text)


def lean(value):
    """The fraction as Lean writes a rational."""
    value = Fraction(value)
    return f"{value.numerator}" if value.denominator == 1 else f"{value.numerator} / {value.denominator}"


def cast(value):
    """The fraction as a real number in Lean, by way of the rationals."""
    return f"(({lean(value)} : ℚ) : ℝ)"


def half_unit(value):
    """Half a unit in the last place of the double."""
    return Fraction(math.ulp(value)) / 2


def nearest_root(square):
    """The double nearest the square root of the fraction."""
    root = math.sqrt(square)
    while square > 0:
        below, above = math.nextafter(root, -math.inf), math.nextafter(root, math.inf)
        if ((Fraction(root) + Fraction(above)) / 2) ** 2 < square:
            root = above
        elif ((Fraction(root) + Fraction(below)) / 2) ** 2 > square:
            root = below
        else:
            break
    return root


def nearest_root_of(value, order):
    """The double nearest the root of the fraction, which is above 0, at
    the order, a whole number above 0."""
    with localcontext() as context:
        context.prec = 60
        root = float(((Decimal(value.numerator) / Decimal(value.denominator)).ln() / order).exp())
    while True:
        below, above = math.nextafter(root, -math.inf), math.nextafter(root, math.inf)
        if ((Fraction(root) + Fraction(above)) / 2) ** order < value:
            root = above
        elif ((Fraction(root) + Fraction(below)) / 2) ** order > value:
            root = below
        else:
            return root


def tolerance(roundings, reason, exact):
    """A relative tolerance of a number of roundings, rounded up to three
    significant digits, and its reason. An expected value that is not exactly
    the definition's is one rounding more."""
    if exact:
        reason += "; the expected value is exact"
    else:
        roundings += 1
        reason += "; and the expected value"
    if roundings == 0:
        return {"relative": 0.0, "reason": f"no rounding: {reason}"}
    bound = Decimal(roundings) * Decimal(ROUNDING.numerator) / Decimal(ROUNDING.denominator)
    bound = bound.quantize(Decimal(1).scaleb(bound.adjusted() - 2), rounding=ROUND_CEILING)
    return {"relative": float(bound), "reason": f"{roundings} roundings, each within 2^-53 relatively: {reason}"}


def rounded_up(value):
    """The fraction as a decimal of three significant digits, rounded up."""
    decimal = Decimal(value.numerator) / Decimal(value.denominator)
    return str(decimal.quantize(Decimal(1).scaleb(decimal.adjusted() - 2), rounding=ROUND_CEILING))


def coarser(bound):
    """A bound at or above the one given that has at most 64 significant
    bits, which keeps the bounds of a long computation short."""
    spare = bound.numerator.bit_length() - bound.denominator.bit_length() - 64
    unit = Fraction(2) ** spare
    return math.ceil(bound / unit) * unit


# The largest known errors of the calls that take a logarithm and an
# exponential, which a tolerance counts as two units in the last place
LOG_AND_EXP = (
    "each call of log and of exp is taken as within two units in the last place of its value, which is 4 "
    "roundings (an assumption: the largest known errors in table 3 of Gladman, Innocente, Mather, Ozaki and "
    "Zimmermann, hal-03141101, are 0.520 units for log and 0.511 for exp in GNU libc, 0.508 and 0.521 in "
    "Apple's library and 0.577 and 1.50 in Microsoft's, and no library promises a bound)"
)


def geometric_mean_roundings(xs):
    """The roundings of the library's geometric mean of the fractions, each
    a double above 0, and their reason. The library takes each value as a
    power of two times a value from the root of a half to the root of 2,
    adds the exponents, which is exact, and takes the logarithm of the other
    factor: the mean exponent less its nearest whole number, times the
    logarithm of 2, and the mean logarithm are the argument of exp."""
    n = len(xs)
    root_of_half = float("0.70710678118654752440")
    with localcontext() as context:
        context.prec = 60
        magnitude = Decimal(0)
        for x in xs:
            mantissa = math.frexp(float(x))[0]
            assert x > 0 and Fraction(float(x)) == x
            if mantissa < root_of_half:
                mantissa *= 2
            magnitude += abs(Decimal(mantissa).ln())
        magnitude /= n
    # The n calls of log, the n - 1 additions and the division by the count, against the
    # mean magnitude of a logarithm. The quotient of the rest of the exponents by the
    # count is at most a half: its rounding, that of its product by the logarithm of 2 and
    # that of the constant are 3 roundings of 0.35, and the addition one of 0.7
    moved = math.ceil((n + 4) * magnitude + 2)
    return moved + 4, (
        f"{LOG_AND_EXP}; the {n} logarithms, each of a value from the root of a half to the root of 2, their "
        f"{n - 1} additions and the division by the count move the mean logarithm by at most {n + 4} roundings "
        f"of the mean magnitude of a logarithm, which is below {math.ceil(magnitude * 100) / 100}; the "
        "exponents add exactly, and the part of their mean that is not whole, its product by the logarithm of "
        "2, that constant and the addition of the mean logarithm move the sum by less than 2 roundings of 1; the "
        f"exponential moves its value by as large a part, {moved} roundings; the call of exp, whose product by "
        "a power of two is exact"
    )


@functools.total_ordering
class Dyadic:
    """A whole number over a power of two, which every sum and every product
    of doubles is. A Fraction takes the common divisor out after each
    operation, which is most of the time of a recursion over thousands of
    values; this takes none out."""

    def __init__(self, numerator, power=0):
        self.numerator = numerator
        self.power = power

    @staticmethod
    def of(value):
        """The fraction, whose denominator is a power of two."""
        if isinstance(value, Dyadic):
            return value
        value = Fraction(value)
        power = value.denominator.bit_length() - 1
        assert value.denominator == 1 << power
        return Dyadic(value.numerator, power)

    def aligned(self, other):
        """The numerators of the two over one power of two, and the power."""
        other = Dyadic.of(other)
        power = max(self.power, other.power)
        return self.numerator << (power - self.power), other.numerator << (power - other.power), power

    def __add__(self, other):
        mine, others, power = self.aligned(other)
        return Dyadic(mine + others, power)

    __radd__ = __add__

    def __sub__(self, other):
        mine, others, power = self.aligned(other)
        return Dyadic(mine - others, power)

    def __rsub__(self, other):
        return Dyadic.of(other) - self

    def __mul__(self, other):
        other = Dyadic.of(other)
        return Dyadic(self.numerator * other.numerator, self.power + other.power)

    __rmul__ = __mul__

    def __neg__(self):
        return Dyadic(-self.numerator, self.power)

    def __abs__(self):
        return Dyadic(abs(self.numerator), self.power)

    def __eq__(self, other):
        mine, others, _ = self.aligned(other)
        return mine == others

    def __lt__(self, other):
        mine, others, _ = self.aligned(other)
        return mine < others

    def __float__(self):
        return self.numerator / (1 << self.power)

    def fraction(self):
        return Fraction(self.numerator, 1 << self.power)

    def above(self):
        """A fraction at or above the magnitude that has at most 64
        significant bits."""
        magnitude = abs(self.numerator)
        spare = max(magnitude.bit_length() - 64, 0)
        return -(-magnitude >> spare) * Fraction(2) ** (spare - self.power)


@functools.cache
def transform_tool():
    """transform_bound.cpp compiled by the C++ compiler on the path, with
    contraction off, in a directory removed when the script ends."""
    directory = tempfile.TemporaryDirectory(prefix="transform_bound-")
    binary = pathlib.Path(directory.name) / "transform_bound"
    subprocess.run(
        ["c++", "-std=c++17", "-O1", "-ffp-contract=off", "-o", str(binary), str(TRANSFORM_TOOL)], check=True
    )
    return directory, binary


def transform_bounds(feature, data, length, *arguments):
    """The values that the library gives for a feature built on the
    transform at the doubles `data`, in a context made for `length` values,
    with the feature's `arguments` where it takes any, each with the most it
    can be from the exact value of the feature's expression, as fractions:
    what transform_bound.cpp carries through the library's operations."""
    _, binary = transform_tool()
    output = subprocess.run(
        [str(binary), feature, str(length)] + [str(argument) for argument in arguments if argument is not None],
        input="".join(f"{float(value).hex()}\n" for value in data),
        capture_output=True,
        text=True,
        check=True,
    ).stdout
    return [tuple(Fraction(float.fromhex(field)) for field in line.split()) for line in output.splitlines()]


class Carried:
    """A value that the library computes: the exact value of its expression
    at the exact data, and the most that the rounding of each operation on
    the way can have moved the library's value from it. An operation on
    exact operands whose result is a double rounds nothing."""

    def __init__(self, exact, bound=Fraction(0)):
        self.exact = Fraction(exact)
        self.bound = bound

    @staticmethod
    def of(value):
        return value if isinstance(value, Carried) else Carried(value)

    def result(self, exact, moved):
        """The rounded result of an operation whose exact operands give
        `exact` and whose operands are within their bounds, which moves the
        result by at most `moved` before it is rounded."""
        if moved == 0 and abs(exact) < Fraction(2) ** 1000 and Fraction(float(exact)) == exact:
            return Carried(exact)
        assert abs(exact) < Fraction(2) ** 1000
        largest = abs(exact) + moved
        # The bound of a rounding is in proportion to the most that the
        # result can be where that is a normal double. A result below the
        # least normal double rounds by at most 2 to the power -1075, and
        # by no more than its own size, since it rounds to 0 or away from it
        if largest < Fraction(2) ** -1022:
            return Carried(exact, coarser(moved + min(Fraction(2) ** -1075, largest)))
        return Carried(exact, coarser(moved + ROUNDING * largest))

    def __add__(self, other):
        other = Carried.of(other)
        return self.result(self.exact + other.exact, self.bound + other.bound)

    def __sub__(self, other):
        other = Carried.of(other)
        return self.result(self.exact - other.exact, self.bound + other.bound)

    def __mul__(self, other):
        other = Carried.of(other)
        moved = abs(self.exact) * other.bound + abs(other.exact) * self.bound + self.bound * other.bound
        return self.result(self.exact * other.exact, moved)

    __rmul__ = __mul__

    def __truediv__(self, other):
        other = Carried.of(other)
        assert abs(other.exact) > other.bound
        exact = self.exact / other.exact
        return self.result(exact, (self.bound + abs(exact) * other.bound) / (abs(other.exact) - other.bound))

    def __neg__(self):
        return Carried(-self.exact, self.bound)

    def trimmed(self, bits=SIGNIFICANT_BITS):
        """The same value with its exact value cut to `bits` significant
        bits and the cut added to its bound, which keeps the fractions of a
        long computation short."""
        if self.exact == 0:
            return self
        spare = self.exact.numerator.bit_length() - self.exact.denominator.bit_length() - bits
        unit = Fraction(2) ** spare
        cut = Fraction(round(self.exact / unit)) * unit
        if cut == self.exact:
            return self
        return Carried(cut, coarser(self.bound + abs(cut - self.exact)))

    def __abs__(self):
        return Carried(abs(self.exact), self.bound)

    def __radd__(self, other):
        return Carried.of(other) + self

    def __rsub__(self, other):
        return Carried.of(other) - self


def mean_in_two_parts(values, doubles=None):
    """The two parts of the mean of values as the library takes it: a double
    from the offsets of the values to the first, which is known exactly as
    the library computes it, and the mean of the differences of the values
    from that double. `doubles` holds the values as the library computes
    them, and may be left out where the values are exact doubles. A value
    less the first part, less the second, is the value less the mean,
    whatever double the first part is, so the rounding of the first part
    moves no difference from the mean."""
    if doubles is None:
        assert all(value.bound == 0 and is_double(value.exact) for value in values)
        doubles = [float(value.exact) for value in values]
    offsets = 0.0
    for double in doubles[1:]:
        offsets += double - doubles[0]
    mean = Carried(Fraction(doubles[0] + offsets / len(doubles)))
    differences = Carried(0)
    for value in values:
        differences = differences + (value - mean)
    return mean, differences / len(values)


def from_the_mean(values):
    """The difference of each exact double from the mean of them all as
    the library takes it: the value less the first part of the mean, less
    the second."""
    carried = [Carried.of(value) for value in values]
    mean, rest = mean_in_two_parts(carried)
    return [(value - mean) - rest for value in carried]


def added_in_any_order(terms):
    """The sum of the terms where the library adds them in an order that is
    the compiler's to choose. Terms that are exact and add without rounding
    give their sum. Otherwise each of the N - 1 additions rounds a sum that
    is no larger than the magnitudes of the terms together, with the
    roundings before it."""
    exact = sum(term.exact for term in terms)
    if all(term.bound == 0 for term in terms) and adds_exactly([term.exact for term in terms]):
        return Carried(exact)
    magnitudes = sum(abs(term.exact) + term.bound for term in terms)
    additions = (len(terms) - 1) * ROUNDING
    return Carried(exact, coarser(sum(term.bound for term in terms) + magnitudes * additions / (1 - additions)))


def variance_from_the_mean(values):
    """The variance of exact doubles as the library takes it: the squares
    of their differences from the mean in two parts, added in any order,
    over the count less one."""
    return added_in_any_order([difference * difference for difference in from_the_mean(values)]) / (len(values) - 1)


def rounding_count(carried, largest=None):
    """The most that the library's operations move the value, in roundings
    of `largest`, or of the value itself."""
    if carried.bound == 0:
        return 0
    return math.ceil(carried.bound / (ROUNDING * (abs(carried.exact) if largest is None else largest)))


def moved(carried, exact, rounded):
    """The roundings of a value that the library's operations give, and
    their reason: `exact` where no operation rounds, and otherwise what
    rounds, which is `rounded`."""
    count = rounding_count(carried)
    if count == 0:
        return 0, exact
    return count, (
        f"the rounding of {rounded}, carried through the library's operations from the exact values, moves the "
        f"result by at most {count} times its rounding"
    )


def constant(decimal):
    """A constant of the library: the decimal, and how far the double that
    the compiler reads is from it."""
    return Carried(Fraction(decimal), abs(Fraction(float(decimal)) - Fraction(decimal)))


def logarithm_of(argument, base=None):
    """The library's logarithm of a carried value above 0, natural or to
    `base`: the logarithm of the exact value to 50 digits, and the most that
    the library's is from that. The bound of the argument moves the
    logarithm by at most the bound over the least the argument can be, the
    call is taken as within two units in the last place of its value, and
    the bound includes what the 50 digits leave out. The logarithm of a
    double of 1 is 0."""
    argument = Carried.of(argument)
    least = argument.exact - argument.bound
    assert least > 0
    if argument.exact == 1 and argument.bound == 0:
        return Carried(0)
    with localcontext() as context:
        context.prec = 60
        scale = Decimal(1) if base is None else 1 / Decimal(base).ln()
        value = Fraction((Decimal(argument.exact.numerator) / Decimal(argument.exact.denominator)).ln() * scale)
        slope = Fraction(scale) * (1 + Fraction(1, 10**40))
    moved = argument.bound / least * slope
    return Carried(value, coarser(moved + TWO_UNITS * (abs(value) + moved) + Fraction(1, 10**50)))


def log1p_of(argument):
    """The library's log1p of a carried value at least 0: the logarithm of
    one more than the exact value to 50 digits, and the most that the
    library's is from that, by the rules of `logarithm_of`: the bound of the
    argument moves it by at most the bound over one more than the least the
    argument can be. The log1p of a double of 0 is 0."""
    argument = Carried.of(argument)
    least = argument.exact - argument.bound
    assert least >= 0
    if argument.exact == 0 and argument.bound == 0:
        return Carried(0)
    with localcontext() as context:
        context.prec = 60
        one_more = 1 + argument.exact
        value = Fraction((Decimal(one_more.numerator) / Decimal(one_more.denominator)).ln())
    moved = argument.bound / (1 + least) * (1 + Fraction(1, 10**40))
    return Carried(value, coarser(moved + TWO_UNITS * (abs(value) + moved) + Fraction(1, 10**50)))


def exponential_of(argument):
    """The library's exponential of a carried value: the exponential of the
    exact value to 50 digits, and the most that the library's is from that.
    The bound of the argument, at most 1, moves the exponential by at most
    its value times the bound times one more than the bound, the call is
    taken as within two units in the last place of its value, and the bound
    includes what the 50 digits leave out. The exponential of 0 is 1."""
    argument = Carried.of(argument)
    assert argument.bound <= 1
    if argument.exact == 0 and argument.bound == 0:
        return Carried(1)
    with localcontext() as context:
        context.prec = 60
        value = Fraction((Decimal(argument.exact.numerator) / Decimal(argument.exact.denominator)).exp())
    largest = value * (1 + Fraction(1, 10**50))
    moved = largest * argument.bound * (1 + argument.bound)
    return Carried(value, coarser(moved + TWO_UNITS * (largest + moved) + value / 10**50))


def root_below(value):
    """A fraction at or below the square root of a fraction of 0 or more,
    within a part in 2^320 of it."""
    scale = 2**SIGNIFICANT_BITS
    return Fraction(math.isqrt(value.numerator * value.denominator * scale * scale), value.denominator * scale)


def square_root_of(argument):
    """The library's square root of a carried value at or above 0: the root
    of the exact value to 320 bits, and the most that the library's is from
    it. The bound of the argument moves the root by at most the bound over the
    sum of the roots of the least the argument can be and of its exact value,
    and the call rounds correctly."""
    argument = Carried.of(argument)
    least = argument.exact - argument.bound
    assert least >= 0
    root = root_below(argument.exact)
    approximation = 0 if root * root == argument.exact else Fraction(1, argument.exact.denominator * 2**SIGNIFICANT_BITS)
    if argument.bound == 0:
        moved = Fraction(0)
    elif root + root_below(least) > 0:
        moved = argument.bound / (root + root_below(least))
    else:
        moved = root_below(argument.bound) + Fraction(1, 2**SIGNIFICANT_BITS)
    if moved == 0 and approximation == 0 and Fraction(float(root)) == root:
        return Carried(root)
    return Carried(root, coarser(moved + approximation + ROUNDING * (root + moved + approximation)))


def arctangent_series(x):
    """The arctangent of a decimal of magnitude at most 1/4 by its Taylor
    series, to the precision of the context."""
    term, total, power = x, x, 1
    while abs(term) > Decimal(10) ** -(getcontext().prec + 5):
        power += 2
        term = -term * x * x
        total += term / power
    return total


def decimal_pi():
    """π to 70 digits, by Machin's formula."""
    with localcontext() as context:
        context.prec = 80
        value = 16 * arctangent_series(Decimal(1) / 5) - 4 * arctangent_series(Decimal(1) / 239)
    with localcontext() as context:
        context.prec = 70
        return +value


def arctangent(ratio):
    """The arctangent of a fraction to 70 digits. A ratio above 1 in
    magnitude is taken from π / 2, and the angle is then halved until its
    tangent is at most 1/4."""
    with localcontext() as context:
        context.prec = 80
        x = Decimal(ratio.numerator) / Decimal(ratio.denominator)
        turned = abs(x) > 1
        if turned:
            x = 1 / x
        halvings = 0
        while abs(x) > Decimal(1) / 4:
            x = x / (1 + (1 + x * x).sqrt())
            halvings += 1
        value = arctangent_series(x) * 2**halvings
        if turned:
            value = (1 if x > 0 else -1) * decimal_pi() / 2 - value
    with localcontext() as context:
        context.prec = 70
        return +value


# `logGuardBits`, `logBits` and `logTerms` of spec/XtractSpec/FixedLogarithm.lean
LOG_GUARD_BITS = 16
LOG_BITS = FIXED_BITS + LOG_GUARD_BITS
LOG_TERMS = 50


def log_ratio(num, den):
    """`logRatio` of spec/XtractSpec/FixedLogarithm.lean at `logBits`
    places: the natural numbers either side of the logarithm of
    (den + num) / (den - num), by the same steps."""
    z_low = (num << LOG_BITS) // den
    z_high = z_low + 1
    square_low = (z_low * z_low) >> LOG_BITS
    square_high = ((z_high * z_high) >> LOG_BITS) + 1
    power_low, power_high, low, high = z_low, z_high, 0, 0
    for n in range(LOG_TERMS):
        low += power_low // (2 * n + 1)
        high += power_high // (2 * n + 1) + 1
        power_low = (power_low * square_low) >> LOG_BITS
        power_high = ((power_high * square_high) >> LOG_BITS) + 1
    return 2 * low, 2 * (high + power_high)


LOG_TWO = log_ratio(1, 3)


def log_natural(n):
    """`logNat` of spec/XtractSpec/FixedLogarithm.lean: the natural numbers
    either side of the logarithm of a natural number above 0, at the
    scale."""
    assert n > 0
    k = n.bit_length() - 1
    ratio = log_ratio(n - (1 << k), n + (1 << k))
    return (k * LOG_TWO[0] + ratio[0]) >> LOG_GUARD_BITS, ((k * LOG_TWO[1] + ratio[1]) >> LOG_GUARD_BITS) + 1


def fixed_logarithm(bounds):
    """`FixedBounds.logarithm` of spec/XtractSpec/FixedLogarithm.lean: the
    integers either side of the logarithm of a number between two fractions
    above 0, at the scale. The logarithm of a fraction is that of its
    numerator less that of its denominator."""
    assert bounds[0] > 0
    low = log_natural(bounds[0].numerator)[0] - log_natural(bounds[0].denominator)[1]
    high = log_natural(bounds[1].numerator)[1] - log_natural(bounds[1].denominator)[0]
    return low, high


def kernel_logarithm(value):
    """The two fractions that the kernel computes for the logarithm of a
    fraction above 0: `logBounds` of spec/XtractSpec/LogarithmBounds.lean."""
    low, high = fixed_logarithm((value, value))
    return Fraction(low, 2**FIXED_BITS), Fraction(high, 2**FIXED_BITS)


def lean_constant(name):
    """The rational that spec/XtractSpec/Constants.lean defines under the
    name."""
    text = (SPEC / "XtractSpec" / "Constants.lean").read_text(encoding="utf-8")
    numerator, denominator = re.search(rf"def {name} : ℚ := (\d+) / (\d+)", text).groups()
    return Fraction(int(numerator), int(denominator))


class Bounds:
    """Two fractions that a number is between, and the two of a sum, a
    difference, a product and a quotient, as `Bounds` of
    spec/XtractSpec/Interval.lean has them."""

    @staticmethod
    def exactly(value):
        return (Fraction(value), Fraction(value))

    @staticmethod
    def add(a, b):
        return (a[0] + b[0], a[1] + b[1])

    @staticmethod
    def neg(a):
        return (-a[1], -a[0])

    @staticmethod
    def sub(a, b):
        return (a[0] - b[1], a[1] - b[0])

    @staticmethod
    def mul(a, b):
        products = [a[0] * b[0], a[0] * b[1], a[1] * b[0], a[1] * b[1]]
        return (min(products), max(products))

    @staticmethod
    def div(a, b):
        assert b[0] > 0
        return Bounds.mul(a, (1 / b[1], 1 / b[0]))

    @staticmethod
    def max(a, b):
        return (max(a[0], b[0]), max(a[1], b[1]))

    @staticmethod
    def logarithm(a):
        """`Bounds.logarithm` of spec/XtractSpec/LogarithmBounds.lean: the
        two of the logarithm of a number between two fractions above 0."""
        low, high = fixed_logarithm(a)
        return (Fraction(low, 2**FIXED_BITS), Fraction(high, 2**FIXED_BITS))

    @staticmethod
    def sum(bounds):
        total = (Fraction(0), Fraction(0))
        for pair in bounds:
            total = Bounds.add(total, pair)
        return total

    @staticmethod
    def unit(a):
        return (max(Fraction(0), min(Fraction(1), a[0])), max(Fraction(0), min(Fraction(1), a[1])))

    @staticmethod
    def lean(pair):
        return f"(({lean(pair[0])} : ℚ), ({lean(pair[1])} : ℚ))"


def log_offset_bounds(below, middle, above):
    """`logOffsetBounds` of spec/XtractSpec/Peaks.lean: two fractions that
    the vertex of the parabola through the logarithms of three numbers is
    between, each number between two fractions, where the vertex is within
    half a place of the middle one."""
    wide = (Fraction(-1, 2), Fraction(1, 2))
    if min(below[0], middle[0], above[0]) <= 0:
        return wide
    below, middle, above = Bounds.logarithm(below), Bounds.logarithm(middle), Bounds.logarithm(above)
    second = Bounds.add(Bounds.sub(below, Bounds.mul(Bounds.exactly(2), middle)), above)
    if second[1] >= 0:
        return wide
    return Bounds.mul(
        Bounds.exactly(Fraction(1, 2)), Bounds.div(Bounds.neg(Bounds.sub(below, above)), Bounds.neg(second))
    )


def log_offset_bounds_of(below, middle, above):
    """`logOffsetBoundsOf` of spec/XtractSpec/Peaks.lean: the two fractions
    of the vertex for three fractions, which are zero where the outer two
    are equal."""
    if below == above:
        return Bounds.exactly(0)
    return log_offset_bounds(Bounds.exactly(below), Bounds.exactly(middle), Bounds.exactly(above))


def log_offset_as_the_library(below, middle, above, largest):
    """The offset of the vertex of the parabola through the logarithms of
    three coefficients by the library's operations in its order, those of
    `xtract_log_parabola_offset()` of src/xtract_macros_private.h, where
    `largest` is the larger of 0 and the largest coefficient of the
    spectrum. The library takes the
    logarithm of each coefficient as a share of the largest, a share of no
    less than 2^-52, so outer coefficients that count as one value have one
    logarithm, a difference of 0 and an offset of 0. A share that the
    division rounds onto 2^-52 is within the division's bound of it."""
    lowest = LEAST_SHARE * largest
    if max(below, lowest) == max(above, lowest):
        return Carried(0)

    def counted(coefficient):
        if coefficient <= lowest:
            return logarithm_of(Carried(LEAST_SHARE))
        return logarithm_of(Carried(coefficient) / Carried(largest))

    log_middle = counted(middle)
    log_below = counted(below) - log_middle
    log_above = counted(above) - log_middle
    return Fraction(1, 2) * (log_below - log_above) / (log_below + log_above)


def pi_bounds():
    """The two rationals that π is between, `piBounds` of
    spec/XtractSpec/Trigonometry.lean."""
    text = (SPEC / "XtractSpec" / "Trigonometry.lean").read_text(encoding="utf-8")
    sixths = re.findall(r"def sixth(?:Below|Above) : ℚ := (\d+) / 10 \^ (\d+)", text)
    assert len(sixths) == 2
    below, above = (Fraction(int(numerator), 10 ** int(places)) for numerator, places in sixths)
    return 6 * below, 6 * above


def taylor_enclosure(coefficients, interval):
    """The two rationals that the kernel has either side of a cosine or a
    sine over an interval of angles, `cosComputable` and `sinComputable` of
    LeanCert by the same arithmetic: the Taylor sum of the coefficients over
    the interval by Horner's rule, the remainder of the next power of the
    largest angle over its factorial either side, and the range from -1 to 1
    where the two meet."""
    low, high = interval
    below = above = Fraction(0)
    for coefficient in reversed(coefficients):
        products = (below * low, below * high, above * low, above * high)
        below, above = coefficient + min(products), coefficient + max(products)
    remainder = max(abs(low), abs(high)) ** len(coefficients) / math.factorial(len(coefficients))
    below, above = below - remainder, above + remainder
    if max(below, Fraction(-1)) <= min(above, Fraction(1)):
        return max(below, Fraction(-1)), min(above, Fraction(1))
    return below, above


def fixed_product(a, b):
    """`FixedBounds.mul` of spec/XtractSpec/Fixed.lean: the least and the
    greatest of the four products, each shifted back to the scale, down for
    the lower bound and up for the upper."""
    products = (a[0] * b[0], a[0] * b[1], a[1] * b[0], a[1] * b[1])
    return min(products) >> FIXED_BITS, -((-max(products)) >> FIXED_BITS)


def fixed_bounds(bounds):
    """`FixedBounds.ofBounds` of spec/XtractSpec/Fixed.lean: the integers
    either side of two fractions at the scale."""
    scale = 2**FIXED_BITS
    return math.floor(bounds[0] * scale), math.ceil(bounds[1] * scale)


def natural_bounds(value):
    """`NatBounds.ofRat` of spec/XtractSpec/Fixed.lean: the natural numbers
    either side of the larger of a fraction and 0 at the scale."""
    scaled = max(value.numerator, 0) << FIXED_BITS
    return scaled // value.denominator, (scaled + value.denominator - 1) // value.denominator


def natural_difference(a, b):
    """`NatBounds.sub` of spec/XtractSpec/Fixed.lean: the bounds of the
    larger of a difference and 0."""
    return max(a[0] - b[1], 0), max(a[1] - b[0], 0)


def natural_product(a, b):
    """`NatBounds.mul` of spec/XtractSpec/Fixed.lean: each product shifted
    back to the scale, down for the lower bound and up for the upper."""
    return (a[0] * b[0]) >> FIXED_BITS, (a[1] * b[1] + 2**FIXED_BITS - 1) >> FIXED_BITS


def natural_reciprocal(a):
    """`NatBounds.inv` of spec/XtractSpec/Fixed.lean: the square of the
    scale over each bound, down for the lower bound and up for the upper."""
    assert a[0] > 0
    square = 4**FIXED_BITS
    return square // a[1], (square + a[0] - 1) // a[0]


def fixed_complex_product(a, b):
    """`ComplexFixed.mul` of spec/XtractSpec/Fixed.lean: the bounds of the
    real part and of the imaginary part of a product of two complex
    numbers."""
    first, second = fixed_product(a[0], b[0]), fixed_product(a[1], b[1])
    third, fourth = fixed_product(a[0], b[1]), fixed_product(a[1], b[0])
    return (first[0] - second[1], first[1] - second[0]), (third[0] + fourth[0], third[1] + fourth[1])


def fixed_turns(count, length):
    """The first `length` powers of the bounds of `e^{-2 pi i / count}`, as
    the kernel has them: `powersFrom ComplexFixed.mul (fixedOneTurn count)`
    of spec/XtractSpec/Turns.lean from 1, by the same arithmetic. Integers
    at the scale either side of the cosine and of the opposite of the sine
    of one part of the turn come from their Taylor enclosures over the
    angles that the bounds of π give, and each power is the one before
    times those."""
    assert count > 0
    below, above = pi_bounds()
    angles = (Fraction(2, count) * below, Fraction(2, count) * above)
    signs = [Fraction((-1) ** (i // 2), math.factorial(i)) for i in range(TURN_DEGREE + 1)]
    cosine = taylor_enclosure([c if i % 2 == 0 else Fraction(0) for i, c in enumerate(signs)], angles)
    sine = taylor_enclosure([c if i % 2 == 1 else Fraction(0) for i, c in enumerate(signs)], angles)
    scale = 2**FIXED_BITS
    step = (
        (math.floor(cosine[0] * scale), math.ceil(cosine[1] * scale)),
        (math.floor(-sine[1] * scale), math.ceil(-sine[0] * scale)),
    )
    powers = [((scale, scale), (0, 0))]
    while len(powers) < length:
        powers.append(fixed_complex_product(powers[-1], step))
    return powers[:length]


def turn_tables(count):
    """The two rationals that the kernel has either side of the cosine, and
    of the sine, of each part of a turn of `count`: `turnCosines` and
    `turnSines` of spec/XtractSpec/Turns.lean."""
    scale = 2**FIXED_BITS
    turns = fixed_turns(count, count)
    return (
        [(Fraction(real[0], scale), Fraction(real[1], scale)) for real, _ in turns],
        [(Fraction(-imaginary[1], scale), Fraction(-imaginary[0], scale)) for _, imaginary in turns],
    )


def fixed_values(xs):
    """The integers either side of each fraction at the scale, as a complex
    number with no imaginary part."""
    scale = 2**FIXED_BITS
    return [((math.floor(x * scale), math.ceil(x * scale)), (0, 0)) for x in xs]


def fixed_transform(turns, values):
    """`transformWith` of spec/XtractSpec/Split.lean over the integers of
    Fixed.lean: the transform of the values at the even places plus and
    minus each power of the root times that of the values at the odd
    places. `turns` are the first half of the powers of the root."""
    if len(values) == 1:
        return values
    even = fixed_transform(turns[::2], values[::2])
    odd = [fixed_complex_product(turn, value) for turn, value in zip(turns, fixed_transform(turns[::2], values[1::2]))]
    return [
        ((e[0][0] + o[0][0], e[0][1] + o[0][1]), (e[1][0] + o[1][0], e[1][1] + o[1][1])) for e, o in zip(even, odd)
    ] + [((e[0][0] - o[0][1], e[0][1] - o[0][0]), (e[1][0] - o[1][1], e[1][1] - o[1][0])) for e, o in zip(even, odd)]


def fixed_spectrum_bounds(xs):
    """The two rationals that the kernel has either side of each value of
    the spectrum of the fractions `xs`, a power of two of them:
    `fixedSpectrumBounds` of spec/XtractSpec/Split.lean, by the same
    arithmetic."""
    count = len(xs)
    assert count >= 2 and count & (count - 1) == 0
    scale = 2**FIXED_BITS
    bins = fixed_transform(fixed_turns(count, count // 2), fixed_values(xs))[: count // 2]
    return [(Fraction(z[part][0], scale) / count, Fraction(z[part][1], scale) / count) for part in (0, 1) for z in bins]


def fixed_dct_bounds(xs):
    """The two rationals that the kernel has either side of each
    coefficient of the cosine transform of the fractions `xs`, a power of
    two of them: `fixedDctBounds` of spec/XtractSpec/Dct.lean, by the same
    arithmetic. The transform of the values at the even places and then
    those at the odd places from the last gives the value of their
    polynomial at each power of the root of the count, and a coefficient is
    the real part of that value times a power of the root of four times the
    count."""
    count = len(xs)
    assert count >= 1 and count & (count - 1) == 0
    scale = 2**FIXED_BITS
    values = fixed_transform(fixed_turns(count, count // 2), fixed_values(xs[::2] + xs[1::2][::-1]))
    products = [fixed_complex_product(turn, value) for turn, value in zip(fixed_turns(4 * count, count), values)]
    return [(Fraction(real[0], scale), Fraction(real[1], scale)) for real, _ in products]


def whole_numbers(xs):
    """The power of two that every double is a whole number over, and the
    whole numbers."""
    power = max(x.denominator.bit_length() - 1 for x in xs)
    return power, [int(x * 2**power) for x in xs]


def packed(values, base):
    """The integer whose digits in the base are the values, lowest first."""
    total = 0
    for value in reversed(values):
        total = value + base * total
    return total


def half_base_bits(wholes):
    """The bits of the largest magnitude, and those of a half base above the
    count of the values times the square of two to those bits."""
    bits = max(abs(whole) for whole in wholes).bit_length()
    return bits, len(wholes).bit_length() + 2 * bits


def lag_sums(wholes):
    """The sum at every lag of the products of each whole number and the one
    that lag after it, as `lagSumsPacked` of spec/XtractSpec/Packed.lean
    gives them: the digits of one product of two integers."""
    n = len(wholes)
    half = 2 ** half_base_bits(wholes)[1]
    product = packed(wholes[::-1], 2 * half) * packed(wholes, 2 * half) + packed([half] * (2 * n), 2 * half)
    digits = []
    for _ in range(2 * n):
        product, digit = divmod(product, 2 * half)
        digits.append(digit)
    return [digit - half for digit in digits[n - 1 : 2 * n - 1]]


def kernel_logarithm_ten(argument):
    """Two fractions that have between them the two that the kernel
    computes for the logarithm to base 10 of a number between the two
    fractions of `argument`, both above 0: `Bounds.logarithmTen` of
    spec/XtractSpec/Constants.lean."""
    natural = (kernel_logarithm(argument[0])[0], kernel_logarithm(argument[1])[1])
    return Bounds.div(natural, (lean_constant("logTenBelow"), lean_constant("logTenAbove")))


def lean_list(values):
    """The decimals as a Lean list of the doubles nearest them, two to a line."""
    doubles = [f"({lean(float(value))} : ℚ)" for value in values]
    rows = [", ".join(doubles[i : i + 2]) for i in range(0, len(doubles), 2)]
    return "[" + ",\n    ".join(rows) + "]"


def recursion_limit(length):
    """The line of options for a list of `length` values written out, or for
    a theorem about one. Lean's default depth of recursion is enough for
    1024 values and too little for 4096."""
    return f"set_option maxRecDepth {8 * length} in\n" if length > 1024 else ""


def is_double(value):
    """Whether the fraction is a double."""
    try:
        return Fraction(float(value)) == value
    except OverflowError:
        return False


def adds_exactly(terms):
    """Whether the fractions are doubles that add without rounding in any
    order: each is a multiple of one power of two, and their magnitudes sum
    to at most 2^53 times it, so every sum of some of them is a double."""
    unit = Fraction(1, max(term.denominator for term in terms))
    return all(is_double(term) for term in terms) and sum(abs(term) for term in terms) <= 2**53 * unit


def mean_is_exact(values):
    """Whether the library's mean of the fractions is their mean: they add
    without rounding, and the sum over their count is a double that the
    product of the sum and the reciprocal of the count rounds to as well."""
    mean = sum(values) / len(values)
    return adds_exactly(values) and is_double(mean) and float(sum(values)) * (1.0 / len(values)) == mean


def exact_sum(what, terms):
    """Why the terms add without rounding, for terms that `adds_exactly`
    is true of. A unit below 2^-64 is written as a power of two."""
    if not any(terms):
        return f"every {what} is 0, so each addition is exact"
    unit = max(term.denominator for term in terms)
    if unit == 1:
        return f"every {what} is a whole number and their magnitudes sum to no more than 2^53, so each addition is exact"
    multiple = f"2^-{unit.bit_length() - 1}" if unit > 2**64 else f"1/{unit}"
    return (
        f"every {what} is a multiple of {multiple} and their magnitudes sum to no more than 2^53 times that, "
        "so each addition is exact"
    )


def spread(terms):
    """The sum of the magnitudes of the terms over the magnitude of their
    sum, which is 1 for terms of one sign: a rounding that is relative to
    the terms is that many times larger relative to the sum."""
    return sum(abs(term) for term in terms) / abs(sum(terms))


def series_definition(name, prefix, cycle, repeats):
    parts = []
    if prefix:
        parts.append(lean_list(prefix))
    if cycle:
        parts.append(f"(List.replicate {repeats} {lean_list(cycle)}).flatten")
    return f"def {name} : List ℚ :=\n  " + " ++\n  ".join(parts) + "\n"


def series_file(prefix, cycle, repeats):
    """The series as its file in tests/reference/series has it."""
    document = {}
    if prefix:
        document["prefix"] = [float(value) for value in prefix]
    if cycle:
        document["cycle"] = [float(value) for value in cycle]
        document["repeats"] = repeats
    return json.dumps(document, indent=2) + "\n"


def stated(values):
    """The double nearest each fraction, and the most it is from the
    fraction: half a unit in its last place, or zero when it is the
    fraction."""
    expected = [float(value) for value in values]
    return expected, [Fraction(0) if Fraction(d) == value else half_unit(d) for d, value in zip(expected, values)]


def stated_between(bounds):
    """The double nearest the middle of each two fractions, and the most it
    is from a number between them: zero where the two are the double, and
    otherwise half a unit in its last place, which is asserted to hold the
    two."""
    expected, errors = [], []
    for low, high in bounds:
        d = float((low + high) / 2)
        error = Fraction(0) if low == high == Fraction(d) else half_unit(d)
        assert Fraction(d) - error <= low and high <= Fraction(d) + error
        expected.append(d)
        errors.append(error)
    return expected, errors


def stated_roots(squares):
    """The double nearest the square root of each fraction, and the most it
    is from the root: half a unit in its last place, or zero when it is the
    root."""
    expected = [nearest_root(square) for square in squares]
    return expected, [
        Fraction(0) if Fraction(d) ** 2 == square else half_unit(d) for d, square in zip(expected, squares)
    ]


def stated_signed_roots(signed):
    """For each sign and fraction, the double nearest the sign times the
    square root of the fraction, and the most it is from that."""
    expected, bounds = stated_roots([square for _, square in signed])
    return [sign * root for (sign, _), root in zip(signed, expected)], bounds


def pairs(expected, bounds):
    """Each expected value with its bound, as a Lean list."""
    return "[" + ",\n    ".join(f"(({lean(d)} : ℚ), ({lean(bound)} : ℚ))" for d, bound in zip(expected, bounds)) + "]"


class Certificates:
    """The theorems and the records, one of each for every expected value."""

    def __init__(self):
        self.blocks = []
        self.records = []
        self.series_files = {}
        self.stores_series = False
        self.shared_series = []
        self.limits = {}
        self.bounds_logarithms = False
        self.varies = None
        self.setting = None
        self.names_lists = False
        self.states_parts = False
        self.places_parts = 0
        self.states_bins = False
        self.turns = {}

    @contextmanager
    def varying(self, varies, setting=None):
        """The records added inside state `varies` as what they vary from
        the record of their feature that varies nothing, and for "setting"
        the name of the setting. A record without data states a threshold
        or a setting and nothing else, since the rest is about the data."""
        outer = self.varies, self.setting
        self.varies, self.setting = varies, setting
        try:
            yield
        finally:
            self.varies, self.setting = outer

    def series(self, name, prefix, cycle, repeats):
        """Defines the series in Lean, and stores it when the records are
        stored, after every assertion of the script has passed. Returns the
        doubles nearest its values, as fractions."""
        self.series_files[name] = series_file(prefix, cycle, repeats)
        self.stores_series = True
        self.blocks.append(series_definition(name, prefix, cycle, repeats))
        return [Fraction(float(value)) for value in prefix + cycle * repeats]

    def shared(self, name, prefix, cycle, repeats):
        """A series of lean_series.py, which stores it and defines it in
        a Lean module of its own, which the records module imports. Returns
        the doubles nearest its values, as fractions."""
        if name not in self.shared_series:
            self.shared_series.append(name)
        self.limits[name] = recursion_limit(len(prefix))
        return [Fraction(float(value)) for value in prefix + cycle * repeats]

    def add(
        self, feature, series, theorem, expected, takes_data, arguments, roundings, reason, exact, name=None, limit=""
    ):
        """`name` names the theorem where several records of a feature
        have one series. `limit` is a line of options for the theorem.
        `expected` is a value, a list of values, or the prefix and the cycle
        of a list in the form of a series file."""
        name = name or f"{feature}_{series}"
        if takes_data and not limit:
            limit = self.limits.get(series, "")
        self.blocks.append(f"{limit}theorem {name} :\n    {theorem}\n")
        if not isinstance(expected, (list, dict)):
            expected = [expected]
        self.record(feature, series, name, expected, takes_data, arguments, tolerance(roundings, reason, exact))

    def record(self, feature, series, name, expected, takes_data, arguments, within):
        record = {"feature": feature}
        if takes_data:
            record["data"] = series
        if arguments:
            record["arguments"] = arguments
        if self.varies and (takes_data or self.varies in ("threshold", "setting")):
            record["varies"] = self.varies
            if self.setting:
                record["setting"] = self.setting
        record["expected"] = expected
        record["tolerance"] = within
        record["call"] = f"theorem XtractSpec.Records.{name}"
        self.records.append(record)

    def rational(
        self,
        feature,
        series,
        call,
        lemma,
        value,
        roundings,
        reason,
        arguments=None,
        takes_data=True,
        name=None,
        limit="",
    ):
        """A feature whose definition gives the fraction `value`: the
        expected double is the nearest, proved equal to it or within half a
        unit in its last place of it. `name` names the theorem where
        several records of the feature have one series. `limit` is a line
        of options for the theorem, which those of its series follow."""
        expected = float(value)
        exact = Fraction(expected) == value
        if exact:
            theorem = f"{call} = {cast(expected)} :=\n  eq_of_rat ({lemma}) {DECIDE}"
        else:
            theorem = (
                f"|{call} - {cast(expected)}| ≤ {cast(half_unit(expected))} :=\n  within_of_rat ({lemma}) {DECIDE}"
            )
        self.add(
            feature,
            series,
            theorem,
            expected,
            takes_data,
            arguments,
            roundings,
            reason,
            exact,
            name,
            limit and limit + self.limits.get(series, ""),
        )
        return expected

    def turn(self, prefix, count, sines=True):
        """The tables of the cosines and of the sines of the parts of a turn
        of `count` as the kernel computes them, each written once as a list
        under a name that starts with `prefix`, with a theorem that it is
        the kernel's, and the proof for each that a certificate takes.
        Without `sines` only the cosines are written."""
        if (prefix, count) not in self.turns:
            tables = turn_tables(count)
            names = [f"{prefix}_{kind}_of_{count}" for kind in ("cosines", "sines")][: 2 if sines else 1]
            for name, table in zip(names, tables):
                rows = ",\n    ".join(Bounds.lean(pair) for pair in table)
                self.blocks.append(f"def {name} : List (ℚ × ℚ) :=\n  [{rows}]\n")
            statement = " ∧ ".join(
                f"turn{kind} {count} = {name}" for kind, name in zip(("Cosines", "Sines"), names)
            )
            self.blocks.append(
                UNLIMITED + f"theorem {prefix}_tables_of_{count} :\n    {statement} :=\n  by decide +kernel\n"
            )
            computed = f"{prefix}_tables_of_{count}"
            proofs = (
                (f"(turnCosines_of_eq {computed}.1)", f"(turnSines_of_eq {computed}.2)")
                if sines
                else (f"(turnCosines_of_eq {computed})", None)
            )
            self.turns[(prefix, count)] = (*tables, *proofs)
        # A count first asked for without its sines has no list of them
        assert not sines or self.turns[(prefix, count)][3]
        return self.turns[(prefix, count)]

    def fixed_cosines(self, prefix, count):
        """The integers either side of the cosine of each part of a turn of
        `count` at the scale, as the kernel computes them, written once as a
        list under a name that starts with `prefix` with a theorem that it
        is the kernel's, and the proof that a certificate takes."""
        if (prefix, count, "fixed") not in self.turns:
            table = [turn[0] for turn in fixed_turns(count, count)]
            name = f"{prefix}_fixed_cosines_of_{count}"
            rows = ",\n    ".join(f"({below}, {above})" for below, above in table)
            self.blocks.append(f"def {name} : List FixedBounds :=\n  [{rows}]\n")
            self.blocks.append(
                UNLIMITED + f"theorem {name}_hold :\n    fixedCosines {count} = {name} :=\n  by decide +kernel\n"
            )
            self.turns[(prefix, count, "fixed")] = table, f"(fixedCosines_of_eq {name}_hold)"
        return self.turns[(prefix, count, "fixed")]

    def logarithm(self, name, value):
        """A theorem under `name` that the natural logarithm of the
        fraction is between two decimals of 25 places, and no record. The
        kernel bounds the logarithm of the fraction, or those of two
        decimals of 30 places that have a longer fraction between them. A
        fraction of 1024 or more, or one below 1/1024, is first stated as a
        number from 1 to 2 times a power of 2 or over one. Returns the proof
        of the theorem and the two decimals."""
        if value == 1:
            return "between_log_one", (Fraction(0), Fraction(0))
        self.bounds_logarithms = True
        power = 0
        if value >= 1024 or value < Fraction(1, 1024):
            power = value.numerator.bit_length() - value.denominator.bit_length()
            if Fraction(2) ** power > value:
                power -= 1
        part = value / Fraction(2) ** power
        places = 10**ARGUMENT_PLACES
        below = Fraction(math.floor(part * places), places)
        above = Fraction(math.ceil(part * places), places)
        assert 0 < below <= part <= above
        with localcontext() as context:
            context.prec = 60
            place = Decimal(1).scaleb(-LOGARITHM_PLACES)
            shift = power * Decimal(2).ln()
            lo = Fraction(
                ((Decimal(below.numerator) / Decimal(below.denominator)).ln() + shift).quantize(place, ROUND_FLOOR)
            )
            hi = Fraction(
                ((Decimal(above.numerator) / Decimal(above.denominator)).ln() + shift).quantize(place, ROUND_CEILING)
            )
        scale = Fraction(2) ** power
        assert lo <= kernel_logarithm(below * scale)[0] and kernel_logarithm(above * scale)[1] <= hi
        scaled = f" * 2 ^ {power}" if power > 0 else f" / 2 ^ {-power}" if power < 0 else ""
        self.blocks.append(
            f"theorem {name} :\n"
            f"    Between (Real.log {cast(value)}) (({lean(lo)} : ℚ), ({lean(hi)} : ℚ)) :=\n"
            f"  between_log_of_bounds (below := {lean(below)}{scaled}) (above := {lean(above)}{scaled}) {DECIDE}\n"
        )
        return name, (lo, hi)

    def placed(self, call, closing, bounds, value, above=Fraction(0)):
        """The statement and the proof that `call` is within half a unit in
        the last place of the double nearest `value`, and that double with
        its bound. `call` is at least a number written with logarithms of
        rationals and at most `above` more, `value` is that number to more
        digits than a double has, `bounds` has between its two fractions the
        two that the kernel computes for the number, and `closing` is the
        lemma that takes the kernel's comparison of those two with the
        double and its bound to `call`."""
        expected = float(value)
        bound = half_unit(expected)
        assert Fraction(expected) - bound <= bounds[0] and bounds[1] + above <= Fraction(expected) + bound
        theorem = f"|{call} - {cast(expected)}| ≤ {cast(bound)} :=\n  {closing}"
        return theorem, expected, bound

    def enclosed(self, feature, series, call, closing, bounds, value, roundings, reason, arguments, takes_data):
        """A feature whose definition gives a number that is no rational:
        the theorem of `placed`, and its record."""
        theorem, expected, _ = self.placed(call, closing, bounds, value)
        self.add(feature, series, theorem, expected, takes_data, arguments, roundings, reason, False)
        return expected

    def term(self, name, call, closing, bounds, value, above=Fraction(0)):
        """One value of a list that a feature's definition gives, where the
        value is no rational: the theorem of `placed` under `name`, which
        is the theorem of no record. Returns the double and its bound."""
        theorem, expected, bound = self.placed(call, closing, bounds, value, above)
        self.blocks.append(f"theorem {name} :\n    {theorem}\n")
        return expected, bound

    def gathered(
        self, feature, series, call, gathering, terms, roundings, reason, arguments=None, name=None, limit=""
    ):
        """A feature whose definition gives a list of values that each have
        a theorem of their own. `terms` gives for each value the proof that
        it is within its bound of its expected double, with the double and
        the bound, and `gathering` is the lemma that takes those proofs, in
        order, to the list. The roundings are counted against the largest
        magnitude among the expected values. `limit` is a line of options
        for the theorem."""
        proofs = " ".join(f"(.cons {proof}" for proof, _, _ in terms) + " .nil" + ")" * len(terms)
        expected = [d for _, d, _ in terms]
        bounds = [bound for _, _, bound in terms]
        theorem = f"EachWithin ({call})\n    {pairs(expected, bounds)} :=\n  {gathering} {proofs}"
        self.add(feature, series, theorem, expected, True, arguments, roundings, reason, not any(bounds), name, limit)
        return expected

    def middle(self, feature, series, call, bridge, values, roundings, reason, arguments=None):
        """A feature whose definition gives the median of the fractions
        `values`: each middle value is placed by counting the values below
        it and the values at or below it. `bridge` wraps the theorem about
        the median into one about the feature."""
        ordered = sorted(values)
        n = len(ordered)
        if n % 2 == 1:
            middle = ordered[n // 2]
            lemma = f"median_eq_of_rat_odd (v := {lean(middle)}) {DECIDE} {DECIDE} {DECIDE}"
        else:
            low, high = ordered[n // 2 - 1], ordered[n // 2]
            middle = (low + high) / 2
            lemma = (
                f"median_eq_of_rat_even (a := {lean(low)}) (b := {lean(high)}) "
                f"{DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}"
            )
        return self.rational(feature, series, call, bridge.format(lemma), middle, roundings, reason, arguments)

    def member(self, feature, series, call, proof, value, reason, arguments=None, name=None):
        """A feature whose definition gives a value of the series, proved by
        comparing it with every value."""
        expected = float(value)
        assert Fraction(expected) == value
        theorem = f"{call} = {cast(expected)} :=\n  {proof}"
        self.add(feature, series, theorem, expected, True, arguments, 0, reason, True, name)
        return expected

    def root(
        self,
        feature,
        series,
        call,
        lemma,
        square,
        roundings,
        reason,
        takes_data,
        arguments=None,
        exactly="sqrt_eq_of_rat",
        within="sqrt_within_of_rat",
        name=None,
    ):
        """A feature whose definition gives the square root of the fraction
        `square`, placed by comparing squares. `lemma` shows what the root
        is taken of to be a rational, and `exactly` and `within` name the
        lemmas that take the comparisons, for a definition that is not
        itself a square root. With no `exactly`, a root that is a double is
        stated within a bound of 0. `name` names the theorem where several
        records of the feature have one series."""
        expected = nearest_root(square)
        exact = Fraction(expected) ** 2 == square
        if exact and exactly:
            theorem = f"{call} = {cast(expected)} :=\n  " + " ".join(filter(None, [exactly, lemma, DECIDE, DECIDE]))
        else:
            bound = Fraction(0) if exact else half_unit(expected)
            theorem = f"|{call} - {cast(expected)}| ≤ {cast(bound)} :=\n  " + " ".join(
                filter(None, [within, lemma, DECIDE, DECIDE, DECIDE, DECIDE])
            )
        self.add(feature, series, theorem, expected, takes_data, arguments, roundings, reason, exact, name)
        return expected

    def each(self, feature, series, call, proof, stated, roundings, reason, arguments, name, repeated, named, limit=""):
        """One theorem of every expected value of a record with the most
        it is from its value. `repeated` says that the values are one value
        throughout, which the theorem and the record give once with its
        count. `named` gives the list of the theorem a name, for the
        records of the feature at a level of this one. `limit` is a line of
        options for the theorem, which those of its series follow."""
        name = name or f"{feature}_{series}"
        expected, bounds = stated
        listed = pairs(expected, bounds)
        if repeated:
            assert len(set(expected)) == 1 and len(set(bounds)) == 1
            listed = f"(List.replicate {len(expected)} {pairs(expected[:1], bounds[:1])[1:-1]})"
        if named:
            self.names_lists = True
            self.blocks.append(f"def {name}_expected : List (ℚ × ℚ) :=\n  {listed}\n")
            listed = f"{name}_expected"
        self.add(
            feature,
            series,
            f"EachWithin ({call})\n    {listed} :=\n  {proof}",
            {"cycle": expected[:1], "repeats": len(expected)} if repeated else expected,
            True,
            arguments,
            roundings,
            reason,
            not any(bounds),
            name,
            limit and limit + self.limits.get(series, ""),
        )
        return expected

    def parts(self, name, series, relation, part, stated, size=1024):
        """States the expected values of a long list in parts of `size`,
        each a named list with a theorem of its own, so that the kernel
        checks no more than that many values in one theorem. The values
        are those of a feature at the series. `part` gives
        the values of the definition for a count of expected values after
        those skipped, and `relation` is what a theorem says of them and
        the expected values: EachWithin or EachSquareWithin, or BoundsWithin
        where `part` gives two rationals for each value. Returns the
        whole list as the parts appended, the proof of the relation for
        the parts appended, and the count of each part."""
        expected, bounds = stated
        lists, proofs, counts = [], [], []
        if relation == "BoundsWithin":
            self.places_parts = size
        else:
            self.states_parts = True
        for skipped in range(0, len(expected), size):
            index = len(lists)
            count = len(expected[skipped : skipped + size])
            listed = pairs(expected[skipped : skipped + size], bounds[skipped : skipped + size])
            self.blocks.append(f"def {name}_expected_{index} : List (ℚ × ℚ) :=\n  {listed}\n")
            self.blocks.append(
                f"{self.limits.get(series, '')}theorem {name}_part_{index} :\n    {relation} ({part(skipped, count)})\n"
                f"    {name}_expected_{index} :=\n  by decide +kernel\n"
            )
            lists.append(f"{name}_expected_{index}")
            proofs.append(f"{name}_part_{index}")
            counts.append(count)
        appended = {
            "EachWithin": "eachWithin_append",
            "EachSquareWithin": "eachSquareWithin_append",
            "BoundsWithin": "boundsWithin_append",
        }[relation]

        def nested(items, joined):
            return items[0] if len(items) == 1 else joined(items[0], nested(items[1:], joined))

        return (
            nested(lists, lambda first, rest: f"({first} ++\n      {rest})"),
            nested(proofs, lambda first, rest: f"({appended} {first}\n      {rest})"),
            counts,
        )

    def vector(
        self,
        feature,
        series,
        call,
        lemma,
        values,
        roundings,
        reason,
        arguments=None,
        name=None,
        repeated=False,
        named=False,
        limit="",
    ):
        """A feature whose definition gives the fractions `values`, in
        order: each expected double is the nearest, and one theorem states
        every one of them with the most it is from its value, which is zero
        for a value that is a double. The roundings are counted against the
        largest magnitude among the expected values. `limit` is a line of
        options for the theorem."""
        proof = f"eachWithin_of_rat ({lemma}) {DECIDE}"
        return self.each(
            feature, series, call, proof, stated(values), roundings, reason, arguments, name, repeated, named, limit
        )

    def wholes(
        self,
        feature,
        series,
        call,
        lemma,
        values,
        roundings,
        reason,
        arguments=None,
        name=None,
        repeated=False,
        named=False,
        limit="",
    ):
        """A feature whose definition gives the fractions `values`, in
        order, and whose `lemma` gives each as a whole number over a whole
        number: the theorem states what `vector` states, and Lean checks the
        bound of each value with every denominator multiplied out."""
        proof = f"eachWithin_of_whole ({lemma}) {DECIDE}"
        return self.each(
            feature, series, call, proof, stated(values), roundings, reason, arguments, name, repeated, named, limit
        )

    def roots(
        self,
        feature,
        series,
        call,
        lemma,
        squares,
        roundings,
        reason,
        arguments=None,
        name=None,
        repeated=False,
        named=False,
    ):
        """A feature whose definition gives the square roots of the
        fractions `squares`, in order: each expected double is the nearest,
        placed by comparing squares, and one theorem states every one of
        them with the most it is from its root, which is zero for a root
        that is a double. `lemma` shows the results to be the roots of
        rationals."""
        proof = f"eachWithin_sqrt_of_rat ({lemma}) {DECIDE}"
        return self.each(
            feature, series, call, proof, stated_roots(squares), roundings, reason, arguments, name, repeated, named
        )

    def level(self, feature, series, call, law, base, level, power=1, arguments=None, of_arguments=None, name=None):
        """A record of the feature at a series of lean_series.py that is
        the series of another record times `level`, a power of two. `base`
        names the theorem of that record, which varies nothing and has a
        named list. By `law`, the feature's level law with every argument
        that the data does not give, the values of the definition are those
        of the other record times the level to the `power`: the theorem
        states that list times that factor, and the record gives the factor
        in the place of its expected values, with the other's tolerance,
        since each rounding is relative. With a `power` of 0 the values are
        those of the other record, and the theorem states its list.
        `of_arguments` are the arguments of the other record, where the
        level moves an argument with the data. `name` names the theorem
        where several records of the feature have the series."""
        exponent = max(level.numerator, level.denominator).bit_length() - 1
        assert level in (Fraction(2) ** exponent, Fraction(1, 2**exponent)) and exponent > 0
        of = next(record for record in self.records if record["call"] == f"theorem XtractSpec.Records.{base}")
        assert of["feature"] == feature and of["varies"] == "nothing"
        assert of.get("arguments") == (arguments if of_arguments is None else of_arguments)
        # The series is written as the other's times the level, or over its
        # reciprocal
        factor, rewrite = f"2 ^ {exponent}", "map_cast_times"
        if level < 1:
            factor, rewrite = f"1 / 2 ^ {exponent}", "map_cast_over"
        closing = ""
        if power != 1:
            factor, closing = f"({factor}) ^ {power}", "; push_cast; rfl"
        name = name or f"{feature}_{series}"
        if power == 0:
            self.blocks.append(
                f"theorem {name} :\n    EachWithin ({call})\n    {base}_expected :=\n"
                f"  by rw [{series}, {rewrite}, {law}]; exact {base}\n"
            )
        else:
            self.blocks.append(
                f"theorem {name} :\n    EachWithin ({call})\n    (scaled ({factor}) {base}_expected) :=\n"
                f"  eachWithin_scaled (by rw [{series}, {rewrite}, {law}]{closing})\n    (by norm_num) {base}\n"
            )
        self.record(feature, series, name, {"times": float(level**power)}, True, arguments, of["tolerance"])

    def store(self, family, module, imports, title, script=None):
        """Writes the theorems to the module of spec/XtractSpec/Records and
        the records to the file of values of the family. `imports` names the
        modules of XtractSpec that the theorems use, and `title` the
        features. `script` is the family that the script is named for, where
        it writes more families than its own."""
        for name, text in self.series_files.items():
            write(REFERENCE / "series" / f"{name}.json", text)
        script = f"tests/reference/generate/lean_{script or family}.py"
        values = f"tests/reference/values/lean_{family}.json"
        records = f"spec/XtractSpec/Records/{module}.lean"
        text = f"Written by `{script}` with the records of `{values}`. "
        if self.stores_series:
            text += (
                "Each list is the series of that name in `tests/reference/series`, in the form it has there: its "
                "prefix, then its cycle taken a number of times. Every value is the double nearest the stored "
                "decimal. "
            )
        if self.shared_series:
            text += f"A series that other modules take too is in a module of its name in `{SHARED_SERIES}`. "
        if not self.stores_series and not self.shared_series:
            text += "A record gives its arguments and no data, and every argument is the double nearest its decimal. "
        if self.names_lists:
            text += (
                "A list named for a theorem is the expected values of that theorem with their bounds, which the "
                "theorem of a record at a level of its record states times a factor. "
            )
        if self.states_parts:
            text += (
                "The expected values of a record with more than 1024 of them are in lists of that many, each "
                "with a theorem of its own, and the theorem of the record is about those lists, one after another. "
            )
        if self.places_parts:
            text += (
                f"The values of a long record that the kernel places between two rationals are in lists of at most "
                f"{self.places_parts}, each with a theorem of its own that the rationals of its part are within "
                "its expected values, and the theorem of the record is about those lists, one after another. "
            )
        if self.turns:
            text += (
                "A list of the cosines or of the sines of the parts of a turn is the one that `Turns.lean` "
                "defines for its count, by the theorem that follows it. "
            )
        if self.states_bins:
            text += (
                "A list of a window, of the powers of a root or of the bins of a segment has the integers that "
                "`Split.lean` defines for it, by the theorem that follows it. "
            )
        text += "Each theorem is about the expected value of one record."
        header = HEADER.format(
            imports="\n".join(
                [f"import XtractSpec.{name}" for name in ["Certificate"] + imports]
                + ["import XtractSpec.LogarithmBounds"] * self.bounds_logarithms
                + ["import XtractSpec.Turns"] * bool(self.turns)
                + [f"import XtractSpec.Records.{SHARED_SERIES}.{name}" for name in self.shared_series]
            ),
            title=title,
            text=textwrap.fill(text, width=78, break_long_words=False, break_on_hyphens=False),
        )
        write(ROOT / records, header + "\n" + "\n".join(self.blocks) + "\nend XtractSpec.Records\n")
        toolchain = (SPEC / "lean-toolchain").read_text(encoding="ascii").strip().rsplit(":v", 1)[1]
        manifest = json.loads((SPEC / "lake-manifest.json").read_text(encoding="ascii"))
        mathlib = next(package["inputRev"] for package in manifest["packages"] if package["name"] == "mathlib")
        document = {
            "source": {
                "name": f"Theorems about the definitions of {title}, checked by Lean",
                "version": f"Lean {toolchain}, Mathlib {mathlib}",
                "licence": "Zlib, as the library",
                "how": "each expected value is proved to be the value of the feature's definition at the doubles "
                "nearest the stored values, or within half a unit in its last place of it, by the theorem its "
                f"record names in {records}; written by {script} and checked by Lean's kernel",
                "level": 3,
            },
            "records": self.records,
        }
        write(ROOT / values, json.dumps(document, indent=2) + "\n")
