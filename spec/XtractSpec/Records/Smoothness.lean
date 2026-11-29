/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Tactic
import XtractSpec.Certificate
import XtractSpec.Smoothness

/-!
# Certified values of the irregularity of a spectrum from its smoothness

Written by `tests/reference/generate/lean_smoothness.py` with the records of
`tests/reference/values/lean_smoothness.json`. A record gives its arguments
and no data, and every argument is the double nearest its decimal. Each
theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

set_option maxHeartbeats 0 in
theorem irregularity_k_smoothness_of_11_48_decibels :
    |irregularityK ((3231332732638331 / 281474976710656 : ℚ) : ℝ) - ((4773553892110199 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) := by
  have lower : (105994188806195473177 / 100000000000000000000 : ℝ) ≤ Real.log (3231332732638331 / 281474976710656) * (Real.log 10)⁻¹ := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (3231332732638331 / 281474976710656) * (Real.log 10)⁻¹ ≤ (52997094403097736589 / 50000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact irregularityK_within (lo := 105994188806195473177 / 100000000000000000000) (hi := 52997094403097736589 / 50000000000000000000) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

set_option maxHeartbeats 0 in
theorem irregularity_k_smoothness_of_0_3_decibels :
    |irregularityK ((5404319552844595 / 18014398509481984 : ℚ) : ℝ) - ((-2354836522404481 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) := by
  have lower : (-26143937264016878939 / 50000000000000000000 : ℝ) ≤ Real.log (5404319552844595 / 18014398509481984) * (Real.log 10)⁻¹ := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (5404319552844595 / 18014398509481984) * (Real.log 10)⁻¹ ≤ (-52287874528033757877 / 100000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact irregularityK_within (lo := -26143937264016878939 / 50000000000000000000) (hi := -52287874528033757877 / 100000000000000000000) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

end XtractSpec.Records
