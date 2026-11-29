/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Tactic
import XtractSpec.Certificate
import XtractSpec.Flatness

/-!
# Certified values of the flatness in decibels and the tonality of a spectrum

Written by `tests/reference/generate/lean_flatness.py` with the records of
`tests/reference/values/lean_flatness.json`. A record gives its arguments and
no data, and every argument is the double nearest its decimal. Each theorem is
about the expected value of one record.
-/

namespace XtractSpec.Records

set_option maxHeartbeats 0 in
theorem flatness_db_flatness_of_0_37 :
    |flatnessDb ((3332663724254167 / 9007199254740992 : ℚ) : ℝ) - ((-75962756038715 / 17592186044416 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) := by
  have lower : (-86359655186601001681 / 20000000000000000000 : ℝ) ≤ 10 * Real.log (3332663724254167 / 9007199254740992) * (Real.log 10)⁻¹ := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : 10 * Real.log (3332663724254167 / 9007199254740992) * (Real.log 10)⁻¹ ≤ (-107949568983251252101 / 25000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact flatnessDb_within (by decide +kernel) (lo := -86359655186601001681 / 20000000000000000000) (hi := -107949568983251252101 / 25000000000000000000) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

set_option maxHeartbeats 0 in
theorem flatness_db_flatness_of_0 :
    |flatnessDb 0 - ((-7335760381768015 / 17592186044416 : ℚ) : ℝ)| ≤ ((1 / 35184372088832 : ℚ) : ℝ) := by
  have lower : (-41698970004336018804787 / 100000000000000000000 : ℝ) ≤ 10 * Real.log 2 * (Real.log 10)⁻¹ - 420 := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : 10 * Real.log 2 * (Real.log 10)⁻¹ - 420 ≤ (-20849485002168009402393 / 50000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact flatnessDb_zero_within (lo := -41698970004336018804787 / 100000000000000000000) (hi := -20849485002168009402393 / 50000000000000000000) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

theorem tonality_above_minus_60_decibels :
    |tonality ((-8219069319951155 / 1125899906842624 : ℚ) : ℝ) - ((8767007274614565 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  within_of_rat (tonality_cast _) (by decide +kernel)

theorem tonality_below_minus_60_decibels :
    tonality ((-75 : ℚ) : ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (tonality_cast _) (by decide +kernel)

end XtractSpec.Records
