/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib

/-!
# Statistics of a series

The definitions in `src/features.json` of `mean`, `variance`,
`standard_deviation`, `average_deviation`, `skewness`, `kurtosis`, `sum`,
`rms_amplitude`, `highest_value`, `lowest_value`, `nonzero_count`, `zcr` and
`crest`. A definition without a
square root is stated over any field: over ℝ it is the specification, and
over ℚ it computes, which gives its value at a series of doubles exactly.

A definition is the feature's only where the feature gives a result. Lean's
division by zero is zero and its square root of a negative number is zero, so
`mean` of no values, `variance` of one value and `standardDeviation` of a
negative variance are all zero here, and the library refuses each of them.
`highestValue` of no values is zero, as is `lowestValue` when no value is
above the threshold, where the library gives no result. `crest` of a mean of
zero is one, where the library gives no result, and the library refuses a
maximum or a mean below zero.
-/

namespace XtractSpec

section Field

variable {α : Type*} [Field α]

/-- The sum of the values over their count. -/
def mean (xs : List α) : α :=
  xs.sum / (xs.length : α)

/-- The sum of the squared differences from the mean, over the count less one. -/
def variance (xs : List α) : α :=
  (xs.map fun x => (x - mean xs) ^ 2).sum / ((xs.length : α) - 1)

/-- The sum of the values. -/
def sum (xs : List α) : α :=
  xs.sum

/-- The sum of the squares of the values over their count. -/
def meanSquare (xs : List α) : α :=
  (xs.map fun x => x ^ 2).sum / (xs.length : α)

/-- The mean of the cubes of the differences from the mean, each over the standard deviation
given, `s`. -/
def skewness (xs : List α) (s : α) : α :=
  (xs.map fun x => ((x - mean xs) / s) ^ 3).sum / (xs.length : α)

/-- The mean of the fourth powers of the differences from the mean, each over the standard
deviation given, `s`, less 3. -/
def kurtosis (xs : List α) (s : α) : α :=
  (xs.map fun x => ((x - mean xs) / s) ^ 4).sum / (xs.length : α) - 3

/-- The count of the values that are not zero. -/
def nonzeroCount [DecidableEq α] (xs : List α) : α :=
  ((xs.filter fun x => x ≠ 0).length : α)

end Field

section Ordered

variable {α : Type*} [Field α] [LinearOrder α] [IsStrictOrderedRing α]

/-- The sum of the distances from the mean over the count. -/
def averageDeviation (xs : List α) : α :=
  (xs.map fun x => |x - mean xs|).sum / (xs.length : α)

/-- The largest value. -/
def highestValue : List α → α
  | [] => 0
  | x :: rest => rest.foldl max x

/-- The smallest of the values above the threshold given, `t`. -/
def lowestValue (xs : List α) (t : α) : α :=
  match xs.filter fun x => t < x with
  | [] => 0
  | x :: rest => rest.foldl min x

/-- The count of the neighbouring pairs of opposite sign. -/
def signChanges : List α → ℕ
  | x :: y :: rest => (if x * y < 0 then 1 else 0) + signChanges (y :: rest)
  | _ => 0

/-- The count of the changes of sign among the values that are not zero, over the count of all
the values. -/
def zcr (xs : List α) : α :=
  (signChanges (xs.filter fun x => x ≠ 0) : α) / (xs.length : α)

/-- The maximum given over the mean given, and one where that is below one. -/
def crest (maximum μ : α) : α :=
  max (maximum / μ) 1

end Ordered

/-- The square root of the variance given. -/
noncomputable def standardDeviation (v : ℝ) : ℝ :=
  Real.sqrt v

/-- The square root of the mean of the squares. -/
noncomputable def rmsAmplitude (xs : List ℝ) : ℝ :=
  Real.sqrt (meanSquare xs)

/-! ## Evaluation over ℚ -/

theorem mean_cast (xs : List ℚ) : mean (xs.map (↑) : List ℝ) = ((mean xs : ℚ) : ℝ) := by
  simp [mean]

theorem variance_cast (xs : List ℚ) :
    variance (xs.map (↑) : List ℝ) = ((variance xs : ℚ) : ℝ) := by
  simp [variance, mean_cast, List.map_map, Function.comp_def]

theorem sum_cast (xs : List ℚ) : sum (xs.map (↑) : List ℝ) = ((sum xs : ℚ) : ℝ) := by
  simp [sum]

