# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes complex spectra, the spectra made from each, and a theorem for
every list of those values that Lean checks.

usage: lean_spectra.py

The series go to ../series, the values of `power_spectrum` and of
`magnitude_spectrum` to ../values/lean_spectra.json, those of `log_spectrum`
to ../values/lean_log_spectrum.json and, for its record of 200 bins, to
../values/lean_log_spectrum_large.json, and those of `phase_spectrum` to
../values/lean_phase_spectrum.json. The theorems go to the modules Spectra,
LogSpectrum, LogSpectrumLarge and PhaseSpectrum of spec/XtractSpec/Records.
A series is a complex spectrum as the library is given it: the real parts of
its bins, then the imaginary parts of the same bins. It is stored in
decimal, as a prefix and a cycle that follows it a number of times, and the
results are those of the doubles nearest its values: the theorems state each
double as a fraction. A theorem says of each expected value of a record that
it is the value of the feature's definition at its place, or within half a
unit in its last place of it. This script only proposes the values; run
`lake build` in spec to have them checked.

The records of `power_spectrum` and of `magnitude_spectrum` take the seeded
series of lean_series.py: 512 bins whose parts have one sign, 512 whose
parts have both, the first times a power of two up and down, 512 equal
bins, 2048 bins, and one bin. A spectrum of this script has four bins whose
parts are multiples of 1/4 of both signs, one bin with both parts zero, on
which the library's arithmetic is exact, and one of lean_series.py has 20
bins whose parts are a cycle of eight values of both signs.

A record has one tolerance for its coefficients and its frequencies. The
spectra of this script and the cycle have a bin spacing that the script
states. A record on any other series has the largest power of two that keeps
the frequencies below its largest coefficient, so that the tolerance is that
of the coefficients. A record of `power_spectrum` or of `magnitude_spectrum`
at another level has the spacing of the first record times the level, and
one of `log_spectrum` or of `phase_spectrum` has the spacing of the first
record. Where a frequency of a record of `power_spectrum` is above its
largest coefficient, the tolerance is the roundings of that coefficient as a
part of the largest frequency: each frequency is a double, which the library
has without rounding.

`log_spectrum` takes the seeded series of 64 bins and of 200, and has three
spectra of its own. A log coefficient is one more than the logarithm of the
power of a bin over the logarithm of 2 to the power 104, and 0 for a power
that is not above 2 to the power -104. The script writes a theorem for the
logarithm of each power above that floor and for the logarithm of 2, which
the kernel places between two decimals of 25 places, and the kernel carries
those through the quotient and the sum and compares the result with the
double that the script proposes. The first spectrum has six bins, of which
one has no power and one a power below the floor. The second has eight bins
whose parts repeat four values. The third has four bins: one whose power is
the floor, one whose power is the floor times 1 + 2^-20, and two with powers
of 1 and of 0.5. The library compares the rounded power of a bin with the floor,
and the script asserts that the comparison agrees with the exact one. The
power of a bin at another level is that of the first record times or over 2
to the power 32, and its logarithm is between the two decimals of the first
record's theorem with 32 times those of the logarithm of 2 added or taken.
The tolerance is the most that the library's own operations can move a
value, each carried with its bound. A call of `log` is taken as within two
units in the last place of the logarithm of its argument, which is above the
largest known errors of `log` on the platforms the tests run on in Gladman,
Innocente, Mather, Ozaki and Zimmermann, "Accuracy of Mathematical Functions in
Single, Double, Double Extended, and Quadruple Precision" (hal-03141101, table
3): 0.520 units for GNU libc, 0.508 for Apple's library and 0.577 for
Microsoft's. Those are the largest errors a search found and no library promises
a bound, so the figure is an assumption that the tests on the three platforms
check.

