/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Packed
import XtractSpec.Temporal

/-!
# A series against itself at every lag

The definitions in `src/features.json` of `autocorrelation`, `amdf` and
`asdf`. The result of each has one value for each lag from zero to the count of the
values less one, and the value at a lag is a sum over each value of the
series and the value that lag after it. A definition is stated over any
field, or any ordered one: over ℝ it is the specification, and over ℚ it
computes, which gives its values at a series of doubles exactly.

`autocorrelation_fft` has the definition of `autocorrelation`, which the
library computes there by a transform of the series padded to twice its
length.

The result of no values is empty, and the library refuses a series of no
values.
-/

namespace XtractSpec

section Field

variable {α : Type*} [Field α]

/-- For each lag, the sum of the terms that `term` gives for each value and the value that lag
after it, over the count of the values. -/
def atEveryLag (term : α → α → α) (xs : List α) : List α :=
  (List.range xs.length).map fun lag =>
    ((xs.zip (xs.drop lag)).map fun pair => term pair.1 pair.2).sum / (xs.length : α)

/-- For each lag, the sum of the products of each value and the value that lag after it, over
the count of the values. -/
def autocorrelation (xs : List α) : List α :=
  atEveryLag (fun a b => a * b) xs

/-- For each lag, the sum of the squared differences between each value and the value that lag
after it, over the count of the values. -/
def asdf (xs : List α) : List α :=
  atEveryLag (fun a b => (a - b) ^ 2) xs

end Field

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- For each lag, the sum of the distances between each value and the value that lag after it,
over the count of the values. -/
def amdf (xs : List α) : List α :=
  atEveryLag (fun a b => |a - b|) xs

end Ordered

/-! ## Evaluation over ℚ -/

theorem atEveryLag_cast (term : ℚ → ℚ → ℚ) (real : ℝ → ℝ → ℝ)
    (same : ∀ a b : ℚ, real (a : ℝ) (b : ℝ) = ((term a b : ℚ) : ℝ)) (xs : List ℚ) :
    atEveryLag real (xs.map (↑) : List ℝ) = (atEveryLag term xs).map (↑) := by
  unfold atEveryLag
  rw [List.length_map, List.map_map]
  apply List.map_congr_left
  intro lag _
  simp only [Function.comp_apply]
  rw [← List.map_drop, List.zip_map, List.map_map]
  simp [Function.comp_def, same]

theorem autocorrelation_cast (xs : List ℚ) :
    autocorrelation (xs.map (↑) : List ℝ) = (autocorrelation xs).map (↑) :=
  atEveryLag_cast _ _ (by intro a b; push_cast; rfl) xs

theorem amdf_cast (xs : List ℚ) : amdf (xs.map (↑) : List ℝ) = (amdf xs).map (↑) :=
  atEveryLag_cast _ _ (by intro a b; push_cast; rfl) xs

theorem asdf_cast (xs : List ℚ) : asdf (xs.map (↑) : List ℝ) = (asdf xs).map (↑) :=
  atEveryLag_cast _ _ (by intro a b; push_cast; rfl) xs

/-!
## Invariance

The laws that `invariance` states for each feature in `src/features.json`.
-/

/-- A term that is the same for two values and for their negations gives the same result for a
series and for its negation. -/
theorem atEveryLag_neg (term : ℝ → ℝ → ℝ) (even : ∀ a b : ℝ, term (-a) (-b) = term a b)
    (xs : List ℝ) : atEveryLag term (xs.map (-·)) = atEveryLag term xs := by
  unfold atEveryLag
  rw [List.length_map]
  apply List.map_congr_left
  intro lag _
  rw [← List.map_drop, List.zip_map, List.map_map]
  simp [Function.comp_def, even]

/-- A term that is the same for two values either way round gives the same result for a series
and for its reversal. -/
theorem atEveryLag_reverse (term : ℝ → ℝ → ℝ) (symmetric : ∀ a b : ℝ, term b a = term a b)
    (xs : List ℝ) : atEveryLag term xs.reverse = atEveryLag term xs := by
  unfold atEveryLag
  rw [List.length_reverse]
  apply List.map_congr_left
  intro lag _
  rw [zip_drop_reverse, List.map_reverse, List.sum_reverse, List.map_map]
  simp [Function.comp_def, symmetric]

/-- A term that is the same for two values and for the two with one amount added gives the same
result for a series and for the series offset. -/
theorem atEveryLag_offset (term : ℝ → ℝ → ℝ) (c : ℝ)
    (same : ∀ a b : ℝ, term (a + c) (b + c) = term a b) (xs : List ℝ) :
    atEveryLag term (xs.map (· + c)) = atEveryLag term xs := by
  unfold atEveryLag
  rw [List.length_map]
  apply List.map_congr_left
  intro lag _
  rw [← List.map_drop, List.zip_map, List.map_map]
  simp [Function.comp_def, same]

