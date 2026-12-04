/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Interval

/-!
# Bounds over integers at a fixed scale

A pair of integers stands for the two rationals that are those integers over
`2 ^ fixedBits`. The kernel adds and multiplies integers at a fraction of the
cost of rationals, and a product is shifted back to the scale: down for its
lower bound and up for its upper one. `Fixed` states that a real number is
between the two rationals, and `InFixed` that the real part and the
imaginary part of a complex number are each between theirs.
-/

namespace XtractSpec

/-- The binary places after the point. -/
def fixedBits : ℕ := 150

/-- Two integers that a number times `2 ^ fixedBits` is between. -/
abbrev FixedBounds := ℤ × ℤ

/-- The bounds of the real part of a complex number, then those of its imaginary part. -/
abbrev ComplexFixed := FixedBounds × FixedBounds

namespace FixedBounds

/-- The two rationals that the integers stand for. -/
def toRat (a : FixedBounds) : ℚ × ℚ := ((a.1 : ℚ) / 2 ^ fixedBits, (a.2 : ℚ) / 2 ^ fixedBits)

def add (a b : FixedBounds) : FixedBounds := (a.1 + b.1, a.2 + b.2)

def sub (a b : FixedBounds) : FixedBounds := (a.1 - b.2, a.2 - b.1)

/-- The least and the greatest of the four products, each shifted back to the scale: down for
the lower bound and up for the upper. -/
def mul (a b : FixedBounds) : FixedBounds :=
  ((min (min (a.1 * b.1) (a.1 * b.2)) (min (a.2 * b.1) (a.2 * b.2))) >>> fixedBits,
    -((-(max (max (a.1 * b.1) (a.1 * b.2)) (max (a.2 * b.1) (a.2 * b.2)))) >>> fixedBits))

/-- The integers either side of two rationals at the scale. -/
def ofBounds (b : ℚ × ℚ) : FixedBounds := (⌊b.1 * 2 ^ fixedBits⌋, ⌈b.2 * 2 ^ fixedBits⌉)

/-- The two rationals that the integers stand for, over `count`. -/
def overCount (count : ℕ) (a : FixedBounds) : ℚ × ℚ :=
  ((a.1 : ℚ) / 2 ^ fixedBits / count, (a.2 : ℚ) / 2 ^ fixedBits / count)

end FixedBounds

namespace ComplexFixed

def add (a b : ComplexFixed) : ComplexFixed := (FixedBounds.add a.1 b.1, FixedBounds.add a.2 b.2)

def sub (a b : ComplexFixed) : ComplexFixed := (FixedBounds.sub a.1 b.1, FixedBounds.sub a.2 b.2)

def mul (a b : ComplexFixed) : ComplexFixed :=
  (FixedBounds.sub (FixedBounds.mul a.1 b.1) (FixedBounds.mul a.2 b.2),
    FixedBounds.add (FixedBounds.mul a.1 b.2) (FixedBounds.mul a.2 b.1))

/-- The number 1. -/
def one : ComplexFixed := ((2 ^ fixedBits, 2 ^ fixedBits), (0, 0))

end ComplexFixed

/-- A real number is between the two rationals that the integers stand for. -/
def Fixed (x : ℝ) (a : FixedBounds) : Prop := Between x a.toRat

theorem fixed_lower {x : ℝ} {a : FixedBounds} (hx : Fixed x a) :
    (a.1 : ℝ) / 2 ^ fixedBits ≤ x := by
  have lower := hx.1
  simp only [FixedBounds.toRat] at lower
  exact_mod_cast lower

theorem fixed_upper {x : ℝ} {a : FixedBounds} (hx : Fixed x a) :
    x ≤ (a.2 : ℝ) / 2 ^ fixedBits := by
  have upper := hx.2
  simp only [FixedBounds.toRat] at upper
  exact_mod_cast upper

