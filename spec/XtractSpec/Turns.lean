/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Fixed
import XtractSpec.Trigonometry

/-!
# The cosines and the sines of every part of a turn

`turnCosines count` and `turnSines count` hold two rationals either side of
the cosine and of the sine of each part `k` of a turn of `count`, the angle
`2π k / count`. The number `e^{-2πi/count}` is between integers at a fixed
scale by the Taylor enclosures of `Trigonometry.lean` at one part, and each
entry is the one before times those bounds. `turnCosines_hold` and
`turnSines_hold` are about every count, so no theorem is stated for an
entry. A module of records states the list of a count once, the kernel
compares it with the one it computes, and `turnCosines_of_eq` and
`turnSines_of_eq` give the stated list to each certificate that reads it.
-/

namespace XtractSpec

open LeanCert.Core

/-- `count` values from `z`, each the one before times `step`. -/
def powersFrom {α : Type*} (mul : α → α → α) (step : α) : ℕ → α → List α
  | 0, _ => []
  | count + 1, z => z :: powersFrom mul step count (mul z step)

/-- Values that are related stay so through their products by related steps. -/
theorem forall₂_powers {α β : Type*} {R : α → β → Prop} {mul : α → α → α} {mul' : β → β → β}
    (hmul : ∀ {a a' : α} {b b' : β}, R a b → R a' b' → R (mul a a') (mul' b b'))
    {step : α} {step' : β} (hstep : R step step') (count : ℕ) :
    ∀ {z : α} {z' : β}, R z z' →
      List.Forall₂ R (powersFrom mul step count z) (powersFrom mul' step' count z') := by
  induction count with
  | zero => intro _ _ _; exact .nil
  | succ count ih => intro z z' hz; exact .cons hz (ih (hmul hz hstep))

theorem powersFrom_mul (ω : ℂ) (count : ℕ) (z : ℂ) :
    powersFrom (· * ·) ω count z = (List.range count).map fun k => z * ω ^ k := by
  induction count generalizing z with
  | zero => rfl
  | succ count ih =>
    rw [powersFrom, ih, List.range_succ_eq_map, List.map_cons, List.map_map, pow_zero, mul_one]
    congr 1
    apply List.map_congr_left
    intro k _
    simp only [Function.comp_apply, pow_succ']
    ring

/-- The number `e^{-2πi/count}`, whose power `k` has the cosine of `k` parts of a turn of the
count for its real part and the opposite of the sine for its imaginary part. -/
noncomputable def turnRoot (count : ℕ) : ℂ :=
  Complex.exp ((-(2 * Real.pi / count) : ℝ) * Complex.I)

theorem turnRoot_pow (count k : ℕ) :
    turnRoot count ^ k = Complex.exp ((-(2 * Real.pi * k / count) : ℝ) * Complex.I) := by
  rw [turnRoot, ← Complex.exp_nat_mul]
  congr 1
  push_cast
  ring

theorem turnRoot_pow_re (count k : ℕ) :
    (turnRoot count ^ k).re = Real.cos (2 * Real.pi * k / count) := by
  rw [turnRoot_pow, Complex.exp_ofReal_mul_I_re, Real.cos_neg]

theorem turnRoot_pow_im (count k : ℕ) :
    (turnRoot count ^ k).im = -Real.sin (2 * Real.pi * k / count) := by
  rw [turnRoot_pow, Complex.exp_ofReal_mul_I_im, Real.sin_neg]

/-- The integers either side of `e^{-2πi/count}` at the scale, from the Taylor enclosures of the
cosine and of the sine of one part of a turn. -/
def fixedOneTurn (count : ℕ) : ComplexFixed :=
  (FixedBounds.ofBounds
      ((IntervalRat.cosComputable (turnInterval 1 count) turnDegree).lo,
        (IntervalRat.cosComputable (turnInterval 1 count) turnDegree).hi),
    FixedBounds.ofBounds (Bounds.neg
      ((IntervalRat.sinComputable (turnInterval 1 count) turnDegree).lo,
        (IntervalRat.sinComputable (turnInterval 1 count) turnDegree).hi)))

theorem inFixed_turnRoot (count : ℕ) : InFixed (turnRoot count) (fixedOneTurn count) := by
  have real := turnRoot_pow_re count 1
  have imaginary := turnRoot_pow_im count 1
  rw [pow_one] at real imaginary
  refine ⟨?_, ?_⟩
  · rw [real]
    exact fixed_ofBounds (between_cos_turn (k := 1) (count := count) ⟨le_rfl, le_rfl⟩)
  · rw [imaginary]
    exact fixed_ofBounds
      (between_neg (between_sin_turn (k := 1) (count := count) ⟨le_rfl, le_rfl⟩))

/-- The integers either side of each power of `e^{-2πi/count}` below the count: each entry is
the one before times the bounds of the number. -/
def fixedTurns (count : ℕ) : List ComplexFixed :=
  powersFrom ComplexFixed.mul (fixedOneTurn count) count ComplexFixed.one

theorem fixedTurns_hold (count : ℕ) :
    List.Forall₂ (fun (k : ℕ) (b : ComplexFixed) => InFixed (turnRoot count ^ k) b)
      (List.range count) (fixedTurns count) := by
  have powers := forall₂_powers (R := InFixed) (mul := (· * ·)) (mul' := ComplexFixed.mul)
    inFixed_mul (inFixed_turnRoot count) count inFixed_one
  rw [powersFrom_mul, List.forall₂_map_left_iff] at powers
  simpa only [one_mul, fixedTurns] using powers

/-- The integers either side of the cosine of each part of a turn of the count. -/
def fixedCosines (count : ℕ) : List FixedBounds :=
  (fixedTurns count).map fun z => z.1

/-- A list that the integers of the cosines of a count are holds each cosine. -/
theorem fixedCosines_of_eq {count : ℕ} {table : List FixedBounds}
    (h : fixedCosines count = table) :
    List.Forall₂ (fun (k : ℕ) (b : FixedBounds) => Fixed (Real.cos (2 * Real.pi * k / count)) b)
      (List.range count) table := by
  subst h
  rw [fixedCosines, List.forall₂_map_right_iff]
  refine (fixedTurns_hold count).imp fun k b h => ?_
  rw [← turnRoot_pow_re]
  exact h.1

theorem fixed_of_table {f : ℕ → ℝ} {table : List FixedBounds} {count : ℕ}
    (h : List.Forall₂ (fun (k : ℕ) (b : FixedBounds) => Fixed (f k) b) (List.range count) table)
    {k : ℕ} (hk : k < count) : Fixed (f k) (table.getD k (0, 0)) := by
  have lengths := h.length_eq
  rw [List.length_range] at lengths
  have pointwise := List.forall₂_iff_get.mp h
  have entry := pointwise.2 k (by simpa using hk) (by omega)
  rw [List.getD_eq_getElem _ _ (show k < table.length by omega)]
  simpa using entry

/-- Two rationals either side of the cosine of each part of a turn of the count. -/
def turnCosines (count : ℕ) : List (ℚ × ℚ) :=
  (fixedTurns count).map fun z => z.1.toRat

/-- Two rationals either side of the sine of each part of a turn of the count. -/
def turnSines (count : ℕ) : List (ℚ × ℚ) :=
  (fixedTurns count).map fun z => Bounds.neg z.2.toRat

theorem turnCosines_hold (count : ℕ) :
    List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * k / count)) b)
      (List.range count) (turnCosines count) := by
  rw [turnCosines, List.forall₂_map_right_iff]
  refine (fixedTurns_hold count).imp fun k b h => ?_
  rw [← turnRoot_pow_re]
  exact h.1

theorem turnSines_hold (count : ℕ) :
    List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.sin (2 * Real.pi * k / count)) b)
      (List.range count) (turnSines count) := by
  rw [turnSines, List.forall₂_map_right_iff]
  refine (fixedTurns_hold count).imp fun k b h => ?_
  have opposite := between_neg h.2
  rwa [turnRoot_pow_im, neg_neg] at opposite

/-- A list that the table of the cosines of a count is holds each cosine. -/
theorem turnCosines_of_eq {count : ℕ} {table : List (ℚ × ℚ)} (h : turnCosines count = table) :
    List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * k / count)) b)
      (List.range count) table :=
  h ▸ turnCosines_hold count

/-- A list that the table of the sines of a count is holds each sine. -/
theorem turnSines_of_eq {count : ℕ} {table : List (ℚ × ℚ)} (h : turnSines count = table) :
    List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.sin (2 * Real.pi * k / count)) b)
      (List.range count) table :=
  h ▸ turnSines_hold count

end XtractSpec
