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
fraction of a second. π / 6 is the angle from 0 to π / 2 whose sine is
1/2, so π is between six times two decimals of 40 places whose sines the
enclosures place either side of 1/2.

The arctangent of a rational has no Taylor sum here. An angle inside the
quarter turn either side of 0 is at most the arctangent of a ratio when its
sine is at most the ratio times its cosine, and at least the arctangent when
its sine is at least that, since the tangent and the arctangent both
increase. `ArctanCertificate` is that comparison for two angles, which the
kernel decides, and `between_arctan` places the arctangent between them.

The angle 2π k / N of `k` parts of a turn of `N` is no rational. It is
between the two rationals that the bounds of π give, and the cosine and the
sine of every angle between those are between the two rationals of the
Taylor enclosure over that interval, of degree `turnDegree`, which covers
an angle up to a whole turn.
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

/-- A decimal of 40 places below π / 6. -/
def sixthBelow : ℚ := 5235987755982988730771072305465838140328 / 10 ^ 40

/-- The decimal one unit in the 40th place above `sixthBelow`, above π / 6. -/
def sixthAbove : ℚ := 5235987755982988730771072305465838140329 / 10 ^ 40

/-- Two rationals that π is between, six units in the 40th place apart. -/
def piBounds : ℚ × ℚ := (6 * sixthBelow, 6 * sixthAbove)

/-- An angle from 0 to 3/2 whose sine is below 1/2 is below π / 6, since the sine increases up
to π / 2. -/
theorem lt_sixth_of_sin_lt_half {a : ℚ} (inside : 0 ≤ a ∧ a ≤ 3 / 2)
    (h : (sineBounds a).2 < 1 / 2) : (a : ℝ) < Real.pi / 6 := by
  by_contra hle
  have hle := not_lt.mp hle
  have small : ((a : ℚ) : ℝ) ≤ ((3 / 2 : ℚ) : ℝ) := Rat.cast_le.mpr inside.2
  push_cast at small
  have higher : Real.sin (Real.pi / 6) ≤ Real.sin a :=
    Real.sin_le_sin_of_le_of_le_pi_div_two (by linarith [Real.pi_pos]) (by linarith [Real.pi_gt_three])
      hle
  rw [Real.sin_pi_div_six] at higher
  have below : ((sineBounds a).2 : ℝ) < ((1 / 2 : ℚ) : ℝ) := Rat.cast_lt.mpr h
  push_cast at below
  linarith [(between_sin a).2]

/-- An angle from 0 to 3/2 whose sine is above 1/2 is above π / 6. -/
theorem sixth_lt_of_half_lt_sin {b : ℚ} (inside : 0 ≤ b ∧ b ≤ 3 / 2)
    (h : 1 / 2 < (sineBounds b).1) : Real.pi / 6 < (b : ℝ) := by
  by_contra hle
  have hle := not_lt.mp hle
  have positive : ((0 : ℚ) : ℝ) ≤ ((b : ℚ) : ℝ) := Rat.cast_le.mpr inside.1
  push_cast at positive
  have lower : Real.sin b ≤ Real.sin (Real.pi / 6) :=
    Real.sin_le_sin_of_le_of_le_pi_div_two (by linarith [Real.pi_pos]) (by linarith [Real.pi_pos])
      hle
  rw [Real.sin_pi_div_six] at lower
  have above : ((1 / 2 : ℚ) : ℝ) < ((sineBounds b).1 : ℝ) := Rat.cast_lt.mpr h
  push_cast at above
  linarith [(between_sin b).1]

theorem between_pi : Between Real.pi piBounds := by
  have below := lt_sixth_of_sin_lt_half (a := sixthBelow) (by decide +kernel) (by decide +kernel)
  have above := sixth_lt_of_half_lt_sin (b := sixthAbove) (by decide +kernel) (by decide +kernel)
  constructor
  · simp only [piBounds]
    push_cast
    linarith
  · simp only [piBounds]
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

/-! ## Parts of a turn -/

/-- The degree of the Taylor sums of an angle up to a whole turn, whose remainder is below
10 to the power -45 there. -/
def turnDegree : ℕ := 70

theorem piBounds_le : piBounds.1 ≤ piBounds.2 := by
  norm_num [piBounds, sixthBelow, sixthAbove]

/-- The angles from `2 k / count` times the lower bound of π to that times its upper bound. -/
def turnInterval (k count : ℕ) : IntervalRat :=
  ⟨2 * k / count * piBounds.1, 2 * k / count * piBounds.2,
    mul_le_mul_of_nonneg_left piBounds_le (by positivity)⟩

