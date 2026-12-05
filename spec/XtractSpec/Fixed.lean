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

A pair of natural numbers stands the same way for bounds of a number that is
at least 0, which `FixedNat` states. The kernel has the arithmetic of natural
numbers built in, so a list of such bounds costs it a time in proportion to
its length. A difference is the larger of the difference and 0, and a
quotient is a product with the bounds of a reciprocal.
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

namespace FixedBounds

def sum (bounds : List FixedBounds) : FixedBounds := bounds.foldr add (0, 0)

end FixedBounds

theorem fixed_zero : Fixed 0 (0, 0) := fixed_of (by simp) (by simp)

theorem widen_of_scaled (n : ℕ) {x : ℝ} {a b c d : ℤ} (lower : (a : ℝ) / 2 ^ n ≤ x)
    (upper : x ≤ (b : ℝ) / 2 ^ n) (below : c ≤ a) (above : b ≤ d) :
    (c : ℝ) / 2 ^ n ≤ x ∧ x ≤ (d : ℝ) / 2 ^ n := by
  have scale : (0 : ℝ) < 2 ^ n := by positivity
  exact ⟨le_trans (div_le_div_of_nonneg_right (Int.cast_le.mpr below) scale.le) lower,
    le_trans upper (div_le_div_of_nonneg_right (Int.cast_le.mpr above) scale.le)⟩

/-- A number between two integers at the scale is between two that those are between. -/
theorem fixed_widen {x : ℝ} {a b : FixedBounds} (hx : Fixed x a) (below : b.1 ≤ a.1)
    (above : a.2 ≤ b.2) : Fixed x b :=
  have both := widen_of_scaled fixedBits (fixed_lower hx) (fixed_upper hx) below above
  fixed_of both.1 both.2

/-! ## Bounds over natural numbers -/

/-- Two natural numbers that a number at least 0 times `2 ^ fixedBits` is between. -/
abbrev NatBounds := ℕ × ℕ

namespace NatBounds

/-- The natural numbers either side of the larger of a rational and 0 at the scale. -/
def ofRat (q : ℚ) : NatBounds :=
  (q.num.toNat * 2 ^ fixedBits / q.den, (q.num.toNat * 2 ^ fixedBits + q.den - 1) / q.den)

/-- The natural numbers that two integers at least 0 are. -/
def ofFixed (a : FixedBounds) : NatBounds := (a.1.toNat, a.2.toNat)

def add (a b : NatBounds) : NatBounds := (a.1 + b.1, a.2 + b.2)

/-- Bounds of the larger of a difference and 0. -/
def sub (a b : NatBounds) : NatBounds := (a.1 - b.2, a.2 - b.1)

/-- Each product shifted back to the scale: down for the lower bound and up for the upper. -/
def mul (a b : NatBounds) : NatBounds :=
  ((a.1 * b.1) >>> fixedBits, (a.2 * b.2 + 2 ^ fixedBits - 1) >>> fixedBits)

/-- Bounds of the reciprocal of a number whose lower bound is above 0: the square of the scale
over each bound, down for the lower bound and up for the upper. -/
def inv (a : NatBounds) : NatBounds :=
  (2 ^ (2 * fixedBits) / a.2, (2 ^ (2 * fixedBits) + a.1 - 1) / a.1)

/-- Bounds of the smaller of two numbers. -/
def min (a b : NatBounds) : NatBounds := (Min.min a.1 b.1, Min.min a.2 b.2)

def sum (bounds : List NatBounds) : NatBounds := bounds.foldr add (0, 0)

/-- The integers either side of the difference of two numbers. -/
def difference (a b : NatBounds) : FixedBounds := ((a.1 : ℤ) - b.2, (a.2 : ℤ) - b.1)

end NatBounds

/-- The number is between the two rationals that the natural numbers stand for. -/
def FixedNat (x : ℝ) (a : NatBounds) : Prop :=
  (a.1 : ℝ) / 2 ^ fixedBits ≤ x ∧ x ≤ (a.2 : ℝ) / 2 ^ fixedBits

theorem le_ceilDiv_mul (m : ℕ) {d : ℕ} (positive : 0 < d) : m ≤ (m + d - 1) / d * d := by
  have := Nat.lt_div_mul_add positive (a := m + d - 1)
  omega

theorem cast_le_ceilDiv (m : ℕ) {d : ℕ} (positive : 0 < d) :
    (m : ℝ) / d ≤ (((m + d - 1) / d : ℕ) : ℝ) := by
  rw [div_le_iff₀ (by exact_mod_cast positive)]
  exact_mod_cast le_ceilDiv_mul m positive

