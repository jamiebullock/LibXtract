/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Interval

/-!
# Divergences of two frames

The definitions in `src/features.json` of `modified_kullback_leibler` and of
`itakura_saito_divergence`. Each takes two frames of coefficients and sums a
term for each place.

The term of the modified Kullback-Leibler divergence, for a coefficient of
the first frame that is above 0, is the logarithm of one more than its
quotient by the coefficient at its place in the second frame and an offset. A
coefficient of the second frame that is below 0 counts as 0. The definition
is the feature's only where the library gives a result: it gives none where
a coefficient above 0 has a coefficient of the second frame and an offset
that are both 0.

The term of the Itakura-Saito divergence is the quotient of the two
coefficients, less its logarithm and less 1. The definition is the feature's
only where the library gives a result, which is where every coefficient of
both frames is above 0.

The quotients compute over ℚ, so the kernel has those of a record's frames.
A theorem about a record has a theorem for the logarithm of each, which
LeanCert places between two rationals by interval arithmetic that the kernel
checks, and a lemma of the feature takes those to the bounds of the sum,
which the kernel compares with the expected value.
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

/-!
## The Itakura-Saito divergence
-/

/-- The quotient of each coefficient of the first frame by the coefficient at its place in the
second. -/
def frameRatios {α : Type*} [Field α] (xs : List α) : List α :=
  ((xs.take (xs.length / 2)).zip (xs.drop (xs.length / 2))).map fun p => p.1 / p.2

/-- The sum over those quotients of each less its logarithm and less 1. -/
noncomputable def itakuraSaitoDivergence (xs : List ℝ) : ℝ :=
  ((frameRatios xs).map fun r => r - Real.log r - 1).sum

/-- The range that `src/features.json` states for the result, for coefficients above 0, which
is where the library gives a result. -/
theorem itakuraSaitoDivergence_nonneg {xs : List ℝ} (h : ∀ x ∈ xs, 0 < x) :
    0 ≤ itakuraSaitoDivergence xs := by
  apply List.sum_nonneg
  intro term member
  obtain ⟨ratio, hratio, rfl⟩ := List.mem_map.mp member
  obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hratio
  have current : 0 < p.1 := h p.1 (List.mem_of_mem_take (List.of_mem_zip hp).1)
  have previous : 0 < p.2 := h p.2 (List.mem_of_mem_drop (List.of_mem_zip hp).2)
  have := Real.log_le_sub_one_of_pos (div_pos current previous)
  linarith

/-! ### Evaluation over ℚ -/

theorem frameRatios_cast (xs : List ℚ) :
    frameRatios (xs.map (↑) : List ℝ) = (frameRatios xs).map (↑) := by
  simp only [frameRatios, List.length_map, ← List.map_take, ← List.map_drop, List.zip_map,
    List.map_map]
  apply List.map_congr_left
  intro p _
  simp

/-- The sum of each quotient less its logarithm and less 1 is between the sum of the bounds of
those terms. -/
theorem between_ratio_terms {ratios : List ℚ} {bounds : List (ℚ × ℚ)}
    (h : List.Forall₂ (fun (q : ℚ) (b : ℚ × ℚ) => Between (Real.log (q : ℝ)) b) ratios bounds) :
    Between ((ratios.map fun (q : ℚ) => (q : ℝ) - Real.log (q : ℝ) - 1).sum)
      (Bounds.sum ((ratios.zip bounds).map fun t => Bounds.sub (Bounds.exactly (t.1 - 1)) t.2)) := by
  induction h with
  | nil => simp [Between, Bounds.sum]
  | @cons q b _ _ head _ ih =>
    have term : Between ((q : ℝ) - Real.log (q : ℝ) - 1) (Bounds.sub (Bounds.exactly (q - 1)) b) := by
      have := between_sub (between_exactly (q - 1)) head
      have same : ((q - 1 : ℚ) : ℝ) - Real.log (q : ℝ) = (q : ℝ) - Real.log (q : ℝ) - 1 := by
        push_cast
        ring
      rwa [same] at this
    exact between_add term ih

/-- The divergence is within a bound of an expected value when the sum of the bounds of its
terms is. -/
theorem itakuraSaitoDivergence_within {xs ratios : List ℚ} {bounds : List (ℚ × ℚ)} {d ε : ℚ}
    (hr : frameRatios xs = ratios)
    (h : List.Forall₂ (fun (q : ℚ) (b : ℚ × ℚ) => Between (Real.log (q : ℝ)) b) ratios bounds)
    (hd : d - ε ≤
        (Bounds.sum ((ratios.zip bounds).map fun t => Bounds.sub (Bounds.exactly (t.1 - 1)) t.2)).1 ∧
      (Bounds.sum ((ratios.zip bounds).map fun t => Bounds.sub (Bounds.exactly (t.1 - 1)) t.2)).2 ≤
        d + ε) :
    |itakuraSaitoDivergence (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  unfold itakuraSaitoDivergence
  rw [frameRatios_cast, hr, List.map_map]
  exact within_of_bounds (between_ratio_terms h) hd

end XtractSpec
