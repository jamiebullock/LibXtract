# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the flatness of the spectra that RECORDS names, the level in
decibels of two values of the flatness, the tonality of two values of that
level, and a theorem for each that Lean checks.

usage: lean_flatness.py

The spectra go to ../series, the values to ../values/lean_flatness.json and
the theorems to spec/XtractSpec/Records/Flatness.lean. Each spectrum is
stored in decimal, as a prefix and a cycle that follows it a number of
times, and its flatness is that of the doubles nearest its values. The
other two features take an argument and no data, and the value of each is
that of the double nearest the argument. That is what the library is given:
the theorems state each double as a fraction. A theorem says of the
expected value of a record that it is the value of the feature's
definition, or within half a unit in its last place of it. This script only
proposes the values; run `lake build` in spec to have them checked.

The flatness is a geometric mean over an arithmetic mean. The script
proposes the double nearest it, and the kernel compares the product of the
coefficients with two powers of rationals, which takes no logarithm. RECORDS
gives what each record varies. The seeded series of lean_series.py are 1024
coefficients, the same times a power of two up and down, 4096 coefficients,
and 1024 equal ones, whose flatness is 1, as is that of one coefficient, the
least count. The spectra of this script are 8 coefficients above and below
1, 8 equal coefficients, and 64 coefficients. Three state a threshold: 8
coefficients of which one is 0, whose flatness is 0, 8 of which one alone is
above 0, and 8 of which one is DBL_MIN, the least double above 0 that is
not subnormal. A record at another level has the theorem of
the first record by the level law of the definition, and a tolerance of its
own, since the library takes the logarithms of other values there.

The library takes the geometric mean as the exponential of the mean of the
logarithms. Each logarithm is within its bound of the logarithm of its
coefficient, each addition rounds the sum by at most a rounding of the sum
of the magnitudes, and the exponential turns what its argument is moved by
into as large a part of its value. The tolerance counts that against the
mean magnitude of a logarithm, which the script bounds.

The first flatness in decibels is above -60 decibels and its quotient by
-60 is not a double. The second is below -60 decibels, where the result is
limited to 1.

The level of a flatness in decibels is a logarithm. The script proposes the
double nearest it, and the kernel compares the bounds that it computes for
the level with the double: the script asserts that two fractions which
those bounds are between are within half a unit of the double. The first
flatness is 0.37. The second is 0, which the feature takes as 2e-42.

