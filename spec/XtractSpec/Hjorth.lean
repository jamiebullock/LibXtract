/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Statistics

/-!
# The parameters of Hjorth

The definitions in `src/features.json` of `hjorth_activity`,
`hjorth_mobility` and `hjorth_complexity`. A definition without a root is
stated over any field: over ℝ it is the specification, and over ℚ it
computes, which gives its value at a series of doubles exactly. The mobility
is the square root of such a value, and so is the complexity, which is a
ratio of two mobilities.

Lean's division by zero is zero, so the activity of no values is zero here,
and the library refuses a series of no values. The mobility of a constant
series is zero here, where the library gives no result, and it refuses fewer
than two values. The complexity is zero here when the series or its
differences are constant, where the library gives no result, and it refuses
fewer than three values.
-/

namespace XtractSpec

section Field

variable {α : Type*} [Field α]

/-- The sum of the squared differences of the values from their mean, over their count. -/
def populationVariance (xs : List α) : α :=
  (xs.map fun x => (x - mean xs) ^ 2).sum / (xs.length : α)

/-- The activity of a series: the variance of its values about their mean, over their count. -/
def hjorthActivity (xs : List α) : α :=
  populationVariance xs

/-- Each value after the first less the value before it. -/
def differences (xs : List α) : List α :=
  List.zipWith (fun before after => after - before) xs (xs.drop 1)

/-- The variance of the differences over the variance of the values. -/
def mobilityRatio (xs : List α) : α :=
  populationVariance (differences xs) / populationVariance xs

end Field

/-- The mobility of a series: the square root of the variance of its differences over the
variance of its values. -/
noncomputable def hjorthMobility (xs : List ℝ) : ℝ :=
  Real.sqrt (mobilityRatio xs)

/-- The complexity of a series: the mobility of its differences over its mobility. -/
noncomputable def hjorthComplexity (xs : List ℝ) : ℝ :=
  hjorthMobility (differences xs) / hjorthMobility xs

/-! ## Evaluation over ℚ -/

theorem populationVariance_cast (xs : List ℚ) :
    populationVariance (xs.map (↑) : List ℝ) = ((populationVariance xs : ℚ) : ℝ) := by
  simp [populationVariance, mean_cast, List.map_map, Function.comp_def, Rat.cast_list_sum]

theorem hjorthActivity_cast (xs : List ℚ) :
    hjorthActivity (xs.map (↑) : List ℝ) = ((hjorthActivity xs : ℚ) : ℝ) :=
  populationVariance_cast xs

theorem differences_cast (xs : List ℚ) :
    differences (xs.map (↑) : List ℝ) = (differences xs).map (↑) := by
  unfold differences
  rw [← List.map_drop, List.zipWith_map, List.map_zipWith]
  congr 1
  funext before after
  push_cast
  rfl

theorem mobilityRatio_cast (xs : List ℚ) :
    mobilityRatio (xs.map (↑) : List ℝ) = ((mobilityRatio xs : ℚ) : ℝ) := by
  unfold mobilityRatio
  rw [differences_cast, populationVariance_cast, populationVariance_cast]
  push_cast
  rfl

theorem populationVariance_nonneg (xs : List ℝ) : 0 ≤ populationVariance xs := by
  unfold populationVariance
  apply div_nonneg _ (Nat.cast_nonneg _)
  apply List.sum_nonneg
  intro y hy
  obtain ⟨x, _, rfl⟩ := List.mem_map.mp hy
  positivity

theorem mobilityRatio_nonneg (xs : List ℝ) : 0 ≤ mobilityRatio xs :=
  div_nonneg (populationVariance_nonneg _) (populationVariance_nonneg _)

/-- The complexity is the square root of the ratio of the differences over the ratio of the
values. -/
theorem hjorthComplexity_eq_sqrt (xs : List ℝ) :
    hjorthComplexity xs = Real.sqrt (mobilityRatio (differences xs) / mobilityRatio xs) := by
  unfold hjorthComplexity hjorthMobility
  rw [Real.sqrt_div (mobilityRatio_nonneg _)]