/-- A term that two values times a level multiply by a factor gives a result that the factor
multiplies. -/
theorem atEveryLag_scale (term : ℝ → ℝ → ℝ) (level factor : ℝ)
    (scaled : ∀ a b : ℝ, term (level * a) (level * b) = factor * term a b) (xs : List ℝ) :
    atEveryLag term (xs.map (level * ·)) = (atEveryLag term xs).map (factor * ·) := by
  unfold atEveryLag
  rw [List.length_map, List.map_map]
  apply List.map_congr_left
  intro lag _
  rw [← List.map_drop, List.zip_map, List.map_map]
  simp only [Function.comp_def, Prod.map, scaled, List.sum_map_mul_left, mul_div_assoc]

/-- `level`: unit. -/
theorem autocorrelation_level (xs : List ℝ) (level : ℝ) :
    autocorrelation (xs.map (level * ·)) = (autocorrelation xs).map (level ^ 2 * ·) :=
  atEveryLag_scale _ _ _ (by intro a b; ring) xs

/-- `sign`: unchanged. -/
theorem autocorrelation_neg (xs : List ℝ) : autocorrelation (xs.map (-·)) = autocorrelation xs :=
  atEveryLag_neg _ (by intro a b; ring) xs

/-- `reversal`: unchanged. -/
theorem autocorrelation_reverse (xs : List ℝ) : autocorrelation xs.reverse = autocorrelation xs :=
  atEveryLag_reverse _ (by intro a b; ring) xs

/-- `offset`: unchanged. -/
theorem amdf_offset (xs : List ℝ) (c : ℝ) : amdf (xs.map (· + c)) = amdf xs :=
  atEveryLag_offset _ c (by intro a b; congr 1; ring) xs

/-- `sign`: unchanged. -/
theorem amdf_neg (xs : List ℝ) : amdf (xs.map (-·)) = amdf xs :=
  atEveryLag_neg _ (by intro a b; rw [← abs_neg]; congr 1; ring) xs

/-- `reversal`: unchanged. -/
theorem amdf_reverse (xs : List ℝ) : amdf xs.reverse = amdf xs :=
  atEveryLag_reverse _ (by intro a b; exact abs_sub_comm b a) xs

/-- `level`: unit. -/
theorem amdf_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    amdf (xs.map (level * ·)) = (amdf xs).map (level * ·) :=
  atEveryLag_scale _ _ _ (by intro a b; rw [← mul_sub, abs_mul, abs_of_pos h]) xs

/-- `offset`: unchanged. -/
theorem asdf_offset (xs : List ℝ) (c : ℝ) : asdf (xs.map (· + c)) = asdf xs :=
  atEveryLag_offset _ c (by intro a b; ring) xs

/-- `sign`: unchanged. -/
theorem asdf_neg (xs : List ℝ) : asdf (xs.map (-·)) = asdf xs :=
  atEveryLag_neg _ (by intro a b; ring) xs

/-- `reversal`: unchanged. -/
theorem asdf_reverse (xs : List ℝ) : asdf xs.reverse = asdf xs :=
  atEveryLag_reverse _ (by intro a b; ring) xs

/-- `level`: unit. -/
theorem asdf_level (xs : List ℝ) (level : ℝ) :
    asdf (xs.map (level * ·)) = (asdf xs).map (level ^ 2 * ·) :=
  atEveryLag_scale _ _ _ (by intro a b; ring) xs

/-!
## Evaluation in whole numbers

The values of a series of doubles are each a whole number over one power of two, `K`. A term
of a sum is then a whole number over `K` or over its square, so each result is a sum of whole
numbers over a whole number, which the kernel takes without the lowest terms of a fraction.
-/

/-- For each lag, the sum of the terms that `term` gives for each whole number and the one that
lag after it. -/
def sumsAtEveryLag (term : ℤ → ℤ → ℤ) (Xs : List ℤ) : List ℤ :=
  (List.range Xs.length).map fun lag =>
    ((Xs.zip (Xs.drop lag)).map fun pair => term pair.1 pair.2).sum

theorem atEveryLag_whole (term : ℤ → ℤ → ℤ) (real : ℝ → ℝ → ℝ)
    (same : ∀ A B : ℤ, real (A : ℝ) (B : ℝ) = ((term A B : ℤ) : ℝ)) (Xs : List ℤ) :
    atEveryLag real (Xs.map (↑) : List ℝ) =
      (sumsAtEveryLag term Xs).map fun S : ℤ => (S : ℝ) / (Xs.length : ℝ) := by
  unfold atEveryLag sumsAtEveryLag
  rw [List.length_map, List.map_map]
  apply List.map_congr_left
  intro lag _
  simp only [Function.comp_apply]
  rw [← List.map_drop, List.zip_map, List.map_map]
  simp [Function.comp_def, same]

