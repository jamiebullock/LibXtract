/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Interval
import XtractSpec.Trigonometry

/-!
# The discrete Fourier transform of a series

The definition in `src/features.json` of `spectrum`: for each bin `m` below
half the count `N` of the values, the real part of the sum of each value
`x_n` times `e^{-2πimn/N}`, over `N`, then the imaginary part of each. The
real part is the sum of each value times the cosine of `2π m n / N` and the
imaginary part the opposite of the sum of each value times the sine.

A theorem about a record has a theorem for the cosine and one for the sine
of each part `k` of a turn of `N`, which places it between two decimals by
the Taylor enclosure of `Trigonometry.lean`, and `spectrum_within` carries
those through the sums: the angle of `m n` parts is that of the remainder of
`m n` after division by `N`, whole turns less.

The library refuses a count that is not a power of two of at least 2.
-/

namespace XtractSpec

/-- The real part of bin `m` of the transform of the values, over their count: the sum of each
value times the cosine of `2π m n / N`, where `n` is its place, over the count `N`. -/
noncomputable def binReal (xs : List ℝ) (m : ℕ) : ℝ :=
  (xs.zipIdx.map fun p => p.1 * Real.cos (2 * Real.pi * (m * p.2 : ℕ) / xs.length)).sum /
    xs.length

/-- The imaginary part of bin `m` of the transform of the values, over their count: the
opposite of the sum of each value times the sine of `2π m n / N`, over the count `N`. -/
noncomputable def binImaginary (xs : List ℝ) (m : ℕ) : ℝ :=
  -(xs.zipIdx.map fun p => p.1 * Real.sin (2 * Real.pi * (m * p.2 : ℕ) / xs.length)).sum /
    xs.length

/-- The real part of each bin below half the count, then the imaginary part of each. -/
noncomputable def spectrum (xs : List ℝ) : List ℝ :=
  (List.range (xs.length / 2)).map (binReal xs) ++
    (List.range (xs.length / 2)).map (binImaginary xs)

/-!
## Laws

The level law and the law that `invariance` states for `spectrum` in
`src/features.json`.
-/

theorem binReal_scale (xs : List ℝ) (level : ℝ) (m : ℕ) :
    binReal (xs.map (level * ·)) m = level * binReal xs m := by
  simp only [binReal, List.length_map, List.zipIdx_map, List.map_map, Function.comp_def,
    Prod.map, id, mul_assoc, List.sum_map_mul_left, mul_div_assoc]

theorem binImaginary_scale (xs : List ℝ) (level : ℝ) (m : ℕ) :
    binImaginary (xs.map (level * ·)) m = level * binImaginary xs m := by
  simp only [binImaginary, List.length_map, List.zipIdx_map, List.map_map, Function.comp_def,
    Prod.map, id, mul_assoc, List.sum_map_mul_left]
  ring

/-- `level`: unit. -/
theorem spectrum_level (xs : List ℝ) (level : ℝ) :
    spectrum (xs.map (level * ·)) = (spectrum xs).map (level * ·) := by
  simp only [spectrum, List.length_map, List.map_append, List.map_map]
  congr 1 <;> apply List.map_congr_left <;> intro m _
  · exact binReal_scale xs level m
  · exact binImaginary_scale xs level m

/-- `sign`: negated. -/
theorem spectrum_neg (xs : List ℝ) : spectrum (xs.map (-·)) = (spectrum xs).map (-·) := by
  have negated : (fun x : ℝ => -x) = fun x => -1 * x := by
    funext x
    ring
  rw [negated]
  exact spectrum_level xs (-1)

/-! ## Bounds of a spectrum of rationals -/

/-- The bounds of the sum of each value times the function of its angle, for bin `m`: the bounds
of the function at the part `m n` of a turn of the count, which `table` gives at the remainder
of `m n` after division by the count. -/
def turnSumBounds (qs : List ℚ) (table : List (ℚ × ℚ)) (m : ℕ) : ℚ × ℚ :=
  Bounds.sum (qs.zipIdx.map fun p =>
    Bounds.mul (Bounds.exactly p.1) (table.getD (m * p.2 % qs.length) (0, 0)))