theorem hjorthComplexity_within_of_rat {qs : List ℚ} {d ε : ℚ} (hε : 0 ≤ ε) (hd : 0 ≤ d - ε)
    (hlo : (d - ε) ^ 2 ≤ mobilityRatio (differences qs) / mobilityRatio qs)
    (hhi : mobilityRatio (differences qs) / mobilityRatio qs ≤ (d + ε) ^ 2) :
    |hjorthComplexity (qs.map (↑) : List ℝ) - (d : ℝ)| ≤ (ε : ℝ) := by
  rw [hjorthComplexity_eq_sqrt]
  refine sqrt_within_of_rat ?_ hε hd hlo hhi
  rw [differences_cast, mobilityRatio_cast, mobilityRatio_cast]
  push_cast
  rfl

/-!
## Invariance

The laws that `invariance` states for each feature in `src/features.json`.
-/

/-- `offset`: unchanged. -/
theorem populationVariance_offset (xs : List ℝ) (c : ℝ) :
    populationVariance (xs.map (· + c)) = populationVariance xs := by
  cases xs with
  | nil => rfl
  | cons x rest =>
    simp only [populationVariance, mean_offset (x :: rest) c (List.cons_ne_nil x rest),
      List.map_map, Function.comp_def, List.length_map, add_sub_add_right_eq_sub]

/-- `sign`: unchanged. -/
theorem populationVariance_neg (xs : List ℝ) :
    populationVariance (xs.map (-·)) = populationVariance xs := by
  simp only [populationVariance, mean_neg, List.map_map, Function.comp_def, List.length_map]
  congr 2
  apply List.map_congr_left
  intro x _
  ring

/-- `order`: unchanged. -/
theorem populationVariance_perm {xs ys : List ℝ} (h : xs.Perm ys) :
    populationVariance xs = populationVariance ys := by
  simp [populationVariance, mean_perm h, (h.map _).sum_eq, h.length_eq]

/-- `reversal`: unchanged. -/
theorem populationVariance_reverse (xs : List ℝ) :
    populationVariance xs.reverse = populationVariance xs :=
  populationVariance_perm (List.reverse_perm xs)

/-- `offset`: unchanged. -/
theorem hjorthActivity_offset (xs : List ℝ) (c : ℝ) :
    hjorthActivity (xs.map (· + c)) = hjorthActivity xs :=
  populationVariance_offset xs c

/-- `sign`: unchanged. -/
theorem hjorthActivity_neg (xs : List ℝ) : hjorthActivity (xs.map (-·)) = hjorthActivity xs :=
  populationVariance_neg xs

/-- `order`: unchanged. -/
theorem hjorthActivity_perm {xs ys : List ℝ} (h : xs.Perm ys) :
    hjorthActivity xs = hjorthActivity ys :=
  populationVariance_perm h

/-- `reversal`: unchanged. -/
theorem hjorthActivity_reverse (xs : List ℝ) : hjorthActivity xs.reverse = hjorthActivity xs :=
  populationVariance_reverse xs

/-- An offset of the series leaves its differences unchanged. -/
theorem differences_offset (xs : List ℝ) (c : ℝ) : differences (xs.map (· + c)) = differences xs := by
  unfold differences
  rw [← List.map_drop, List.zipWith_map]
  congr 1
  funext before after
  ring

/-- The differences of the opposite series are the opposites of the differences. -/
theorem differences_neg (xs : List ℝ) : differences (xs.map (-·)) = (differences xs).map (-·) := by
  unfold differences
  rw [← List.map_drop, List.zipWith_map, List.map_zipWith]
  congr 1
  funext before after
  ring

/-- The differences of the reversed series are the opposites of the differences, reversed. -/
theorem differences_reverse (xs : List ℝ) :
    differences xs.reverse = ((differences xs).map (-·)).reverse := by
  apply List.ext_getElem
  · simp [differences]
  · intro n h₁ h₂
    simp only [differences, List.length_zipWith, List.length_reverse, List.length_drop,
      List.length_map] at h₁ h₂
    simp only [differences, List.getElem_zipWith, List.getElem_reverse, List.getElem_drop,
      List.getElem_map, List.length_zipWith, List.length_drop, List.length_map]
    have first : xs.length - 1 - (1 + n) = min xs.length (xs.length - 1) - 1 - n := by omega
    have second : 1 + (min xs.length (xs.length - 1) - 1 - n) = xs.length - 1 - n := by omega
    simp only [first, second]
    ring

/-- `offset`: unchanged. -/
theorem mobilityRatio_offset (xs : List ℝ) (c : ℝ) :
    mobilityRatio (xs.map (· + c)) = mobilityRatio xs := by
  rw [mobilityRatio, differences_offset, populationVariance_offset, mobilityRatio]

