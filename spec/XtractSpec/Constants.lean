/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.LogarithmBounds

/-!
# The logarithm of 10 and a logarithm to base 10 between two rationals

The natural logarithm of 10 between two rationals 25 decimal places apart,
which the bounds of `LogarithmBounds.lean` are within. A theorem about a
level in decibels divides by it, and with these two rationals the kernel
takes the quotient over the rationals: the bounds of a logarithm to base 10
are those of the natural logarithm over these two.
-/

namespace XtractSpec

/-- A rational below the natural logarithm of 10, which it has to 25 places. -/
def logTenBelow : ℚ := 23025850929940456840179914 / 10000000000000000000000000

/-- The rational one unit in the 25th place above `logTenBelow`. -/
def logTenAbove : ℚ := 23025850929940456840179915 / 10000000000000000000000000

/-- The natural logarithm of 10 is between the two. -/
theorem logTen_between : Between (Real.log 10) (logTenBelow, logTenAbove) := by
  have enclosure := between_log_rat (q := 10) (by norm_num)
  have fits : logTenBelow ≤ (logBounds 10).1 ∧ (logBounds 10).2 ≤ logTenAbove := by
    decide +kernel
  rw [Rat.cast_ofNat] at enclosure
  exact ⟨le_trans (by exact_mod_cast fits.1) enclosure.1,
    le_trans enclosure.2 (by exact_mod_cast fits.2)⟩

/-- The bounds of the logarithm to base 10 of a number between two rationals above 0. -/
def Bounds.logarithmTen (a : ℚ × ℚ) : ℚ × ℚ :=
  Bounds.div (Bounds.logarithm a) (logTenBelow, logTenAbove)

theorem between_logb_ten {x : ℝ} {a : ℚ × ℚ} (hx : Between x a) (positive : 0 < a.1) :
    Between (Real.logb 10 x) (Bounds.logarithmTen a) :=
  between_div (between_logarithm hx positive) logTen_between (by decide +kernel)

/-- The same for a rational above 0. -/
theorem between_logb_ten_rat {q : ℚ} (hq : 0 < q) :
    Between (Real.logb 10 (q : ℝ)) (Bounds.logarithmTen (q, q)) :=
  between_logb_ten (between_exactly q) hq

end XtractSpec