/-- The bounds of the real part of each bin, then those of the imaginary part of each, from the
bounds of the cosine and of the sine of each part of a turn of the count. -/
def spectrumBounds (qs : List ℚ) (cosines sines : List (ℚ × ℚ)) : List (ℚ × ℚ) :=
  (List.range (qs.length / 2)).map (fun m =>
      Bounds.mul (turnSumBounds qs cosines m) (Bounds.exactly (1 / qs.length))) ++
    (List.range (qs.length / 2)).map (fun m =>
      Bounds.neg (Bounds.mul (turnSumBounds qs sines m) (Bounds.exactly (1 / qs.length))))

theorem between_of_table {f : ℕ → ℝ} {table : List (ℚ × ℚ)} {count : ℕ}
    (h : List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (f k) b) (List.range count) table)
    {k : ℕ} (hk : k < count) : Between (f k) (table.getD k (0, 0)) := by
  have lengths := h.length_eq
  rw [List.length_range] at lengths
  have pointwise := List.forall₂_iff_get.mp h
  have entry := pointwise.2 k (by simpa using hk) (by omega)
  rw [List.getD_eq_getElem _ _ (show k < table.length by omega)]
  simpa using entry

/-- The sum of each value times a function of its angle that a whole number of turns leaves
unchanged is between the bounds that a table of the function at each part of a turn gives. -/
theorem between_turnSum {qs : List ℚ} {table : List (ℚ × ℚ)} (f : ℝ → ℝ)
    (periodic : ∀ j : ℕ, 0 < qs.length →
      f (2 * Real.pi * j / qs.length) = f (2 * Real.pi * (j % qs.length : ℕ) / qs.length))
    (h : List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (f (2 * Real.pi * k / qs.length)) b)
      (List.range qs.length) table) (m : ℕ) :
    Between ((qs.map (↑) : List ℝ).zipIdx.map fun p =>
        p.1 * f (2 * Real.pi * (m * p.2 : ℕ) / (qs.map (↑) : List ℝ).length)).sum
      (turnSumBounds qs table m) := by
  unfold turnSumBounds
  apply between_sum
  rw [List.length_map, List.zipIdx_map, List.map_map, List.forall₂_map_left_iff,
    List.forall₂_map_right_iff, List.forall₂_same]
  intro p hp
  have inside := List.mem_zipIdx' (x := p.1) (i := p.2) hp
  have positive : 0 < qs.length := by omega
  have entry := between_of_table (f := fun k => f (2 * Real.pi * k / qs.length)) h
    (Nat.mod_lt (m * p.2) positive)
  simp only [Function.comp_apply, Prod.map, id]
  rw [periodic _ positive]
  exact between_mul (between_exactly p.1) entry

/-- The spectrum is within the expected values when the bounds that the tables of the cosines
and the sines give are. -/
theorem spectrum_within {qs : List ℚ} {count : ℕ} {cosines sines expected : List (ℚ × ℚ)}
    (hcount : qs.length = count)
    (hcos : List.Forall₂
      (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * k / count)) b)
      (List.range count) cosines)
    (hsin : List.Forall₂
      (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.sin (2 * Real.pi * k / count)) b)
      (List.range count) sines)
    (hd : BoundsWithin (spectrumBounds qs cosines sines) expected) :
    EachWithin (spectrum (qs.map (↑) : List ℝ)) expected := by
  subst hcount
  refine eachWithin_of_between ?_ hd
  unfold spectrum spectrumBounds
  rw [List.length_map]
  apply List.rel_append
  · rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
    intro m _
    have sum := between_turnSum Real.cos (fun j hj => cos_turn_mod j qs.length hj) hcos m
    have scaled := between_mul sum (between_exactly (1 / qs.length))
    unfold binReal
    rw [div_eq_mul_inv]
    simpa using scaled
  · rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
    intro m _
    have sum := between_turnSum Real.sin (fun j hj => sin_turn_mod j qs.length hj) hsin m
    have scaled := between_neg (between_mul sum (between_exactly (1 / qs.length)))
    unfold binImaginary
    rw [neg_div, div_eq_mul_inv]
    simpa using scaled

end XtractSpec
