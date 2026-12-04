/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib.Data.Rat.Defs

/-!
# The series `twenty_complex_bins_cycle`

Written by `tests/reference/generate/lean_series.py`. The list is the series
of this name in `tests/reference/series`: its prefix, then its cycle taken a
number of times. Every value is the double nearest the stored decimal.
-/

namespace XtractSpec.Records

def twenty_complex_bins_cycle : List ℚ :=
  (List.replicate 5 [(5404319552844595 / 9007199254740992 : ℚ), (-3602879701896397 / 36028797018963968 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (-5404319552844595 / 18014398509481984 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (-3152519739159347 / 4503599627370496 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (-3602879701896397 / 4503599627370496 : ℚ)]).flatten

end XtractSpec.Records
