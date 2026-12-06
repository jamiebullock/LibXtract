/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Records.Series.autocorrelation_32_lags_seed_32

/-!
# The series `autocorrelation_32_lags_seed_32_times_65536`

Written by `tests/reference/generate/lean_series.py`. The list is the series
of this name in `tests/reference/series`: its prefix, then its cycle taken a
number of times. Every value is the double nearest the stored decimal. Each is
the value of `autocorrelation_32_lags_seed_32` at its place times 65536, which
is that double.
-/

namespace XtractSpec.Records

def autocorrelation_32_lags_seed_32_times_65536 : List ℚ :=
  autocorrelation_32_lags_seed_32.map (2 ^ 16 * ·)

end XtractSpec.Records
