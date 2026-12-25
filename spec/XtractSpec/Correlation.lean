/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Peaks
import XtractSpec.Statistics
import XtractSpec.Subframes

/-!
# Correlation

The definitions in `src/features.json` of `pearson_correlation`,
`normalised_cross_correlation` and `cross_correlation_lag`. The data is two
frames of one length, the first and then the second. The sums of the
definition are stated over any field and compute over ℚ. The correlation is
a quotient by two square roots, stated over ℝ, and a certificate takes it as
the sign of its numerator times one square root of a rational.

Lean's division by zero is zero, so the correlation is zero here when either
frame is constant, where the library gives no result, and so is the
correlation at every lag. The lag of the largest correlation is found by the
search that the definition's rule for equal correlations describes, outward
from a lag of zero, and moved to the vertex of the parabola through that
correlation and the ones either side of it. Every correlation is a rational
over the same two square roots, which leave the order of the correlations and
the vertex of the parabola as they are, so the lag is a rational that the
sums of the products give. The frames of a list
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

/-- Each value less the mean of the values. -/
def deviations (xs : List α) : List α :=
  xs.map fun x => x - mean xs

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

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The index that the search keeps after looking the distance given either side of the middle
of the values: the index below the middle when its value is above the one kept, and then the
index above the middle when its value is above the one then kept. -/
def lagStep (values : List α) (middle best distance : ℕ) : ℕ :=
  if values.getD (if values.getD best 0 < values.getD (middle - distance) 0 then middle - distance
      else best) 0 < values.getD (middle + distance) 0
  then middle + distance
  else if values.getD best 0 < values.getD (middle - distance) 0 then middle - distance else best

