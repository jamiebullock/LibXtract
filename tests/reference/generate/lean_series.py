# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

"""Writes the series that the records of several features share, and their
definitions for Lean.

usage: lean_series.py

The series go to ../series and the definition of each to a module of its
name in spec/XtractSpec/Records/Series, so that a records module imports
the series it takes and no other. The script of each family of features
takes a series from SERIES by its name, and its records name it as their
data.

A seeded series has values of two decimal places from a recurrence that is
written out here, so that it depends on no library's random numbers: the
name of a series gives its length and its seed. The others are the first
seeded series times a power of two up and down, which is exact in doubles, a
series of one value repeated, and series of one value and of two.
"""

import textwrap
from fractions import Fraction

from certificates import REFERENCE, ROOT, SHARED_SERIES, recursion_limit, series_definition, series_file, write

# The multiplier and the increment of Knuth's MMIX generator
MULTIPLIER = 6364136223846793005
INCREMENT = 1442695040888963407


def hundredths(seed, count, least, greatest):
    """`count` whole numbers from `least` to `greatest`: the state of a
    linear congruential recurrence modulo 2^64 that starts at the seed, and
    after each step its upper 32 bits scaled to the range."""
    state = seed
    values = []
    for _ in range(count):
        state = (MULTIPLIER * state + INCREMENT) % 2**64
        values.append(least + ((state >> 32) * (greatest - least + 1) >> 32))
    return values


def decimal(value):
    """A whole number of hundredths as a decimal of two places."""
    return f"{'-' if value < 0 else ''}{abs(value) // 100}.{abs(value) % 100:02d}"


def seeded(seed, count, least, greatest):
    return [decimal(value) for value in hundredths(seed, count, least, greatest)]


def scaled(values, power):
    """The decimals whose nearest doubles are those of `values` times 2 to
    the power, which the multiplication gives exactly."""
    doubles = [float(value) * 2.0**power for value in values]
    for double, value in zip(doubles, values):
        assert Fraction(double) == Fraction(float(value)) * Fraction(2) ** power
    return [repr(double) for double in doubles]


POSITIVE = "positive_1024_seed_1"
SIGNED = "signed_1024_seed_2"
LARGE = "positive_4096_seed_3"
# The power of two that the first series is scaled by
SCALE = 16
SCALED_UP = f"{POSITIVE}_times_{2**SCALE}"
SCALED_DOWN = f"{POSITIVE}_over_{2**SCALE}"
CONSTANT = "constant_1024"
ONE_VALUE = "one_value"
TWO_VALUES = "two_values"

# A series is a prefix, then a cycle taken a number of times
SERIES = {
    POSITIVE: (seeded(1, 1024, 1, 999), [], 0),
    SIGNED: (seeded(2, 1024, -999, 999), [], 0),
    LARGE: (seeded(3, 4096, 1, 999), [], 0),
}
SERIES[SCALED_UP] = (scaled(SERIES[POSITIVE][0], SCALE), [], 0)
SERIES[SCALED_DOWN] = (scaled(SERIES[POSITIVE][0], -SCALE), [], 0)
SERIES[CONSTANT] = ([], ["2.75"], 1024)
SERIES[ONE_VALUE] = (["1.25"], [], 0)
SERIES[TWO_VALUES] = (["1.25", "-0.5"], [], 0)

HEADER = """/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
{imports}

/-!
# The series `{name}`

{text}
-/

namespace XtractSpec.Records
"""


def main():
    scaled_by = {SCALED_UP: (f"(2 ^ {SCALE} * ·)", "times"), SCALED_DOWN: (f"(· / 2 ^ {SCALE})", "over")}
    for name, (prefix, cycle, repeats) in SERIES.items():
        write(REFERENCE / "series" / f"{name}.json", series_file(prefix, cycle, repeats))
        text = (
            "Written by `tests/reference/generate/lean_series.py`. The list is the series of this name in "
            "`tests/reference/series`: its prefix, then its cycle taken a number of times. Every value is the "
            "double nearest the stored decimal."
        )
        if name in scaled_by:
            imports = f"import XtractSpec.Records.{SHARED_SERIES}.{POSITIVE}"
            scaling, word = scaled_by[name]
            block = f"def {name} : List ℚ :=\n  {POSITIVE}.map {scaling}\n"
            text += f" Each is the value of `{POSITIVE}` at its place {word} {2**SCALE}, which is that double."
        else:
            imports = "import Mathlib.Data.Rat.Defs"
            block = recursion_limit(len(prefix)) + series_definition(name, prefix, cycle, repeats)
        header = HEADER.format(
            imports=imports,
            name=name,
            text=textwrap.fill(text, width=78, break_long_words=False, break_on_hyphens=False),
        )
        write(
            ROOT / "spec" / "XtractSpec" / "Records" / SHARED_SERIES / f"{name}.lean",
            header + "\n" + block + "\nend XtractSpec.Records\n",
        )


if __name__ == "__main__":
    main()
