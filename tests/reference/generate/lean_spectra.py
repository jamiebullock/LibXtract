# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes four complex spectra, spectra made from each, and a theorem for
every list of those values that Lean checks.

usage: lean_spectra.py

The series go to ../series, the values to ../values/lean_spectra.json and
the theorems to spec/XtractSpec/Records/Spectra.lean. A series is a complex
spectrum as the library is given it: the real parts of its bins, then the
imaginary parts of the same bins. It is stored in decimal, as a prefix and a
cycle that follows it a number of times, and the results are those of the
doubles nearest its values: the theorems state each double as a fraction. A
theorem says of each expected value of a record that it is the value of the
feature's definition at its place, or within half a unit in its last place
of it. This script only proposes the values; run `lake build` in spec to
have them checked.

The first spectrum has four bins whose parts are multiples of 1/4 of both
signs, one bin with both parts zero, on which the library's arithmetic is
exact. The second has 20 bins whose parts are a cycle of eight values of
both signs.

A record has one tolerance for its coefficients and its frequencies. The
records of `magnitude_spectrum` have a bin spacing that keeps the
frequencies below the largest magnitude, so that the tolerance is that of
the magnitudes.

`log_spectrum` has two spectra of its own. A log coefficient is one more
than the logarithm of the power of a bin over the logarithm of 2 to the
power 104, and 0 for a power that is not above 2 to the power -104. The
script writes a theorem for the logarithm of each power above that floor
and for the logarithm of 2, which the kernel places between two decimals of
25 places, and the kernel carries those through the quotient and the sum
and compares the result with the double that the script proposes. The
first spectrum has six bins, of which one has no power and one a power
below the floor. The second has eight bins whose parts repeat four values.
The library compares the rounded power of a bin with the floor, and the
script asserts that the comparison agrees with the exact one. The tolerance
is the most that the library's own operations can move a value, each
carried with its bound. A call of `log` is taken as within two units in the
last place of the logarithm of its argument, which is above every largest
known error of `log` in Gladman, Innocente, Mather, Ozaki and Zimmermann,
"Accuracy of Mathematical Functions in Single, Double, Double Extended, and
Quadruple Precision" (hal-03141101, table 3): 0.520 units for GNU libc,
0.508 for Apple's library and 0.577 for Microsoft's. Those are the largest
errors a search found and no library promises a bound, so the figure is an
assumption that the tests on the three platforms check.