theorem meanSquare_cast (xs : List ℚ) :
    meanSquare (xs.map (↑) : List ℝ) = ((meanSquare xs : ℚ) : ℝ) := by
  simp [meanSquare, List.map_map, Function.comp_def]

theorem averageDeviation_cast (xs : List ℚ) :
    averageDeviation (xs.map (↑) : List ℝ) = ((averageDeviation xs : ℚ) : ℝ) := by
  simp [averageDeviation, mean_cast, List.map_map, Function.comp_def]

theorem skewness_cast (xs : List ℚ) (s : ℚ) :
    skewness (xs.map (↑) : List ℝ) (s : ℝ) = ((skewness xs s : ℚ) : ℝ) := by
  simp [skewness, mean_cast, List.map_map, Function.comp_def]

theorem kurtosis_cast (xs : List ℚ) (s : ℚ) :
    kurtosis (xs.map (↑) : List ℝ) (s : ℝ) = ((kurtosis xs s : ℚ) : ℝ) := by
  simp [kurtosis, mean_cast, List.map_map, Function.comp_def]

theorem nonzeroCount_cast (xs : List ℚ) :
    nonzeroCount (xs.map (↑) : List ℝ) = ((nonzeroCount xs : ℚ) : ℝ) := by
  simp [nonzeroCount, List.filter_map, Function.comp_def]

theorem crest_cast (maximum μ : ℚ) :
    crest (maximum : ℝ) (μ : ℝ) = ((crest maximum μ : ℚ) : ℝ) := by
  simp [crest]

theorem foldl_max_cast (rest : List ℚ) :
    ∀ x : ℚ, (rest.map (↑) : List ℝ).foldl max (x : ℝ) = ((rest.foldl max x : ℚ) : ℝ) := by
  induction rest with
  | nil => intro x; rfl
  | cons y rest ih =>
    intro x
    simp only [List.map_cons, List.foldl_cons]
    rw [← Rat.cast_max, ih]

theorem highestValue_cast (qs : List ℚ) :
    highestValue (qs.map (↑) : List ℝ) = ((highestValue qs : ℚ) : ℝ) := by
  cases qs with
  | nil => simp [highestValue]
  | cons x rest => exact foldl_max_cast rest x

theorem signChanges_cast (qs : List ℚ) :
    signChanges (qs.map (↑) : List ℝ) = signChanges qs := by
  induction qs with
  | nil => rfl
  | cons x rest ih =>
    cases rest with
    | nil => rfl
    | cons y rest =>
      simp only [List.map_cons, signChanges] at ih ⊢
      rw [ih]
      congr 1
      have : ((x : ℝ) * (y : ℝ) < 0) ↔ (x * y < 0) := by exact_mod_cast Iff.rfl
      simp only [this]

theorem zcr_cast (qs : List ℚ) : zcr (qs.map (↑) : List ℝ) = ((zcr qs : ℚ) : ℝ) := by
  have h : (qs.map (↑) : List ℝ).filter (fun x => x ≠ 0) = (qs.filter fun x => x ≠ 0).map (↑) := by
    induction qs with
    | nil => rfl
    | cons x rest ih =>
      simp only [List.map_cons, List.filter_cons, ih]
      by_cases hx : x = 0 <;> simp [hx]
  unfold zcr
  rw [h, signChanges_cast, List.length_map]
  push_cast
  rfl

/-!
## Invariance

The laws that `invariance` states for each feature in `src/features.json`. An
argument that is a statistic of the data is that statistic of the transformed
data. `offset` is stated for a series that has a value: the mean of none is
zero here, which an offset does not move.
-/

theorem sum_map_neg (xs : List ℝ) : (xs.map (-·)).sum = -xs.sum := by
  induction xs with
  | nil => simp
  | cons x rest ih =>
    simp only [List.map_cons, List.sum_cons, ih]
    ring

/-- `offset`: follows. -/
theorem mean_offset (xs : List ℝ) (c : ℝ) (h : xs ≠ []) :
    mean (xs.map (· + c)) = mean xs + c := by
  have hn : (xs.length : ℝ) ≠ 0 := by simpa using h
  simp only [mean, List.length_map]
  rw [List.sum_map_add]
  simp only [List.map_id', List.map_const', List.sum_replicate, nsmul_eq_mul]
  field_simp

/-- `sign`: negated. -/
theorem mean_neg (xs : List ℝ) : mean (xs.map (-·)) = -mean xs := by
  simp [mean, sum_map_neg, neg_div]

