/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate

/-!
# The irregularity of a spectrum from its smoothness

The definition in `src/features.json` of `irregularity_k`, which takes the
smoothness of a spectrum in decibels as its argument and no data, and gives
its logarithm to base 10. A logarithm has no rational value to compute. A
theorem about a record places it between two rationals that LeanCert proves
it lies between, by interval arithmetic that the kernel checks, and compares
those with the expected value.

The definition is the feature's only where the feature gives a result, which
is for a smoothness above 0. The library gives no result for a smoothness of
0, where Lean's logarithm is 0.
-/

namespace XtractSpec

/-- The logarithm to base 10 of the smoothness. -/
noncomputable def irregularityK (smoothness : ℝ) : ℝ :=
  Real.logb 10 smoothness

/-- A smoothness of 1 decibel or more has an irregularity of 0 or more. -/
theorem irregularityK_nonneg {smoothness : ℝ} (h : 1 ≤ smoothness) :
    0 ≤ irregularityK smoothness :=
  Real.logb_nonneg (by norm_num) h

/-- A smoothness between 0 and 1 decibel has an irregularity below 0. -/
theorem irregularityK_neg {smoothness : ℝ} (h₀ : 0 < smoothness) (h₁ : smoothness < 1) :
    irregularityK smoothness < 0 :=
  Real.logb_neg (by norm_num) h₀ h₁

/-- The irregularity rises with the smoothness. -/
theorem irregularityK_lt {a b : ℝ} (ha : 0 < a) (hab : a < b) :
    irregularityK a < irregularityK b :=
  Real.logb_lt_logb (by norm_num) ha hab

/-- Ten times the smoothness is one more of irregularity. -/
theorem irregularityK_ten_mul {smoothness : ℝ} (h : 0 < smoothness) :
    irregularityK (10 * smoothness) = irregularityK smoothness + 1 := by
  unfold irregularityK
  rw [Real.logb_mul (by norm_num) h.ne', Real.logb_self_eq_one (by norm_num)]
  ring

/-! ## In natural logarithms, which LeanCert takes -/

theorem irregularityK_eq (smoothness : ℝ) :
    irregularityK smoothness = Real.log smoothness * (Real.log 10)⁻¹ := by
  rw [irregularityK, Real.logb, div_eq_mul_inv]

theorem irregularityK_within {q d ε lo hi : ℚ}
    (lower : (lo : ℝ) ≤ Real.log (q : ℝ) * (Real.log 10)⁻¹)
    (upper : Real.log (q : ℝ) * (Real.log 10)⁻¹ ≤ (hi : ℝ))
    (hd : d - ε ≤ lo ∧ hi ≤ d + ε) : |irregularityK (q : ℝ) - (d : ℝ)| ≤ (ε : ℝ) := by
  rw [irregularityK_eq]
  exact within_of_between lower upper hd

end XtractSpec