/-- `sign`: unchanged. -/
theorem mobilityRatio_neg (xs : List ℝ) : mobilityRatio (xs.map (-·)) = mobilityRatio xs := by
  rw [mobilityRatio, differences_neg, populationVariance_neg, populationVariance_neg,
    mobilityRatio]

/-- `reversal`: unchanged. -/
theorem mobilityRatio_reverse (xs : List ℝ) : mobilityRatio xs.reverse = mobilityRatio xs := by
  rw [mobilityRatio, differences_reverse, populationVariance_reverse, populationVariance_neg,
    populationVariance_reverse, mobilityRatio]

/-- `offset`: unchanged. -/
theorem hjorthMobility_offset (xs : List ℝ) (c : ℝ) :
    hjorthMobility (xs.map (· + c)) = hjorthMobility xs := by
  rw [hjorthMobility, mobilityRatio_offset, hjorthMobility]

/-- `sign`: unchanged. -/
theorem hjorthMobility_neg (xs : List ℝ) : hjorthMobility (xs.map (-·)) = hjorthMobility xs := by
  rw [hjorthMobility, mobilityRatio_neg, hjorthMobility]

/-- `reversal`: unchanged. -/
theorem hjorthMobility_reverse (xs : List ℝ) : hjorthMobility xs.reverse = hjorthMobility xs := by
  rw [hjorthMobility, mobilityRatio_reverse, hjorthMobility]

/-- `offset`: unchanged. -/
theorem hjorthComplexity_offset (xs : List ℝ) (c : ℝ) :
    hjorthComplexity (xs.map (· + c)) = hjorthComplexity xs := by
  rw [hjorthComplexity, differences_offset, hjorthMobility_offset, hjorthComplexity]

/-- `sign`: unchanged. -/
theorem hjorthComplexity_neg (xs : List ℝ) :
    hjorthComplexity (xs.map (-·)) = hjorthComplexity xs := by
  rw [hjorthComplexity, differences_neg, hjorthMobility_neg, hjorthMobility_neg,
    hjorthComplexity]

/-- `reversal`: unchanged. -/
theorem hjorthComplexity_reverse (xs : List ℝ) :
    hjorthComplexity xs.reverse = hjorthComplexity xs := by
  rw [hjorthComplexity, differences_reverse, hjorthMobility_reverse, hjorthMobility_neg,
    hjorthMobility_reverse, hjorthComplexity]

/-! ## The level law -/

theorem populationVariance_scale (xs : List ℝ) (level : ℝ) :
    populationVariance (xs.map (level * ·)) = level ^ 2 * populationVariance xs := by
  unfold populationVariance
  rw [List.length_map, mean_level, List.map_map, ← mul_div_assoc, ← List.sum_map_mul_left]
  congr 2
  apply List.map_congr_left
  intro x _
  simp only [Function.comp_apply]
  ring

theorem differences_scale (xs : List ℝ) (level : ℝ) :
    differences (xs.map (level * ·)) = (differences xs).map (level * ·) := by
  unfold differences
  rw [← List.map_drop, List.zipWith_map, List.map_zipWith]
  congr 1
  funext before after
  ring

/-- `level`: unit. -/
theorem hjorthActivity_level (xs : List ℝ) (level : ℝ) :
    hjorthActivity (xs.map (level * ·)) = level ^ 2 * hjorthActivity xs :=
  populationVariance_scale xs level

theorem mobilityRatio_scale (xs : List ℝ) {level : ℝ} (h : level ≠ 0) :
    mobilityRatio (xs.map (level * ·)) = mobilityRatio xs := by
  unfold mobilityRatio
  rw [differences_scale, populationVariance_scale, populationVariance_scale,
    mul_div_mul_left _ _ (pow_ne_zero 2 h)]

/-- `level`: unit. -/
theorem hjorthMobility_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    hjorthMobility (xs.map (level * ·)) = hjorthMobility xs := by
  unfold hjorthMobility
  rw [mobilityRatio_scale xs h.ne']

/-- `level`: unit. -/
theorem hjorthComplexity_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    hjorthComplexity (xs.map (level * ·)) = hjorthComplexity xs := by
  unfold hjorthComplexity
  rw [differences_scale, hjorthMobility_level _ h, hjorthMobility_level _ h]

end XtractSpec
