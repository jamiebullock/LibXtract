/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Turns

/-!
# A windowed frame

The definition in `src/features.json` of `windowed`: each value of the data
times the value of a window at its place, with the window as
`xtract_init_window()` builds it for a length and a type. A record of
reference values gives those two numbers, and the theorems here are about the
window and the product together. The types have the numbers that the
library gives them: 0 Gauss, 1 Hamming, 2 Hann, 3 Bartlett, 4 triangular,
5 Bartlett-Hann, 6 Blackman, 7 Kaiser and 8 Blackman-Harris.

The Bartlett and the triangular window are rational at every length. The
five windows with cosines are rational where the cosines are, and a window of
seven values has its angles at multiples of a sixth of a turn, whose cosines
are 1, 1/2, -1/2 and -1. At any other count `windowed_within` takes two
rationals either side of each cosine from the powers of a root of unity over
the integers of `Fixed.lean`. The Gauss and the Kaiser window are defined
here and no theorem gives a value of theirs.

A definition is the library's only where the library builds a window, which
is from a length of 2: a window of one value divides by zero here.
-/

namespace XtractSpec

section Field

variable {α : Type*} [Field α]

/-- Each value of the data times the value of the window at its place. -/
def windowed (window xs : List α) : List α :=
  List.zipWith (· * ·) xs window

end Field

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The window of the library's type number, of `count` values, with `cosine m n` for the
cosine of `m` times the angle `2 π n / (count - 1)`. Types 0 and 7, the Gauss and the Kaiser
window, are not a sum of cosines and have no value here. -/
def windowWith (cosine : ℕ → ℕ → α) (type count : ℕ) : List α :=
  (List.range count).map fun n =>
    match type with
    | 1 => 27 / 50 - 23 / 50 * cosine 1 n
    | 2 => 1 / 2 * (1 - cosine 1 n)
    | 3 => 1 - |2 * (n : α) / ((count : α) - 1) - 1|
    | 4 => 2 / (count : α) * ((count : α) / 2 - |(n : α) - ((count : α) - 1) / 2|)
    | 5 => 31 / 50 - 12 / 25 * |(n : α) / ((count : α) - 1) - 1 / 2| - 19 / 50 * cosine 1 n
    | 6 => 21 / 50 - 1 / 2 * cosine 1 n + 2 / 25 * cosine 2 n
    | 8 => 287 / 800 - 48829 / 100000 * cosine 1 n + 883 / 6250 * cosine 2 n
        - 73 / 6250 * cosine 3 n
    | _ => 0

end Ordered

/-- The cosine of `m` times the angle of value `n` of a window of `count` values. -/
noncomputable def windowCosine (count m n : ℕ) : ℝ :=
  Real.cos (m * (2 * Real.pi * n / ((count : ℝ) - 1)))

/-- The modified Bessel function of the first kind and order 0, by its power series. -/
noncomputable def besselI0 (x : ℝ) : ℝ :=
  ∑' k : ℕ, ((x / 2) ^ k / (k.factorial : ℝ)) ^ 2

/-- The window of the library's type number, of `count` values. -/
noncomputable def window (type count : ℕ) : List ℝ :=
  match type with
  | 0 => (List.range count).map fun n =>
      Real.exp (-(1 / 2) * (((n : ℝ) - ((count : ℝ) - 1) / 2) / (2 / 5 * ((count : ℝ) - 1) / 2)) ^ 2)
  | 7 => (List.range count).map fun n =>
      besselI0 (3 * Real.pi * Real.sqrt (1 - (2 * (n : ℝ) / ((count : ℝ) - 1) - 1) ^ 2)) /
        besselI0 (3 * Real.pi)
  | type => windowWith (windowCosine count) type count

/-- The cosine of each multiple of a sixth of a turn, by the multiple modulo 6. -/
def sixthCosine (k : ℕ) : ℚ :=
  match k % 6 with
  | 0 => 1
  | 1 => 1 / 2
  | 2 => -1 / 2
  | 3 => -1
  | 4 => -1 / 2
  | _ => 1 / 2

/-- The cosine of each multiple of a quarter of a turn, by the multiple modulo 4. -/
def quarterCosine (k : ℕ) : ℚ :=
  match k % 4 with
  | 0 => 1
  | 2 => -1
  | _ => 0

