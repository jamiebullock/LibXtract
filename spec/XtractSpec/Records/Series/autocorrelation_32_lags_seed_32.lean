/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib.Data.Rat.Defs

/-!
# The series `autocorrelation_32_lags_seed_32`

Written by `tests/reference/generate/lean_series.py`. The list is the series
of this name in `tests/reference/series`: its prefix, then its cycle taken a
number of times. Every value is the double nearest the stored decimal.
-/

namespace XtractSpec.Records

def autocorrelation_32_lags_seed_32 : List ℚ :=
  [(14333830 : ℚ), (494295 : ℚ),
    (398636 : ℚ), (382445 : ℚ),
    (282338 : ℚ), (435312 : ℚ),
    (371017 : ℚ), (502496 : ℚ),
    (543516 : ℚ), (448011 : ℚ),
    (249092 : ℚ), (414196 : ℚ),
    (509445 : ℚ), (352521 : ℚ),
    (248134 : ℚ), (432373 : ℚ),
    (378411 : ℚ), (477446 : ℚ),
    (579102 : ℚ), (458602 : ℚ),
    (407948 : ℚ), (399349 : ℚ),
    (463737 : ℚ), (445892 : ℚ),
    (292336 : ℚ), (522238 : ℚ),
    (364031 : ℚ), (280147 : ℚ),
    (438844 : ℚ), (272811 : ℚ),
    (361945 : ℚ), (371776 : ℚ)]

end XtractSpec.Records
