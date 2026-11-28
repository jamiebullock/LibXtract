/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Statistics

/-!
# Correlation

The definition in `src/features.json` of `pearson_correlation`. The data is
two frames of one length, the first and then the second. The sums of the
definition are stated over any field and compute over ℚ. The correlation is
a quotient by two square roots, stated over ℝ, and a certificate takes it as
the sign of its numerator times one square root of a rational.

Lean's division by zero is zero, so the correlation is zero here when either
frame is constant, where the library gives no result. The frames of a list
of odd length leave its last value out, and the library refuses such a list
and one of fewer than four values.
-/

namespace XtractSpec

section Field

variable {α : Type*} [Field α]

/-- The sum of the squared differences of the values from their mean. -/
def squaredDeviations (xs : List α) : α :=
  (xs.map fun x => (x - mean xs) ^ 2).sum

/-- The sum of the products of the differences of the values of two lists from their means,
each value of the first with the value at its place in the second. -/
def deviationProducts (xs ys : List α) : α :=
  ((xs.zip ys).map fun pair => (pair.1 - mean xs) * (pair.2 - mean ys)).sum

end Field

/-- The correlation of two lists: the sum of the products of their differences from their means
over the square roots of the sums of the squares of those differences, limited to the range
from -1 to 1. -/
noncomputable def correlation (xs ys : List ℝ) : ℝ :=
  max (-1) (min 1 (deviationProducts xs ys /
    (Real.sqrt (squaredDeviations xs) * Real.sqrt (squaredDeviations ys))))

/-- The correlation of the two frames of the data. -/
noncomputable def pearsonCorrelation (xs : List ℝ) : ℝ :=
  correlation (xs.take (xs.length / 2)) (xs.drop (xs.length / 2))

/-! ## Evaluation over ℚ -/

theorem squaredDeviations_cast (xs : List ℚ) :
    squaredDeviations (xs.map (↑) : List ℝ) = ((squaredDeviations xs : ℚ) : ℝ) := by
  simp [squaredDeviations, mean_cast, List.map_map, Function.comp_def, Rat.cast_list_sum]

theorem deviationProducts_cast (xs ys : List ℚ) :
    deviationProducts (xs.map (↑) : List ℝ) (ys.map (↑)) =
      ((deviationProducts xs ys : ℚ) : ℝ) := by
  simp [deviationProducts, mean_cast, List.zip_map, List.map_map, Function.comp_def,
    Rat.cast_list_sum]

/-- A value over the square roots of two values above zero is the sign of the value times the
square root of its square over the product of the two. -/
theorem quotient_by_roots_eq (c u v : ℝ) (hu : 0 < u) :
    c / (Real.sqrt u * Real.sqrt v) = (if 0 ≤ c then 1 else -1) * Real.sqrt (c ^ 2 / (u * v)) := by
  rw [← Real.sqrt_mul hu.le v, Real.sqrt_div (sq_nonneg c), Real.sqrt_sq_eq_abs]
  split_ifs with h
  · rw [abs_of_nonneg h, one_mul]
  · rw [abs_of_neg (not_le.mp h)]
    ring

/-- Such a quotient is in the range from -1 to 1 when the square of the value is at most the
product of the two, and limiting it to that range leaves it unchanged. -/
theorem limited_quotient_eq (c u v : ℝ) (hu : 0 < u) (hv : 0 < v) (hone : c ^ 2 ≤ u * v) :
    max (-1) (min 1 (c / (Real.sqrt u * Real.sqrt v))) =
      (if 0 ≤ c then 1 else -1) * Real.sqrt (c ^ 2 / (u * v)) := by
  have atMostOne : Real.sqrt (c ^ 2 / (u * v)) ≤ 1 := by
    rw [Real.sqrt_le_one, div_le_one (mul_pos hu hv)]
    exact hone
  have nonneg := Real.sqrt_nonneg (c ^ 2 / (u * v))
  rw [quotient_by_roots_eq c u v hu]
  split_ifs with h
  · rw [one_mul, min_eq_right atMostOne, max_eq_right (by linarith)]
  · rw [min_eq_right (by linarith), max_eq_right (by linarith)]

