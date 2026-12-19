/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Fourier

/-!
# The Nyquist coefficient of a series

The definition in `src/features.json` of `nyquist_coefficient`: the sum of
the values with alternating signs, the first taken as it is, over their
count. It is stated over any field: over ℝ it is the specification, and over
ℚ it computes, which gives its value at a series of doubles exactly.

`nyquistCoefficient_eq_binReal` and `binImaginary_half` say what the
coefficient is of: for an even count `N` of values it is the real part of bin
`N / 2` of the transform that `Fourier.lean` defines, and the imaginary part
of that bin is zero.

The library refuses an odd count and a count below 2. The coefficient of no
values is zero here, since Lean's division by zero is zero.
-/

namespace XtractSpec

section Field

variable {α : Type*} [Field α]

/-- The sum of the values with alternating signs, the first taken as it is, over their count. -/
def nyquistCoefficient (xs : List α) : α :=
  xs.alternatingSum / (xs.length : α)

end Field

/-! ## Evaluation over ℚ -/

theorem alternatingSum_cast (xs : List ℚ) :
    (xs.map (↑) : List ℝ).alternatingSum = ((xs.alternatingSum : ℚ) : ℝ) := by
  induction xs with
  | nil => simp
  | cons x rest ih => simp [List.alternatingSum_cons, ih]

theorem nyquistCoefficient_cast (xs : List ℚ) :
    nyquistCoefficient (xs.map (↑) : List ℝ) = ((nyquistCoefficient xs : ℚ) : ℝ) := by
  simp [nyquistCoefficient, alternatingSum_cast]

/-!
## Invariance

The level law and the laws that `invariance` states for `nyquist_coefficient`
in `src/features.json`. `offset` and `reversal` are stated for an even count
of values, which is every count the library accepts: at an odd count the
alternating signs of a constant do not cancel, and the last value keeps the
sign of the first.
-/

theorem alternatingSum_scale (xs : List ℝ) (level : ℝ) :
    (xs.map (level * ·)).alternatingSum = level * xs.alternatingSum := by
  induction xs with
  | nil => simp
  | cons x rest ih =>
    simp only [List.map_cons, List.alternatingSum_cons, ih]
    ring

/-- `level`: unit. -/
theorem nyquistCoefficient_level (xs : List ℝ) (level : ℝ) :
    nyquistCoefficient (xs.map (level * ·)) = level * nyquistCoefficient xs := by
  unfold nyquistCoefficient
  rw [alternatingSum_scale, List.length_map, mul_div_assoc]

/-- `sign`: negated. -/
theorem nyquistCoefficient_neg (xs : List ℝ) :
    nyquistCoefficient (xs.map (-·)) = -nyquistCoefficient xs := by
  have negated : (fun x : ℝ => -x) = fun x => -1 * x := by
    funext x
    ring
  rw [negated, nyquistCoefficient_level]
  ring

/-- A constant added to every value adds itself to the alternating sum of an odd count of them
and nothing to that of an even count. -/
theorem alternatingSum_offset (xs : List ℝ) (c : ℝ) :
    (xs.map (· + c)).alternatingSum = xs.alternatingSum + if Even xs.length then 0 else c := by
  induction xs with
  | nil => simp
  | cons x rest ih =>
    simp only [List.map_cons, List.alternatingSum_cons, ih, List.length_cons, Nat.even_add_one]
    by_cases h : Even rest.length
    · simp only [h, not_true_eq_false, ite_true, ite_false]
      ring
    · simp only [h, not_false_eq_true, ite_true, ite_false]
      ring

/-- `offset`: unchanged. -/
theorem nyquistCoefficient_offset (xs : List ℝ) (c : ℝ) (h : Even xs.length) :
    nyquistCoefficient (xs.map (· + c)) = nyquistCoefficient xs := by
  unfold nyquistCoefficient
  rw [alternatingSum_offset, List.length_map]
  simp only [h, ite_true, add_zero]

/-- `reversal`: negated. -/
theorem nyquistCoefficient_reverse (xs : List ℝ) (h : Even xs.length) :
    nyquistCoefficient xs.reverse = -nyquistCoefficient xs := by
  unfold nyquistCoefficient
  rw [List.alternatingSum_reverse, List.length_reverse, (Even.add_one h).neg_one_pow, neg_smul,
    one_smul, neg_div]

/-!
## The bin of the transform

The cosine of `2π (N / 2) n / N` is 1 at an even place `n` and -1 at an odd
one, and the sine is 0 at every place.
-/

theorem sum_zipIdx_alternating (xs : List ℝ) (k : ℕ) :
    ((xs.zipIdx k).map fun p => p.1 * (-1 : ℝ) ^ p.2).sum = (-1) ^ k * xs.alternatingSum := by
  induction xs generalizing k with
  | nil => simp
  | cons x rest ih =>
    simp only [List.zipIdx_cons, List.map_cons, List.sum_cons, ih, List.alternatingSum_cons,
      pow_succ]
    ring

/-- The angle of bin `N / 2` at place `n` is `n` half turns, for an even count `N` above 0. -/
theorem half_turns {m : ℕ} (h : 0 < m) (n : ℕ) :
    2 * Real.pi * ((m * n : ℕ) : ℝ) / ((m + m : ℕ) : ℝ) = (n : ℝ) * Real.pi := by
  have positive : (m : ℝ) ≠ 0 := by exact_mod_cast h.ne'
  push_cast
  field_simp
  ring

/-- The coefficient is the real part of the bin at half the count of an even count of values. -/
theorem nyquistCoefficient_eq_binReal (xs : List ℝ) (h : Even xs.length) :
    nyquistCoefficient xs = binReal xs (xs.length / 2) := by
  obtain ⟨m, hm⟩ := h
  rcases Nat.eq_zero_or_pos m with zero | positive
  · have empty : xs = [] := List.length_eq_zero_iff.mp (by omega)
    subst empty
    simp [nyquistCoefficient, binReal]
  · have half : xs.length / 2 = m := by omega
    unfold nyquistCoefficient binReal
    rw [half, hm]
    congr 1
    rw [← one_mul xs.alternatingSum, ← pow_zero (-1 : ℝ), ← sum_zipIdx_alternating xs 0]
    congr 1
    apply List.map_congr_left
    intro p _
    rw [half_turns positive, Real.cos_nat_mul_pi]

/-- The imaginary part of the bin at half the count of an even count of values is zero. -/
theorem binImaginary_half (xs : List ℝ) (h : Even xs.length) :
    binImaginary xs (xs.length / 2) = 0 := by
  obtain ⟨m, hm⟩ := h
  rcases Nat.eq_zero_or_pos m with zero | positive
  · have empty : xs = [] := List.length_eq_zero_iff.mp (by omega)
    subst empty
    simp [binImaginary]
  · have half : xs.length / 2 = m := by omega
    have vanishes : (xs.zipIdx.map fun p =>
        p.1 * Real.sin (2 * Real.pi * ((m * p.2 : ℕ) : ℝ) / ((m + m : ℕ) : ℝ))) =
        xs.zipIdx.map fun _ => (0 : ℝ) := by
      apply List.map_congr_left
      intro p _
      rw [half_turns positive, Real.sin_nat_mul_pi, mul_zero]
    unfold binImaginary
    rw [half, hm, vanishes]
    simp

end XtractSpec
