/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Records.Series.positive_256_seed_8

/-!
# The series `positive_256_seed_8_times_65536`

Written by `tests/reference/generate/lean_series.py`. The list is the series
of this name in `tests/reference/series`: its prefix, then its cycle taken a
number of times. Every value is the double nearest the stored decimal. Each is
the value of `positive_256_seed_8` at its place times 65536, which is that
double.
-/

namespace XtractSpec.Records

def positive_256_seed_8_times_65536 : List ℚ :=
  positive_256_seed_8.map (2 ^ 16 * ·)

end XtractSpec.Records
