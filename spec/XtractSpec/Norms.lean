/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Subframes

/-!
# Norms

The definition in `src/features.json` of `lnorm`. The norm is stated over ℝ
for any order. At an order of 2 it is the square root of a sum of squares,
which is stated over any ordered field and computes over ℚ, and a
certificate places that root by comparing squares.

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

end Ordered

/-- The norm of the values that the filter selects: the sum of the powers `p` of their
magnitudes, to the power `1 / p`, where `p` is the order given when it is above zero and 2 when
it is not. -/
noncomputable def lnorm (xs : List ℝ) (order : ℝ) (filter : ℕ) : ℝ :=
  ((selected filter xs).map fun x => |x| ^ (if 0 < order then order else 2)).sum ^
    (1 / (if 0 < order then order else 2))

/-- At an order of 2 the norm is the square root of the sum of the squares. -/
theorem lnorm_two (xs : List ℝ) (filter : ℕ) :
    lnorm xs 2 filter = Real.sqrt (selectedSquares xs filter) := by
  have squares : (fun x : ℝ => |x| ^ (2 : ℝ)) = fun x => x ^ 2 := by
    funext x
    rw [Real.rpow_two, sq_abs]
  unfold lnorm selectedSquares
  simp only [show (0 : ℝ) < 2 by norm_num, ↓reduceIte, squares]
  rw [Real.sqrt_eq_rpow]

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

/-!
## Invariance

The laws that `invariance` states for `lnorm` in `src/features.json`. The
order of the values does not matter with any filter. A change of sign
leaves the norm unchanged with the filter that selects every value, and
with either of the others it gives the norm that the other gives.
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

/-- `sign`: unchanged, with the filter that selects every value. -/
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

end XtractSpec