theorem mem_turnInterval (k count : ℕ) :
    2 * Real.pi * k / count ∈ turnInterval k count := by
  have pi := between_pi
  have scale : (0 : ℝ) ≤ 2 * k / count := by positivity
  have reordered : 2 * Real.pi * k / count = 2 * k / count * Real.pi := by ring
  simp only [IntervalRat.mem_def, turnInterval]
  push_cast
  rw [reordered]
  exact ⟨mul_le_mul_of_nonneg_left (by exact_mod_cast pi.1) scale,
    mul_le_mul_of_nonneg_left (by exact_mod_cast pi.2) scale⟩

/-- The bounds are at or beyond those of the Taylor enclosure of the cosine of `k` parts of a
turn of `count`. -/
def TurnCosineCertificate (k count : ℕ) (bounds : ℚ × ℚ) : Prop :=
  bounds.1 ≤ (IntervalRat.cosComputable (turnInterval k count) turnDegree).lo ∧
    (IntervalRat.cosComputable (turnInterval k count) turnDegree).hi ≤ bounds.2

instance (k count : ℕ) (bounds : ℚ × ℚ) : Decidable (TurnCosineCertificate k count bounds) := by
  unfold TurnCosineCertificate
  infer_instance

/-- The bounds are at or beyond those of the Taylor enclosure of the sine of `k` parts of a
turn of `count`. -/
def TurnSineCertificate (k count : ℕ) (bounds : ℚ × ℚ) : Prop :=
  bounds.1 ≤ (IntervalRat.sinComputable (turnInterval k count) turnDegree).lo ∧
    (IntervalRat.sinComputable (turnInterval k count) turnDegree).hi ≤ bounds.2

instance (k count : ℕ) (bounds : ℚ × ℚ) : Decidable (TurnSineCertificate k count bounds) := by
  unfold TurnSineCertificate
  infer_instance

theorem between_cos_turn {k count : ℕ} {bounds : ℚ × ℚ} (h : TurnCosineCertificate k count bounds) :
    Between (Real.cos (2 * Real.pi * k / count)) bounds := by
  have enclosed := IntervalRat.mem_cosComputable (mem_turnInterval k count) turnDegree
  rw [IntervalRat.mem_def] at enclosed
  exact ⟨le_trans (by exact_mod_cast h.1) enclosed.1, le_trans enclosed.2 (by exact_mod_cast h.2)⟩

theorem between_sin_turn {k count : ℕ} {bounds : ℚ × ℚ} (h : TurnSineCertificate k count bounds) :
    Between (Real.sin (2 * Real.pi * k / count)) bounds := by
  have enclosed := IntervalRat.mem_sinComputable (mem_turnInterval k count) turnDegree
  rw [IntervalRat.mem_def] at enclosed
  exact ⟨le_trans (by exact_mod_cast h.1) enclosed.1, le_trans enclosed.2 (by exact_mod_cast h.2)⟩

/-- A whole number of turns more leaves a cosine unchanged. -/
theorem cos_turn_mod (j count : ℕ) (h : 0 < count) :
    Real.cos (2 * Real.pi * j / count) = Real.cos (2 * Real.pi * (j % count : ℕ) / count) := by
  have hc : (count : ℝ) ≠ 0 := by exact_mod_cast h.ne'
  have split : (2 * Real.pi * j / count : ℝ) =
      2 * Real.pi * (j % count : ℕ) / count + (j / count : ℕ) * (2 * Real.pi) := by
    conv_lhs => rw [← Nat.mod_add_div j count]
    push_cast
    field_simp
  rw [split, Real.cos_add_nat_mul_two_pi]

/-- A whole number of turns more leaves a sine unchanged. -/
theorem sin_turn_mod (j count : ℕ) (h : 0 < count) :
    Real.sin (2 * Real.pi * j / count) = Real.sin (2 * Real.pi * (j % count : ℕ) / count) := by
  have hc : (count : ℝ) ≠ 0 := by exact_mod_cast h.ne'
  have split : (2 * Real.pi * j / count : ℝ) =
      2 * Real.pi * (j % count : ℕ) / count + (j / count : ℕ) * (2 * Real.pi) := by
    conv_lhs => rw [← Nat.mod_add_div j count]
    push_cast
    field_simp
  rw [split, Real.sin_add_nat_mul_two_pi]

end XtractSpec
