/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.FixedLogarithm

/-!
# Logarithms between two rationals

The logarithm of a rational above 0 is between the two rationals that the
integers of `logRat` stand for at the scale. The logarithm of a number between
two rationals above 0 is between the lower of those bounds for the one and the
upper for the other, since the logarithm increases.
-/

namespace XtractSpec

/-- The bounds of the logarithm of a rational above 0. -/
def logBounds (q : ℚ) : ℚ × ℚ := (logRat q).toRat

theorem between_log_rat {q : ℚ} (hq : 0 < q) : Between (Real.log q) (logBounds q) :=
  fixed_logRat hq

/-- The bounds of the logarithm of a number between two rationals above 0. -/
def Bounds.logarithm (a : ℚ × ℚ) : ℚ × ℚ := ((logBounds a.1).1, (logBounds a.2).2)

theorem between_logarithm {x : ℝ} {a : ℚ × ℚ} (hx : Between x a) (positive : 0 < a.1) :
    Between (Real.log x) (Bounds.logarithm a) := by
  have lower : (0 : ℝ) < a.1 := by exact_mod_cast positive
  have upper : (0 : ℚ) < a.2 := by
    have := lt_of_lt_of_le lower (le_trans hx.1 hx.2)
    exact_mod_cast this
  have hx0 : 0 < x := lt_of_lt_of_le lower hx.1
  exact ⟨le_trans (between_log_rat positive).1 (Real.log_le_log lower hx.1),
    le_trans (Real.log_le_log hx0 hx.2) (between_log_rat upper).2⟩

/-- The logarithm of a rational between two others, the lower of them above 0, is between two
rationals that the bounds of the logarithms of the two are within. -/
theorem between_log_of_bounds {q below above lo hi : ℚ}
    (h : 0 < below ∧ below ≤ q ∧ q ≤ above ∧
      lo ≤ (logBounds below).1 ∧ (logBounds above).2 ≤ hi) :
    Between (Real.log (q : ℝ)) (lo, hi) := by
  obtain ⟨positive, least, most, lower, upper⟩ := h
  have enclosed : Between (q : ℝ) (below, above) :=
    ⟨by exact_mod_cast least, by exact_mod_cast most⟩
  have bounds := between_logarithm enclosed positive
  exact ⟨le_trans (by exact_mod_cast lower) bounds.1, le_trans bounds.2 (by exact_mod_cast upper)⟩

/-- The logarithm of 2 is between its bounds. -/
theorem between_log_two : Between (Real.log 2) (logBounds 2) := by
  have enclosure := between_log_rat (q := 2) (by norm_num)
  rwa [Rat.cast_ofNat] at enclosure

/-- The logarithm of a whole number above 0 is between its bounds. -/
theorem between_log_nat {n : ℕ} (hn : 0 < n) : Between (Real.log (n : ℝ)) (logBounds n) := by
  have enclosure := between_log_rat (q := (n : ℚ)) (by exact_mod_cast hn)
  rwa [Rat.cast_natCast] at enclosure

/-- The sum of the logarithms of rationals above zero is the logarithm of their product. -/
theorem sum_log_eq_log_prod {qs : List ℚ} (positive : ∀ q ∈ qs, 0 < q) :
    (qs.map fun q : ℚ => Real.log (q : ℝ)).sum = Real.log ((qs.prod : ℚ) : ℝ) := by
  induction qs with
  | nil => simp
  | cons q rest ih =>
    have first : (0 : ℝ) < (q : ℝ) := by exact_mod_cast positive q (by simp)
    have others : (0 : ℝ) < ((rest.prod : ℚ) : ℝ) := by
      exact_mod_cast List.prod_pos fun x hx => positive x (by simp [hx])
    rw [List.map_cons, List.sum_cons, List.prod_cons, Rat.cast_mul,
      Real.log_mul first.ne' others.ne', ih fun x hx => positive x (by simp [hx])]

end XtractSpec