/-- The index of the largest of the values, the nearest the middle of those equally large and
the lower of two as near, by a search outward from the middle. -/
def bestIndex (values : List α) (middle : ℕ) : ℕ :=
  (List.range' 1 middle).foldl (lagStep values middle) middle

/-- The place of the index `best` from the middle of the values, moved to the vertex of the
parabola through the value there and the values either side of it when it has both. A parabola
through three equal values has a `vertexOffset` of zero. -/
def vertexPlace (values : List α) (middle best : ℕ) : α :=
  (best : α) - (middle : α) +
    if 0 < best ∧ best + 1 < values.length then
      vertexOffset (values.getD (best - 1) 0) (values.getD best 0) (values.getD (best + 1) 0)
    else 0

end Ordered

/-- The correlation of two lists at each lag from one less than their length below zero to as
far above it: the sum of the products of their differences from their means at that lag, over
the square roots of the sums of the squares of those differences, limited to the range from -1
to 1. -/
noncomputable def laggedCorrelations (first second : List ℝ) : List ℝ :=
  (List.range (2 * first.length - 1)).map fun (index : ℕ) =>
    max (-1) (min 1
      (laggedProducts (deviations first) (deviations second)
          ((index : ℤ) - (first.length : ℤ) + 1) /
        (Real.sqrt (squaredDeviations first) * Real.sqrt (squaredDeviations second))))

/-- The correlation of the two frames of the data at each lag. -/
noncomputable def normalisedCrossCorrelation (xs : List ℝ) : List ℝ :=
  laggedCorrelations (xs.take (xs.length / 2)) (xs.drop (xs.length / 2))

/-- The lag at which the correlation of the two frames is largest, the least in magnitude of
those equally large and the one below zero of two that differ in sign, moved to the vertex of
the parabola through that correlation and the ones either side of it. -/
noncomputable def crossCorrelationLag (xs : List ℝ) : ℝ :=
  vertexPlace (normalisedCrossCorrelation xs) (xs.length / 2 - 1)
    (bestIndex (normalisedCrossCorrelation xs) (xs.length / 2 - 1))

/-- The sum of the products of the differences of two lists from their means at the lag of the
index given, counted from the lowest lag. -/
def laggedDeviationProducts (first second : List ℚ) (index : ℕ) : ℚ :=
  laggedProducts (deviations first) (deviations second) ((index : ℤ) - (first.length : ℤ) + 1)

/-- The sign of the correlation at each lag, and its square. -/
def laggedCorrelationSquares (first second : List ℚ) : List (ℚ × ℚ) :=
  (List.range (2 * first.length - 1)).map fun (index : ℕ) =>
    (if 0 ≤ laggedDeviationProducts first second index then 1 else -1,
      laggedDeviationProducts first second index ^ 2 /
        (squaredDeviations first * squaredDeviations second))

theorem deviations_cast (xs : List ℚ) :
    deviations (xs.map (↑) : List ℝ) = (deviations xs).map (↑) := by
  simp [deviations, mean_cast, List.map_map, Function.comp_def]

theorem laggedCorrelations_eq_of_rat {first second : List ℚ} (hu : 0 < squaredDeviations first)
    (hv : 0 < squaredDeviations second)
    (hone : ∀ index ∈ List.range (2 * first.length - 1),
      laggedDeviationProducts first second index ^ 2 ≤
        squaredDeviations first * squaredDeviations second) :
    laggedCorrelations (first.map (↑) : List ℝ) (second.map (↑)) =
      (laggedCorrelationSquares first second).map fun (p : ℚ × ℚ) =>
        (p.1 : ℝ) * Real.sqrt (p.2 : ℝ) := by
  unfold laggedCorrelations laggedCorrelationSquares
  rw [List.length_map, List.map_map]
  apply List.map_congr_left
  intro index hindex
  rw [deviations_cast, deviations_cast, laggedProducts_cast, squaredDeviations_cast,
    squaredDeviations_cast]
  exact limited_quotient_eq_of_rat _ _ _ hu hv (hone index hindex)

/-- The correlations at every lag are within the bounds of the expected values when both
frames vary, the square of each is at most 1, and each square is between the squares that its
bound gives. -/
theorem normalisedCrossCorrelation_within {qs : List ℚ} {expected : List (ℚ × ℚ)}
    (hu : 0 < squaredDeviations (qs.take (qs.length / 2)))
    (hv : 0 < squaredDeviations (qs.drop (qs.length / 2)))
    (hone : ∀ index ∈ List.range (2 * (qs.take (qs.length / 2)).length - 1),
      laggedDeviationProducts (qs.take (qs.length / 2)) (qs.drop (qs.length / 2)) index ^ 2 ≤
        squaredDeviations (qs.take (qs.length / 2)) * squaredDeviations (qs.drop (qs.length / 2)))
    (hsquares : EachSignedSquareWithin
      (laggedCorrelationSquares (qs.take (qs.length / 2)) (qs.drop (qs.length / 2))) expected) :
    EachWithin (normalisedCrossCorrelation (qs.map (↑) : List ℝ)) expected := by
  refine eachWithin_signed_sqrt_of_rat ?_ hsquares
  unfold normalisedCrossCorrelation
  rw [List.length_map, ← List.map_take, ← List.map_drop]
  exact laggedCorrelations_eq_of_rat hu hv hone

/-- The rationals times a number above zero, in the order of the rationals. -/
theorem scaledCast_strictMono {c : ℝ} (hc : 0 < c) : StrictMono fun q : ℚ => c * (q : ℝ) := by
  intro a b hab
  have real : (a : ℝ) < (b : ℝ) := by exact_mod_cast hab
  exact mul_lt_mul_of_pos_left real hc

theorem getD_scaledCast (values : List ℚ) (c : ℝ) (index : ℕ) :
    (values.map fun q : ℚ => c * (q : ℝ)).getD index 0 = c * ((values.getD index 0 : ℚ) : ℝ) := by
  simpa using
    List.getD_map (f := fun q : ℚ => c * (q : ℝ)) (l := values) (n := index) (d := 0)

theorem bestIndex_scaledCast (values : List ℚ) {c : ℝ} (hc : 0 < c) (middle : ℕ) :
    bestIndex (values.map fun q : ℚ => c * (q : ℝ)) middle = bestIndex values middle := by
  have order : ∀ a b : ℚ, c * (a : ℝ) < c * (b : ℝ) ↔ a < b :=
    fun a b => (scaledCast_strictMono hc).lt_iff_lt
  unfold bestIndex
  congr 1
  funext best distance
  unfold lagStep
  simp only [getD_scaledCast, order]

theorem vertexPlace_scaledCast (values : List ℚ) {c : ℝ} (hc : 0 < c) (middle best : ℕ) :
    vertexPlace (values.map fun q : ℚ => c * (q : ℝ)) middle best =
      ((vertexPlace values middle best : ℚ) : ℝ) := by
  unfold vertexPlace
  simp only [getD_scaledCast, List.length_map, vertexOffset_scale _ _ _ hc, vertexOffset_cast]
  split_ifs <;> push_cast <;> rfl

/-- The correlations at every lag are the sums of the products times one number above zero. -/
theorem laggedCorrelations_eq_scaled {first second : List ℚ} (hu : 0 < squaredDeviations first)
    (hv : 0 < squaredDeviations second)
    (hone : ∀ index ∈ List.range (2 * first.length - 1),
      laggedDeviationProducts first second index ^ 2 ≤
        squaredDeviations first * squaredDeviations second) :
    laggedCorrelations (first.map (↑) : List ℝ) (second.map (↑)) =
      ((List.range (2 * first.length - 1)).map (laggedDeviationProducts first second)).map
        fun q : ℚ => (Real.sqrt ((squaredDeviations first : ℚ) : ℝ) *
          Real.sqrt ((squaredDeviations second : ℚ) : ℝ))⁻¹ * (q : ℝ) := by
  have u0 : (0 : ℝ) < ((squaredDeviations first : ℚ) : ℝ) := by exact_mod_cast hu
  have v0 : (0 : ℝ) < ((squaredDeviations second : ℚ) : ℝ) := by exact_mod_cast hv
  have roots := mul_pos (Real.sqrt_pos.mpr u0) (Real.sqrt_pos.mpr v0)
  unfold laggedCorrelations
  rw [List.length_map, List.map_map]
  apply List.map_congr_left
  intro index hindex
  rw [deviations_cast, deviations_cast, laggedProducts_cast, squaredDeviations_cast,
    squaredDeviations_cast]
  have square : ((laggedDeviationProducts first second index : ℚ) : ℝ) ^ 2 ≤
      ((squaredDeviations first : ℚ) : ℝ) * ((squaredDeviations second : ℚ) : ℝ) := by
    exact_mod_cast hone index hindex
  have within := Real.abs_le_sqrt square
  rw [Real.sqrt_mul u0.le] at within
  obtain ⟨low, high⟩ := abs_le.mp within
  have atMostOne := (div_le_one roots).mpr high
  have atLeast := (le_div_iff₀ roots).mpr ((neg_one_mul _).trans_le low)
  change max (-1) (min 1 (((laggedDeviationProducts first second index : ℚ) : ℝ) / _)) = _
  rw [min_eq_right atMostOne, max_eq_right atLeast, div_eq_inv_mul]
  rfl

/-- The lag is the place that the sums of the products give, whose largest is at the index
`best`. -/
theorem crossCorrelationLag_eq_of_rat {qs : List ℚ} (best : ℕ)
    (hu : 0 < squaredDeviations (qs.take (qs.length / 2)))
    (hv : 0 < squaredDeviations (qs.drop (qs.length / 2)))
    (hone : ∀ index ∈ List.range (2 * (qs.take (qs.length / 2)).length - 1),
      laggedDeviationProducts (qs.take (qs.length / 2)) (qs.drop (qs.length / 2)) index ^ 2 ≤
        squaredDeviations (qs.take (qs.length / 2)) * squaredDeviations (qs.drop (qs.length / 2)))
    (hbest : bestIndex ((List.range (2 * (qs.take (qs.length / 2)).length - 1)).map
      (laggedDeviationProducts (qs.take (qs.length / 2)) (qs.drop (qs.length / 2))))
      (qs.length / 2 - 1) = best) :
    crossCorrelationLag (qs.map (↑) : List ℝ) =
      ((vertexPlace ((List.range (2 * (qs.take (qs.length / 2)).length - 1)).map
        (laggedDeviationProducts (qs.take (qs.length / 2)) (qs.drop (qs.length / 2))))
        (qs.length / 2 - 1) best : ℚ) : ℝ) := by
  have u0 : (0 : ℝ) < (squaredDeviations (qs.take (qs.length / 2)) : ℚ) := by exact_mod_cast hu
  have v0 : (0 : ℝ) < (squaredDeviations (qs.drop (qs.length / 2)) : ℚ) := by exact_mod_cast hv
  have scale := inv_pos.mpr (mul_pos (Real.sqrt_pos.mpr u0) (Real.sqrt_pos.mpr v0))
  unfold crossCorrelationLag normalisedCrossCorrelation
  rw [List.length_map, ← List.map_take, ← List.map_drop, laggedCorrelations_eq_scaled hu hv hone,
    bestIndex_scaledCast _ scale, vertexPlace_scaledCast _ scale, hbest]

/-!
## Invariance

The laws that `invariance` states for each feature in `src/features.json`.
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

theorem deviations_offset (xs : List ℝ) (c : ℝ) : deviations (xs.map (· + c)) = deviations xs := by
  cases xs with
  | nil => rfl
  | cons x rest =>
    simp only [deviations, mean_offset (x :: rest) c (List.cons_ne_nil x rest), List.map_map,
      Function.comp_def, add_sub_add_right_eq_sub]

theorem deviations_neg (xs : List ℝ) : deviations (xs.map (-·)) = (deviations xs).map (-·) := by
  simp only [deviations, mean_neg, List.map_map, Function.comp_def]
  apply List.map_congr_left
  intro x _
  ring

/-- `offset`: unchanged. -/
theorem laggedCorrelations_offset (first second : List ℝ) (c : ℝ) :
    laggedCorrelations (first.map (· + c)) (second.map (· + c)) =
      laggedCorrelations first second := by
  unfold laggedCorrelations
  rw [deviations_offset, deviations_offset, squaredDeviations_offset, squaredDeviations_offset,
    List.length_map]

/-- `sign`: unchanged. -/
theorem laggedCorrelations_neg (first second : List ℝ) :
    laggedCorrelations (first.map (-·)) (second.map (-·)) = laggedCorrelations first second := by
  unfold laggedCorrelations
  rw [deviations_neg, deviations_neg, squaredDeviations_neg, squaredDeviations_neg,
    List.length_map]
  apply List.map_congr_left
  intro index _
  rw [laggedProducts_neg]

/-- `swap`: reversed. -/
theorem laggedCorrelations_swap {first second : List ℝ} (h : first.length = second.length) :
    laggedCorrelations second first = (laggedCorrelations first second).reverse := by
  unfold laggedCorrelations
  rw [← h]
  apply List.ext_getElem
  · simp
  · intro index h₁ h₂
    have bound : index < 2 * first.length - 1 := by simpa using h₁
    simp only [List.getElem_map, List.getElem_range, List.getElem_reverse, List.length_map,
      List.length_range]
    rw [laggedProducts_swap, mul_comm (Real.sqrt (squaredDeviations second))]
    congr 5
    omega

/-- `offset`: unchanged. -/
theorem normalisedCrossCorrelation_offset (xs : List ℝ) (c : ℝ) :
    normalisedCrossCorrelation (xs.map (· + c)) = normalisedCrossCorrelation xs := by
  unfold normalisedCrossCorrelation
  rw [List.length_map, ← List.map_take, ← List.map_drop, laggedCorrelations_offset]

/-- `sign`: unchanged. -/
theorem normalisedCrossCorrelation_neg (xs : List ℝ) :
    normalisedCrossCorrelation (xs.map (-·)) = normalisedCrossCorrelation xs := by
  unfold normalisedCrossCorrelation
  rw [List.length_map, ← List.map_take, ← List.map_drop, laggedCorrelations_neg]

/-- `swap`: reversed. -/
theorem normalisedCrossCorrelation_swap {first second : List ℝ}
    (h : first.length = second.length) :
    normalisedCrossCorrelation (second ++ first) =
      (normalisedCrossCorrelation (first ++ second)).reverse := by
  have half : (first ++ second).length / 2 = first.length := by
    rw [List.length_append, ← h]
    omega
  have half' : (second ++ first).length / 2 = second.length := by
    rw [List.length_append, h]
    omega
  unfold normalisedCrossCorrelation
  rw [half, half', List.take_left, List.drop_left, List.take_left, List.drop_left,
    laggedCorrelations_swap h]

/-- `sign`: unchanged. -/
theorem crossCorrelationLag_neg (xs : List ℝ) :
    crossCorrelationLag (xs.map (-·)) = crossCorrelationLag xs := by
  unfold crossCorrelationLag
  rw [normalisedCrossCorrelation_neg, List.length_map]

/-!
## The level law

The level moves both series, which leaves every correlation and the lag of the largest.
-/

theorem deviations_scale (xs : List ℝ) (level : ℝ) :
    deviations (xs.map (level * ·)) = (deviations xs).map (level * ·) := by
  unfold deviations
  rw [mean_level, List.map_map, List.map_map]
  apply List.map_congr_left
  intro x _
  simp only [Function.comp_apply]
  ring

theorem squaredDeviations_scale (xs : List ℝ) (level : ℝ) :
    squaredDeviations (xs.map (level * ·)) = level ^ 2 * squaredDeviations xs := by
  unfold squaredDeviations
  rw [mean_level, List.map_map, ← List.sum_map_mul_left]
  congr 1
  apply List.map_congr_left
  intro x _
  simp only [Function.comp_apply]
  ring

theorem deviationProducts_scale (xs ys : List ℝ) (level : ℝ) :
    deviationProducts (xs.map (level * ·)) (ys.map (level * ·)) =
      level ^ 2 * deviationProducts xs ys := by
  unfold deviationProducts
  rw [mean_level, mean_level, List.zip_map, List.map_map, ← List.sum_map_mul_left]
  congr 1
  apply List.map_congr_left
  intro pair _
  simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd]
  ring