theorem fixed_of {x : ℝ} {a : FixedBounds} (lower : (a.1 : ℝ) / 2 ^ fixedBits ≤ x)
    (upper : x ≤ (a.2 : ℝ) / 2 ^ fixedBits) : Fixed x a := by
  refine ⟨?_, ?_⟩
  · simp only [FixedBounds.toRat]; exact_mod_cast lower
  · simp only [FixedBounds.toRat]; exact_mod_cast upper

theorem fixed_add {x y : ℝ} {a b : FixedBounds} (hx : Fixed x a) (hy : Fixed y b) :
    Fixed (x + y) (FixedBounds.add a b) := by
  refine fixed_of ?_ ?_
  · simp only [FixedBounds.add]; push_cast; rw [add_div]
    linarith [fixed_lower hx, fixed_lower hy]
  · simp only [FixedBounds.add]; push_cast; rw [add_div]
    linarith [fixed_upper hx, fixed_upper hy]

theorem fixed_sub {x y : ℝ} {a b : FixedBounds} (hx : Fixed x a) (hy : Fixed y b) :
    Fixed (x - y) (FixedBounds.sub a b) := by
  refine fixed_of ?_ ?_
  · simp only [FixedBounds.sub]; push_cast; rw [sub_div]
    linarith [fixed_lower hx, fixed_upper hy]
  · simp only [FixedBounds.sub]; push_cast; rw [sub_div]
    linarith [fixed_upper hx, fixed_lower hy]

/-- A shift down by the scale is at most the quotient. -/
theorem shift_le (m : ℤ) : ((m >>> fixedBits : ℤ) : ℚ) ≤ (m : ℚ) / 2 ^ fixedBits := by
  rw [Int.shiftRight_eq_div_pow, le_div_iff₀ (by positivity)]
  have floored := Int.ediv_mul_le m (show ((2 ^ fixedBits : ℕ) : ℤ) ≠ 0 by positivity)
  exact_mod_cast floored

theorem shift_lower {m a b : ℤ} (h : m ≤ a * b) :
    ((m >>> fixedBits : ℤ) : ℚ) / 2 ^ fixedBits ≤
      (a : ℚ) / 2 ^ fixedBits * ((b : ℚ) / 2 ^ fixedBits) := by
  have scale : (0 : ℚ) < 2 ^ fixedBits := by positivity
  have product : (m : ℚ) ≤ (a : ℚ) * b := by exact_mod_cast h
  calc ((m >>> fixedBits : ℤ) : ℚ) / 2 ^ fixedBits
      ≤ (m : ℚ) / 2 ^ fixedBits / 2 ^ fixedBits :=
        div_le_div_of_nonneg_right (shift_le m) scale.le
    _ ≤ (a : ℚ) * b / 2 ^ fixedBits / 2 ^ fixedBits := by gcongr
    _ = (a : ℚ) / 2 ^ fixedBits * ((b : ℚ) / 2 ^ fixedBits) := by ring

theorem shift_upper {m a b : ℤ} (h : a * b ≤ m) :
    (a : ℚ) / 2 ^ fixedBits * ((b : ℚ) / 2 ^ fixedBits) ≤
      ((-((-m) >>> fixedBits) : ℤ) : ℚ) / 2 ^ fixedBits := by
  have lower := shift_lower (m := -m) (a := -a) (b := b) (by rw [neg_mul]; exact neg_le_neg h)
  rw [Int.cast_neg, neg_div, neg_mul] at lower
  rw [Int.cast_neg, neg_div]
  linarith

theorem fixed_mul {x y : ℝ} {a b : FixedBounds} (hx : Fixed x a) (hy : Fixed y b) :
    Fixed (x * y) (FixedBounds.mul a b) := by
  have h := between_mul hx hy
  refine ⟨le_trans (Rat.cast_le.2 ?_) h.1, le_trans h.2 (Rat.cast_le.2 ?_)⟩
  · simp only [FixedBounds.toRat, FixedBounds.mul, Bounds.mul]
    exact le_min
      (le_min (shift_lower (min_le_of_left_le (min_le_left _ _)))
        (shift_lower (min_le_of_left_le (min_le_right _ _))))
      (le_min (shift_lower (min_le_of_right_le (min_le_left _ _)))
        (shift_lower (min_le_of_right_le (min_le_right _ _))))
  · simp only [FixedBounds.toRat, FixedBounds.mul, Bounds.mul]
    exact max_le
      (max_le (shift_upper (le_max_of_le_left (le_max_left _ _)))
        (shift_upper (le_max_of_le_left (le_max_right _ _))))
      (max_le (shift_upper (le_max_of_le_right (le_max_left _ _)))
        (shift_upper (le_max_of_le_right (le_max_right _ _))))