/-- The autocorrelation of doubles that are each a whole number over `K`, from the sums of the
products of the numerators of the doubles times `K`. -/
theorem autocorrelation_cast_whole (xs : List ℚ) (K : ℕ)
    (whole : xs = (xs.map fun x : ℚ => (x * K).num).map fun X : ℤ => (X : ℚ) / K) :
    autocorrelation (xs.map (↑) : List ℝ) =
      ((sumsAtEveryLag (fun A B => A * B) (xs.map fun x : ℚ => (x * K).num)).map
        fun S : ℤ => ((S, (K : ℤ) ^ 2 * (xs.length : ℤ)) : ℤ × ℤ)).map
          fun value => (value.1 : ℝ) / value.2 := by
  generalize xs.map (fun x : ℚ => (x * K).num) = Xs at whole ⊢
  subst whole
  rw [map_cast_over_whole, autocorrelation_level]
  unfold autocorrelation
  rw [atEveryLag_whole (fun A B => A * B) _ (by intro A B; push_cast; rfl), List.map_map,
    List.map_map]
  refine List.map_congr_left fun S _ => ?_
  simp only [Function.comp, List.length_map]
  push_cast
  ring

/-- The autocorrelation of doubles that are each a whole number over `K`, from one product of
two integers: the numerators of the doubles times `K`, at most `M` in magnitude, packed at a
half base `H` above the count of the values times `M` squared (`Packed.lean`). -/
theorem autocorrelation_cast_packed (xs : List ℚ) (K depth : ℕ) {H M : ℤ}
    (fits : xs.length ≤ 2 ^ depth)
    (whole : xs = (xs.map fun x : ℚ => (x * K).num).map fun X : ℤ => (X : ℚ) / K)
    (hM : ∀ X ∈ xs.map (fun x : ℚ => (x * K).num), |X| ≤ M)
    (hH : (xs.length : ℤ) * (M * M) < H) :
    autocorrelation (xs.map (↑) : List ℝ) =
      ((lagSumsPacked H depth (xs.map fun x : ℚ => (x * K).num)).map
        fun S : ℤ => ((S, (K : ℤ) ^ 2 * (xs.length : ℤ)) : ℤ × ℤ)).map
          fun value => (value.1 : ℝ) / value.2 := by
  rw [autocorrelation_cast_whole xs K whole, ← lagSums_eq_packed _ (by rwa [List.length_map]) hM
    (by rwa [List.length_map])]
  rfl

/-- The squared differences of doubles that are each a whole number over `K`, from the sums of
the squared differences of the numerators of the doubles times `K`. -/
theorem asdf_cast_whole (xs : List ℚ) (K : ℕ)
    (whole : xs = (xs.map fun x : ℚ => (x * K).num).map fun X : ℤ => (X : ℚ) / K) :
    asdf (xs.map (↑) : List ℝ) =
      ((sumsAtEveryLag (fun A B => (A - B) ^ 2) (xs.map fun x : ℚ => (x * K).num)).map
        fun S : ℤ => ((S, (K : ℤ) ^ 2 * (xs.length : ℤ)) : ℤ × ℤ)).map
          fun value => (value.1 : ℝ) / value.2 := by
  generalize xs.map (fun x : ℚ => (x * K).num) = Xs at whole ⊢
  subst whole
  rw [map_cast_over_whole, asdf_level]
  unfold asdf
  rw [atEveryLag_whole (fun A B => (A - B) ^ 2) _ (by intro A B; push_cast; rfl), List.map_map,
    List.map_map]
  refine List.map_congr_left fun S _ => ?_
  simp only [Function.comp, List.length_map]
  push_cast
  ring

/-- The distances of doubles that are each a whole number over `K`, which is above zero, from
the sums of the distances of the numerators of the doubles times `K`. -/
theorem amdf_cast_whole (xs : List ℚ) (K : ℕ) (positive : 0 < K)
    (whole : xs = (xs.map fun x : ℚ => (x * K).num).map fun X : ℤ => (X : ℚ) / K) :
    amdf (xs.map (↑) : List ℝ) =
      ((sumsAtEveryLag (fun A B => |A - B|) (xs.map fun x : ℚ => (x * K).num)).map
        fun S : ℤ => ((S, (K : ℤ) * (xs.length : ℤ)) : ℤ × ℤ)).map
          fun value => (value.1 : ℝ) / value.2 := by
  have level : (0 : ℝ) < 1 / K := by positivity
  generalize xs.map (fun x : ℚ => (x * K).num) = Xs at whole ⊢
  subst whole
  rw [map_cast_over_whole, amdf_level _ level]
  unfold amdf
  rw [atEveryLag_whole (fun A B => |A - B|) _ (by intro A B; push_cast; rfl), List.map_map,
    List.map_map]
  refine List.map_congr_left fun S _ => ?_
  simp only [Function.comp, List.length_map]
  push_cast
  ring

end XtractSpec
