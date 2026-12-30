/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Subframes

/-!
# Norms

The definitions in `src/features.json` of `lnorm` and `flux`. The norm is
stated over ℝ for any order. At an order of 2 it is the square root of a sum
of squares, which is stated over any ordered field and computes over ℚ, and
a certificate places that root by comparing squares. The flux of two frames
is the norm of their differences.

At an infinite order the norm is the largest magnitude, which is the limit of
the norm as the order grows.

A filter is given by its number: 0 selects every value, 1 the values above
zero and any other the values below zero. The library refuses a number above
2. The norm of no values is zero here, and the library gives no result when
the filter selects none.
-/

namespace XtractSpec

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The values that the filter of the number given selects. -/
def selected (filter : ℕ) (xs : List α) : List α :=
  match filter with
  | 0 => xs
  | 1 => xs.filter fun x => decide (0 < x)
  | _ => xs.filter fun x => decide (x < 0)

/-- The sum of the squares of the values that the filter selects. -/
def selectedSquares (xs : List α) (filter : ℕ) : α :=
  ((selected filter xs).map fun x => x ^ 2).sum

/-- The sum of the magnitudes of the values that the filter selects. -/
def selectedMagnitudes (xs : List α) (filter : ℕ) : α :=
  ((selected filter xs).map fun x => |x|).sum

/-- The largest of the magnitudes of the values that the filter selects, and 0 when it selects
none: the norm at an infinite order. -/
def selectedLargest (xs : List α) (filter : ℕ) : α :=
  ((selected filter xs).map fun x => |x|).foldr max 0

end Ordered

/-- The norm of the values that the filter selects: the sum of the powers `p` of their
magnitudes, to the power `1 / p`, where `p` is the order given when it is above zero and 2 when
it is not. -/
noncomputable def lnorm (xs : List ℝ) (order : ℝ) (filter : ℕ) : ℝ :=
  ((selected filter xs).map fun x => |x| ^ (if 0 < order then order else 2)).sum ^
    (1 / (if 0 < order then order else 2))

/-- The flux of two frames: the norm of the differences of each value of the first frame from
the value at its place in the second. -/
noncomputable def flux (xs : List ℝ) (order : ℝ) (filter : ℕ) : ℝ :=
  lnorm (differenceVector xs) order filter

/-- At an order of 2 the norm is the square root of the sum of the squares. -/
theorem lnorm_two (xs : List ℝ) (filter : ℕ) :
    lnorm xs 2 filter = Real.sqrt (selectedSquares xs filter) := by
  have squares : (fun x : ℝ => |x| ^ (2 : ℝ)) = fun x => x ^ 2 := by
    funext x
    rw [Real.rpow_two, sq_abs]
  unfold lnorm selectedSquares
  simp only [show (0 : ℝ) < 2 by norm_num, ↓reduceIte, squares]
  rw [Real.sqrt_eq_rpow]

/-- At an order of 1 the norm is the sum of the magnitudes. -/
theorem lnorm_one (xs : List ℝ) (filter : ℕ) :
    lnorm xs 1 filter = selectedMagnitudes xs filter := by
  unfold lnorm selectedMagnitudes
  simp only [zero_lt_one, ↓reduceIte, Real.rpow_one, div_one]

/-! ## Evaluation over ℚ -/

theorem selected_cast (filter : ℕ) (xs : List ℚ) :
    selected filter (xs.map (↑) : List ℝ) = (selected filter xs).map (↑) := by
  have above : ((fun x : ℝ => decide (0 < x)) ∘ ((↑) : ℚ → ℝ)) = fun x : ℚ => decide (0 < x) := by
    funext x
    simp
  have below : ((fun x : ℝ => decide (x < 0)) ∘ ((↑) : ℚ → ℝ)) = fun x : ℚ => decide (x < 0) := by
    funext x
    simp
  unfold selected
  split
  · rfl
  · rw [List.filter_map, above]
  · rw [List.filter_map, below]

