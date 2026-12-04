/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Interval
import XtractSpec.LogarithmBounds

/-!
# Divergences of two frames

The definitions in `src/features.json` of `modified_kullback_leibler`, of
`itakura_saito_divergence` and of `kullback_leibler_divergence`. Each takes
two frames of coefficients and sums a term for each place.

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

The Kullback-Leibler divergence takes each frame as shares of its sum, a
coefficient below 0 counted as 0. Its term, for a place where the first
frame is above 0, is the share of the first frame times the logarithm of
that share over the share of the second. The definition is the feature's
only where the library gives a result, which is where the first frame has a
coefficient above 0 and the second frame has one wherever the first does.

The quotients compute over ℚ, so the kernel has those of a record's frames.
A theorem about a record of the Kullback-Leibler divergence has a theorem for
the logarithm of each, which the kernel places between two rationals by the
bounds of `LogarithmBounds.lean`, and a lemma of the feature takes those to
the bounds of the sum, which the kernel compares with the expected value. The
logarithms of the other two divergences sum to the logarithm of the product
of their arguments, which the kernel takes, and a record has one theorem for
that logarithm.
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

/-- The logarithms of rationals above 0, as reals, sum to the logarithm of their product. -/
theorem sum_log_cast {ratios : List ℚ} {product : ℚ} (positive : ∀ r ∈ ratios, 0 < r)
    (hp : ratios.prod = product) :
    ((ratios.map ((↑) : ℚ → ℝ)).map Real.log).sum = Real.log (product : ℝ) := by
  rw [List.map_map, ← hp, ← sum_log_eq_log_prod positive]
  rfl