The library takes each logarithm and exponential from the mathematics
library, which the C standard gives no accuracy for. A call is taken as
within two units in the last place of the function's value at its argument,
which is above the largest known errors of `log10`, `log` and `exp` on the
platforms the tests run on in Gladman, Innocente, Mather, Ozaki and
Zimmermann, "Accuracy of Mathematical Functions in Single, Double, Double
Extended, and Quadruple Precision" (hal-03141101, table 3): for `log10` 1.62
units for GNU libc, 0.514 for Apple's library and 0.633 for Microsoft's, for
`log` 0.577 at most, and for `exp` 0.511, 0.521 and 1.50. Those are the
largest errors a search found and no library promises a bound, so the figure
is an assumption that the tests on the three platforms check.
"""

import math
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import DECIDE, Bounds, Certificates, cast, half_unit, kernel_logarithm_ten
from lean_series import CONSTANT, LARGE, ONE_VALUE, POSITIVE, SCALED_DOWN, SCALED_UP
from lean_series import SERIES as SHARED

MIXED = "eight_coefficients_about_1"
EQUAL = "eight_equal_coefficients"
EMPTY = "eight_coefficients_one_of_0"
LONG = "coefficients_cycle_of_64"
ALONE = "eight_coefficients_one_above_0"
LEAST = "eight_coefficients_one_at_the_least_value"
# A spectrum is a prefix, then a cycle taken a number of times
SPECTRA = {
    MIXED: (["0.4", "1.9", "0.75", "3.2", "0.15", "1.1", "2.6", "0.9"], [], 0),
    EQUAL: ([], ["0.3"], 8),
    EMPTY: (["0.4", "1.9", "0.75", "0", "0.15", "1.1", "2.6", "0.9"], [], 0),
    LONG: (
        ["2.4", "0.35", "1.6", "0.08"],
        ["0.7", "1.3", "0.25", "0.9", "2.1", "0.45", "1.05", "0.6", "0.15", "1.8", "0.55", "0.3"],
        5,
    ),
    ALONE: (["0", "0", "0.75", "0", "0", "0", "0", "0"], [], 0),
    LEAST: (["0.4", "1.9", "0.75", repr(float.fromhex("0x1p-1022")), "0.15", "1.1", "2.6", "0.9"], [], 0),
}
# What each record of the flatness varies, with its spectrum
RECORDS = [
    ("nothing", POSITIVE),
    ("constant", CONSTANT),
    ("count_small", MIXED),
    ("count_small", EQUAL),
    ("count_small", LONG),
    ("count_least", ONE_VALUE),
    ("count_large", LARGE),
    ("threshold", EMPTY),
    ("threshold", ALONE),
    ("threshold", LEAST),
]
# The spectrum of the first record times a power of two, with what the
# record of each varies
LEVELS = {SCALED_UP: "level_up", SCALED_DOWN: "level_down"}
PAPER = "table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, hal-03141101"

# The name of a record and the flatness it gives
LEVEL_OF = {"flatness_of_0_37": "0.37", "flatness_of_0": "0"}
LOG10 = (
    "the call of log10, taken as within two units in the last place of the logarithm, which is 4 roundings (an "
    "assumption: the largest known errors of log10 in table 3 of Gladman, Innocente, Mather, Ozaki and "
    "Zimmermann, hal-03141101, are 1.62 units for GNU libc and below one unit for the libraries of Apple and "
    "Microsoft, and no library promises a bound); the product by 10"
)

# The name of a record and the flatness in decibels it gives
FLATNESS = {"above_minus_60_decibels": "-7.3", "below_minus_60_decibels": "-75"}


def level_of(flatness):
    """Ten times the logarithm to base 10 of the fraction, to 60 digits."""
    with localcontext() as context:
        context.prec = 60
        return 10 * (Decimal(flatness.numerator) / Decimal(flatness.denominator)).log10()


def decibel_bounds(flatness):
    """Two fractions that have between them the two that the kernel
    computes for the level of a fraction above 0, as `decibelBounds` of
    Flatness.lean has them."""
    return Bounds.mul(Bounds.exactly(10), kernel_logarithm_ten((flatness, flatness)))


def flatness_of(xs):
    """The geometric mean of the fractions over their arithmetic mean, to
    60 digits, and an upper bound on the mean magnitude of their natural
    logarithms."""
    with localcontext() as context:
        context.prec = 60
        logarithms = [(Decimal(x.numerator) / Decimal(x.denominator)).ln() for x in xs]
        mean = sum(xs, Fraction(0)) / len(xs)
        geometric = (sum(logarithms) / len(xs)).exp()
        magnitude = sum(abs(logarithm) for logarithm in logarithms) / len(xs)
        return geometric / (Decimal(mean.numerator) / Decimal(mean.denominator)), magnitude


def tolerance_of(xs, magnitude):
    """The roundings of the library's flatness of coefficients above 0,
    whose logarithms have the mean magnitude, and the reason."""
    n = len(xs)
    # The logarithms: n calls, n - 1 additions and the division by the count, against
    # the mean magnitude of a logarithm, which the exponential takes to its value. Then
    # the call of exp, the n - 1 additions of the coefficients, the division by the
    # count and the quotient.
    moved = math.ceil((n + 4) * magnitude)
    return moved + 4 + n + 1, (
        f"each call of log and of exp is taken as within two units in the last place of its value, which is "
        f"4 roundings (an assumption: the largest known errors in {PAPER}, are 0.520 units for log and 0.511 "
        "for exp in GNU libc, 0.508 and 0.521 in Apple's library and 0.577 and 1.50 in Microsoft's, and no "
        f"library promises a bound); the {n} logarithms, their {n - 1} additions and the "
        f"division by the count move the mean logarithm by at most {n + 4} roundings of the mean magnitude "
        f"of a logarithm, which is below {math.ceil(magnitude * 100) / 100}, and the exponential by as large "
        f"a part of its value, {moved} roundings; the call of exp; the {n - 1} additions of the coefficients "
        f"and the division by the count; the quotient"
    )


def flatness(out, series, xs):
    """Adds the record of the flatness of the spectrum, and returns the
    double of the record and its bound where the kernel compares the product
    of the coefficients with two powers."""
    n = len(xs)
    call = f"flatness ({series}.map (↑) : List ℝ)"
    if any(x <= 0 for x in xs):
        assert series in (EMPTY, ALONE) and (sum(x > 0 for x in xs) == 1) == (series == ALONE)
        out.rational(
            "flatness",
            series,
            call,
            f"flatness_eq_zero_of_rat {DECIDE}",
            Fraction(0),
            0,
            "a coefficient is 0, for which the library gives 0 without arithmetic",
        )
        return None
    value, magnitude = flatness_of(xs)
    mean = sum(xs, Fraction(0)) / n
    product = math.prod(xs)
    roundings, reason = tolerance_of(xs, magnitude)
    if len(set(xs)) == 1:
        assert series in (EQUAL, CONSTANT, ONE_VALUE) and mean**n == product
        out.rational(
            "flatness",
            series,
            call,
            f"flatness_eq_of_rat (d := 1) {DECIDE} {DECIDE} {DECIDE} {DECIDE}",
            Fraction(1),
            roundings,
            reason + ", limited to 1",
        )
        return None
    expected = float(value)
    bound = half_unit(expected)
    low, high = Fraction(expected) - bound, Fraction(expected) + bound
    assert low >= 0 and (low * mean) ** n <= product <= (high * mean) ** n
    theorem = (
        f"|{call} - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  flatness_within_of_rat {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}"
    )
    out.add("flatness", series, theorem, expected, True, None, roundings, reason, False)
    return expected, bound


def flatness_at_a_level(out, series, xs, of):
    """Adds the record of the flatness of the spectrum of the first record
    times a power of two: by the level law it is the flatness of that
    spectrum, whose record states the double and the bound `of`. The
    tolerance is that of the library's expressions at this spectrum."""
    expected, bound = of
    values = [Fraction(float(value)) for value in SHARED[POSITIVE][0]]
    factor = xs[0] / values[0]
    assert factor > 0 and xs == [value * factor for value in values]
    value, magnitude = flatness_of(xs)
    assert float(value) == expected
    roundings, reason = tolerance_of(xs, magnitude)
    rewrite = "map_cast_times" if factor > 1 else "map_cast_over"
    theorem = (
        f"|flatness ({series}.map (↑) : List ℝ) - {cast(expected)}| ≤ {cast(bound)} :=\n"
        f"  by rw [{series}, {rewrite}, flatness_level _ (by norm_num)]; exact flatness_{POSITIVE}"
    )
    out.add("flatness", series, theorem, expected, True, None, roundings, reason, False)