`phase_spectrum` takes the same seeded series, the twenty bins of the cycle,
and a spectrum of nine bins with a bin in each quadrant, one on each half
axis and one of 0. The script places the arctangent of the imaginary part
over the real part of each bin between two decimals of 30 places, and the
kernel compares their sines and cosines, from Taylor enclosures, with the
ratio, adds or takes π where the real part is below 0, and compares the
result with the double that the script proposes. The phase of a bin has a
theorem of its own, and the theorem of a record gathers those of its bins. A
record at another level has the theorem of the first record, by the level
law of the definition. A call of `atan2` is taken as within two units in the
last place of the phase, as `log` is above: its largest known errors in the
same table are 0.524 units for GNU libc, 0.747 for Apple's library and 1.00
for Microsoft's.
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
    is_double,
    lean,
    logarithm_of,
    pairs,
    recursion_limit,
    rounded_up,
    stated,
    stated_roots,
)
from lean_series import (
    COMPLEX_CYCLE,
    CONSTANT,
    CONSTANT_128,
    LARGE,
    POSITIVE,
    POSITIVE_128,
    POSITIVE_400,
    SCALE,
    SCALED_DOWN,
    SCALED_DOWN_128,
    SCALED_UP,
    SCALED_UP_128,
    SIGNED,
    SIGNED_128,
    TWO_VALUES,
)
from lean_series import SERIES as SHARED

SHORT = "four_complex_bins"
LONG = COMPLEX_CYCLE
# A series is a prefix, then a cycle taken a number of times
SERIES = {SHORT: (["3", "-1.5", "0", "0.25"] + ["-2", "0.5", "0", "1.75"], [], 0)}
SPACING = {SHORT: Fraction(172.265625), LONG: Fraction(1102.5)}
MAGNITUDE_SPACING = {SHORT: Fraction(0.125), LONG: Fraction(0.025)}
# What a record of the power spectrum and of the magnitude spectrum varies, and its spectrum
RECORDS = [
    ("nothing", POSITIVE),
    ("sign", SIGNED),
    ("constant", CONSTANT),
    ("count_small", SHORT),
    ("count_small", LONG),
    ("count_least", TWO_VALUES),
    ("count_large", LARGE),
    ("level_up", SCALED_UP),
    ("level_down", SCALED_DOWN),
]
# The spectrum that a spectrum at another level is a power of two times, and the power
LEVELS = {
    SCALED_UP: (POSITIVE, SCALE),
    SCALED_DOWN: (POSITIVE, -SCALE),
    SCALED_UP_128: (POSITIVE_128, SCALE),
    SCALED_DOWN_128: (POSITIVE_128, -SCALE),
}

# The spectra of the log spectrum, and the bin spacing of each record: the frequencies are
# then of the size of the coefficients, which one tolerance serves
FLOORED = "six_complex_bins_two_below_the_floor"
REPEATED = "eight_complex_bins_cycle"
AT_FLOOR = "four_complex_bins_one_at_the_floor"
# The square root of the floor, 2 to the power -52, and the imaginary part that
# gives a bin with that real part a power of the floor times 1 + 2^-20
ROOT_OF_FLOOR = float.fromhex("0x1p-52")
ABOVE_FLOOR = float.fromhex("0x1p-62")
LOG_SERIES = {
    FLOORED: (["0.6", "0", "1.5", "-0.2", "1e-17", "2.4"] + ["0.8", "0", "-0.7", "0.05", "0", "1.0"], [], 0),
    REPEATED: ([], ["0.9", "-0.35", "0.05", "1.7"], 4),
    AT_FLOOR: (
        [repr(ROOT_OF_FLOOR), repr(ROOT_OF_FLOOR), "1", "0.5"] + ["0", repr(ABOVE_FLOOR), "0", "-0.5"],
        [],
        0,
    ),
}
LOG_SPACING = {FLOORED: Fraction(0.25), REPEATED: Fraction(0.125), AT_FLOOR: Fraction(0.25)}
# The count of the bins of a spectrum that have a log coefficient of 0
AT_OR_BELOW_FLOOR = {FLOORED: 2, AT_FLOOR: 1}
LOG_RECORDS = [
    ("nothing", POSITIVE_128),
    ("sign", SIGNED_128),
    ("constant", CONSTANT_128),
    ("count_small", REPEATED),
    ("count_least", TWO_VALUES),
    ("count_large", POSITIVE_400),
    ("level_up", SCALED_UP_128),
    ("level_down", SCALED_DOWN_128),
    ("threshold", FLOORED),
    ("threshold", AT_FLOOR),
]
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
PHASE_SPACING = {QUADRANTS: Fraction(0.375), LONG: Fraction(0.125)}
PHASE_RECORDS = [
    ("nothing", POSITIVE_128),
    ("sign", SIGNED_128),
    ("constant", CONSTANT_128),
    ("count_small", QUADRANTS),
    ("count_small", LONG),
    ("count_least", TWO_VALUES),
    ("count_large", POSITIVE_400),
]
# The two rationals that π is between, as `piBounds` of Trigonometry.lean has them
PI_BOUNDS = (
    6 * Fraction(5235987755982988730771072305465838140328, 10**40),
    6 * Fraction(5235987755982988730771072305465838140329, 10**40),
)