theorem fixed_ofBounds {x : ℝ} {b : ℚ × ℚ} (hx : Between x b) :
    Fixed x (FixedBounds.ofBounds b) := by
  have scale : (0 : ℚ) < 2 ^ fixedBits := by positivity
  have below : ((⌊b.1 * 2 ^ fixedBits⌋ : ℤ) : ℚ) / 2 ^ fixedBits ≤ b.1 := by
    rw [div_le_iff₀ scale]
    exact Int.floor_le _
  have above : b.2 ≤ ((⌈b.2 * 2 ^ fixedBits⌉ : ℤ) : ℚ) / 2 ^ fixedBits := by
    rw [le_div_iff₀ scale]
    exact Int.le_ceil _
  exact ⟨le_trans (Rat.cast_le.2 below) hx.1, le_trans hx.2 (Rat.cast_le.2 above)⟩

theorem between_over {x : ℝ} {a : FixedBounds} (count : ℕ) (hx : Fixed x a) :
    Between (x / (count : ℝ)) (FixedBounds.overCount count a) := by
  have hc : (0 : ℝ) ≤ count := Nat.cast_nonneg _
  refine ⟨?_, ?_⟩
  · simp only [FixedBounds.overCount]; push_cast
    exact div_le_div_of_nonneg_right (fixed_lower hx) hc
  · simp only [FixedBounds.overCount]; push_cast
    exact div_le_div_of_nonneg_right (fixed_upper hx) hc

/-- The real part and the imaginary part of a complex number are between their bounds. -/
def InFixed (z : ℂ) (b : ComplexFixed) : Prop := Fixed z.re b.1 ∧ Fixed z.im b.2

theorem inFixed_add {z w : ℂ} {a b : ComplexFixed} (hz : InFixed z a) (hw : InFixed w b) :
    InFixed (z + w) (ComplexFixed.add a b) :=
  ⟨by rw [Complex.add_re]; exact fixed_add hz.1 hw.1,
    by rw [Complex.add_im]; exact fixed_add hz.2 hw.2⟩

theorem inFixed_sub {z w : ℂ} {a b : ComplexFixed} (hz : InFixed z a) (hw : InFixed w b) :
    InFixed (z - w) (ComplexFixed.sub a b) :=
  ⟨by rw [Complex.sub_re]; exact fixed_sub hz.1 hw.1,
    by rw [Complex.sub_im]; exact fixed_sub hz.2 hw.2⟩

theorem inFixed_mul {z w : ℂ} {a b : ComplexFixed} (hz : InFixed z a) (hw : InFixed w b) :
    InFixed (z * w) (ComplexFixed.mul a b) :=
  ⟨by rw [Complex.mul_re]; exact fixed_sub (fixed_mul hz.1 hw.1) (fixed_mul hz.2 hw.2),
    by rw [Complex.mul_im]; exact fixed_add (fixed_mul hz.1 hw.2) (fixed_mul hz.2 hw.1)⟩

theorem inFixed_one : InFixed 1 ComplexFixed.one := by
  refine ⟨fixed_of ?_ ?_, fixed_of ?_ ?_⟩ <;> simp [ComplexFixed.one]

theorem inFixed_ofReal (q : ℚ) : InFixed ((q : ℝ) : ℂ) (FixedBounds.ofBounds (q, q), (0, 0)) := by
  refine ⟨fixed_ofBounds ?_, fixed_of ?_ ?_⟩
  · simpa [Bounds.exactly] using between_exactly q
  · simp
  · simp

end XtractSpec
