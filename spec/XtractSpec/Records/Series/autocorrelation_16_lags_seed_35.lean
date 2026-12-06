/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib.Data.Rat.Defs

/-!
# The series `autocorrelation_16_lags_seed_35`

Written by `tests/reference/generate/lean_series.py`. The list is the series
of this name in `tests/reference/series`: its prefix, then its cycle taken a
number of times. Every value is the double nearest the stored decimal.
-/

namespace XtractSpec.Records

def autocorrelation_16_lags_seed_35 : List ℚ :=
  [(14271092 : ℚ), (481727 : ℚ),
    (338568 : ℚ), (258680 : ℚ),
    (458864 : ℚ), (268664 : ℚ),
    (535041 : ℚ), (494104 : ℚ),
    (476954 : ℚ), (460118 : ℚ),
    (565593 : ℚ), (291849 : ℚ),
    (283301 : ℚ), (399262 : ℚ),
    (423387 : ℚ), (372109 : ℚ)]

end XtractSpec.Records