def spacing_under(largest, bins):
    """The largest power of two that keeps the frequency of every one of
    the bins below `largest`, and 1 for one bin."""
    spacing = Fraction(1)
    if bins == 1:
        return spacing
    while (bins - 1) * spacing >= largest:
        spacing /= 2
    while 2 * (bins - 1) * spacing < largest:
        spacing *= 2
    return spacing


def data(series):
    return f"({series}.map (↑) : List ℝ)"


def gathering(proofs):
    """The proofs of the bins of a spectrum, one after another."""
    return " ".join(f"(.cons {proof}" for proof in proofs) + " .nil" + ")" * len(proofs)


def limit_of(proofs):
    """The line of options for a theorem that gathers the proofs."""
    return f"set_option maxRecDepth {64 * len(proofs)} in\n{UNLIMITED}" if len(proofs) >= 64 else UNLIMITED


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


def against_the_coefficients(record, half):
    """Restates the tolerance of a record whose largest expected value is a
    frequency, where every frequency is a double: the roundings are those
    of the coefficients, and the tolerance is theirs as a part of the
    largest frequency."""
    expected = [Fraction(value) for value in record["expected"]]
    part = max(expected[:half]) / max(expected[half:])
    assert 0 < part < 1
    tolerance = record["tolerance"]
    tolerance["relative"] = float(rounded_up(Fraction(tolerance["relative"]) * part))
    tolerance["reason"] += (
        "; the roundings are of the largest coefficient, and the tolerance is that part of the largest expected "
        "value, which is a frequency"
    )


def power_spectrum(out, series, xs, spacing):
    half = len(xs) // 2
    powers = [a**2 + b**2 for a, b in zip(xs[:half], xs[half:])]
    frequencies = [bin * spacing for bin in range(half)]
    # The product of a bin number and the spacing is a double
    assert all(is_double(frequency) for frequency in frequencies)
    exact = all((4 * value).denominator == 1 for value in xs)
    assert not exact or all(is_double(power) for power in powers)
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
    if not exact and max(frequencies) > max(powers):
        against_the_coefficients(out.records[-1], half)
    return max(powers)


def magnitude_spectrum(out, series, xs, spacing):
    """`spacing` gives the bin spacing for the largest magnitude."""
    half = len(xs) // 2
    powers = [a**2 + b**2 for a, b in zip(xs[:half], xs[half:])]
    magnitudes, magnitude_bounds = stated_roots(powers)
    spacing = spacing(Fraction(max(magnitudes)))
    frequencies = [bin * spacing for bin in range(half)]
    stated_frequencies, frequency_bounds = stated(frequencies)
    exact = all((4 * value).denominator == 1 for value in xs)
    assert not exact or not any(frequency_bounds)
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
        limit=UNLIMITED + recursion_limit(len(xs)) if len(xs) > 1024 else "",
    )
    return spacing


