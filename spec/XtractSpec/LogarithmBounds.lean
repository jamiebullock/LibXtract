/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Core.IntervalRat.Taylor
import XtractSpec.Interval

/-!
# Logarithms between two rationals

The logarithm of a rational above 0 is between the two rationals of
LeanCert's Taylor enclosures, which the kernel computes over the rationals in
a fraction of a second: twice the inverse hyperbolic tangent of
`(m - 1) / (m + 1)`, for the rational `m` from 1/2 to 2 that a power of 2
divides it to, and that power times the logarithm of 2. The logarithm of a
number between two rationals above 0 is between the lower of those bounds for
the one and the upper for the other, since the logarithm increases.
-/

namespace XtractSpec

open LeanCert.Core

/-- The degree of the Taylor sums of the logarithms. The enclosure of the logarithm of a
rational from 1/2 to 2, and that of the logarithm of 2, is within twice 3 to the power -70 of
it, which is below 10 to the power -33. -/
def logDegree : ℕ := 70

/-- The rational divided or multiplied by 2 until it is from 1/2 to 2, at most `fuel` times,
and `k` plus the power of 2 that it was divided by. -/
def halved : ℕ → ℚ → ℤ → ℚ × ℤ
  | 0, q, k => (q, k)
  | fuel + 1, q, k =>
    if 2 < q then halved fuel (q / 2) (k + 1)
    else if q < 1 / 2 then halved fuel (q * 2) (k - 1)
    else (q, k)

theorem halved_eq (fuel : ℕ) (q : ℚ) (k : ℤ) :
    q * 2 ^ k = (halved fuel q k).1 * 2 ^ (halved fuel q k).2 ∧
      (0 < q → 0 < (halved fuel q k).1) := by
  induction fuel generalizing q k with
  | zero => exact ⟨rfl, id⟩
  | succ fuel ih =>
    unfold halved
    split_ifs
    · obtain ⟨same, positive⟩ := ih (q / 2) (k + 1)
      refine ⟨?_, fun hq => positive (by positivity)⟩
      rw [← same, zpow_add_one₀ two_ne_zero]
      ring
    · obtain ⟨same, positive⟩ := ih (q * 2) (k - 1)
      refine ⟨?_, fun hq => positive (by positivity)⟩
      rw [← same, zpow_sub_one₀ two_ne_zero]
      field_simp
    · exact ⟨rfl, id⟩

/-- As many halvings or doublings as take a rational above 0 to the range from 1/2 to 2: the
count of the digits in base 2 of its numerator and of its denominator. -/
def halvings (q : ℚ) : ℕ :=
  q.num.natAbs.log2 + q.den.log2 + 2

/-- The bounds of the logarithm of a rational above 0. -/
def logBounds (q : ℚ) : ℚ × ℚ :=
  let m := (halved (halvings q) q 0).1
  let enclosure := IntervalRat.add
    (IntervalRat.scale 2 (IntervalRat.atanhPointComputable ((m - 1) / (m + 1)) logDegree))
    (IntervalRat.scale ((halved (halvings q) q 0).2 : ℚ) (IntervalRat.ln2Computable logDegree))
  (enclosure.lo, enclosure.hi)

theorem between_log_rat {q : ℚ} (hq : 0 < q) : Between (Real.log q) (logBounds q) := by
  obtain ⟨same, positive⟩ := halved_eq (halvings q) q 0
  have hm : 0 < (halved (halvings q) q 0).1 := positive hq
  set m := (halved (halvings q) q 0).1
  set k := (halved (halvings q) q 0).2
  have split : Real.log q = Real.log m + (k : ℚ) * Real.log 2 := by
    have value : (q : ℝ) = m * 2 ^ k := by
      have cast := congrArg (fun r : ℚ => (r : ℝ)) same
      simpa using cast
    rw [value, Real.log_mul (by positivity) (by positivity), Real.log_zpow]
    push_cast
    ring
  have inside : |((m - 1) / (m + 1) : ℚ)| < 1 := by
    rw [abs_lt]
    constructor
    · rw [lt_div_iff₀ (by linarith)]
      linarith
    · rw [div_lt_one (by linarith)]
      linarith
  have hy : |(((m - 1) / (m + 1) : ℚ) : ℝ)| < 1 := by exact_mod_cast inside
  have atanh := IntervalRat.mem_atanhPointComputable ((m - 1) / (m + 1)) logDegree hy
  have sum := IntervalRat.mem_add (IntervalRat.mem_scale 2 atanh)
    (IntervalRat.mem_scale (k : ℚ) (IntervalRat.mem_ln2Computable logDegree))
  rw [split, LogReduction.log_via_atanh hm]
  simp only [IntervalRat.mem_def] at sum
  push_cast at sum ⊢
  exact sum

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