/-- `order`: unchanged. -/
theorem mean_perm {xs ys : List ℝ} (h : xs.Perm ys) : mean xs = mean ys := by
  simp [mean, h.sum_eq, h.length_eq]

/-- `reversal`: unchanged. -/
theorem mean_reverse (xs : List ℝ) : mean xs.reverse = mean xs :=
  mean_perm (List.reverse_perm xs)

/-- `level`: unit. -/
theorem mean_level (xs : List ℝ) (level : ℝ) : mean (xs.map (level * ·)) = level * mean xs := by
  unfold mean
  rw [List.length_map, List.sum_map_mul_left, List.map_id', mul_div_assoc]

/-- `offset`: unchanged. -/
theorem variance_offset (xs : List ℝ) (c : ℝ) (h : xs ≠ []) :
    variance (xs.map (· + c)) = variance xs := by
  simp [variance, mean_offset xs c h, List.map_map, Function.comp_def]

/-- `sign`: unchanged. -/
theorem variance_neg (xs : List ℝ) : variance (xs.map (-·)) = variance xs := by
  simp only [variance, mean_neg, List.map_map, Function.comp_def, List.length_map]
  congr 2
  apply List.map_congr_left
  intro x _
  ring

/-- `order`: unchanged. -/
theorem variance_perm {xs ys : List ℝ} (h : xs.Perm ys) : variance xs = variance ys := by
  simp [variance, mean_perm h, (h.map _).sum_eq, h.length_eq]

/-- `reversal`: unchanged. -/
theorem variance_reverse (xs : List ℝ) : variance xs.reverse = variance xs :=
  variance_perm (List.reverse_perm xs)

/-- `level`: unit. -/
theorem variance_level (xs : List ℝ) (level : ℝ) :
    variance (xs.map (level * ·)) = level ^ 2 * variance xs := by
  unfold variance
  rw [mean_level, List.length_map, List.map_map]
  have squared : ((fun x => (x - level * mean xs) ^ 2) ∘ (level * ·)) =
      fun x => level ^ 2 * (x - mean xs) ^ 2 := by
    funext x
    simp only [Function.comp_apply]
    ring
  rw [squared, List.sum_map_mul_left, mul_div_assoc]

/-- `level`: unit. -/
theorem standardDeviation_level (v : ℝ) {level : ℝ} (h : 0 < level) :
    standardDeviation (level ^ 2 * v) = level * standardDeviation v := by
  unfold standardDeviation
  rw [Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq h.le]

/-- `offset`: unchanged. -/
theorem skewness_offset (xs : List ℝ) (s c : ℝ) (h : xs ≠ []) :
    skewness (xs.map (· + c)) s = skewness xs s := by
  simp [skewness, mean_offset xs c h, List.map_map, Function.comp_def]

/-- `sign`: negated. -/
theorem skewness_neg (xs : List ℝ) (s : ℝ) :
    skewness (xs.map (-·)) s = -skewness xs s := by
  have h : (xs.map fun x => ((-x - -mean xs) / s) ^ 3) =
      (xs.map fun x => ((x - mean xs) / s) ^ 3).map (-·) := by
    rw [List.map_map]
    apply List.map_congr_left
    intro x _
    simp only [Function.comp_apply]
    ring
  simp only [skewness, mean_neg, List.map_map, Function.comp_def, List.length_map]
  rw [h, sum_map_neg, neg_div]

/-- `order`: unchanged. -/
theorem skewness_perm {xs ys : List ℝ} (s : ℝ) (h : xs.Perm ys) :
    skewness xs s = skewness ys s := by
  simp [skewness, mean_perm h, (h.map _).sum_eq, h.length_eq]

/-- `reversal`: unchanged. -/
theorem skewness_reverse (xs : List ℝ) (s : ℝ) : skewness xs.reverse s = skewness xs s :=
  skewness_perm s (List.reverse_perm xs)

/-- `level`: unit. -/
theorem skewness_level (xs : List ℝ) (s : ℝ) {level : ℝ} (h : 0 < level) :
    skewness (xs.map (level * ·)) (level * s) = skewness xs s := by
  unfold skewness
  rw [mean_level, List.length_map, List.map_map]
  congr 2
  apply List.map_congr_left
  intro x _
  simp only [Function.comp_apply]
  rw [← mul_sub, mul_div_mul_left _ _ h.ne']

/-- `offset`: unchanged. -/
theorem kurtosis_offset (xs : List ℝ) (s c : ℝ) (h : xs ≠ []) :
    kurtosis (xs.map (· + c)) s = kurtosis xs s := by
  simp [kurtosis, mean_offset xs c h, List.map_map, Function.comp_def]

/-- `sign`: unchanged. -/
theorem kurtosis_neg (xs : List ℝ) (s : ℝ) :
    kurtosis (xs.map (-·)) s = kurtosis xs s := by
  simp only [kurtosis, mean_neg, List.map_map, Function.comp_def, List.length_map]
  congr 3
  apply List.map_congr_left
  intro x _
  ring

/-- `order`: unchanged. -/
theorem kurtosis_perm {xs ys : List ℝ} (s : ℝ) (h : xs.Perm ys) :
    kurtosis xs s = kurtosis ys s := by
  simp [kurtosis, mean_perm h, (h.map _).sum_eq, h.length_eq]

/-- `reversal`: unchanged. -/
theorem kurtosis_reverse (xs : List ℝ) (s : ℝ) : kurtosis xs.reverse s = kurtosis xs s :=
  kurtosis_perm s (List.reverse_perm xs)

/-- `level`: unit. -/
theorem kurtosis_level (xs : List ℝ) (s : ℝ) {level : ℝ} (h : 0 < level) :
    kurtosis (xs.map (level * ·)) (level * s) = kurtosis xs s := by
  unfold kurtosis
  rw [mean_level, List.length_map, List.map_map]
  congr 3
  apply List.map_congr_left
  intro x _
  simp only [Function.comp_apply]
  rw [← mul_sub, mul_div_mul_left _ _ h.ne']

/-- `sign`: negated. -/
theorem sum_neg (xs : List ℝ) : sum (xs.map (-·)) = -sum xs :=
  sum_map_neg xs

/-- `order`: unchanged. -/
theorem sum_perm {xs ys : List ℝ} (h : xs.Perm ys) : sum xs = sum ys :=
  h.sum_eq

/-- `reversal`: unchanged. -/
theorem sum_reverse (xs : List ℝ) : sum xs.reverse = sum xs :=
  sum_perm (List.reverse_perm xs)

/-- `level`: unit. -/
theorem sum_level (xs : List ℝ) (level : ℝ) : sum (xs.map (level * ·)) = level * sum xs := by
  unfold sum
  rw [List.sum_map_mul_left, List.map_id']

/-- `offset`: unchanged. -/
theorem averageDeviation_offset (xs : List ℝ) (c : ℝ) (h : xs ≠ []) :
    averageDeviation (xs.map (· + c)) = averageDeviation xs := by
  simp [averageDeviation, mean_offset xs c h, List.map_map, Function.comp_def]

/-- `sign`: unchanged. -/
theorem averageDeviation_neg (xs : List ℝ) :
    averageDeviation (xs.map (-·)) = averageDeviation xs := by
  simp only [averageDeviation, mean_neg, List.map_map, Function.comp_def, List.length_map]
  congr 2
  apply List.map_congr_left
  intro x _
  rw [← abs_neg]
  ring_nf

/-- `order`: unchanged. -/
theorem averageDeviation_perm {xs ys : List ℝ} (h : xs.Perm ys) :
    averageDeviation xs = averageDeviation ys := by
  simp [averageDeviation, mean_perm h, (h.map _).sum_eq, h.length_eq]

/-- `reversal`: unchanged. -/
theorem averageDeviation_reverse (xs : List ℝ) :
    averageDeviation xs.reverse = averageDeviation xs :=
  averageDeviation_perm (List.reverse_perm xs)

/-- `level`: unit. -/
theorem averageDeviation_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    averageDeviation (xs.map (level * ·)) = level * averageDeviation xs := by
  unfold averageDeviation
  rw [mean_level, List.length_map, List.map_map]
  have distances : ((fun x => |x - level * mean xs|) ∘ (level * ·)) =
      fun x => level * |x - mean xs| := by
    funext x
    simp only [Function.comp_apply]
    rw [← mul_sub, abs_mul, abs_of_pos h]
  rw [distances, List.sum_map_mul_left, mul_div_assoc]

/-- `sign`: unchanged. -/
theorem rmsAmplitude_neg (xs : List ℝ) : rmsAmplitude (xs.map (-·)) = rmsAmplitude xs := by
  simp [rmsAmplitude, meanSquare, List.map_map, Function.comp_def]

/-- `order`: unchanged. -/
theorem rmsAmplitude_perm {xs ys : List ℝ} (h : xs.Perm ys) : rmsAmplitude xs = rmsAmplitude ys := by
  simp [rmsAmplitude, meanSquare, (h.map _).sum_eq, h.length_eq]

/-- `reversal`: unchanged. -/
theorem rmsAmplitude_reverse (xs : List ℝ) : rmsAmplitude xs.reverse = rmsAmplitude xs :=
  rmsAmplitude_perm (List.reverse_perm xs)

/-- `level`: unit. -/
theorem rmsAmplitude_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    rmsAmplitude (xs.map (level * ·)) = level * rmsAmplitude xs := by
  unfold rmsAmplitude meanSquare
  rw [List.length_map, List.map_map]
  have squared : ((fun x => x ^ 2) ∘ (level * ·)) = fun x => level ^ 2 * x ^ 2 := by
    funext x
    simp only [Function.comp_apply]
    ring
  rw [squared, List.sum_map_mul_left, mul_div_assoc, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq h.le]

/-- `sign`: unchanged. -/
theorem nonzeroCount_neg (xs : List ℝ) : nonzeroCount (xs.map (-·)) = nonzeroCount xs := by
  simp [nonzeroCount, List.filter_map, Function.comp_def]

/-- `order`: unchanged. -/
theorem nonzeroCount_perm {xs ys : List ℝ} (h : xs.Perm ys) : nonzeroCount xs = nonzeroCount ys := by
  simp [nonzeroCount, (h.filter _).length_eq]

/-- `reversal`: unchanged. -/
theorem nonzeroCount_reverse (xs : List ℝ) : nonzeroCount xs.reverse = nonzeroCount xs :=
  nonzeroCount_perm (List.reverse_perm xs)

/-- `level`: unit. -/
theorem nonzeroCount_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    nonzeroCount (xs.map (level * ·)) = nonzeroCount xs := by
  unfold nonzeroCount
  rw [List.filter_map, List.length_map]
  congr 3
  funext x
  simp [h.ne']

theorem foldl_max_mem (x : ℝ) (rest : List ℝ) : rest.foldl max x ∈ x :: rest := by
  induction rest generalizing x with
  | nil => simp
  | cons z rest ih =>
    simp only [List.foldl_cons]
    rcases List.mem_cons.mp (ih (max x z)) with h | h
    · rcases max_choice x z with hx | hz
      · rw [h, hx]; simp
      · rw [h, hz]; simp
    · simp [h]

theorem le_foldl_max (x : ℝ) (rest : List ℝ) : ∀ y ∈ x :: rest, y ≤ rest.foldl max x := by
  induction rest generalizing x with
  | nil => simp
  | cons z rest ih =>
    intro y hy
    simp only [List.foldl_cons]
    have hub := ih (max x z)
    rcases List.mem_cons.mp hy with rfl | hy
    · exact le_trans (le_max_left _ _) (hub _ List.mem_cons_self)
    · rcases List.mem_cons.mp hy with rfl | hy
      · exact le_trans (le_max_right _ _) (hub _ List.mem_cons_self)
      · exact hub _ (by simp [hy])

theorem highestValue_mem {xs : List ℝ} (h : xs ≠ []) : highestValue xs ∈ xs := by
  cases xs with
  | nil => exact absurd rfl h
  | cons x rest => exact foldl_max_mem x rest

theorem le_highestValue {xs : List ℝ} {y : ℝ} (hy : y ∈ xs) : y ≤ highestValue xs := by
  cases xs with
  | nil => simp at hy
  | cons x rest => exact le_foldl_max x rest y hy

/-- The largest value is the value of the series that no other exceeds. -/
theorem highestValue_eq {xs : List ℝ} {d : ℝ} (hmem : d ∈ xs) (hub : ∀ y ∈ xs, y ≤ d) :
    highestValue xs = d :=
  le_antisymm (hub _ (highestValue_mem (List.ne_nil_of_mem hmem))) (le_highestValue hmem)

theorem highestValue_eq_of_rat {qs : List ℚ} {q : ℚ} (hmem : q ∈ qs) (hub : ∀ y ∈ qs, y ≤ q) :
    highestValue (qs.map (↑) : List ℝ) = (q : ℝ) := by
  apply highestValue_eq (List.mem_map.mpr ⟨q, hmem, rfl⟩)
  intro y hy
  obtain ⟨r, hr, rfl⟩ := List.mem_map.mp hy
  exact_mod_cast hub r hr

/-- `offset`: follows. -/
theorem highestValue_offset {xs : List ℝ} (c : ℝ) (h : xs ≠ []) :
    highestValue (xs.map (· + c)) = highestValue xs + c := by
  have hm : xs.map (· + c) ≠ [] := by simpa using h
  apply le_antisymm
  · obtain ⟨x, hx, hxc⟩ := List.mem_map.mp (highestValue_mem hm)
    have := le_highestValue hx
    linarith
  · exact le_highestValue (List.mem_map.mpr ⟨_, highestValue_mem h, rfl⟩)

/-- The largest of the values times a level at or above zero is the largest value times it. -/
theorem highestValue_scale (xs : List ℝ) {level : ℝ} (h : 0 ≤ level) :
    highestValue (xs.map (level * ·)) = level * highestValue xs := by
  by_cases hx : xs = []
  · subst hx
    simp [highestValue]
  · have hm : xs.map (level * ·) ≠ [] := by simpa using hx
    apply le_antisymm
    · obtain ⟨x, hx', hxl⟩ := List.mem_map.mp (highestValue_mem hm)
      rw [← hxl]
      exact mul_le_mul_of_nonneg_left (le_highestValue hx') h
    · exact le_highestValue (List.mem_map.mpr ⟨_, highestValue_mem hx, rfl⟩)

/-- `level`: unit. -/
theorem highestValue_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    highestValue (xs.map (level * ·)) = level * highestValue xs :=
  highestValue_scale xs h.le

/-- `order`: unchanged. -/
theorem highestValue_perm {xs ys : List ℝ} (h : xs.Perm ys) :
    highestValue xs = highestValue ys := by
  by_cases hx : xs = []
  · subst hx
    rw [List.nil_perm.mp h]
  · have hy : ys ≠ [] := fun e => hx (by subst e; exact List.perm_nil.mp h)
    exact le_antisymm (le_highestValue (h.mem_iff.mp (highestValue_mem hx)))
      (le_highestValue (h.mem_iff.mpr (highestValue_mem hy)))

/-- `reversal`: unchanged. -/
theorem highestValue_reverse (xs : List ℝ) : highestValue xs.reverse = highestValue xs :=
  highestValue_perm (List.reverse_perm xs)

theorem foldl_min_mem (x : ℝ) (rest : List ℝ) : rest.foldl min x ∈ x :: rest := by
  induction rest generalizing x with
  | nil => simp
  | cons z rest ih =>
    simp only [List.foldl_cons]
    rcases List.mem_cons.mp (ih (min x z)) with h | h
    · rcases min_choice x z with hx | hz
      · rw [h, hx]; simp
      · rw [h, hz]; simp
    · simp [h]

theorem foldl_min_le (x : ℝ) (rest : List ℝ) : ∀ y ∈ x :: rest, rest.foldl min x ≤ y := by
  induction rest generalizing x with
  | nil => simp
  | cons z rest ih =>
    intro y hy
    simp only [List.foldl_cons]
    have hlb := ih (min x z)
    rcases List.mem_cons.mp hy with rfl | hy
    · exact le_trans (hlb _ List.mem_cons_self) (min_le_left _ _)
    · rcases List.mem_cons.mp hy with rfl | hy
      · exact le_trans (hlb _ List.mem_cons_self) (min_le_right _ _)
      · exact hlb _ (by simp [hy])

theorem lowestValue_mem {xs : List ℝ} {t : ℝ} (h : ∃ x ∈ xs, t < x) :
    lowestValue xs t ∈ xs ∧ t < lowestValue xs t := by
  obtain ⟨x, hx, hxt⟩ := h
  have hmem : x ∈ xs.filter fun x => t < x := by simp [hx, hxt]
  unfold lowestValue
  cases hf : xs.filter fun x => t < x with
  | nil => simp [hf] at hmem
  | cons z rest =>
    have := foldl_min_mem z rest
    rw [← hf] at this
    simpa using this

theorem lowestValue_le {xs : List ℝ} {t y : ℝ} (hy : y ∈ xs) (hty : t < y) :
    lowestValue xs t ≤ y := by
  have hmem : y ∈ xs.filter fun x => t < x := by simp [hy, hty]
  unfold lowestValue
  cases hf : xs.filter fun x => t < x with
  | nil => simp [hf] at hmem
  | cons z rest =>
    rw [hf] at hmem
    exact foldl_min_le z rest y hmem

/-- The result is the value above the threshold that no other value above it is below. -/
theorem lowestValue_eq {xs : List ℝ} {t d : ℝ} (hmem : d ∈ xs) (hgt : t < d)
    (hlb : ∀ y ∈ xs, t < y → d ≤ y) : lowestValue xs t = d := by
  obtain ⟨hin, hlt⟩ := lowestValue_mem ⟨d, hmem, hgt⟩
  exact le_antisymm (lowestValue_le hmem hgt) (hlb _ hin hlt)

theorem lowestValue_eq_of_rat {qs : List ℚ} {t q : ℚ} (hmem : q ∈ qs) (hgt : t < q)
    (hlb : ∀ y ∈ qs, t < y → q ≤ y) : lowestValue (qs.map (↑) : List ℝ) (t : ℝ) = (q : ℝ) := by
  apply lowestValue_eq (List.mem_map.mpr ⟨q, hmem, rfl⟩) (by exact_mod_cast hgt)
  intro y hy hty
  obtain ⟨r, hr, rfl⟩ := List.mem_map.mp hy
  exact_mod_cast hlb r hr (by exact_mod_cast hty)

/-- A constant added to the values and to the threshold is added to the result. -/
theorem lowestValue_offset_with_threshold {xs : List ℝ} {t : ℝ} (c : ℝ) (h : ∃ x ∈ xs, t < x) :
    lowestValue (xs.map (· + c)) (t + c) = lowestValue xs t + c := by
  have hm : ∃ x ∈ xs.map (· + c), t + c < x := by
    obtain ⟨x, hx, hxt⟩ := h
    exact ⟨x + c, List.mem_map.mpr ⟨x, hx, rfl⟩, by linarith⟩
  obtain ⟨hin, hgt⟩ := lowestValue_mem h
  obtain ⟨hin', hgt'⟩ := lowestValue_mem hm
  apply le_antisymm
  · exact lowestValue_le (List.mem_map.mpr ⟨_, hin, rfl⟩) (by linarith)
  · obtain ⟨x, hx, hxc⟩ := List.mem_map.mp hin'
    have := lowestValue_le hx (by linarith : t < x)
    linarith

/-- `offset`: follows when `values_above_the_threshold`, before the constant is added and
after. -/
theorem lowestValue_offset {xs : List ℝ} {t : ℝ} (c : ℝ) (hne : xs ≠ []) (h : ∀ x ∈ xs, t < x)
    (h' : ∀ x ∈ xs, t < x + c) : lowestValue (xs.map (· + c)) t = lowestValue xs t + c := by
  obtain ⟨x₀, hx₀⟩ := List.exists_mem_of_ne_nil xs hne
  have above : ∃ x ∈ xs, t < x := ⟨x₀, hx₀, h x₀ hx₀⟩
  have above' : ∃ x ∈ xs.map (· + c), t < x :=
    ⟨x₀ + c, List.mem_map.mpr ⟨x₀, hx₀, rfl⟩, h' x₀ hx₀⟩
  obtain ⟨hin, _⟩ := lowestValue_mem above
  obtain ⟨hin', _⟩ := lowestValue_mem above'
  apply le_antisymm
  · exact lowestValue_le (List.mem_map.mpr ⟨_, hin, rfl⟩) (h' _ hin)
  · obtain ⟨x, hx, hxc⟩ := List.mem_map.mp hin'
    have := lowestValue_le hx (h x hx)
    linarith

/-- `order`: unchanged. -/
theorem lowestValue_perm {xs ys : List ℝ} (t : ℝ) (h : xs.Perm ys) :
    lowestValue xs t = lowestValue ys t := by
  by_cases hx : ∃ x ∈ xs, t < x
  · have hy : ∃ y ∈ ys, t < y := by
      obtain ⟨x, hx, hxt⟩ := hx
      exact ⟨x, h.mem_iff.mp hx, hxt⟩
    obtain ⟨hin, hgt⟩ := lowestValue_mem hx
    obtain ⟨hin', hgt'⟩ := lowestValue_mem hy
    exact le_antisymm (lowestValue_le (h.mem_iff.mpr hin') hgt')
      (lowestValue_le (h.mem_iff.mp hin) hgt)
  · have hy : ¬∃ y ∈ ys, t < y := fun ⟨y, hy, hyt⟩ => hx ⟨y, h.mem_iff.mpr hy, hyt⟩
    have ex : xs.filter (fun x => t < x) = [] := by
      simpa [List.filter_eq_nil_iff] using hx
    have ey : ys.filter (fun x => t < x) = [] := by
      simpa [List.filter_eq_nil_iff] using hy
    simp [lowestValue, ex, ey]

/-- `reversal`: unchanged. -/
theorem lowestValue_reverse (xs : List ℝ) (t : ℝ) :
    lowestValue xs.reverse t = lowestValue xs t :=
  lowestValue_perm t (List.reverse_perm xs)

theorem foldl_min_scale (rest : List ℝ) {level : ℝ} (h : 0 ≤ level) (x : ℝ) :
    (rest.map (level * ·)).foldl min (level * x) = level * rest.foldl min x := by
  induction rest generalizing x with
  | nil => rfl
  | cons y rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    rw [← mul_min_of_nonneg _ _ h, ih]

/-- `level`: unit. -/
theorem lowestValue_level (xs : List ℝ) (t : ℝ) {level : ℝ} (h : 0 < level) :
    lowestValue (xs.map (level * ·)) (level * t) = level * lowestValue xs t := by
  have kept : ((fun x => decide (level * t < x)) ∘ (level * ·)) = fun x => decide (t < x) := by
    funext x
    simp [mul_lt_mul_iff_of_pos_left h]
  unfold lowestValue
  rw [List.filter_map, kept]
  cases xs.filter (fun x => decide (t < x)) with
  | nil => simp
  | cons x rest =>
    simp only [List.map_cons]
    exact foldl_min_scale rest h.le x

theorem signChanges_map_neg (xs : List ℝ) : signChanges (xs.map (-·)) = signChanges xs := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    cases rest with
    | nil => rfl
    | cons y rest =>
      simp only [List.map_cons, signChanges] at ih ⊢
      rw [ih, neg_mul_neg]

theorem signChanges_append_pair (l : List ℝ) (y x : ℝ) :
    signChanges (l ++ [y, x]) = signChanges (l ++ [y]) + (if y * x < 0 then 1 else 0) := by
  induction l with
  | nil => simp [signChanges]
  | cons a rest ih =>
    cases rest with
    | nil => simp [signChanges]
    | cons b rest =>
      simp only [List.cons_append, signChanges] at ih ⊢
      rw [ih]
      omega

theorem signChanges_reverse (xs : List ℝ) : signChanges xs.reverse = signChanges xs := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    cases rest with
    | nil => rfl
    | cons y rest =>
      have e : (x :: y :: rest).reverse = rest.reverse ++ [y, x] := by simp
      have e' : (y :: rest).reverse = rest.reverse ++ [y] := by simp
      rw [e, signChanges_append_pair, ← e', ih, mul_comm y x]
      simp only [signChanges]
      omega

/-- `sign`: unchanged. -/
theorem zcr_neg (xs : List ℝ) : zcr (xs.map (-·)) = zcr xs := by
  have h : (xs.map (-·)).filter (fun x => x ≠ 0) = (xs.filter fun x => x ≠ 0).map (-·) := by
    induction xs with
    | nil => rfl
    | cons x rest ih =>
      simp only [List.map_cons, List.filter_cons, ih]
      by_cases hx : x = 0 <;> simp [hx]
  unfold zcr
  rw [h, signChanges_map_neg, List.length_map]

/-- `reversal`: unchanged. -/
theorem zcr_reverse (xs : List ℝ) : zcr xs.reverse = zcr xs := by
  simp [zcr, List.filter_reverse, signChanges_reverse]

theorem signChanges_map_scale (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    signChanges (xs.map (level * ·)) = signChanges xs := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    cases rest with
    | nil => rfl
    | cons y rest =>
      have positive : 0 < level ^ 2 := pow_pos h 2
      have same : level * x * (level * y) < 0 ↔ x * y < 0 := by
        rw [show level * x * (level * y) = level ^ 2 * (x * y) by ring]
        exact ⟨fun hneg => neg_of_mul_neg_right hneg positive.le,
          fun hneg => mul_neg_of_pos_of_neg positive hneg⟩
      simp only [List.map_cons, signChanges] at ih ⊢
      simp only [ih, same]

/-- `level`: unit. -/
theorem zcr_level (xs : List ℝ) {level : ℝ} (h : 0 < level) : zcr (xs.map (level * ·)) = zcr xs := by
  have kept : ((fun x : ℝ => decide (x ≠ 0)) ∘ (level * ·)) = fun x => decide (x ≠ 0) := by
    funext x
    simp [h.ne']
  unfold zcr
  rw [List.filter_map, kept, signChanges_map_scale _ h, List.length_map]

/-- `level`: unit. -/
theorem crest_level (maximum μ : ℝ) {level : ℝ} (h : 0 < level) :
    crest (level * maximum) (level * μ) = crest maximum μ := by
  unfold crest
  rw [mul_div_mul_left _ _ h.ne']

end XtractSpec