theorem roots_scale (a b : ℝ) {level : ℝ} (h : 0 < level) :
    Real.sqrt (level ^ 2 * a) * Real.sqrt (level ^ 2 * b) =
      level ^ 2 * (Real.sqrt a * Real.sqrt b) := by
  rw [Real.sqrt_mul (sq_nonneg _), Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq h.le]
  ring

theorem correlation_scale (xs ys : List ℝ) {level : ℝ} (h : 0 < level) :
    correlation (xs.map (level * ·)) (ys.map (level * ·)) = correlation xs ys := by
  unfold correlation
  rw [deviationProducts_scale, squaredDeviations_scale, squaredDeviations_scale, roots_scale _ _ h,
    mul_div_mul_left _ _ (pow_ne_zero 2 h.ne')]

/-- `level`: unit. -/
theorem pearsonCorrelation_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    pearsonCorrelation (xs.map (level * ·)) = pearsonCorrelation xs := by
  unfold pearsonCorrelation
  rw [List.length_map, ← List.map_take, ← List.map_drop, correlation_scale _ _ h]

/-- `level`: unit. -/
theorem normalisedCrossCorrelation_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    normalisedCrossCorrelation (xs.map (level * ·)) = normalisedCrossCorrelation xs := by
  unfold normalisedCrossCorrelation laggedCorrelations
  rw [List.length_map, ← List.map_take, ← List.map_drop, List.length_map]
  apply List.map_congr_left
  intro index _
  rw [deviations_scale, deviations_scale, laggedProducts_scale, squaredDeviations_scale,
    squaredDeviations_scale, roots_scale _ _ h, mul_div_mul_left _ _ (pow_ne_zero 2 h.ne')]

/-- `level`: unit. -/
theorem crossCorrelationLag_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    crossCorrelationLag (xs.map (level * ·)) = crossCorrelationLag xs := by
  unfold crossCorrelationLag
  rw [normalisedCrossCorrelation_level xs h, List.length_map]

end XtractSpec