def phase_spectrum(out, series, xs, spacing, named):
    """`spacing` gives the bin spacing for the largest magnitude of a
    phase. `named` says that the list of the theorem has a name, for the
    records at a level of this one."""
    half = len(xs) // 2
    parts = list(zip(xs[:half], xs[half:]))
    of_bin = {}
    for re, im in parts:
        if (re, im) in of_bin:
            continue
        arctan = arctangent_bounds(im / re) if re != 0 else Bounds.exactly(0)
        low, high = phase_bounds(re, im, arctan)
        value = phase_of(re, im)
        expected = float(value)
        exact = Fraction(value) == Fraction(expected)
        bound = Fraction(0) if exact else half_unit(expected)
        assert Fraction(expected) - bound <= low and high <= Fraction(expected) + bound
        # A phase that is a double is one the library's atan2 gives exactly: 0
        assert not exact or expected == 0
        moved = Fraction(0) if exact else TWO_UNITS * abs(Fraction(value)) + Fraction(1, 10**60)
        proof = f"phase_spectrum_bin_{len(of_bin)}_{series}"
        out.blocks.append(
            f"theorem {proof} :\n"
            f"    Between (phase {cast(re)} {cast(im)})\n"
            f"      (phaseBounds ({lean(re)}) ({lean(im)}) {Bounds.lean(arctan)}) :=\n"
            f"  between_phase {DECIDE}\n"
        )
        of_bin[(re, im)] = (proof, expected, bound, moved)
    proofs, phases, phase_errors, moved = zip(*(of_bin[part] for part in parts))
    spacing = spacing(max(abs(Fraction(phase)) for phase in phases))
    frequencies = [bin * spacing for bin in range(half)]
    stated_frequencies, frequency_bounds = stated(frequencies)
    assert not any(frequency_bounds)
    largest = max(abs(value) for value in list(phases) + stated_frequencies)
    roundings = math.ceil(max(moved) / (ROUNDING * Fraction(largest)))
    listed = ",\n      ".join(Bounds.lean(part) for part in parts)
    name = f"phase_spectrum_{series}"
    expected = f"({pairs(phases, phase_errors)} ++\n    {pairs(stated_frequencies, frequency_bounds)})"
    if named:
        out.names_lists = True
        out.blocks.append(f"def {name}_expected : List (ℚ × ℚ) :=\n  {expected}\n")
        expected = f"{name}_expected"
    theorem = (
        f"EachWithin (phaseSpectrum {data(series)} {cast(spacing)})\n"
        f"    {expected} :=\n"
        f"  phaseSpectrum_within\n"
        f"    (parts := [{listed}])\n"
        f"    {DECIDE}\n    {gathering(proofs)}\n    {DECIDE} {DECIDE}"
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
        list(phases) + stated_frequencies,
        True,
        {"bin_spacing": float(spacing)},
        roundings,
        reason,
        False,
        limit=limit_of(proofs),
    )
    return spacing


def log_spectrum(out, series, xs, spacing, two, of=None):
    """`spacing` gives the bin spacing for the largest coefficient. `of`
    gives the theorems of the logarithms of the powers of the spectrum that
    this one is a power of two times, and the power of two: the logarithm
    of a power of this spectrum is then that of the other and a multiple of
    the logarithm of 2. Returns the spacing and the theorems of the
    logarithms."""
    two_proof, two_bounds = two
    half = len(xs) // 2
    powers = [a**2 + b**2 for a, b in zip(xs[:half], xs[half:])]
    assert sum(power <= LOG_FLOOR for power in powers) == AT_OR_BELOW_FLOOR.get(series, 0)
    # The library's span, the opposite of the logarithm of the floor
    span = -logarithm_of(LOG_FLOOR)
    proofs, coefficients, coefficient_bounds, moved, named, written = [], [], [], [], {}, []
    for (a, b), power in zip(zip(xs[:half], xs[half:]), powers):
        library_power = Carried(a) * a + Carried(b) * b
        # The library's comparison of its rounded power with the floor agrees with the exact one
        assert library_power.exact == power
        written.append(lean(power))
        if power > LOG_FLOOR:
            assert library_power.exact - library_power.bound > LOG_FLOOR
            if of:
                # A level of the parts is twice that power of two of the power
                others, exponent = of
                other = power / Fraction(4) ** exponent
                other_proof, other_bounds = others[other]
                times, lemma, shifted = (
                    ("*", "between_log_mul_two_pow", Bounds.add)
                    if exponent > 0
                    else ("/", "between_log_div_two_pow", Bounds.sub)
                )
                doublings = 2 * abs(exponent)
                written[-1] = f"{lean(other)} {times} 2 ^ {doublings}"
                named[power] = (
                    f"({lemma} {doublings} {DECIDE} {other_proof} {two_proof})",
                    shifted(other_bounds, Bounds.mul(Bounds.exactly(doublings), two_bounds)),
                )
            elif power not in named:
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
    spacing = spacing(Fraction(max(coefficients)))
    frequencies = [bin * spacing for bin in range(half)]
    stated_frequencies, frequency_bounds = stated(frequencies)
    moved += [(Carried(bin) * spacing).bound for bin in range(half)]
    largest = max(abs(value) for value in coefficients + stated_frequencies)
    roundings = math.ceil(max(moved) / (ROUNDING * Fraction(largest)))
    theorem = (
        f"EachWithin (logSpectrum {data(series)} {cast(spacing)})\n"
        f"    ({pairs(coefficients, coefficient_bounds)} ++\n"
        f"    {pairs(stated_frequencies, frequency_bounds)}) :=\n"
        f"  logSpectrum_within\n"
        f"    (powers := [{', '.join(written)}])\n"
        f"    {DECIDE}\n    {gathering(proofs)}\n    {DECIDE} {DECIDE}"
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
        limit=limit_of(proofs),
    )
    return spacing, named