/-! ## Evaluation over ℚ -/

theorem cos_nat_mul_pi_div_two (k : ℕ) :
    Real.cos (k * (Real.pi / 2)) = (quarterCosine k : ℝ) := by
  have split : (k : ℝ) * (Real.pi / 2) = (k % 4 : ℕ) * (Real.pi / 2) + (k / 4 : ℕ) * (2 * Real.pi) := by
    have := Nat.mod_add_div k 4
    have cast : (k : ℝ) = ((k % 4 : ℕ) : ℝ) + 4 * ((k / 4 : ℕ) : ℝ) := by exact_mod_cast this.symm
    rw [cast]
    ring
  rw [split, Real.cos_add_nat_mul_two_pi]
  have bound : k % 4 < 4 := Nat.mod_lt _ (by norm_num)
  unfold quarterCosine
  interval_cases h : k % 4
  · simp
  · simp
  · have : ((2 : ℕ) : ℝ) * (Real.pi / 2) = Real.pi := by push_cast; ring
    rw [this, Real.cos_pi]
    norm_num
  · have : ((3 : ℕ) : ℝ) * (Real.pi / 2) = Real.pi / 2 + Real.pi := by push_cast; ring
    rw [this, Real.cos_add_pi, Real.cos_pi_div_two]
    norm_num

theorem cos_nat_mul_pi_div_three (k : ℕ) :
    Real.cos (k * (Real.pi / 3)) = (sixthCosine k : ℝ) := by
  have split : (k : ℝ) * (Real.pi / 3) = (k % 6 : ℕ) * (Real.pi / 3) + (k / 6 : ℕ) * (2 * Real.pi) := by
    have := Nat.mod_add_div k 6
    have cast : (k : ℝ) = ((k % 6 : ℕ) : ℝ) + 6 * ((k / 6 : ℕ) : ℝ) := by exact_mod_cast this.symm
    rw [cast]
    ring
  rw [split, Real.cos_add_nat_mul_two_pi]
  have bound : k % 6 < 6 := Nat.mod_lt _ (by norm_num)
  unfold sixthCosine
  interval_cases h : k % 6
  · simp
  · simp [Real.cos_pi_div_three]
  · have : ((2 : ℕ) : ℝ) * (Real.pi / 3) = Real.pi - Real.pi / 3 := by push_cast; ring
    rw [this, Real.cos_pi_sub, Real.cos_pi_div_three]
    norm_num
  · have : ((3 : ℕ) : ℝ) * (Real.pi / 3) = Real.pi := by push_cast; ring
    rw [this, Real.cos_pi]
    norm_num
  · have : ((4 : ℕ) : ℝ) * (Real.pi / 3) = Real.pi / 3 + Real.pi := by push_cast; ring
    rw [this, Real.cos_add_pi, Real.cos_pi_div_three]
    norm_num
  · have : ((5 : ℕ) : ℝ) * (Real.pi / 3) = 2 * Real.pi - Real.pi / 3 := by push_cast; ring
    rw [this, Real.cos_two_pi_sub, Real.cos_pi_div_three]
    norm_num

/-- In a window of seven values the angle is a multiple of a sixth of a turn. -/
theorem windowCosine_seven (m n : ℕ) : windowCosine 7 m n = (sixthCosine (m * n) : ℝ) := by
  rw [← cos_nat_mul_pi_div_three]
  unfold windowCosine
  congr 1
  push_cast
  ring

theorem windowWith_cast (cosine : ℕ → ℕ → ℚ) (type count : ℕ) :
    windowWith (fun m n => (cosine m n : ℝ)) type count =
      (windowWith cosine type count).map (↑) := by
  simp only [windowWith, List.map_map]
  apply List.map_congr_left
  intro n _
  simp only [Function.comp_apply]
  split <;> push_cast <;> rfl

/-- A window of seven values of a type that is a sum of cosines has rational values. -/
theorem window_seven_cast {type : ℕ} (h : type ≠ 0 ∧ type ≠ 7) :
    window type 7 = (windowWith (fun m n => sixthCosine (m * n)) type 7).map (↑) := by
  rw [← windowWith_cast]
  have cosines : windowCosine 7 = fun m n => (sixthCosine (m * n) : ℝ) := by
    funext m n
    exact windowCosine_seven m n
  unfold window
  split
  · exact absurd rfl h.1
  · exact absurd rfl h.2
  · rw [cosines]

