/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Statistics

/-!
# The parameters of Hjorth

The definition in `src/features.json` of `hjorth_activity`. A definition is
stated over any field: over ℝ it is the specification, and over ℚ it
computes, which gives its value at a series of doubles exactly.

Lean's division by zero is zero, so the activity of no values is zero here,
and the library refuses a series of no values.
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

end Field

/-! ## Evaluation over ℚ -/

theorem populationVariance_cast (xs : List ℚ) :
    populationVariance (xs.map (↑) : List ℝ) = ((populationVariance xs : ℚ) : ℝ) := by
  simp [populationVariance, mean_cast, List.map_map, Function.comp_def, Rat.cast_list_sum]

theorem hjorthActivity_cast (xs : List ℚ) :
    hjorthActivity (xs.map (↑) : List ℝ) = ((hjorthActivity xs : ℚ) : ℝ) :=
  populationVariance_cast xs

/-!
## Invariance

The laws that `invariance` states for `hjorth_activity` in `src/features.json`.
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

end XtractSpec