def values(out, series, own):
    """The doubles of the series, which the module of `out` defines when
    the series is its own."""
    if series in own:
        return out.series(series, *own[series])
    return out.shared(series, *SHARED[series])


def main():
    out, logs, large_logs, phases = Certificates(), Certificates(), Certificates(), Certificates()

    spacings, magnitude_spacings = {}, {}
    for varies, series in RECORDS:
        xs = values(out, series, SERIES)
        half = len(xs) // 2
        # A record at another level has the bin spacing of the first times the level
        of, power = LEVELS.get(series, (None, 0))
        with out.varying(varies):
            spacing = SPACING.get(series) or (
                spacings[of] * Fraction(2) ** power
                if of
                else spacing_under(max(a**2 + b**2 for a, b in zip(xs[:half], xs[half:])), half)
            )
            largest = power_spectrum(out, series, xs, spacing)
            assert series in SPACING or power < 0 or (half - 1) * spacing < largest
            spacings[series] = spacing
            magnitude_spacings[series] = magnitude_spectrum(
                out,
                series,
                xs,
                lambda largest: MAGNITUDE_SPACING.get(series)
                or (magnitude_spacings[of] * Fraction(2) ** power if of else spacing_under(largest, half)),
            )
    out.store("spectra", "Spectra", ["Spectra"], "the power spectrum and the magnitude spectrum")

    two = logs.logarithm("log_spectrum_logarithm_of_2", Fraction(2))
    large_two = large_logs.logarithm("log_spectrum_large_logarithm_of_2", Fraction(2))
    log_spacings, logarithms = {}, {}
    for varies, series in LOG_RECORDS:
        into, of_two = (large_logs, large_two) if varies == "count_large" else (logs, two)
        xs = values(into, series, LOG_SERIES)
        of, power = LEVELS.get(series, (None, 0))
        with into.varying(varies):
            log_spacings[series], logarithms[series] = log_spectrum(
                into,
                series,
                xs,
                lambda largest: LOG_SPACING.get(series)
                or (log_spacings[of] if of else spacing_under(largest, len(xs) // 2)),
                of_two,
                (logarithms[of], power) if of else None,
            )
    logs.store("log_spectrum", "LogSpectrum", ["Spectra", "Interval"], "the log spectrum", script="spectra")
    large_logs.store(
        "log_spectrum_large",
        "LogSpectrumLarge",
        ["Spectra", "Interval"],
        "the log spectrum at a large count of bins",
        script="spectra",
    )

    phase_spacings = {}
    for varies, series in PHASE_RECORDS:
        xs = values(phases, series, PHASE_SERIES)
        with phases.varying(varies):
            phase_spacings[series] = phase_spectrum(
                phases,
                series,
                xs,
                lambda largest: PHASE_SPACING.get(series) or spacing_under(largest, len(xs) // 2),
                varies == "nothing",
            )
    for varies, series in (("level_up", SCALED_UP_128), ("level_down", SCALED_DOWN_128)):
        of, power = LEVELS[series]
        phases.shared(series, *SHARED[series])
        spacing = phase_spacings[of]
        with phases.varying(varies):
            phases.level(
                "phase_spectrum",
                series,
                f"phaseSpectrum {data(series)} {cast(spacing)}",
                "phaseSpectrum_level _ _ (by norm_num)",
                f"phase_spectrum_{of}",
                Fraction(2) ** power,
                0,
                {"bin_spacing": float(spacing)},
            )
    phases.store(
        "phase_spectrum", "PhaseSpectrum", ["Spectra", "Interval", "Trigonometry"], "the phase spectrum", script="spectra"
    )


if __name__ == "__main__":
    main()