def spectra(out):
    def values(series):
        if series in SHARED:
            return out.shared(series, *SHARED[series])
        return out.series(series, *SPECTRA[series])

    for varies, series in RECORDS:
        with out.varying(varies):
            stated = flatness(out, series, values(series))
        if varies == "nothing":
            of = stated
    for series, varies in LEVELS.items():
        with out.varying(varies):
            flatness_at_a_level(out, series, values(series), of)


def main():
    out = Certificates()
    spectra(out)

    for name, flatness in LEVEL_OF.items():
        given = Fraction(float(flatness))
        if given == 0:
            # 10 log10(2 / 10^42) is 10 log10(2) - 420
            out.enclosed(
                "flatness_db",
                name,
                "flatnessDb 0",
                f"flatnessDb_zero_within {DECIDE}",
                decibel_bounds(Fraction(2, 10**42)),
                level_of(Fraction(2)) - 420,
                6,
                "the double nearest 2e-42, which moves the logarithm by less than one rounding; " + LOG10,
                {"flatness": 0.0},
                takes_data=False,
            )
        else:
            out.enclosed(
                "flatness_db",
                name,
                f"flatnessDb {cast(given)}",
                f"flatnessDb_within {DECIDE} {DECIDE}",
                decibel_bounds(given),
                level_of(given),
                5,
                LOG10,
                {"flatness": float(given)},
                takes_data=False,
            )

    for name, decibels in FLATNESS.items():
        given = float(decibels)
        quotient = Fraction(given) / -60
        limited = quotient > 1
        assert limited == (name == "below_minus_60_decibels")
        assert limited or Fraction(float(quotient)) != quotient
        out.rational(
            "tonality",
            name,
            f"tonality {cast(given)}",
            "tonality_cast _",
            min(quotient, Fraction(1)),
            0 if limited else 1,
            "the quotient of -75 by -60 is the double 1.25, and the result is the limit" if limited else "the division",
            {"flatness_db": given},
            takes_data=False,
        )

    out.store("flatness", "Flatness", ["Flatness"], "the flatness in decibels and the tonality of a spectrum")


if __name__ == "__main__":
    main()