/-- The Bartlett and the triangular window have rational values at every count. -/
theorem window_cast_of_no_cosine {type : ℕ} (h : type = 3 ∨ type = 4) (count : ℕ) :
    window type count = (windowWith (fun _ _ => (0 : ℚ)) type count).map (↑) := by
  rw [← windowWith_cast]
  rcases h with rfl | rfl <;> rfl

theorem windowed_cast (window xs : List ℚ) :
    windowed (window.map (↑) : List ℝ) (xs.map (↑)) = (windowed window xs).map (↑) := by
  simp only [windowed, List.zipWith_map_left, List.zipWith_map_right, List.map_zipWith]
  congr 1

/-- The data times a window whose values are rational. -/
theorem windowed_of_rat {window : List ℝ} {rational : List ℚ} (h : window = rational.map (↑))
    (xs : List ℚ) : windowed window (xs.map (↑)) = (windowed rational xs).map (↑) := by
  rw [h, windowed_cast]

/-!
## Evaluation over bounds

The five windows with cosines at any count. The cosine of `m` times the angle of value `n` of a
window of `last + 1` values is the real part of `e^{-2πi/last}` to the power `m n`, and the
kernel has the bounds of each power `n` as the one before times the bounds of the root. Where
`m n` is a multiple of a sixth or of a quarter of the turn the cosine is rational, and the bounds
are that value: a product of a double and a rational can be midway between two doubles, where
no bounds of any width place it.
-/

theorem between_of_eq {x : ℝ} (q : ℚ) (h : x = (q : ℝ)) : Between x (Bounds.exactly q) :=
  h ▸ between_exactly q

/-- The bounds of the cosine of `m` times the angle of value `n`, for `m` of 1, 2 or 3 and `z`
the bounds of the root of unity of `last` to the power `n`: the value of the cosine where it is
rational, and the real part of `z` to the power `m` otherwise. -/
def windowCosineBounds (last : ℕ) (z : ComplexFixed) (m n : ℕ) : ℚ × ℚ :=
  if 6 * (m * n) % last = 0 then Bounds.exactly (sixthCosine (6 * (m * n) / last))
  else if 4 * (m * n) % last = 0 then Bounds.exactly (quarterCosine (4 * (m * n) / last))
  else match m with
    | 1 => z.1.toRat
    | 2 => (ComplexFixed.mul z z).1.toRat
    | _ => (ComplexFixed.mul (ComplexFixed.mul z z) z).1.toRat

theorem between_cosine {last : ℕ} (hlast : 0 < last) {z : ComplexFixed} {m n : ℕ}
    (hm : m = 1 ∨ m = 2 ∨ m = 3) (hz : InFixed (turnRoot last ^ n) z) :
    Between (windowCosine (last + 1) m n) (windowCosineBounds last z m n) := by
  have hl : (last : ℝ) ≠ 0 := by exact_mod_cast hlast.ne'
  have angle : windowCosine (last + 1) m n = Real.cos (2 * Real.pi * ((m * n : ℕ) : ℝ) / last) := by
    unfold windowCosine
    congr 1
    push_cast
    ring
  rw [angle]
  unfold windowCosineBounds
  split_ifs with sixth quarter
  · obtain ⟨k, hk⟩ := Nat.dvd_of_mod_eq_zero sixth
    have cast : (6 : ℝ) * ((m * n : ℕ) : ℝ) = last * k := by exact_mod_cast hk
    rw [hk, Nat.mul_div_cancel_left _ hlast]
    refine between_of_eq _ ?_
    rw [← cos_nat_mul_pi_div_three]
    congr 1
    rw [div_eq_iff hl]
    linear_combination (Real.pi / 3) * cast
  · obtain ⟨k, hk⟩ := Nat.dvd_of_mod_eq_zero quarter
    have cast : (4 : ℝ) * ((m * n : ℕ) : ℝ) = last * k := by exact_mod_cast hk
    rw [hk, Nat.mul_div_cancel_left _ hlast]
    refine between_of_eq _ ?_
    rw [← cos_nat_mul_pi_div_two]
    congr 1
    rw [div_eq_iff hl]
    linear_combination (Real.pi / 2) * cast
  · rw [← turnRoot_pow_re]
    rcases hm with rfl | rfl | rfl
    · rw [one_mul]
      exact hz.1
    · rw [two_mul, pow_add]
      exact (inFixed_mul hz hz).1
    · rw [show 3 * n = n + n + n by ring, pow_add, pow_add]
      exact (inFixed_mul (inFixed_mul hz hz) hz).1

