/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.LogarithmBounds

/-!
# Constants between two rationals

The natural logarithm of 10 between two rationals 25 decimal places apart,
which the bounds of `LogarithmBounds.lean` are within. A theorem about a
level in decibels divides by it, and with these two rationals the kernel
takes the quotient over the rationals.
-/

namespace XtractSpec

/-- A rational below the natural logarithm of 10, which it has to 25 places. -/
def logTenBelow : ℚ := 23025850929940456840179914 / 10000000000000000000000000

/-- The rational one unit in the 25th place above `logTenBelow`. -/
def logTenAbove : ℚ := 23025850929940456840179915 / 10000000000000000000000000

/-- The natural logarithm of 10 is between the two. -/
theorem logTen_between :
    (logTenBelow : ℝ) ≤ Real.log 10 ∧ Real.log 10 ≤ (logTenAbove : ℝ) := by
  have enclosure := between_log_rat (q := 10) (by norm_num)
  have fits : logTenBelow ≤ (logBounds 10).1 ∧ (logBounds 10).2 ≤ logTenAbove := by
    decide +kernel
  rw [Rat.cast_ofNat] at enclosure
  exact ⟨le_trans (by exact_mod_cast fits.1) enclosure.1,
    le_trans enclosure.2 (by exact_mod_cast fits.2)⟩

end XtractSpec