/-- The divergence is within a bound of an expected value when the bounds of the logarithm of
the product of the ratios are: the logarithms of the ratios sum to that logarithm. -/
theorem modifiedKullbackLeibler_within {xs : List ℚ} {bounds : ℚ × ℚ} {offset product d ε : ℚ}
    (positive : ∀ r ∈ risingRatios offset xs, 0 < r)
    (hp : (risingRatios offset xs).prod = product)
    (h : Between (Real.log (product : ℝ)) bounds)
    (hd : d - ε ≤ bounds.1 ∧ bounds.2 ≤ d + ε) :
    |modifiedKullbackLeibler (offset : ℝ) (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  unfold modifiedKullbackLeibler
  rw [risingRatios_cast, sum_log_cast positive hp]
  exact within_of_bounds h hd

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

/-- The divergence is within a bound of an expected value when the sum of the quotients each
less 1, less the bounds of the logarithm of the product of the quotients, is: the logarithms of
the quotients sum to that logarithm. -/
theorem itakuraSaitoDivergence_within {xs : List ℚ} {bounds : ℚ × ℚ} {product excess d ε : ℚ}
    (positive : ∀ r ∈ frameRatios xs, 0 < r)
    (hp : (frameRatios xs).prod = product)
    (he : ((frameRatios xs).map (· - 1)).sum = excess)
    (h : Between (Real.log (product : ℝ)) bounds)
    (hd : d - ε ≤ (Bounds.sub (Bounds.exactly excess) bounds).1 ∧
      (Bounds.sub (Bounds.exactly excess) bounds).2 ≤ d + ε) :
    |itakuraSaitoDivergence (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  have split : ∀ l : List ℝ, (l.map fun r => r - Real.log r - 1).sum =
      (l.map (· - 1)).sum - (l.map Real.log).sum := by
    intro l
    induction l with
    | nil => simp
    | cons x rest ih =>
      simp only [List.map_cons, List.sum_cons, ih]
      ring
  have excess_cast : (((frameRatios xs).map ((↑) : ℚ → ℝ)).map (· - 1)).sum = (excess : ℝ) := by
    rw [← he, Rat.cast_list_sum, List.map_map, List.map_map]
    refine congrArg List.sum (List.map_congr_left fun r _ => ?_)
    simp
  unfold itakuraSaitoDivergence
  rw [frameRatios_cast, split, excess_cast, sum_log_cast positive hp]
  exact within_of_bounds (between_sub (between_exactly excess) h) hd

/-!
## The Kullback-Leibler divergence
-/

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- Each coefficient of the first frame with the coefficient at its place in the second, a
coefficient below 0 counted as 0. -/
def framePairs (xs : List α) : List (α × α) :=
  ((xs.take (xs.length / 2)).zip (xs.drop (xs.length / 2))).map fun p => (max p.1 0, max p.2 0)

/-- For each place where the first frame is above 0: the share that its coefficient has of
the sum of its frame, and that share over the share that the coefficient of the second frame
has of the sum of its own. -/
def shareTerms (xs : List α) : List (α × α) :=
  ((framePairs xs).filter fun p => 0 < p.1).map fun p =>
    (p.1 / ((framePairs xs).map Prod.fst).sum,
      p.1 / ((framePairs xs).map Prod.fst).sum / (p.2 / ((framePairs xs).map Prod.snd).sum))

end Ordered

/-- The sum over those places of the share times the logarithm of the quotient of the two
shares. -/
noncomputable def kullbackLeiblerDivergence (xs : List ℝ) : ℝ :=
  ((shareTerms xs).map fun t => t.1 * Real.log t.2).sum

/-! ### Evaluation over ℚ -/

theorem framePairs_cast (xs : List ℚ) :
    framePairs (xs.map (↑) : List ℝ) = (framePairs xs).map fun p => ((p.1 : ℝ), (p.2 : ℝ)) := by
  simp only [framePairs, List.length_map, ← List.map_take, ← List.map_drop, List.zip_map,
    List.map_map]
  apply List.map_congr_left
  intro p _
  simp

theorem shareTerms_cast (xs : List ℚ) :
    shareTerms (xs.map (↑) : List ℝ) = (shareTerms xs).map fun t => ((t.1 : ℝ), (t.2 : ℝ)) := by
  have firsts : ((framePairs xs).map fun p => ((p.1 : ℝ), (p.2 : ℝ))).map Prod.fst =
      ((framePairs xs).map Prod.fst).map (↑) := by
    simp [List.map_map, Function.comp_def]
  have seconds : ((framePairs xs).map fun p => ((p.1 : ℝ), (p.2 : ℝ))).map Prod.snd =
      ((framePairs xs).map Prod.snd).map (↑) := by
    simp [List.map_map, Function.comp_def]
  simp only [shareTerms, framePairs_cast, firsts, seconds, List.filter_map, List.map_map]
  have kept : ((fun p : ℝ × ℝ => decide (0 < p.1)) ∘ fun p : ℚ × ℚ => ((p.1 : ℝ), (p.2 : ℝ))) =
      fun p : ℚ × ℚ => decide (0 < p.1) := by
    funext p
    simp
  rw [kept]
  apply List.map_congr_left
  intro p _
  simp

/-! ### Range -/

/-- A sum of shares times logarithms of quotients of shares is at least the sum of the first
shares less the sum of the second. -/
theorem sum_share_log_ge (current previous : ℝ) (hc : 0 < current) (hp : 0 < previous) :
    ∀ pairs : List (ℝ × ℝ), (∀ p ∈ pairs, 0 ≤ p.1 ∧ 0 ≤ p.2 ∧ (0 < p.1 → 0 < p.2)) →
      (pairs.map Prod.fst).sum / current - (pairs.map Prod.snd).sum / previous ≤
        (((pairs.filter fun p => 0 < p.1).map fun p =>
          (p.1 / current, p.1 / current / (p.2 / previous))).map fun t => t.1 * Real.log t.2).sum
  | [], _ => by simp
  | p :: rest, h => by
    have ih := sum_share_log_ge current previous hc hp rest
      fun q hq => h q (List.mem_cons_of_mem _ hq)
    obtain ⟨first, second, positive⟩ := h p (by simp)
    simp only [List.map_cons, List.sum_cons, List.filter_cons]
    by_cases above : 0 < p.1
    · simp only [above, decide_true, ↓reduceIte, List.map_cons, List.sum_cons]
      have share : 0 < p.1 / current := div_pos above hc
      have other : 0 < p.2 / previous := div_pos (positive above) hp
      have bound := Real.log_le_sub_one_of_pos (div_pos other share)
      have turned : Real.log (p.1 / current / (p.2 / previous)) =
          -Real.log (p.2 / previous / (p.1 / current)) := by
        rw [← Real.log_inv, inv_div]
      have term : p.1 / current - p.2 / previous ≤
          p.1 / current * Real.log (p.1 / current / (p.2 / previous)) := by
        rw [turned]
        have scaled := mul_le_mul_of_nonneg_left bound share.le
        have cancel : p.1 / current * (p.2 / previous / (p.1 / current) - 1) =
            p.2 / previous - p.1 / current := by
          field_simp
        nlinarith
      have split : (p.1 + (rest.map Prod.fst).sum) / current -
          (p.2 + (rest.map Prod.snd).sum) / previous =
          (p.1 / current - p.2 / previous) +
            ((rest.map Prod.fst).sum / current - (rest.map Prod.snd).sum / previous) := by
        ring
      rw [split]
      linarith
    · have zero : p.1 = 0 := le_antisymm (not_lt.mp above) first
      simp only [above, decide_false, Bool.false_eq_true, ↓reduceIte]
      have drop : (p.1 + (rest.map Prod.fst).sum) / current -
          (p.2 + (rest.map Prod.snd).sum) / previous ≤
          (rest.map Prod.fst).sum / current - (rest.map Prod.snd).sum / previous := by
        rw [zero, zero_add, add_div]
        have : 0 ≤ p.2 / previous := div_nonneg second hp.le
        linarith
      linarith

/-- The range that `src/features.json` states for the result, where the first frame has a
coefficient above 0 and the second frame has one wherever the first does, which is where the
library gives a result. -/
theorem kullbackLeiblerDivergence_nonneg {xs : List ℝ}
    (current : 0 < ((framePairs xs).map Prod.fst).sum)
    (covered : ∀ p ∈ framePairs xs, 0 < p.1 → 0 < p.2) : 0 ≤ kullbackLeiblerDivergence xs := by
  have nonneg : ∀ p ∈ framePairs xs, 0 ≤ p.1 ∧ 0 ≤ p.2 := by
    intro p hp
    obtain ⟨q, _, rfl⟩ := List.mem_map.mp hp
    exact ⟨le_max_right _ _, le_max_right _ _⟩
  have previous : 0 < ((framePairs xs).map Prod.snd).sum := by
    have some : ((framePairs xs).map fun _ => (0 : ℝ)).sum < ((framePairs xs).map Prod.fst).sum := by
      simpa using current
    obtain ⟨p, hp, above⟩ := List.exists_lt_of_sum_lt (fun _ => (0 : ℝ)) Prod.fst some
    have second := covered p hp above
    have most : p.2 ≤ ((framePairs xs).map Prod.snd).sum :=
      List.single_le_sum (fun x hx => by
        obtain ⟨q, hq, rfl⟩ := List.mem_map.mp hx
        exact (nonneg q hq).2) p.2 (List.mem_map.mpr ⟨p, hp, rfl⟩)
    linarith
  have bound := sum_share_log_ge _ _ current previous (framePairs xs)
    fun p hp => ⟨(nonneg p hp).1, (nonneg p hp).2, covered p hp⟩
  rw [div_self current.ne', div_self previous.ne', sub_self] at bound
  exact bound

/-! ### The bounds of the divergence -/

/-- The divergence is within a bound of an expected value when the sum of the bounds of its
terms is. -/
theorem kullbackLeiblerDivergence_within {xs : List ℚ} {terms : List (ℚ × ℚ)}
    {bounds : List (ℚ × ℚ)} {d ε : ℚ} (ht : shareTerms xs = terms)
    (h : List.Forall₂ (fun (t : ℚ × ℚ) (b : ℚ × ℚ) => Between (Real.log (t.2 : ℝ)) b) terms
      bounds)
    (hd : d - ε ≤
        (Bounds.sum ((terms.zip bounds).map fun t => Bounds.mul (Bounds.exactly t.1.1) t.2)).1 ∧
      (Bounds.sum ((terms.zip bounds).map fun t => Bounds.mul (Bounds.exactly t.1.1) t.2)).2 ≤
        d + ε) :
    |kullbackLeiblerDivergence (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  unfold kullbackLeiblerDivergence
  rw [shareTerms_cast, ht, List.map_map]
  exact within_of_bounds (between_weighted_logs h) hd

/-!
## The level law

The level of the data moves both frames and the offset, which leaves every ratio and every
share.
-/

theorem frames_scale (xs : List ℝ) (level : ℝ) :
    ((xs.map (level * ·)).take ((xs.map (level * ·)).length / 2)).zip
        ((xs.map (level * ·)).drop ((xs.map (level * ·)).length / 2)) =
      ((xs.take (xs.length / 2)).zip (xs.drop (xs.length / 2))).map
        (Prod.map (level * ·) (level * ·)) := by
  rw [List.length_map, ← List.map_take, ← List.map_drop, List.zip_map]

/-- `level`: unit, for the values and the offset together. -/
theorem modifiedKullbackLeibler_level (offset : ℝ) (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    modifiedKullbackLeibler (level * offset) (xs.map (level * ·)) =
      modifiedKullbackLeibler offset xs := by
  have ratios : risingRatios (level * offset) (xs.map (level * ·)) = risingRatios offset xs := by
    unfold risingRatios
    rw [frames_scale, List.filter_map, List.map_map]
    have kept : ((fun p : ℝ × ℝ => decide (0 < p.1)) ∘ Prod.map (level * ·) (level * ·)) =
        fun p => decide (0 < p.1) := by
      funext p
      simp only [Function.comp_apply, Prod.map_fst, mul_pos_iff_of_pos_left h]
    rw [kept]
    apply List.map_congr_left
    intro p _
    simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd]
    rw [show max (level * p.2) 0 + level * offset = level * (max p.2 0 + offset) by
      rw [mul_add, mul_max_of_nonneg _ _ h.le, mul_zero], mul_div_mul_left _ _ h.ne']
  unfold modifiedKullbackLeibler
  rw [ratios]

/-- `level`: unit. -/
theorem itakuraSaitoDivergence_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    itakuraSaitoDivergence (xs.map (level * ·)) = itakuraSaitoDivergence xs := by
  have ratios : frameRatios (xs.map (level * ·)) = frameRatios xs := by
    unfold frameRatios
    rw [frames_scale, List.map_map]
    apply List.map_congr_left
    intro p _
    simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd]
    exact mul_div_mul_left _ _ h.ne'
  unfold itakuraSaitoDivergence
  rw [ratios]

theorem framePairs_scale (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    framePairs (xs.map (level * ·)) = (framePairs xs).map (Prod.map (level * ·) (level * ·)) := by
  unfold framePairs
  rw [frames_scale, List.map_map, List.map_map]
  apply List.map_congr_left
  intro p _
  simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd, Prod.map_apply,
    mul_max_of_nonneg _ _ h.le, mul_zero]

/-- `level`: unit. -/
theorem kullbackLeiblerDivergence_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    kullbackLeiblerDivergence (xs.map (level * ·)) = kullbackLeiblerDivergence xs := by
  have firsts : ((framePairs xs).map (Prod.map (level * ·) (level * ·))).map Prod.fst =
      ((framePairs xs).map Prod.fst).map (level * ·) := by
    rw [List.map_map, List.map_map]
    rfl
  have seconds : ((framePairs xs).map (Prod.map (level * ·) (level * ·))).map Prod.snd =
      ((framePairs xs).map Prod.snd).map (level * ·) := by
    rw [List.map_map, List.map_map]
    rfl
  have terms : shareTerms (xs.map (level * ·)) = shareTerms xs := by
    have kept : ((fun p : ℝ × ℝ => decide (0 < p.1)) ∘ Prod.map (level * ·) (level * ·)) =
        fun p => decide (0 < p.1) := by
      funext p
      simp only [Function.comp_apply, Prod.map_fst, mul_pos_iff_of_pos_left h]
    unfold shareTerms
    rw [framePairs_scale xs h, firsts, seconds, List.sum_map_mul_left, List.sum_map_mul_left,
      List.map_id', List.map_id', List.filter_map, kept, List.map_map]
    apply List.map_congr_left
    intro p _
    simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd, mul_div_mul_left _ _ h.ne']
  unfold kullbackLeiblerDivergence
  rw [terms]

end XtractSpec