/-- A rational over the square roots of two rationals, the first above zero, as a sign times the
square root of a rational. -/
theorem quotient_by_roots_eq_of_rat (q u v : ℚ) (hu : 0 < u) :
    (q : ℝ) / (Real.sqrt (u : ℝ) * Real.sqrt (v : ℝ)) =
      (((if 0 ≤ q then 1 else -1 : ℚ)) : ℝ) * Real.sqrt (((q ^ 2 / (u * v) : ℚ)) : ℝ) := by
  rw [quotient_by_roots_eq _ _ _ (by exact_mod_cast hu)]
  split_ifs with h₁ h₂ h₂
  · push_cast; rfl
  · exact absurd (by exact_mod_cast h₁) h₂
  · exact absurd (by exact_mod_cast h₂) h₁
  · push_cast; rfl

/-- The quotient of rationals by the square roots of two rationals above zero, limited to the
range from -1 to 1, as a sign times the square root of a rational. -/
theorem limited_quotient_eq_of_rat (q u v : ℚ) (hu : 0 < u) (hv : 0 < v) (hone : q ^ 2 ≤ u * v) :
    max (-1) (min 1 ((q : ℝ) / (Real.sqrt (u : ℝ) * Real.sqrt (v : ℝ)))) =
      (((if 0 ≤ q then 1 else -1 : ℚ)) : ℝ) * Real.sqrt (((q ^ 2 / (u * v) : ℚ)) : ℝ) := by
  rw [limited_quotient_eq _ _ _ (by exact_mod_cast hu) (by exact_mod_cast hv)
    (by exact_mod_cast hone)]
  split_ifs with h₁ h₂ h₂
  · push_cast; rfl
  · exact absurd (by exact_mod_cast h₁) h₂
  · exact absurd (by exact_mod_cast h₂) h₁
  · push_cast; rfl

/-- The sign of the sum of the products, and its square over the product of the two sums of
squares: the correlation is the first times the square root of the second. -/
def correlationSquare (xs ys : List ℚ) : ℚ × ℚ :=
  (if 0 ≤ deviationProducts xs ys then 1 else -1,
    deviationProducts xs ys ^ 2 / (squaredDeviations xs * squaredDeviations ys))

theorem correlation_eq_of_rat {xs ys : List ℚ} (hu : 0 < squaredDeviations xs)
    (hv : 0 < squaredDeviations ys)
    (hone : deviationProducts xs ys ^ 2 ≤ squaredDeviations xs * squaredDeviations ys) :
    correlation (xs.map (↑) : List ℝ) (ys.map (↑)) =
      ((correlationSquare xs ys).1 : ℝ) * Real.sqrt ((correlationSquare xs ys).2 : ℝ) := by
  unfold correlation correlationSquare
  rw [deviationProducts_cast, squaredDeviations_cast, squaredDeviations_cast]
  exact limited_quotient_eq_of_rat _ _ _ hu hv hone

/-- The correlation of two frames is within a bound of a rational when its square is between the
squares that the bound gives for the rational times its sign. -/
theorem pearsonCorrelation_within_of_rat {qs : List ℚ} {d ε : ℚ}
    (hu : 0 < squaredDeviations (qs.take (qs.length / 2)))
    (hv : 0 < squaredDeviations (qs.drop (qs.length / 2)))
    (hone : deviationProducts (qs.take (qs.length / 2)) (qs.drop (qs.length / 2)) ^ 2 ≤
      squaredDeviations (qs.take (qs.length / 2)) * squaredDeviations (qs.drop (qs.length / 2)))
    (hε : 0 ≤ ε)
    (hd : 0 ≤ (correlationSquare (qs.take (qs.length / 2)) (qs.drop (qs.length / 2))).1 * d - ε)
    (hlo : ((correlationSquare (qs.take (qs.length / 2)) (qs.drop (qs.length / 2))).1 * d - ε) ^ 2 ≤
      (correlationSquare (qs.take (qs.length / 2)) (qs.drop (qs.length / 2))).2)
    (hhi : (correlationSquare (qs.take (qs.length / 2)) (qs.drop (qs.length / 2))).2 ≤
      ((correlationSquare (qs.take (qs.length / 2)) (qs.drop (qs.length / 2))).1 * d + ε) ^ 2) :
    |pearsonCorrelation (qs.map (↑) : List ℝ) - (d : ℝ)| ≤ (ε : ℝ) := by
  have sign : (correlationSquare (qs.take (qs.length / 2)) (qs.drop (qs.length / 2))).1 = 1 ∨
      (correlationSquare (qs.take (qs.length / 2)) (qs.drop (qs.length / 2))).1 = -1 := by
    unfold correlationSquare
    split_ifs
    · exact Or.inl rfl
    · exact Or.inr rfl
  unfold pearsonCorrelation
  rw [List.length_map, ← List.map_take, ← List.map_drop, correlation_eq_of_rat hu hv hone]
  exact signed_sqrt_within_of_rat sign hε hd hlo hhi

