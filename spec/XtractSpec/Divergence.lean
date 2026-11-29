/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Interval

/-!
# Divergences of two frames

The definition in `src/features.json` of `modified_kullback_leibler`: the sum,
over the coefficients of the first frame that are above 0, of the logarithm
of one more than the quotient of each by the coefficient at its place in the
second frame and an offset. A coefficient of the second frame that is below
0 counts as 0.

The quotients compute over ℚ, so the kernel has those of a record's frames.
A theorem about a record has a theorem for the logarithm of each, which
LeanCert places between two rationals by interval arithmetic that the kernel
checks, and `modifiedKullbackLeibler_within` compares the sums of those
with the expected value. The definition is the feature's only where the
library gives a result: it gives none where a coefficient above 0 has a
coefficient of the second frame and an offset that are both 0.
-/

namespace XtractSpec

/-!
## The modified Kullback-Leibler divergence
-/

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- For each coefficient of the first frame that is above 0, one more than its quotient by the
coefficient at its place in the second frame, taken as 0 where it is below 0, and the
offset. -/
def risingRatios (offset : α) (xs : List α) : List α :=
  (((xs.take (xs.length / 2)).zip (xs.drop (xs.length / 2))).filter fun p => 0 < p.1).map
    fun p => 1 + p.1 / (max p.2 0 + offset)

end Ordered

/-- The sum of the logarithms of those. -/
noncomputable def modifiedKullbackLeibler (offset : ℝ) (xs : List ℝ) : ℝ :=
  ((risingRatios offset xs).map Real.log).sum

/-- The range that `src/features.json` states for the result, for an offset of 0 or more. -/
theorem modifiedKullbackLeibler_nonneg {offset : ℝ} (h : 0 ≤ offset) (xs : List ℝ) :
    0 ≤ modifiedKullbackLeibler offset xs := by
  apply List.sum_nonneg
  intro term member
  obtain ⟨ratio, hratio, rfl⟩ := List.mem_map.mp member
  obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hratio
  have above : 0 < p.1 := by simpa using (List.mem_filter.mp hp).2
  have denominator : 0 ≤ max p.2 0 + offset := add_nonneg (le_max_right _ _) h
  exact Real.log_nonneg (le_add_of_nonneg_right (div_nonneg above.le denominator))

/-! ### Evaluation over ℚ -/

theorem risingRatios_cast (offset : ℚ) (xs : List ℚ) :
    risingRatios (offset : ℝ) (xs.map (↑)) = (risingRatios offset xs).map (↑) := by
  simp only [risingRatios, List.length_map, ← List.map_take, ← List.map_drop, List.zip_map,
    List.filter_map, List.map_map]
  have kept : ((fun p : ℝ × ℝ => decide (0 < p.1)) ∘ Prod.map ((↑) : ℚ → ℝ) (↑)) =
      fun p : ℚ × ℚ => decide (0 < p.1) := by
    funext p
    simp
  rw [kept]
  apply List.map_congr_left
  intro p _
  simp

/-- The divergence is within a bound of an expected value when the sum of the bounds of the
logarithms of the ratios is. -/
theorem modifiedKullbackLeibler_within {xs ratios : List ℚ} {bounds : List (ℚ × ℚ)}
    {offset d ε : ℚ} (hr : risingRatios offset xs = ratios)
    (h : List.Forall₂ (fun (q : ℚ) (b : ℚ × ℚ) => Between (Real.log (q : ℝ)) b) ratios bounds)
    (hd : d - ε ≤ (Bounds.sum bounds).1 ∧ (Bounds.sum bounds).2 ≤ d + ε) :
    |modifiedKullbackLeibler (offset : ℝ) (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  unfold modifiedKullbackLeibler
  rw [risingRatios_cast, hr, List.map_map]
  apply within_of_bounds (between_sum _) hd
  rw [List.forall₂_map_left_iff]
  exact h

end XtractSpec