theorem selectedSquares_cast (xs : List ℚ) (filter : ℕ) :
    selectedSquares (xs.map (↑) : List ℝ) filter = ((selectedSquares xs filter : ℚ) : ℝ) := by
  simp [selectedSquares, selected_cast, List.map_map, Function.comp_def, Rat.cast_list_sum]

theorem selectedMagnitudes_cast (xs : List ℚ) (filter : ℕ) :
    selectedMagnitudes (xs.map (↑) : List ℝ) filter = ((selectedMagnitudes xs filter : ℚ) : ℝ) := by
  simp [selectedMagnitudes, selected_cast, List.map_map, Function.comp_def, Rat.cast_list_sum]

theorem lnorm_one_cast (xs : List ℚ) (filter : ℕ) :
    lnorm (xs.map (↑) : List ℝ) 1 filter = ((selectedMagnitudes xs filter : ℚ) : ℝ) := by
  rw [lnorm_one, selectedMagnitudes_cast]

theorem flux_one_cast (xs : List ℚ) (filter : ℕ) :
    flux (xs.map (↑) : List ℝ) 1 filter =
      ((selectedMagnitudes (differenceVector xs) filter : ℚ) : ℝ) := by
  unfold flux
  rw [differenceVector_cast, lnorm_one_cast]

theorem lnorm_two_eq_of_rat {qs : List ℚ} {filter : ℕ} {d : ℚ} (hd : 0 ≤ d)
    (hv : d ^ 2 = selectedSquares qs filter) :
    lnorm (qs.map (↑) : List ℝ) 2 filter = (d : ℝ) := by
  rw [lnorm_two]
  exact sqrt_eq_of_rat (selectedSquares_cast qs filter) hd hv

theorem lnorm_two_within_of_rat {qs : List ℚ} {filter : ℕ} {d ε : ℚ} (hε : 0 ≤ ε)
    (hd : 0 ≤ d - ε) (hlo : (d - ε) ^ 2 ≤ selectedSquares qs filter)
    (hhi : selectedSquares qs filter ≤ (d + ε) ^ 2) :
    |lnorm (qs.map (↑) : List ℝ) 2 filter - (d : ℝ)| ≤ (ε : ℝ) := by
  rw [lnorm_two]
  exact sqrt_within_of_rat (selectedSquares_cast qs filter) hε hd hlo hhi

theorem flux_two_eq_of_rat {qs : List ℚ} {filter : ℕ} {d : ℚ} (hd : 0 ≤ d)
    (hv : d ^ 2 = selectedSquares (differenceVector qs) filter) :
    flux (qs.map (↑) : List ℝ) 2 filter = (d : ℝ) := by
  unfold flux
  rw [differenceVector_cast]
  exact lnorm_two_eq_of_rat hd hv

theorem flux_two_within_of_rat {qs : List ℚ} {filter : ℕ} {d ε : ℚ} (hε : 0 ≤ ε)
    (hd : 0 ≤ d - ε) (hlo : (d - ε) ^ 2 ≤ selectedSquares (differenceVector qs) filter)
    (hhi : selectedSquares (differenceVector qs) filter ≤ (d + ε) ^ 2) :
    |flux (qs.map (↑) : List ℝ) 2 filter - (d : ℝ)| ≤ (ε : ℝ) := by
  unfold flux
  rw [differenceVector_cast]
  exact lnorm_two_within_of_rat hε hd hlo hhi

/-!
## Invariance

The laws that `invariance` states for each feature in `src/features.json`.
The order of the values does not matter to the norm with any filter. A
change of sign leaves the norm unchanged with the filter that selects every
value, and with either of the others it gives the norm that the other
gives. An offset leaves the flux unchanged with any filter, and a change of
sign or a swap of the frames does with the filter that selects every value:
each gives the opposite differences.
-/