`phase_spectrum` has a spectrum of nine bins with a bin in each quadrant,
one on each half axis and one of 0, and the twenty bins of the second
spectrum above. The script places the arctangent of the imaginary part over
the real part of each bin between two decimals of 30 places, and the kernel
compares their sines and cosines, from Taylor enclosures, with the ratio,
adds or takes π where the real part is below 0, and compares the result
with the double that the script proposes. A call of `atan2` is taken as
within two units in the last place of the phase, as `log` is above: its
largest known errors in the same table are 0.524 units for GNU libc, 0.747
for Apple's library and 1.00 for Microsoft's.
"""

import math
from decimal import ROUND_CEILING, ROUND_FLOOR, Decimal, localcontext
from fractions import Fraction

from certificates import (
    ARGUMENT_PLACES,
    DECIDE,
    ROUNDING,
    TWO_UNITS,
    UNLIMITED,
    Bounds,
    Carried,
    Certificates,
    arctangent,
    cast,
    decimal_pi,
    half_unit,
    lean,
    logarithm_of,
    pairs,
    stated,
    stated_roots,
)

SHORT = "four_complex_bins"
LONG = "twenty_complex_bins_cycle"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SHORT: (["3", "-1.5", "0", "0.25"] + ["-2", "0.5", "0", "1.75"], [], 0),
    LONG: ([], ["0.6", "-0.1", "0.9", "-0.3", "0.05", "-0.7", "0.2", "-0.8"], 5),
}
SPACING = {SHORT: 172.265625, LONG: 1102.5}
MAGNITUDE_SPACING = {SHORT: 0.125, LONG: 0.025}


# The spectra of the log spectrum, and the bin spacing of each record: the frequencies are
# then of the size of the coefficients, which one tolerance serves
FLOORED = "six_complex_bins_two_below_the_floor"
REPEATED = "eight_complex_bins_cycle"
LOG_SERIES = {
    FLOORED: (["0.6", "0", "1.5", "-0.2", "1e-17", "2.4"] + ["0.8", "0", "-0.7", "0.05", "0", "1.0"], [], 0),
    REPEATED: ([], ["0.9", "-0.35", "0.05", "1.7"], 4),
}
LOG_SPACING = {FLOORED: 0.25, REPEATED: 0.125}
# The power at and below which a log coefficient is 0
LOG_FLOOR = Fraction(1, 2**104)

# The spectrum of the phase spectrum: a bin in each quadrant, one on each half axis and one of 0
QUADRANTS = "nine_complex_bins_every_quadrant"
PHASE_SERIES = {
    QUADRANTS: (
        ["0.6", "-1.5", "-0.8", "0.25", "0", "0", "-2.5", "0", "1.25"]
        + ["0.45", "0.5", "-1.2", "-1.75", "1.1", "-0.3", "0", "0", "0"],
        [],
        0,
    ),
}
PHASE_SPACING = {QUADRANTS: 0.375, LONG: 0.125}
# The two rationals that π is between, as `piBounds` of Trigonometry.lean has them
PI_BOUNDS = (
    6 * Fraction(5235987755982988730771072305465838140328, 10**40),
    6 * Fraction(5235987755982988730771072305465838140329, 10**40),
)


def arctangent_bounds(ratio):
    """The two decimals of 30 places that the arctangent of the fraction is
    between, both inside the quarter turn either side of 0, and far enough
    from it that the Taylor enclosures of their sines and cosines, within
    10 to the power -41, decide the comparisons with the ratio."""
    if ratio == 0:
        return Bounds.exactly(0)
    value = arctangent(ratio)
    with localcontext() as context:
        context.prec = 70
        place = Decimal(1).scaleb(-ARGUMENT_PLACES)
        low = Fraction(value.quantize(place, rounding=ROUND_FLOOR))
        high = Fraction(value.quantize(place, rounding=ROUND_CEILING))
    margin = Fraction(1, 10**38)
    assert abs(ratio) < 1000 and low + margin < Fraction(value) < high - margin
    assert -PI_BOUNDS[0] / 2 < low and high < PI_BOUNDS[0] / 2
    return low, high


def phase_bounds(re, im, bounds):
    """The bounds of the phase of a bin, as `phaseBounds` of Spectra.lean
    has them."""
    if re > 0:
        return bounds
    if re < 0:
        return Bounds.add(bounds, PI_BOUNDS) if im >= 0 else Bounds.sub(bounds, PI_BOUNDS)
    half = Bounds.div(PI_BOUNDS, Bounds.exactly(2))
    if im > 0:
        return half
    return Bounds.neg(half) if im < 0 else Bounds.exactly(0)


def phase_of(re, im):
    """The phase of a bin to 70 digits."""
    pi = decimal_pi()
    if re == 0:
        return Decimal(0) if im == 0 else (1 if im > 0 else -1) * pi / 2
    value = arctangent(im / re)
    if re < 0:
        value += pi if im >= 0 else -pi
    return value


def phase_spectrum(out, series, xs):
    half = len(xs) // 2
    spacing = Fraction(PHASE_SPACING[series])
    parts = list(zip(xs[:half], xs[half:]))
    proofs, phases, phase_errors, moved = [], [], [], []
    for re, im in parts:
        arctan = arctangent_bounds(im / re) if re != 0 else Bounds.exactly(0)
        low, high = phase_bounds(re, im, arctan)
        value = phase_of(re, im)
        expected = float(value)
        exact = Fraction(value) == Fraction(expected)
        bound = Fraction(0) if exact else half_unit(expected)
        assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
        # A phase that is a double is one the library's atan2 gives exactly: 0
        assert not exact or expected == 0
        moved.append(Fraction(0) if exact else TWO_UNITS * abs(Fraction(value)) + Fraction(1, 10**60))
        proofs.append(f"(between_phase (arctan := {Bounds.lean(arctan)}) {DECIDE})")
        phases.append(expected)
        phase_errors.append(bound)
    frequencies = [bin * spacing for bin in range(half)]
    stated_frequencies, frequency_bounds = stated(frequencies)
    assert not any(frequency_bounds)
    largest = max(abs(value) for value in phases + stated_frequencies)
    roundings = math.ceil(max(moved) / (ROUNDING * Fraction(largest)))
    gathered = " ".join(f"(.cons {proof}" for proof in proofs) + " .nil" + ")" * len(proofs)
    listed = ",\n      ".join(Bounds.lean(part) for part in parts)
    theorem = (
        f"EachWithin (phaseSpectrum ({series}.map (↑) : List ℝ) {cast(spacing)})\n"
        f"    ({pairs(phases, phase_errors)} ++\n"
        f"    {pairs(stated_frequencies, frequency_bounds)}) :=\n"
        f"  phaseSpectrum_within\n"
        f"    (parts := [{listed}])\n"
        f"    {DECIDE}\n    {gathered}\n    {DECIDE} {DECIDE}"
    )
    reason = (
        f"at most {roundings} times the rounding of the largest value: a call of atan2 on the two parts of a bin "
        f"is taken as within two units in the last place of the phase, which is 4 roundings (an assumption: the "
        f"largest known errors of atan2 in table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, "
        f"hal-03141101, are 0.524 units for GNU libc, 0.747 for Apple's library and 1.00 for Microsoft's, and no "
        f"library promises a bound), for a phase; each product of a bin number and the spacing is a double"
    )
    out.add(
        "phase_spectrum",
        series,
        theorem,
        phases + stated_frequencies,
        True,
        {"bin_spacing": float(spacing)},
        roundings,
        reason,
        False,
    )


def log_spectrum(out, series, xs, two):
    two_proof, two_bounds = two
    half = len(xs) // 2
    spacing = Fraction(LOG_SPACING[series])
    powers = [a**2 + b**2 for a, b in zip(xs[:half], xs[half:])]
    assert (sum(power <= LOG_FLOOR for power in powers) == 2) == (series == FLOORED)
    # The library's span, the opposite of the logarithm of the floor
    span = -logarithm_of(LOG_FLOOR)
    proofs, coefficients, coefficient_bounds, moved, named = [], [], [], [], {}
    for (a, b), power in zip(zip(xs[:half], xs[half:]), powers):
        library_power = Carried(a) * a + Carried(b) * b
        # The library's comparison of its rounded power with the floor agrees with the exact one
        assert library_power.exact == power
        if power > LOG_FLOOR:
            assert library_power.exact - library_power.bound > LOG_FLOOR
            if power not in named:
                named[power] = out.logarithm(f"log_spectrum_power_{len(named)}_{series}", power)
            proof, logarithm_bounds = named[power]
            low, high = Bounds.add(
                Bounds.exactly(1), Bounds.div(logarithm_bounds, Bounds.mul(Bounds.exactly(104), two_bounds))
            )
            with localcontext() as context:
                context.prec = 60
                value = 1 + (Decimal(power.numerator) / Decimal(power.denominator)).ln() / (104 * Decimal(2).ln())
            expected = float(value)
            bound = half_unit(expected)
            assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
            library = 1 + logarithm_of(library_power) / span
            assert abs(library.exact - Fraction(value)) < Fraction(1, 10**40)
            moved.append(library.bound + Fraction(1, 10**40))
            proofs.append(f"(logCoefficient_between {DECIDE} {proof} {two_proof} {DECIDE})")
        else:
            assert library_power.exact + library_power.bound <= LOG_FLOOR
            expected, bound = 0.0, Fraction(0)
            proofs.append(f"(logCoefficient_zero {DECIDE})")
        coefficients.append(expected)
        coefficient_bounds.append(bound)
    frequencies = [bin * spacing for bin in range(half)]
    stated_frequencies, frequency_bounds = stated(frequencies)
    moved += [(Carried(bin) * spacing).bound for bin in range(half)]
    largest = max(abs(value) for value in coefficients + stated_frequencies)
    roundings = math.ceil(max(moved) / (ROUNDING * Fraction(largest)))
    gathered = " ".join(f"(.cons {proof}" for proof in proofs) + " .nil" + ")" * len(proofs)
    theorem = (
        f"EachWithin (logSpectrum ({series}.map (↑) : List ℝ) {cast(spacing)})\n"
        f"    ({pairs(coefficients, coefficient_bounds)} ++\n"
        f"    {pairs(stated_frequencies, frequency_bounds)}) :=\n"
        f"  logSpectrum_within\n"
        f"    (powers := [{', '.join(lean(power) for power in powers)}])\n"
        f"    {DECIDE}\n    {gathered}\n    {DECIDE} {DECIDE}"
    )
    reason = (
        f"at most {roundings} times the rounding of the largest value: the library's expressions carried from the "
        f"parts of each bin, through the two squares and their sum, the two logarithms, the quotient and the "
        f"sum with 1, for a coefficient, and the product of a bin number and the spacing, for a frequency; a "
        f"call of log is taken as within two units in the last place of the logarithm, which is 4 roundings (an "
        f"assumption: the largest known errors of log in table 3 of Gladman, Innocente, Mather, Ozaki and "
        f"Zimmermann, hal-03141101, are 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 for "
        f"Microsoft's, and no library promises a bound)"
    )
    out.add(
        "log_spectrum",
        series,
        theorem,
        coefficients + stated_frequencies,
        True,
        {"bin_spacing": float(spacing)},
        roundings,
        reason,
        False,
        limit=UNLIMITED,
    )


def main():
    out = Certificates()
    doubles = {}
    for series, (prefix, cycle, repeats) in SERIES.items():
        doubles[series] = out.series(series, prefix, cycle, repeats)

    def data(series):
        return f"({series}.map (↑) : List ℝ)"

    assert all((4 * value).denominator == 1 for value in doubles[SHORT])
    for series in SERIES:
        xs = doubles[series]
        half = len(xs) // 2
        spacing = Fraction(SPACING[series])
        exact = series == SHORT
        powers = [a**2 + b**2 for a, b in zip(xs[:half], xs[half:])]
        frequencies = [bin * spacing for bin in range(half)]
        # The product of a bin number and the spacing is a double
        assert all(Fraction(float(frequency)) == frequency for frequency in frequencies)
        out.vector(
            "power_spectrum",
            series,
            f"powerSpectrum {data(series)} {cast(spacing)}",
            "powerSpectrum_cast _ _",
            powers + frequencies,
            0 if exact else 3,
            "every part is a multiple of 1/4, so each square and each addition is exact, and each product of a "
            "bin number and the spacing is a double"
            if exact
            else "the two squares and their addition, for a coefficient; each product of a bin number and the "
            "spacing is a double",
            {"bin_spacing": float(spacing)},
        )

        spacing = Fraction(MAGNITUDE_SPACING[series])
        frequencies = [bin * spacing for bin in range(half)]
        magnitudes, magnitude_bounds = stated_roots(powers)
        stated_frequencies, frequency_bounds = stated(frequencies)
        assert max(stated_frequencies) < max(magnitudes) and (0 in powers or not exact)
        out.add(
            "magnitude_spectrum",
            series,
            f"EachWithin (magnitudeSpectrum {data(series)} {cast(spacing)})\n"
            f"    ({pairs(magnitudes, magnitude_bounds)} ++\n    {pairs(stated_frequencies, frequency_bounds)}) :=\n"
            f"  magnitudeSpectrum_within {DECIDE} {DECIDE}",
            magnitudes + stated_frequencies,
            True,
            {"bin_spacing": float(spacing)},
            1 if exact else 4,
            "the square root; every part is a multiple of 1/4, so each square and each addition is exact, and "
            "each product of a bin number and the spacing is a double"
            if exact
            else "the two squares and their addition, which move the square root by no more than they move the "
            "sum, and the square root, for a magnitude; the product of a bin number and the spacing, for a "
            "frequency",
            not any(magnitude_bounds + frequency_bounds),
        )

    for series, (prefix, cycle, repeats) in PHASE_SERIES.items():
        phase_spectrum(out, series, out.series(series, prefix, cycle, repeats))
    phase_spectrum(out, LONG, doubles[LONG])

    two = out.logarithm("log_spectrum_logarithm_of_2", Fraction(2))
    for series, (prefix, cycle, repeats) in LOG_SERIES.items():
        log_spectrum(out, series, out.series(series, prefix, cycle, repeats), two)

    out.store(
        "spectra", "Spectra", ["Spectra", "Interval", "Trigonometry"], "the spectra made from a complex spectrum"
    )


if __name__ == "__main__":
    main()