/-!
Each step at a scale of `2 ^ n`. Lean cannot carry a hypothesis about the real number
`2 ^ fixedBits` through these proofs, so the theorems about `FixedNat` are these at `fixedBits`.
-/

theorem ofRat_of_scaled (n : ℕ) (q : ℚ) :
    ((q.num.toNat * 2 ^ n / q.den : ℕ) : ℝ) / 2 ^ n ≤ max (q : ℝ) 0 ∧
      max (q : ℝ) 0 ≤ (((q.num.toNat * 2 ^ n + q.den - 1) / q.den : ℕ) : ℝ) / 2 ^ n := by
  have scale : (0 : ℝ) < 2 ^ n := by positivity
  have den : (0 : ℝ) < q.den := by exact_mod_cast q.den_pos
  have value : max (q : ℝ) 0 = (q.num.toNat : ℝ) / q.den := by
    rw [Rat.cast_def]
    rcases le_total 0 q.num with h | h
    · have same : (q.num.toNat : ℝ) = (q.num : ℝ) := by
        rw [← Int.cast_natCast, Int.toNat_of_nonneg h]
      rw [same, max_eq_left (div_nonneg (by exact_mod_cast h) den.le)]
    · rw [Int.toNat_of_nonpos h, max_eq_right (div_nonpos_of_nonpos_of_nonneg (by exact_mod_cast h) den.le)]
      simp
  rw [value]
  constructor
  · calc ((q.num.toNat * 2 ^ n / q.den : ℕ) : ℝ) / 2 ^ n
        ≤ ((q.num.toNat * 2 ^ n : ℕ) : ℝ) / q.den / 2 ^ n :=
          div_le_div_of_nonneg_right Nat.cast_div_le scale.le
      _ = (q.num.toNat : ℝ) / q.den := by push_cast; field_simp
  · calc (q.num.toNat : ℝ) / q.den
        = ((q.num.toNat * 2 ^ n : ℕ) : ℝ) / q.den / 2 ^ n := by push_cast; field_simp
      _ ≤ (((q.num.toNat * 2 ^ n + q.den - 1) / q.den : ℕ) : ℝ) / 2 ^ n :=
          div_le_div_of_nonneg_right (cast_le_ceilDiv _ q.den_pos) scale.le

theorem sub_of_scaled (n : ℕ) {x y : ℝ} {a b c d : ℕ} (hx : (a : ℝ) / 2 ^ n ≤ x)
    (hx' : x ≤ (b : ℝ) / 2 ^ n) (hy : (c : ℝ) / 2 ^ n ≤ y) (hy' : y ≤ (d : ℝ) / 2 ^ n) :
    ((a - d : ℕ) : ℝ) / 2 ^ n ≤ max (x - y) 0 ∧ max (x - y) 0 ≤ ((b - c : ℕ) : ℝ) / 2 ^ n := by
  have scale : (0 : ℝ) < 2 ^ n := by positivity
  constructor
  · rcases le_total a d with h | h
    · rw [Nat.sub_eq_zero_of_le h, Nat.cast_zero, zero_div]
      exact le_max_right _ _
    · rw [Nat.cast_sub h, sub_div]
      exact le_trans (by linarith) (le_max_left _ _)
  · rcases le_total b c with h | h
    · have : (b : ℝ) / 2 ^ n ≤ (c : ℝ) / 2 ^ n :=
        div_le_div_of_nonneg_right (Nat.cast_le.mpr h) scale.le
      rw [Nat.sub_eq_zero_of_le h, Nat.cast_zero, zero_div]
      exact max_le (by linarith) le_rfl
    · have : (c : ℝ) / 2 ^ n ≤ (b : ℝ) / 2 ^ n :=
        div_le_div_of_nonneg_right (Nat.cast_le.mpr h) scale.le
      rw [Nat.cast_sub h, sub_div]
      exact max_le (by linarith) (by linarith)