theorem selected_perm {xs ys : List ℝ} (filter : ℕ) (h : xs.Perm ys) :
    (selected filter xs).Perm (selected filter ys) := by
  unfold selected
  split
  · exact h
  · exact h.filter _
  · exact h.filter _

/-- `order`: unchanged. -/
theorem lnorm_perm {xs ys : List ℝ} (order : ℝ) (filter : ℕ) (h : xs.Perm ys) :
    lnorm xs order filter = lnorm ys order filter := by
  unfold lnorm
  rw [((selected_perm filter h).map _).sum_eq]

/-- `reversal`: unchanged. -/
theorem lnorm_reverse (xs : List ℝ) (order : ℝ) (filter : ℕ) :
    lnorm xs.reverse order filter = lnorm xs order filter :=
  lnorm_perm order filter (List.reverse_perm xs)

/-- `sign`: unchanged when `default_arguments`: the filter that selects every value. -/
theorem lnorm_neg (xs : List ℝ) (order : ℝ) : lnorm (xs.map (-·)) order 0 = lnorm xs order 0 := by
  simp [lnorm, selected, List.map_map, Function.comp_def]

/-- The norm of the values above zero of the opposite series is the norm of the values below
zero of the series. -/
theorem lnorm_neg_above (xs : List ℝ) (order : ℝ) :
    lnorm (xs.map (-·)) order 1 = lnorm xs order 2 := by
  have below : ((fun x : ℝ => decide (0 < x)) ∘ fun x : ℝ => -x) = fun x : ℝ => decide (x < 0) := by
    funext x
    simp
  simp only [lnorm, selected, List.filter_map, below, List.map_map, Function.comp_def, abs_neg]

/-- `offset`: unchanged. -/
theorem flux_offset (xs : List ℝ) (c order : ℝ) (filter : ℕ) :
    flux (xs.map (· + c)) order filter = flux xs order filter := by
  rw [flux, differenceVector_offset, flux]

/-- `sign`: unchanged when `default_arguments`: the filter that selects every value. -/
theorem flux_neg (xs : List ℝ) (order : ℝ) : flux (xs.map (-·)) order 0 = flux xs order 0 := by
  rw [flux, differenceVector_neg, lnorm_neg, flux]

/-- `swap`: unchanged when `default_arguments`: the filter that selects every value. -/
theorem flux_swap {first second : List ℝ} (h : first.length = second.length) (order : ℝ) :
    flux (second ++ first) order 0 = flux (first ++ second) order 0 := by
  rw [flux, differenceVector_swap h, lnorm_neg, flux]

/-! ## The level law -/