/-!
## Invariance

The laws that `invariance` states for `pearson_correlation` in
`src/features.json`.
-/

theorem squaredDeviations_offset (xs : List ℝ) (c : ℝ) :
    squaredDeviations (xs.map (· + c)) = squaredDeviations xs := by
  cases xs with
  | nil => rfl
  | cons x rest =>
    simp only [squaredDeviations, mean_offset (x :: rest) c (List.cons_ne_nil x rest),
      List.map_map, Function.comp_def, add_sub_add_right_eq_sub]

theorem squaredDeviations_neg (xs : List ℝ) :
    squaredDeviations (xs.map (-·)) = squaredDeviations xs := by
  simp only [squaredDeviations, mean_neg, List.map_map, Function.comp_def]
  congr 1
  apply List.map_congr_left
  intro x _
  ring

theorem deviationProducts_offset (xs ys : List ℝ) (c : ℝ) (hx : xs ≠ []) (hy : ys ≠ []) :
    deviationProducts (xs.map (· + c)) (ys.map (· + c)) = deviationProducts xs ys := by
  simp only [deviationProducts, mean_offset xs c hx, mean_offset ys c hy, List.zip_map,
    List.map_map, Function.comp_def, Prod.map_fst, Prod.map_snd, add_sub_add_right_eq_sub]

theorem deviationProducts_neg (xs ys : List ℝ) :
    deviationProducts (xs.map (-·)) (ys.map (-·)) = deviationProducts xs ys := by
  simp only [deviationProducts, mean_neg, List.zip_map, List.map_map, Function.comp_def,
    Prod.map_fst, Prod.map_snd]
  congr 1
  apply List.map_congr_left
  intro pair _
  ring

theorem deviationProducts_comm (xs ys : List ℝ) :
    deviationProducts xs ys = deviationProducts ys xs := by
  unfold deviationProducts
  rw [← List.zip_swap, List.map_map]
  congr 1
  apply List.map_congr_left
  intro pair _
  simp only [Function.comp_apply, Prod.fst_swap, Prod.snd_swap]
  ring

/-- `offset`: unchanged. -/
theorem correlation_offset (xs ys : List ℝ) (c : ℝ) :
    correlation (xs.map (· + c)) (ys.map (· + c)) = correlation xs ys := by
  by_cases hx : xs = []
  · subst hx
    simp [correlation, deviationProducts, squaredDeviations]
  by_cases hy : ys = []
  · subst hy
    simp [correlation, deviationProducts, squaredDeviations]
  rw [correlation, deviationProducts_offset xs ys c hx hy, squaredDeviations_offset,
    squaredDeviations_offset, correlation]

/-- `sign`: unchanged. -/
theorem correlation_neg (xs ys : List ℝ) :
    correlation (xs.map (-·)) (ys.map (-·)) = correlation xs ys := by
  rw [correlation, deviationProducts_neg, squaredDeviations_neg, squaredDeviations_neg,
    correlation]

/-- `swap`: unchanged. -/
theorem correlation_comm (xs ys : List ℝ) : correlation xs ys = correlation ys xs := by
  rw [correlation, deviationProducts_comm, mul_comm, correlation]

/-- `offset`: unchanged. -/
theorem pearsonCorrelation_offset (xs : List ℝ) (c : ℝ) :
    pearsonCorrelation (xs.map (· + c)) = pearsonCorrelation xs := by
  unfold pearsonCorrelation
  rw [List.length_map, ← List.map_take, ← List.map_drop, correlation_offset]

/-- `sign`: unchanged. -/
theorem pearsonCorrelation_neg (xs : List ℝ) :
    pearsonCorrelation (xs.map (-·)) = pearsonCorrelation xs := by
  unfold pearsonCorrelation
  rw [List.length_map, ← List.map_take, ← List.map_drop, correlation_neg]

/-- `swap`: unchanged. -/
theorem pearsonCorrelation_swap {first second : List ℝ} (h : first.length = second.length) :
    pearsonCorrelation (second ++ first) = pearsonCorrelation (first ++ second) := by
  have half : (first ++ second).length / 2 = first.length := by
    rw [List.length_append, ← h]
    omega
  have half' : (second ++ first).length / 2 = second.length := by
    rw [List.length_append, h]
    omega
  unfold pearsonCorrelation
  rw [half, half', List.take_left, List.drop_left, List.take_left, List.drop_left,
    correlation_comm]

end XtractSpec
