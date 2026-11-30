/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Interval

/-!
# The loudness of the Bark bands of a spectrum

The definition in `src/features.json` of `loudness`. The data is the
energies of the Bark bands of a spectrum, and the loudness is the sum of the
energies above zero, each to the power of 0.23.

A power of 0.23 has no rational value to compute. A theorem about a record
compares powers: an energy to the power of 0.23 is between two rationals of
zero or more when the 23rd power of the energy is between their 100th
powers. Those are rationals, which the kernel compares. The loudness is then
between the sums of those rationals, which the kernel compares with the
expected value.

The definition is the feature's only where the feature gives a result. The
library refuses a list of no energies and one of more than
`XTRACT_BARK_BANDS`.
-/

namespace XtractSpec

/-- The sum of the energies above zero, each to the power of 0.23. -/
noncomputable def loudness (xs : List ℝ) : ℝ :=
  ((xs.filter fun x => decide (0 < x)).map fun x => x ^ ((23 : ℝ) / 100)).sum

/-! ## A power of 0.23 between two rationals -/

/-- A rational of zero or more to the power of 0.23 is between two rationals of zero or more
when its 23rd power is between their 100th powers. -/
theorem between_power {q : ℚ} {bounds : ℚ × ℚ} (base : 0 ≤ q) (least : 0 ≤ bounds.1)
    (most : 0 ≤ bounds.2) (lower : bounds.1 ^ 100 ≤ q ^ 23) (upper : q ^ 23 ≤ bounds.2 ^ 100) :
    Between ((q : ℝ) ^ ((23 : ℝ) / 100)) bounds := by
  have baseR : (0 : ℝ) ≤ (q : ℝ) := by exact_mod_cast base
  have leastR : (0 : ℝ) ≤ (bounds.1 : ℝ) := by exact_mod_cast least
  have mostR : (0 : ℝ) ≤ (bounds.2 : ℝ) := by exact_mod_cast most
  have hundred : (100 : ℕ) ≠ 0 := by norm_num
  have power : (q : ℝ) ^ ((23 : ℝ) / 100) = ((q : ℝ) ^ 23) ^ (((100 : ℕ) : ℝ)⁻¹) := by
    rw [← Real.rpow_natCast, ← Real.rpow_mul baseR]
    norm_num
  rw [Between, power]
  constructor
  · calc (bounds.1 : ℝ) = ((bounds.1 : ℝ) ^ 100) ^ (((100 : ℕ) : ℝ)⁻¹) :=
        (Real.pow_rpow_inv_natCast leastR hundred).symm
      _ ≤ ((q : ℝ) ^ 23) ^ (((100 : ℕ) : ℝ)⁻¹) :=
        Real.rpow_le_rpow (pow_nonneg leastR _) (by exact_mod_cast lower) (by positivity)
  · calc ((q : ℝ) ^ 23) ^ (((100 : ℕ) : ℝ)⁻¹) ≤ ((bounds.2 : ℝ) ^ 100) ^ (((100 : ℕ) : ℝ)⁻¹) :=
        Real.rpow_le_rpow (pow_nonneg baseR _) (by exact_mod_cast upper) (by positivity)
      _ = (bounds.2 : ℝ) := Real.pow_rpow_inv_natCast mostR hundred

/-- There are as many pairs of bounds as rationals, each rational and both of its bounds are
zero or more, and the 23rd power of each rational is between the 100th powers of its
bounds. -/
def PowersBetween (qs : List ℚ) (bounds : List (ℚ × ℚ)) : Prop :=
  qs.length = bounds.length ∧
    ∀ pair ∈ qs.zip bounds,
      0 ≤ pair.1 ∧ 0 ≤ pair.2.1 ∧ 0 ≤ pair.2.2 ∧
        pair.2.1 ^ 100 ≤ pair.1 ^ 23 ∧ pair.1 ^ 23 ≤ pair.2.2 ^ 100

instance (qs : List ℚ) (bounds : List (ℚ × ℚ)) : Decidable (PowersBetween qs bounds) := by
  unfold PowersBetween
  infer_instance

/-- Each rational to the power of 0.23 is between the bounds at its place. -/
theorem powers_between {qs : List ℚ} {bounds : List (ℚ × ℚ)} (h : PowersBetween qs bounds) :
    List.Forall₂ Between (qs.map fun q : ℚ => (q : ℝ) ^ ((23 : ℝ) / 100)) bounds := by
  induction qs generalizing bounds with
  | nil =>
    cases bounds with
    | nil => exact .nil
    | cons _ _ => simp [PowersBetween] at h
  | cons q rest ih =>
    cases bounds with
    | nil => simp [PowersBetween] at h
    | cons pair others =>
      obtain ⟨count, each⟩ := h
      obtain ⟨base, least, most, lower, upper⟩ := each (q, pair) (by simp)
      exact .cons (between_power base least most lower upper)
        (ih ⟨by simpa using count, fun other hp => each other (by simp [hp])⟩)

/-! ## The loudness within a bound of an expected value -/

/-- The loudness is within a bound of an expected value when the energies above zero have
powers between rationals whose sums the expected value less the bound and the expected value
and the bound have between them. -/
theorem loudness_within {xs : List ℚ} {bounds : List (ℚ × ℚ)} {d ε : ℚ}
    (powers : PowersBetween (xs.filter fun x => decide (0 < x)) bounds)
    (hd : d - ε ≤ (Bounds.sum bounds).1 ∧ (Bounds.sum bounds).2 ≤ d + ε) :
    |loudness (xs.map (↑) : List ℝ) - (d : ℝ)| ≤ (ε : ℝ) := by
  have above : (xs.map (↑) : List ℝ).filter (fun x => decide (0 < x)) =
      (xs.filter fun x => decide (0 < x)).map (↑) := by
    rw [List.filter_map]
    congr 1
    apply List.filter_congr
    intro x _
    simp
  have value : loudness (xs.map (↑) : List ℝ) =
      ((xs.filter fun x => decide (0 < x)).map fun q : ℚ => (q : ℝ) ^ ((23 : ℝ) / 100)).sum := by
    unfold loudness
    rw [above, List.map_map]
    rfl
  rw [value]
  exact within_of_bounds (between_sum (powers_between powers)) hd

end XtractSpec
