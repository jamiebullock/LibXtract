/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Tactic
import Mathlib

/-!
# Constants between two rationals

The natural logarithm of 10 between two rationals 25 decimal places apart,
which LeanCert proves by interval arithmetic that the kernel checks. A
theorem about a level in decibels divides by it, and with these two rationals
the kernel takes the quotient over the rationals.
-/

namespace XtractSpec

/-- A rational below the natural logarithm of 10, which it has to 25 places. -/
def logTenBelow : ℚ := 23025850929940456840179914 / 10000000000000000000000000

/-- The rational one unit in the 25th place above `logTenBelow`. -/
def logTenAbove : ℚ := 23025850929940456840179915 / 10000000000000000000000000

set_option maxHeartbeats 0 in
/-- The natural logarithm of 10 is between the two. -/
theorem logTen_between :
    (logTenBelow : ℝ) ≤ Real.log 10 ∧ Real.log 10 ≤ (logTenAbove : ℝ) := by
  have lower : (23025850929940456840179914 / 10000000000000000000000000 : ℝ) ≤ Real.log 10 := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log 10 ≤ (23025850929940456840179915 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  constructor
  · rw [logTenBelow]; push_cast; exact lower
  · rw [logTenAbove]; push_cast; exact upper

end XtractSpec
