/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Records.Series.covariances_32_rows_seed_10

/-!
# The series `covariances_32_rows_seed_10_times_65536`

Written by `tests/reference/generate/lean_series.py`. The list is the series
of this name in `tests/reference/series`: its prefix, then its cycle taken a
number of times. Every value is the double nearest the stored decimal. Each is
the value of `covariances_32_rows_seed_10` at its place times 65536, which is
that double.
-/

namespace XtractSpec.Records

def covariances_32_rows_seed_10_times_65536 : List ℚ :=
  covariances_32_rows_seed_10.map (2 ^ 16 * ·)

end XtractSpec.Records
