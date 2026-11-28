/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Flatness

/-!
# Certified values of the tonality of a spectrum

Written by `tests/reference/generate/lean_flatness.py` with the records of
`tests/reference/values/lean_flatness.json`. A record gives its arguments and
no data, and every argument is the double nearest its decimal. Each theorem is
about the expected value of one record.
-/

namespace XtractSpec.Records

theorem tonality_above_minus_60_decibels :
    |tonality ((-8219069319951155 / 1125899906842624 : ℚ) : ℝ) - ((8767007274614565 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  within_of_rat (tonality_cast _) (by decide +kernel)

theorem tonality_below_minus_60_decibels :
    tonality ((-75 : ℚ) : ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (tonality_cast _) (by decide +kernel)

end XtractSpec.Records