/-- The bounds of value `n` of the window of the library's type number, of `last + 1` values,
with `z` the bounds of the root of unity of `last` to the power `n`. The types 1, 2, 5, 6 and 8
have bounds here. -/
def windowBoundsAt (type last n : ℕ) (z : ComplexFixed) : ℚ × ℚ :=
  match type with
  | 1 => Bounds.sub (Bounds.exactly (27 / 50))
      (Bounds.mul (Bounds.exactly (23 / 50)) (windowCosineBounds last z 1 n))
  | 2 => Bounds.mul (Bounds.exactly (1 / 2))
      (Bounds.sub (Bounds.exactly 1) (windowCosineBounds last z 1 n))
  | 5 => Bounds.sub
      (Bounds.exactly (31 / 50 - 12 / 25 * |(n : ℚ) / (((last + 1 : ℕ) : ℚ) - 1) - 1 / 2|))
      (Bounds.mul (Bounds.exactly (19 / 50)) (windowCosineBounds last z 1 n))
  | 6 => Bounds.add
      (Bounds.sub (Bounds.exactly (21 / 50))
        (Bounds.mul (Bounds.exactly (1 / 2)) (windowCosineBounds last z 1 n)))
      (Bounds.mul (Bounds.exactly (2 / 25)) (windowCosineBounds last z 2 n))
  | 8 => Bounds.sub
      (Bounds.add
        (Bounds.sub (Bounds.exactly (287 / 800))
          (Bounds.mul (Bounds.exactly (48829 / 100000)) (windowCosineBounds last z 1 n)))
        (Bounds.mul (Bounds.exactly (883 / 6250)) (windowCosineBounds last z 2 n)))
      (Bounds.mul (Bounds.exactly (73 / 6250)) (windowCosineBounds last z 3 n))
  | _ => (0, 0)

/-- The bounds that `bounds` gives for each of `count` places from `n`, with `z` the bounds of
a power at the first place and each next one the one before times `step`. -/
def alongPowers (bounds : ℕ → ComplexFixed → ℚ × ℚ) (step : ComplexFixed) :
    ℕ → ℕ → ComplexFixed → List (ℚ × ℚ)
  | 0, _, _ => []
  | count + 1, n, z => bounds n z :: alongPowers bounds step count (n + 1) (ComplexFixed.mul z step)

