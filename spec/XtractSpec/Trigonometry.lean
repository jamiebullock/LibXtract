/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Core.IntervalRat.Taylor
import XtractSpec.Interval

/-!
# Sines, cosines and arctangents between two rationals

The sine and the cosine of a rational are each between the two rationals of
LeanCert's Taylor enclosure, a Taylor sum of degree `taylorDegree` and a
bound on its remainder, which the kernel computes over the rationals in a
fraction of a second. π is between the two decimals of 20 places that
Mathlib proves it lies between.

The arctangent of a rational has no Taylor sum here. An angle inside the
quarter turn either side of 0 is at most the arctangent of a ratio when its
sine is at most the ratio times its cosine, and at least the arctangent when
its sine is at least that, since the tangent and the arctangent both
increase. `ArctanCertificate` is that comparison for two angles, which the
kernel decides, and `between_arctan` places the arctangent between them.
-/

namespace XtractSpec

open LeanCert.Core

/-- The degree of the Taylor sums, whose remainder is below 10 to the power -41 for an angle
up to π / 2. -/
def taylorDegree : ℕ := 40

/-- The bounds of the sine of a rational that its Taylor enclosure gives. -/
def sineBounds (q : ℚ) : ℚ × ℚ :=
  let enclosure := IntervalRat.sinComputable (IntervalRat.singleton q) taylorDegree
  (enclosure.lo, enclosure.hi)

/-- The bounds of the cosine of a rational that its Taylor enclosure gives. -/
def cosineBounds (q : ℚ) : ℚ × ℚ :=
  let enclosure := IntervalRat.cosComputable (IntervalRat.singleton q) taylorDegree
  (enclosure.lo, enclosure.hi)

theorem between_sin (q : ℚ) : Between (Real.sin q) (sineBounds q) :=
  IntervalRat.mem_sinComputable (IntervalRat.mem_singleton q) taylorDegree

theorem between_cos (q : ℚ) : Between (Real.cos q) (cosineBounds q) :=
  IntervalRat.mem_cosComputable (IntervalRat.mem_singleton q) taylorDegree

/-- π to 20 places. -/
def piBounds : ℚ × ℚ := (314159265358979323846 / 10 ^ 20, 314159265358979323847 / 10 ^ 20)

theorem between_pi : Between Real.pi piBounds := by
  constructor
  · have h := Real.pi_gt_d20
    simp only [piBounds]
    push_cast
    linarith
  · have h := Real.pi_lt_d20
    simp only [piBounds]
    push_cast
    linarith

/-- An angle above the opposite of half the lower bound of π and below that half. -/
def InsideQuarter (angle : ℚ) : Prop := -(piBounds.1 / 2) < angle ∧ angle < piBounds.1 / 2

instance (angle : ℚ) : Decidable (InsideQuarter angle) := by
  unfold InsideQuarter
  infer_instance

theorem inside_of_insideQuarter {angle : ℚ} (h : InsideQuarter angle) :
    -(Real.pi / 2) < angle ∧ (angle : ℝ) < Real.pi / 2 := by
  have pi := between_pi.1
  have lower : (-(piBounds.1 / 2 : ℚ) : ℝ) < angle := by exact_mod_cast h.1
  have upper : (angle : ℝ) < ((piBounds.1 / 2 : ℚ) : ℝ) := by exact_mod_cast h.2
  push_cast at lower upper
  constructor <;> linarith

/-- Both bounds are inside the quarter turn either side of 0, and the sine of the lower bound
is at most the ratio times its cosine and that of the upper bound at least the ratio times
its cosine, each by its Taylor enclosure. -/
def ArctanCertificate (ratio : ℚ) (bounds : ℚ × ℚ) : Prop :=
  InsideQuarter bounds.1 ∧ InsideQuarter bounds.2 ∧
    (sineBounds bounds.1).2 ≤ (Bounds.mul (Bounds.exactly ratio) (cosineBounds bounds.1)).1 ∧
    (Bounds.mul (Bounds.exactly ratio) (cosineBounds bounds.2)).2 ≤ (sineBounds bounds.2).1

instance (ratio : ℚ) (bounds : ℚ × ℚ) : Decidable (ArctanCertificate ratio bounds) := by
  unfold ArctanCertificate
  infer_instance

theorem between_arctan {ratio : ℚ} {bounds : ℚ × ℚ} (h : ArctanCertificate ratio bounds) :
    Between (Real.arctan ratio) bounds := by
  obtain ⟨lower, upper, below, above⟩ := h
  obtain ⟨l1, l2⟩ := inside_of_insideQuarter lower
  obtain ⟨u1, u2⟩ := inside_of_insideQuarter upper
  have cl := Real.cos_pos_of_mem_Ioo ⟨l1, l2⟩
  have cu := Real.cos_pos_of_mem_Ioo ⟨u1, u2⟩
  have tl := between_mul (between_exactly ratio) (between_cos bounds.1)
  have tu := between_mul (between_exactly ratio) (between_cos bounds.2)
  have sl := (between_sin bounds.1).2
  have su := (between_sin bounds.2).1
  have below' : ((sineBounds bounds.1).2 : ℝ) ≤
      ((Bounds.mul (Bounds.exactly ratio) (cosineBounds bounds.1)).1 : ℝ) := by
    exact_mod_cast below
  have above' : ((Bounds.mul (Bounds.exactly ratio) (cosineBounds bounds.2)).2 : ℝ) ≤
      ((sineBounds bounds.2).1 : ℝ) := by
    exact_mod_cast above
  constructor
  · rw [← Real.arctan_tan l1 l2, Real.arctan_le_arctan_iff, Real.tan_eq_sin_div_cos,
      div_le_iff₀ cl]
    linarith [tl.1]
  · rw [← Real.arctan_tan u1 u2, Real.arctan_le_arctan_iff, Real.tan_eq_sin_div_cos,
      le_div_iff₀ cu]
    linarith [tu.2]

end XtractSpec