theorem selected_scale (filter : ℕ) (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    selected filter (xs.map (level * ·)) = (selected filter xs).map (level * ·) := by
  have positive : ∀ x : ℝ, 0 < level * x ↔ 0 < x := fun x => mul_pos_iff_of_pos_left h
  have negative : ∀ x : ℝ, level * x < 0 ↔ x < 0 := fun x =>
    ⟨fun hx => neg_of_mul_neg_right hx h.le, fun hx => mul_neg_of_pos_of_neg h hx⟩
  rcases filter with _ | _ | filter
  · rfl
  · simp only [selected, List.filter_map, Function.comp_def, positive]
  · simp only [selected, List.filter_map, Function.comp_def, negative]

/-- `level`: unit. -/
theorem lnorm_level (xs : List ℝ) (order : ℝ) (filter : ℕ) {level : ℝ} (h : 0 < level) :
    lnorm (xs.map (level * ·)) order filter = level * lnorm xs order filter := by
  have power : 0 < (if 0 < order then order else 2) := by
    split_ifs with ho
    · exact ho
    · norm_num
  have terms : ((selected filter xs).map (level * ·)).map
      (fun x => |x| ^ (if 0 < order then order else 2)) =
      ((selected filter xs).map fun x => |x| ^ (if 0 < order then order else 2)).map
        (level ^ (if 0 < order then order else 2) * ·) := by
    rw [List.map_map, List.map_map]
    apply List.map_congr_left
    intro x _
    simp only [Function.comp_apply]
    rw [abs_mul, abs_of_pos h, Real.mul_rpow h.le (abs_nonneg x)]
  unfold lnorm
  rw [selected_scale filter xs h, terms, List.sum_map_mul_left, List.map_id',
    Real.mul_rpow (Real.rpow_nonneg h.le _) (List.sum_nonneg fun y hy => by
      obtain ⟨x, _, rfl⟩ := List.mem_map.mp hy
      exact Real.rpow_nonneg (abs_nonneg x) _),
    one_div, Real.rpow_rpow_inv h.le power.ne']

/-- `level`: unit. -/
theorem flux_level (xs : List ℝ) (order : ℝ) (filter : ℕ) {level : ℝ} (h : 0 < level) :
    flux (xs.map (level * ·)) order filter = level * flux xs order filter := by
  unfold flux
  rw [differenceVector_level, lnorm_level _ _ _ h]

/-!
## The infinite order

The norm of an order above zero is between the largest magnitude and that
magnitude times the count to the power of one over the order, which tends to
1 as the order grows.
-/

theorem le_foldr_max {ys : List ℝ} {y : ℝ} (h : y ∈ ys) : y ≤ ys.foldr max 0 := by
  induction ys with
  | nil => simp at h
  | cons a rest ih =>
    rcases List.mem_cons.mp h with rfl | mem
    · exact le_max_left _ _
    · exact (ih mem).trans (le_max_right _ _)

theorem foldr_max_nonneg (ys : List ℝ) : 0 ≤ ys.foldr max 0 := by
  induction ys with
  | nil => simp
  | cons a rest ih => exact ih.trans (le_max_right _ _)

theorem foldr_max_mem {ys : List ℝ} (hne : ys ≠ []) (h : ∀ y ∈ ys, 0 ≤ y) :
    ys.foldr max 0 ∈ ys := by
  induction ys with
  | nil => exact absurd rfl hne
  | cons a rest ih =>
    rcases eq_or_ne rest [] with rfl | restne
    · simp [max_eq_left (h a (by simp))]
    · have inner := ih restne fun y hy => h y (List.mem_cons_of_mem _ hy)
      rw [List.foldr_cons]
      rcases max_choice a (rest.foldr max 0) with left | right
      · rw [left]
        exact List.mem_cons_self
      · rw [right]
        exact List.mem_cons_of_mem _ inner

/-- The root of the sum of the powers of values at or above zero is at least the largest of
them. -/
theorem foldr_max_le_root {ys : List ℝ} (h : ∀ y ∈ ys, 0 ≤ y) {p : ℝ} (hp : 0 < p) :
    ys.foldr max 0 ≤ (ys.map (· ^ p)).sum ^ (1 / p) := by
  have powers : ∀ z ∈ ys.map (· ^ p), 0 ≤ z := by
    intro z hz
    obtain ⟨y, hy, rfl⟩ := List.mem_map.mp hz
    exact Real.rpow_nonneg (h y hy) _
  have lower : (ys.foldr max 0) ^ p ≤ (ys.map (· ^ p)).sum := by
    rcases eq_or_ne ys [] with rfl | hne
    · simp [Real.zero_rpow hp.ne']
    · exact List.single_le_sum powers _ (List.mem_map.mpr ⟨_, foldr_max_mem hne h, rfl⟩)
  calc ys.foldr max 0 = ((ys.foldr max 0) ^ p) ^ (1 / p) := by
        rw [one_div, Real.rpow_rpow_inv (foldr_max_nonneg ys) hp.ne']
    _ ≤ (ys.map (· ^ p)).sum ^ (1 / p) :=
        Real.rpow_le_rpow (Real.rpow_nonneg (foldr_max_nonneg ys) _) lower (by positivity)

/-- The root of the sum of the powers of values at or above zero is at most the largest of them
times the count to the power of one over the order. -/
theorem root_le_foldr_max {ys : List ℝ} (h : ∀ y ∈ ys, 0 ≤ y) {p : ℝ} (hp : 0 < p) :
    (ys.map (· ^ p)).sum ^ (1 / p) ≤ (ys.length : ℝ) ^ (1 / p) * ys.foldr max 0 := by
  have powers : ∀ z ∈ ys.map (· ^ p), 0 ≤ z := by
    intro z hz
    obtain ⟨y, hy, rfl⟩ := List.mem_map.mp hz
    exact Real.rpow_nonneg (h y hy) _
  have upper : (ys.map (· ^ p)).sum ≤ (ys.length : ℝ) * (ys.foldr max 0) ^ p := by
    have each : ∀ z ∈ ys.map (· ^ p), z ≤ (ys.foldr max 0) ^ p := by
      intro z hz
      obtain ⟨y, hy, rfl⟩ := List.mem_map.mp hz
      exact Real.rpow_le_rpow (h y hy) (le_foldr_max hy) hp.le
    simpa using List.sum_le_length_nsmul _ _ each
  calc (ys.map (· ^ p)).sum ^ (1 / p)
      ≤ ((ys.length : ℝ) * (ys.foldr max 0) ^ p) ^ (1 / p) :=
        Real.rpow_le_rpow (List.sum_nonneg powers) upper (by positivity)
    _ = (ys.length : ℝ) ^ (1 / p) * ys.foldr max 0 := by
        rw [Real.mul_rpow (Nat.cast_nonneg _) (Real.rpow_nonneg (foldr_max_nonneg ys) _), one_div,
          Real.rpow_rpow_inv (foldr_max_nonneg ys) hp.ne']

/-- The norm tends to the largest magnitude as the order grows. -/
theorem lnorm_tendsto_selectedLargest (xs : List ℝ) (filter : ℕ) :
    Filter.Tendsto (fun order => lnorm xs order filter) Filter.atTop
      (nhds (selectedLargest xs filter)) := by
  set ys := (selected filter xs).map fun x => |x| with ysdef
  have nonneg : ∀ y ∈ ys, 0 ≤ y := by
    intro y hy
    obtain ⟨x, _, rfl⟩ := List.mem_map.mp hy
    exact abs_nonneg x
  have form : ∀ order : ℝ, 0 < order →
      lnorm xs order filter = (ys.map (· ^ order)).sum ^ (1 / order) := by
    intro order ho
    simp only [lnorm, ho, ↓reduceIte, ysdef, List.map_map, Function.comp_def]
  have count : Filter.Tendsto (fun order : ℝ => (ys.length : ℝ) ^ (1 / order) * ys.foldr max 0)
      Filter.atTop (nhds (ys.foldr max 0)) := by
    rcases eq_or_ne ys [] with empty | hne
    · simp [empty]
    · have positive : (0 : ℝ) < ys.length := by
        exact_mod_cast List.length_pos_iff.mpr hne
      have root : Filter.Tendsto (fun order : ℝ => (ys.length : ℝ) ^ (1 / order)) Filter.atTop
          (nhds ((ys.length : ℝ) ^ (0 : ℝ))) :=
        tendsto_const_nhds.rpow (tendsto_const_nhds.div_atTop Filter.tendsto_id)
          (Or.inl positive.ne')
      simpa using root.mul_const (ys.foldr max 0)
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds count ?_ ?_
  · filter_upwards [Filter.eventually_gt_atTop (0 : ℝ)] with order ho
    rw [form order ho]
    exact foldr_max_le_root nonneg ho
  · filter_upwards [Filter.eventually_gt_atTop (0 : ℝ)] with order ho
    rw [form order ho]
    exact root_le_foldr_max nonneg ho

end XtractSpec