theorem between_alongPowers {ω : ℂ} {step : ComplexFixed} (hstep : InFixed ω step) {f : ℕ → ℝ}
    {bounds : ℕ → ComplexFixed → ℚ × ℚ}
    (h : ∀ (n : ℕ) (z : ComplexFixed), InFixed (ω ^ n) z → Between (f n) (bounds n z)) :
    ∀ (count n : ℕ) (z : ComplexFixed), InFixed (ω ^ n) z →
      List.Forall₂ Between ((List.range' n count).map f) (alongPowers bounds step count n z) := by
  intro count
  induction count with
  | zero => intro n z _; exact .nil
  | succ count ih =>
    intro n z hz
    rw [List.range'_succ, List.map_cons, alongPowers]
    exact .cons (h n z hz) (ih (n + 1) _ (by rw [pow_succ]; exact inFixed_mul hz hstep))

/-- The bounds of each value of the window of the library's type number, of `last + 1` values. -/
def windowBounds (type last : ℕ) : List (ℚ × ℚ) :=
  alongPowers (windowBoundsAt type last) (fixedOneTurn last) (last + 1) 0 ComplexFixed.one

/-- A window with cosines of `last + 1` values is between its bounds. -/
theorem between_window {type last : ℕ} (htype : type ∈ [1, 2, 5, 6, 8]) (hlast : 0 < last) :
    List.Forall₂ Between (window type (last + 1)) (windowBounds type last) := by
  have cosine : ∀ {m n : ℕ} {z : ComplexFixed}, m = 1 ∨ m = 2 ∨ m = 3 →
      InFixed (turnRoot last ^ n) z → Between (windowCosine (last + 1) m n) (windowCosineBounds last z m n) :=
    fun hm hz => between_cosine hlast hm hz
  have start : InFixed (turnRoot last ^ 0) ComplexFixed.one := by rw [pow_zero]; exact inFixed_one
  simp only [List.mem_cons, List.not_mem_nil, or_false] at htype
  rcases htype with rfl | rfl | rfl | rfl | rfl
  all_goals
    simp only [window, windowWith, windowBounds, List.range_eq_range']
    refine between_alongPowers (inFixed_turnRoot last) (fun n z hz => ?_) _ 0 _ start
  · exact between_sub (between_of_eq _ (by norm_num))
      (between_mul (between_of_eq _ (by norm_num)) (cosine (.inl rfl) hz))
  · exact between_mul (between_of_eq _ (by norm_num))
      (between_sub (between_of_eq _ (by norm_num)) (cosine (.inl rfl) hz))
  · exact between_sub (between_of_eq _ (by push_cast; ring_nf))
      (between_mul (between_of_eq _ (by norm_num)) (cosine (.inl rfl) hz))
  · exact between_add
      (between_sub (between_of_eq _ (by norm_num))
        (between_mul (between_of_eq _ (by norm_num)) (cosine (.inl rfl) hz)))
      (between_mul (between_of_eq _ (by norm_num)) (cosine (.inr (.inl rfl)) hz))
  · exact between_sub
      (between_add
        (between_sub (between_of_eq _ (by norm_num))
          (between_mul (between_of_eq _ (by norm_num)) (cosine (.inl rfl) hz)))
        (between_mul (between_of_eq _ (by norm_num)) (cosine (.inr (.inl rfl)) hz)))
      (between_mul (between_of_eq _ (by norm_num)) (cosine (.inr (.inr rfl)) hz))

theorem between_zipWith_exactly {ws : List ℝ} {bs : List (ℚ × ℚ)} (h : List.Forall₂ Between ws bs)
    (qs : List ℚ) :
    List.Forall₂ Between (List.zipWith (fun (q : ℚ) w => (q : ℝ) * w) qs ws)
      (List.zipWith (fun q b => Bounds.mul (Bounds.exactly q) b) qs bs) := by
  induction h generalizing qs with
  | nil => simp
  | cons hab _ ih =>
    cases qs with
    | nil => simp
    | cons q qs => exact .cons (between_mul (between_exactly q) hab) (ih qs)

/-- The bounds of each rational times the value at its place of the window of `last + 1`
values. -/
def windowedBoundsOf (type last : ℕ) (qs : List ℚ) : List (ℚ × ℚ) :=
  List.zipWith (fun q b => Bounds.mul (Bounds.exactly q) b) qs (windowBounds type last)

/-- The data times a window with cosines is within the expected values when its bounds are. -/
theorem windowed_within {qs : List ℚ} {type last : ℕ} {expected : List (ℚ × ℚ)}
    (htype : type ∈ [1, 2, 5, 6, 8]) (hlast : 0 < last)
    (hd : BoundsWithin (windowedBoundsOf type last qs) expected) :
    EachWithin (windowed (window type (last + 1)) (qs.map (↑) : List ℝ)) expected := by
  refine eachWithin_of_between ?_ hd
  rw [windowed, List.zipWith_map_left]
  exact between_zipWith_exactly (between_window htype hlast) qs

/-!
## Symmetry

A window of seven values of each type that is a sum of cosines reads the same
from either end.
-/

theorem window_seven_reverse {type : ℕ} (h : type ∈ [1, 2, 3, 4, 5, 6, 8]) :
    (window type 7).reverse = window type 7 := by
  have types : type ≠ 0 ∧ type ≠ 7 := by
    constructor <;> rintro rfl <;> simp at h
  rw [window_seven_cast types, ← List.map_reverse]
  congr 1
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide +kernel

/-! ## The level law -/

/-- `level`: unit. -/
theorem windowed_level (window xs : List ℝ) (level : ℝ) :
    windowed window (xs.map (level * ·)) = (windowed window xs).map (level * ·) := by
  simp only [windowed, List.zipWith_map_left, List.map_zipWith]
  congr 1
  funext x w
  ring

end XtractSpec