theorem mul_of_scaled (n : ℕ) {x y : ℝ} {a b c d : ℕ} (hx : (a : ℝ) / 2 ^ n ≤ x)
    (hx' : x ≤ (b : ℝ) / 2 ^ n) (hy : (c : ℝ) / 2 ^ n ≤ y) (hy' : y ≤ (d : ℝ) / 2 ^ n) :
    (((a * c) >>> n : ℕ) : ℝ) / 2 ^ n ≤ x * y ∧
      x * y ≤ (((b * d + 2 ^ n - 1) >>> n : ℕ) : ℝ) / 2 ^ n := by
  have scale : (0 : ℝ) < 2 ^ n := by positivity
  have power : ((2 ^ n : ℕ) : ℝ) = 2 ^ n := by push_cast; rfl
  have first : (0 : ℝ) ≤ (a : ℝ) / 2 ^ n := div_nonneg (Nat.cast_nonneg a) scale.le
  have second : (0 : ℝ) ≤ (c : ℝ) / 2 ^ n := div_nonneg (Nat.cast_nonneg c) scale.le
  rw [Nat.shiftRight_eq_div_pow, Nat.shiftRight_eq_div_pow]
  constructor
  · calc ((a * c / 2 ^ n : ℕ) : ℝ) / 2 ^ n
        ≤ ((a * c : ℕ) : ℝ) / ((2 ^ n : ℕ) : ℝ) / 2 ^ n :=
          div_le_div_of_nonneg_right Nat.cast_div_le scale.le
      _ = (a : ℝ) / 2 ^ n * ((c : ℝ) / 2 ^ n) := by rw [power]; push_cast; field_simp
      _ ≤ x * y := mul_le_mul hx hy second (le_trans first hx)
  · calc x * y ≤ (b : ℝ) / 2 ^ n * ((d : ℝ) / 2 ^ n) :=
          mul_le_mul hx' hy' (le_trans second hy) (le_trans (le_trans first hx) hx')
      _ = ((b * d : ℕ) : ℝ) / ((2 ^ n : ℕ) : ℝ) / 2 ^ n := by rw [power]; push_cast; field_simp
      _ ≤ (((b * d + 2 ^ n - 1) / 2 ^ n : ℕ) : ℝ) / 2 ^ n :=
          div_le_div_of_nonneg_right (cast_le_ceilDiv _ (Nat.pos_of_ne_zero (by positivity)))
            scale.le

theorem inv_of_scaled (n : ℕ) {x : ℝ} {a b : ℕ} (lower : (a : ℝ) / 2 ^ n ≤ x)
    (upper : x ≤ (b : ℝ) / 2 ^ n) (positive : 0 < a) :
    ((2 ^ (2 * n) / b : ℕ) : ℝ) / 2 ^ n ≤ 1 / x ∧
      1 / x ≤ (((2 ^ (2 * n) + a - 1) / a : ℕ) : ℝ) / 2 ^ n := by
  have scale : (0 : ℝ) < 2 ^ n := by positivity
  have first : (0 : ℝ) < a := by exact_mod_cast positive
  have above : 0 < x := lt_of_lt_of_le (div_pos first scale) lower
  have second : (0 : ℝ) < b := by
    have := (le_div_iff₀ scale).mp upper
    nlinarith
  have squared : ((2 ^ (2 * n) : ℕ) : ℝ) = 2 ^ n * 2 ^ n := by
    push_cast
    rw [two_mul, pow_add]
  constructor
  · calc ((2 ^ (2 * n) / b : ℕ) : ℝ) / 2 ^ n
        ≤ ((2 ^ (2 * n) : ℕ) : ℝ) / b / 2 ^ n :=
          div_le_div_of_nonneg_right Nat.cast_div_le scale.le
      _ = 2 ^ n / b := by rw [squared]; field_simp
      _ ≤ 1 / x := by
        rw [div_le_div_iff₀ second above]
        have := (le_div_iff₀ scale).mp upper
        linarith
  · calc 1 / x ≤ 2 ^ n / a := by
          rw [div_le_div_iff₀ above first]
          have := (div_le_iff₀ scale).mp lower
          linarith
      _ = ((2 ^ (2 * n) : ℕ) : ℝ) / a / 2 ^ n := by rw [squared]; field_simp
      _ ≤ (((2 ^ (2 * n) + a - 1) / a : ℕ) : ℝ) / 2 ^ n :=
          div_le_div_of_nonneg_right (cast_le_ceilDiv _ positive) scale.le

theorem min_of_scaled (n : ℕ) {x y : ℝ} {a b c d : ℕ} (hx : (a : ℝ) / 2 ^ n ≤ x)
    (hx' : x ≤ (b : ℝ) / 2 ^ n) (hy : (c : ℝ) / 2 ^ n ≤ y) (hy' : y ≤ (d : ℝ) / 2 ^ n) :
    ((min a c : ℕ) : ℝ) / 2 ^ n ≤ min x y ∧ min x y ≤ ((min b d : ℕ) : ℝ) / 2 ^ n := by
  have scale : (0 : ℝ) < 2 ^ n := by positivity
  refine ⟨le_min (le_trans ?_ hx) (le_trans ?_ hy), ?_⟩
  · exact div_le_div_of_nonneg_right (Nat.cast_le.mpr (min_le_left a c)) scale.le
  · exact div_le_div_of_nonneg_right (Nat.cast_le.mpr (min_le_right a c)) scale.le
  · rw [Nat.cast_min, le_div_iff₀ scale]
    exact le_min
      (le_trans (mul_le_mul_of_nonneg_right (min_le_left x y) scale.le) ((le_div_iff₀ scale).mp hx'))
      (le_trans (mul_le_mul_of_nonneg_right (min_le_right x y) scale.le) ((le_div_iff₀ scale).mp hy'))

theorem add_of_scaled (n : ℕ) {x y : ℝ} {a b c d : ℕ} (hx : (a : ℝ) / 2 ^ n ≤ x)
    (hx' : x ≤ (b : ℝ) / 2 ^ n) (hy : (c : ℝ) / 2 ^ n ≤ y) (hy' : y ≤ (d : ℝ) / 2 ^ n) :
    ((a + c : ℕ) : ℝ) / 2 ^ n ≤ x + y ∧ x + y ≤ ((b + d : ℕ) : ℝ) / 2 ^ n := by
  constructor
  · rw [Nat.cast_add, add_div]
    linarith
  · rw [Nat.cast_add, add_div]
    linarith

theorem difference_of_scaled (n : ℕ) {x y : ℝ} {a b c d : ℕ} (hx : (a : ℝ) / 2 ^ n ≤ x)
    (hx' : x ≤ (b : ℝ) / 2 ^ n) (hy : (c : ℝ) / 2 ^ n ≤ y) (hy' : y ≤ (d : ℝ) / 2 ^ n) :
    (((a : ℤ) - d : ℤ) : ℝ) / 2 ^ n ≤ x - y ∧ x - y ≤ (((b : ℤ) - c : ℤ) : ℝ) / 2 ^ n := by
  constructor
  · rw [Int.cast_sub, Int.cast_natCast, Int.cast_natCast, sub_div]
    linarith
  · rw [Int.cast_sub, Int.cast_natCast, Int.cast_natCast, sub_div]
    linarith

theorem lt_of_scaled (n : ℕ) {x y : ℝ} {a b : ℕ} (hx : x ≤ (a : ℝ) / 2 ^ n)
    (hy : (b : ℝ) / 2 ^ n ≤ y) (h : a < b) : x < y := by
  have scale : (0 : ℝ) < 2 ^ n := by positivity
  have : (a : ℝ) / 2 ^ n < (b : ℝ) / 2 ^ n := div_lt_div_of_pos_right (Nat.cast_lt.mpr h) scale
  linarith

theorem le_of_scaled (n : ℕ) {x y : ℝ} {a b : ℕ} (hx : x ≤ (a : ℝ) / 2 ^ n)
    (hy : (b : ℝ) / 2 ^ n ≤ y) (h : a ≤ b) : x ≤ y := by
  have scale : (0 : ℝ) < 2 ^ n := by positivity
  have : (a : ℝ) / 2 ^ n ≤ (b : ℝ) / 2 ^ n :=
    div_le_div_of_nonneg_right (Nat.cast_le.mpr h) scale.le
  linarith

theorem ordered_of_scaled (n : ℕ) {x : ℝ} {a b : ℕ} (lower : (a : ℝ) / 2 ^ n ≤ x)
    (upper : x ≤ (b : ℝ) / 2 ^ n) : a ≤ b := by
  have scale : (0 : ℝ) < 2 ^ n := by positivity
  have := (div_le_div_iff_of_pos_right scale).mp (le_trans lower upper)
  exact_mod_cast this

theorem ofFixed_of_scaled (n : ℕ) {x : ℝ} {a b : ℤ} (lower : (a : ℝ) / 2 ^ n ≤ x)
    (upper : x ≤ (b : ℝ) / 2 ^ n) (positive : 0 ≤ a) :
    (a.toNat : ℝ) / 2 ^ n ≤ x ∧ x ≤ (b.toNat : ℝ) / 2 ^ n := by
  have scale : (0 : ℝ) < 2 ^ n := by positivity
  have ordered : a ≤ b := by
    have := (div_le_div_iff_of_pos_right scale).mp (le_trans lower upper)
    exact_mod_cast this
  have first : (a.toNat : ℝ) = (a : ℝ) := by rw [← Int.cast_natCast, Int.toNat_of_nonneg positive]
  have second : (b.toNat : ℝ) = (b : ℝ) := by
    rw [← Int.cast_natCast, Int.toNat_of_nonneg (le_trans positive ordered)]
  rw [first, second]
  exact ⟨lower, upper⟩

theorem fixedNat_zero : FixedNat 0 (0, 0) := by simp [FixedNat]

theorem eq_zero_of_fixedNat {x : ℝ} (hx : FixedNat x (0, 0)) : x = 0 :=
  le_antisymm (by simpa using hx.2) (by simpa using hx.1)

theorem fixedNat_ofRat (q : ℚ) : FixedNat (max (q : ℝ) 0) (NatBounds.ofRat q) :=
  ofRat_of_scaled fixedBits q

theorem fixedNat_ofRat_of_nonneg {q : ℚ} (positive : 0 ≤ q) :
    FixedNat (q : ℝ) (NatBounds.ofRat q) := by
  have := ofRat_of_scaled fixedBits q
  rw [max_eq_left (by exact_mod_cast positive)] at this
  exact this

theorem fixedNat_ofFixed {x : ℝ} {a : FixedBounds} (hx : Fixed x a) (positive : 0 ≤ a.1) :
    FixedNat x (NatBounds.ofFixed a) :=
  ofFixed_of_scaled fixedBits (fixed_lower hx) (fixed_upper hx) positive

theorem fixedNat_add {x y : ℝ} {a b : NatBounds} (hx : FixedNat x a) (hy : FixedNat y b) :
    FixedNat (x + y) (NatBounds.add a b) :=
  add_of_scaled fixedBits hx.1 hx.2 hy.1 hy.2

theorem fixedNat_sub {x y : ℝ} {a b : NatBounds} (hx : FixedNat x a) (hy : FixedNat y b) :
    FixedNat (max (x - y) 0) (NatBounds.sub a b) :=
  sub_of_scaled fixedBits hx.1 hx.2 hy.1 hy.2

theorem fixedNat_mul {x y : ℝ} {a b : NatBounds} (hx : FixedNat x a) (hy : FixedNat y b) :
    FixedNat (x * y) (NatBounds.mul a b) :=
  mul_of_scaled fixedBits hx.1 hx.2 hy.1 hy.2

theorem fixedNat_inv {x : ℝ} {a : NatBounds} (hx : FixedNat x a) (positive : 0 < a.1) :
    FixedNat (1 / x) (NatBounds.inv a) :=
  inv_of_scaled fixedBits hx.1 hx.2 positive

theorem fixedNat_min {x y : ℝ} {a b : NatBounds} (hx : FixedNat x a) (hy : FixedNat y b) :
    FixedNat (min x y) (NatBounds.min a b) :=
  min_of_scaled fixedBits hx.1 hx.2 hy.1 hy.2

theorem fixedNat_sum {xs : List ℝ} {bounds : List NatBounds}
    (h : List.Forall₂ FixedNat xs bounds) : FixedNat xs.sum (NatBounds.sum bounds) := by
  induction h with
  | nil => exact fixedNat_zero
  | cons head _ ih => exact fixedNat_add head ih

theorem fixed_difference {x y : ℝ} {a b : NatBounds} (hx : FixedNat x a) (hy : FixedNat y b) :
    Fixed (x - y) (NatBounds.difference a b) :=
  have both := difference_of_scaled fixedBits hx.1 hx.2 hy.1 hy.2
  fixed_of both.1 both.2

/-- A number below another when its upper bound is below the lower bound of the other. -/
theorem fixedNat_lt {x y : ℝ} {a b : NatBounds} (hx : FixedNat x a) (hy : FixedNat y b)
    (h : a.2 < b.1) : x < y :=
  lt_of_scaled fixedBits hx.2 hy.1 h

theorem fixedNat_le {x y : ℝ} {a b : NatBounds} (hx : FixedNat x a) (hy : FixedNat y b)
    (h : a.2 ≤ b.1) : x ≤ y :=
  le_of_scaled fixedBits hx.2 hy.1 h

theorem fixedNat_ordered {x : ℝ} {a : NatBounds} (hx : FixedNat x a) : a.1 ≤ a.2 :=
  ordered_of_scaled fixedBits hx.1 hx.2

theorem fixed_eq {x : ℝ} {a b : FixedBounds} (hx : Fixed x a) (same : a = b) : Fixed x b :=
  same ▸ hx

end XtractSpec
