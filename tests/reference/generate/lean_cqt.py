# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes a complex spectrum, its constant-Q transform for two kernels, and a
theorem for each that Lean checks.

usage: lean_cqt.py

The spectrum goes to ../series, the values to ../values/lean_cqt.json and the
theorems to spec/XtractSpec/Records/Cqt.lean. The spectrum is stored in
decimal, and the transform is that of the doubles nearest its values, which
is what the library is given: the theorems state each double as a fraction.
A record gives the six numbers that xtract_init_cqt builds the kernel from,
and the test has the library build it. A theorem says of each expected value
of a record that it is within half a unit in its last place of the value of
the feature's definition at its place. This script only proposes the values;
run `lake build` in spec to have them checked.

Both records have a transform of 32 points at a sample rate of 32 Hz and
four bands from 1 Hz, one to the octave, so that the quality is 1, the
windows have 32, 16, 8 and 4 places and every angle of the kernel is a whole
number of parts of a turn of 32. The script writes a theorem for the cosine
and the sine of each part of that turn, and for the cosine of each part of a
turn of one less than the length of each window, and repeats the arithmetic
of `Cqt.lean` that the kernel carries from those to the bounds of each
coefficient of the kernel, of each sum and of the square of each magnitude,
which the theorem of each band compares with the square of its expected
value less and plus its bound. The first record keeps every coefficient,
and the second leaves out those below a hundredth of the largest of their
band; the script asserts that the bounds decide each.

The tolerance carries the library's expressions from the exact values: the
kernel as the library builds it, from sums of complex exponentials in closed
form, each call of sin, cos, pow and hypot taken as within two units in the
last place of its value (an assumption: the largest known errors in table 3
of Gladman, Innocente, Mather, Ozaki and Zimmermann, hal-03141101, are below
1.25 units for each of these on GNU libc, Apple's library and MSVC, and no
library promises a bound). Where the angle of a sum is 0, at the centre bin
of each band, the library's angle is a difference of two rounded products
that can be a few units from 0, and the sum is then bounded directly: the
ratio of two sines of angles that small is the length to within the
roundings of its operations and the square of the angle times the length.
"""

import math
from decimal import Decimal, localcontext
from fractions import Fraction

from certificates import (
    DECIDE,
    ROUNDING,
    TWO_UNITS,
    Bounds,
    Carried,
    Certificates,
    cast,
    coarser,
    constant,
    decimal_pi,
    lean,
    root_below,
)
from lean_fourier import sine_and_cosine, stated_bounds, turn_tables

SIZE = 32
RATE = Fraction(32)
LOWEST = Fraction(1)
COUNT = 4
SPECTRUM = "sixteen_complex_bins_for_the_constant_q_transform"
# A series is a prefix, then a cycle taken a number of times
SERIES = {
    SPECTRUM: (
        [f"{((n * 7 + 2) % 13 - 6.5) / 4}" for n in range(16)] + [f"{((n * 5 + 3) % 11 - 5.5) / 4}" for n in range(16)],
        [],
        0,
    )
}
# The name of each record and its threshold
RECORDS = {"cqt_of_four_octaves": "0", "cqt_of_four_octaves_above_a_hundredth": "0.01"}
PLACES = 40
PAPER = "table 3 of Gladman, Innocente, Mather, Ozaki and Zimmermann, hal-03141101"


def outward(bounds):
    scale = 10**PLACES
    return (Fraction(math.floor(bounds[0] * scale), scale), Fraction(math.ceil(bounds[1] * scale), scale))


def square(a):
    """The bounds of the square, as `Bounds.square`."""
    if a[0] >= 0:
        return (a[0] * a[0], a[1] * a[1])
    if a[1] <= 0:
        return (a[1] * a[1], a[0] * a[0])
    return (Fraction(0), max(a[0] * a[0], a[1] * a[1]))


def largest_of(a, b):
    return (max(a[0], b[0]), max(a[1], b[1]))


def to_decimal(value):
    return Decimal(value.numerator) / Decimal(value.denominator)


def exact_turns(count):
    """The cosine and the sine of each part of a turn of `count`, to 70
    digits."""
    with localcontext() as context:
        context.prec = 80
        pi = decimal_pi()
        values = [sine_and_cosine(2 * pi * k / count) for k in range(count)]
    return [Fraction(c) for _, c in values], [Fraction(s) for s, _ in values]


def band_bounds(b, threshold, xs, tables):
    """The bounds of the kernel of band b as `cqtKernelBounds` computes
    them, whether each coefficient is kept, and the bounds of the square of
    the magnitude of the band's sum."""
    p, length = 2**b, SIZE // 2**b
    start = (SIZE - length) // 2
    cosines, sines = tables[SIZE]
    window = tables[length - 1][0]

    def hann(n):
        return Bounds.sub(Bounds.exactly(Fraction(1, 2)), Bounds.mul(Bounds.exactly(Fraction(1, 2)), window[n % (length - 1)]))

    total = Bounds.sum([hann(n) for n in range(length)])
    assert total[0] > 0

    def part(turn, j):
        terms = [Bounds.mul(hann(n), turn[(p * n + (SIZE - 1) * j * (n + start)) % SIZE]) for n in range(length)]
        return outward(Bounds.div(Bounds.sum(terms), total))

    kernel = [(part(cosines, j), part(sines, j)) for j in range(SIZE // 2)]
    squares = [Bounds.add(square(z[0]), square(z[1])) for z in kernel]
    top = (Fraction(0), Fraction(0))
    for s in squares:
        top = largest_of(s, top)
    kept = []
    for s in squares:
        keep = threshold**2 * top[1] <= s[0]
        assert keep or s[1] < threshold**2 * top[0]
        kept.append(keep)
    half = SIZE // 2
    pairs_of_bins = list(zip(xs[:half], xs[half:]))
    real = Bounds.sum(
        [
            Bounds.add(Bounds.mul(Bounds.exactly(x[0]), z[0]), Bounds.mul(Bounds.exactly(x[1]), z[1])) if k else Bounds.exactly(0)
            for x, z, k in zip(pairs_of_bins, kernel, kept)
        ]
    )
    imaginary = Bounds.sum(
        [
            Bounds.sub(Bounds.mul(Bounds.exactly(x[1]), z[0]), Bounds.mul(Bounds.exactly(x[0]), z[1])) if k else Bounds.exactly(0)
            for x, z, k in zip(pairs_of_bins, kernel, kept)
        ]
    )
    return kept, Bounds.add(square(real), square(imaginary))


def function_of(argument, which):
    """The library's sine or cosine of a carried angle: the value at the
    exact angle to 70 digits, moved by no more than the angle's bound, and
    the call within two units in the last place of its value."""
    with localcontext() as context:
        context.prec = 80
        sine, cosine = sine_and_cosine(to_decimal(argument.exact))
    value = Fraction(sine if which == "sin" else cosine)
    if argument.exact == 0 and argument.bound == 0:
        return Carried(value)
    moved = argument.bound
    return Carried(value, coarser(moved + TWO_UNITS * (abs(value) + moved) + Fraction(1, 10**60)))


def power_of_two(exponent):
    """The library's pow(2.0, exponent) for a whole exponent: within two units
    in the last place of 2 to that power."""
    value = Fraction(2) ** exponent
    return Carried(value, coarser(TWO_UNITS * value))


def exponential_sum(alpha, length):
    """The library's sum of the complex exponentials of `length` multiples
    of a carried angle, in closed form, as its real and imaginary part."""
    if alpha.exact == 0:
        if alpha.bound == 0:
            return Carried(length), Carried(0)
        # The library's angle is within its bound of 0: the ratio of the two
        # sines is the length to within the roundings of its operations and
        # the square of the angle times the length, and the phase is within
        # half the angle times the length of 0
        spread = alpha.bound * length
        real = Carried(length, coarser(length * (30 * ROUNDING + spread * spread)))
        imaginary = Carried(0, coarser(length * spread))
        return real, imaginary
    half = alpha * Fraction(1, 2)
    half_sine = function_of(half, "sin")
    assert abs(half_sine.exact) > half_sine.bound
    ratio = function_of(half * length, "sin") / half_sine
    phase = half * (length - 1)
    return ratio * function_of(phase, "cos"), ratio * function_of(phase, "sin")


def hann_sum(alpha, beta, length):
    """The library's sum of the Hann window of `length` places times the
    complex exponentials of a carried angle."""
    centre = exponential_sum(alpha, length)
    upper = exponential_sum(alpha + beta, length)
    lower = exponential_sum(alpha - beta, length)
    return (
        Fraction(1, 2) * centre[0] - Fraction(1, 4) * (upper[0] + lower[0]),
        Fraction(1, 2) * centre[1] - Fraction(1, 4) * (upper[1] + lower[1]),
    )


def library_band(b, threshold, xs, pi):
    """The library's magnitude of band b and its centre frequency."""
    quality = Carried(1) / (power_of_two(1) - 1)
    frequency = LOWEST * power_of_two(b)
    exact_length = quality * RATE / frequency + Fraction(1, 2)
    length = math.floor(exact_length.exact)
    assert length < exact_length.exact - exact_length.bound and exact_length.exact + exact_length.bound < length + 1
    assert length == SIZE // 2**b
    start = (SIZE - length) // 2
    omega = 2 * pi * frequency / RATE
    beta = 2 * pi / (length - 1)
    window_sum = hann_sum(Carried(0), beta, length)[0]
    kernel = []
    for j in range(SIZE // 2):
        shift = -2 * pi * j * start / SIZE
        shift_real, shift_imaginary = function_of(shift, "cos"), function_of(shift, "sin")
        sum_real, sum_imaginary = hann_sum(omega - 2 * pi * j / SIZE, beta, length)
        kernel.append(
            (
                (sum_real * shift_real - sum_imaginary * shift_imaginary) / window_sum,
                (sum_real * shift_imaginary + sum_imaginary * shift_real) / window_sum,
            )
        )
    magnitudes = [z[0].exact ** 2 + z[1].exact ** 2 for z in kernel]
    top = max(magnitudes)
    kept = []
    for z, m in zip(kernel, magnitudes):
        if threshold == 0:
            kept.append(True)
            continue
        # The library compares the root of its squared magnitude with the threshold times the
        # largest root; the exact comparison of the squares is asserted to have room for the bounds
        bound = max(2 * abs(z[0].exact) * z[0].bound + 2 * abs(z[1].exact) * z[1].bound + z[0].bound ** 2 + z[1].bound ** 2, Fraction(1, 10**30))
        assert abs(m - threshold**2 * top) > 64 * bound + 64 * ROUNDING * m
        kept.append(m >= threshold**2 * top)
    half = SIZE // 2
    real, imaginary = Carried(0), Carried(0)
    for (x, y), (zr, zi), k in zip(zip(xs[:half], xs[half:]), kernel, kept):
        if k:
            real = real + (Carried(x) * zr + Carried(y) * zi)
            imaginary = imaginary + (Carried(y) * zr - Carried(x) * zi)
    value = real.exact**2 + imaginary.exact**2
    root = root_below(value)
    moved = real.bound + imaginary.bound + Fraction(1, 2**300)
    magnitude = Carried(root, coarser(moved + TWO_UNITS * (root + moved)))
    return magnitude, frequency, kept


def turn_theorems(out, count, kinds):
    """A theorem for the cosine, and for the sine where asked, of each part
    of a turn of `count`, and the lists of their proofs."""
    cosines, sines = turn_tables(count)
    proofs = {}
    for kind, table, function, lemma in (
        ("cosine", cosines, "Real.cos", "between_cos_turn"),
        ("sine", sines, "Real.sin", "between_sin_turn"),
    ):
        if kind not in kinds:
            continue
        names = []
        for k, bounds in enumerate(table):
            name = f"cqt_{kind}_of_{count}_{k}"
            out.blocks.append(
                f"theorem {name} :\n"
                f"    Between ({function} (2 * Real.pi * ({k} : ℕ) / ({count} : ℕ))) {Bounds.lean(bounds)} :=\n"
                f"  {lemma} {DECIDE}\n"
            )
            names.append(name)
        proofs[kind] = " ".join(f"(.cons {name}" for name in names) + " .nil" + ")" * len(names)
    return (cosines, sines), proofs


def main():
    out = Certificates()
    xs = out.series(SPECTRUM, *SERIES[SPECTRUM])
    assert len(xs) == SIZE
    pi = constant(str(decimal_pi()))
    tables, proofs = {}, {}
    tables[SIZE], proofs[SIZE] = turn_theorems(out, SIZE, ("cosine", "sine"))
    for b in range(COUNT):
        count = SIZE // 2**b - 1
        tables[count], proofs[count] = turn_theorems(out, count, ("cosine",))

    for name, threshold_text in RECORDS.items():
        threshold = Fraction(float(threshold_text))
        bands, computed, frequencies = [], [], []
        band_proofs = []
        for b in range(COUNT):
            kept, squared = band_bounds(b, threshold, xs, tables)
            magnitude, frequency, library_kept = library_band(b, threshold, xs, pi)
            assert kept == library_kept
            assert squared[0] - Fraction(1, 10**40) <= magnitude.exact**2 <= squared[1] + Fraction(1, 10**40)
            d = float(magnitude.exact)
            e = Fraction(math.ulp(d)) / 2
            assert Fraction(d) - e >= 0 and (Fraction(d) - e) ** 2 <= squared[0] and squared[1] <= (Fraction(d) + e) ** 2
            bands.append((d, e))
            computed.append(magnitude)
            frequencies.append(frequency)
            length = SIZE // 2**b
            theorem_name = f"{name}_band_{b}"
            out.blocks.append(
                f"theorem {theorem_name} :\n"
                f"    |cqtBand (cqtKernelOf {SIZE} {cast(RATE)} {cast(LOWEST)} 1 {b}) {cast(threshold)}\n"
                f"      ({SPECTRUM}.map (↑) : List ℝ) - {cast(Fraction(d))}| ≤ {cast(e)} :=\n"
                f"  cqtBand_one_within (p := {2**b}) (length := {length}) (expected := ({lean(Fraction(d))}, {lean(e)}))\n"
                f"    {DECIDE} {DECIDE} {DECIDE} {DECIDE} {DECIDE}\n"
                f"    {proofs[length - 1]['cosine']}\n"
                f"    {proofs[SIZE]['cosine']}\n"
                f"    {proofs[SIZE]['sine']}\n"
                f"    {DECIDE} {DECIDE}\n"
            )
            band_proofs.append(theorem_name)
        expected_frequencies = [LOWEST * 2**b for b in range(COUNT)]
        expected = [d for d, _ in bands] + [float(f) for f in expected_frequencies]
        largest = max(abs(Fraction(v)) for v in expected)
        values = computed + frequencies
        exacts = [c.exact for c in computed] + expected_frequencies
        roundings = math.ceil(max(v.bound + abs(v.exact - x) for v, x in zip(values, exacts)) / (ROUNDING * largest))
        reason = (
            f"at most {roundings} times the rounding of the largest value: the library's expressions carried from "
            "the exact values, through the quality, the centre frequencies, the lengths, the sums of the complex "
            "exponentials in closed form, the shifts and the kernel, the sums of the band and the magnitude, each "
            f"call of sin, cos, pow and hypot taken as within two units in the last place of its value (an "
            f"assumption: the largest known errors in {PAPER}, are below 1.25 units for each of these on GNU libc, "
            "Apple's library and MSVC, and no library promises a bound); a sum whose angle is 0 bounded directly, "
            "as the ratio of two sines of angles within the rounding of the library's angle of 0; and every "
            "length and every coefficient left out or kept decided by the bounds"
        )
        bands_text = "[" + ", ".join(f"(({lean(Fraction(d))} : ℚ), ({lean(e)} : ℚ))" for d, e in bands) + "]"
        frequencies_text = "[" + ", ".join(f"(({lean(f)} : ℚ), (0 : ℚ))" for f in expected_frequencies) + "]"
        gathered = " ".join(f"(.cons {p}" for p in band_proofs) + " .nil" + ")" * len(band_proofs)
        theorem = (
            f"EachWithin (cqt {SIZE} {cast(RATE)} {cast(LOWEST)} 1 {COUNT} {cast(threshold)}\n"
            f"      ({SPECTRUM}.map (↑) : List ℝ))\n    ({bands_text} ++\n      {frequencies_text}) :=\n"
            f"  cqt_within {gathered}\n    {DECIDE}"
        )
        arguments = {
            "kernel": {
                "transform_size": SIZE,
                "sample_rate": float(RATE),
                "fmin": float(LOWEST),
                "bins_per_octave": 1,
                "n_bins": COUNT,
                "threshold": float(threshold),
            }
        }
        out.add("cqt", SPECTRUM, theorem, expected, True, arguments, roundings, reason, False, name)

    out.store("cqt", "Cqt", ["Cqt"], "the constant-Q transform")


if __name__ == "__main__":
    main()
