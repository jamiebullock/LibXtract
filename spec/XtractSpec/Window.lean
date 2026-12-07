/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Exponential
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
the integers of `Fixed.lean`. A value of the Gauss window is the exponential of
a rational, between two rationals of a table that the kernel compares with the
bounds of `Exponential.lean`. A value of the Kaiser window is a quotient of two
values of the modified Bessel function at 3 π times a square root: the kernel
takes the terms of its series before `besselDegree` at the two bounds of π,
and a geometric bound on the terms after.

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

/-! ## The Gauss and the Kaiser window -/

/-- Term `k` of the series of the modified Bessel function at an argument whose square over 4 is `t`. -/
noncomputable def besselTerm (t : ℝ) (k : ℕ) : ℝ := t ^ k / ((k.factorial : ℝ) ^ 2)

theorem besselTerm_nonneg {t : ℝ} (ht : 0 ≤ t) (k : ℕ) : 0 ≤ besselTerm t k := by
  unfold besselTerm; positivity

theorem besselTerm_succ (t : ℝ) (k : ℕ) :
    besselTerm t (k + 1) = besselTerm t k * (t / ((k + 1 : ℕ) : ℝ) ^ 2) := by
  unfold besselTerm
  rw [Nat.factorial_succ]
  have hk : ((k.factorial : ℕ) : ℝ) ≠ 0 := by positivity
  have hk1 : ((k + 1 : ℕ) : ℝ) ≠ 0 := by positivity
  push_cast
  field_simp
  ring

theorem besselTerm_le_div_factorial {t : ℝ} (ht : 0 ≤ t) (k : ℕ) :
    besselTerm t k ≤ t ^ k / (k.factorial : ℝ) := by
  unfold besselTerm
  have h1 : (1 : ℝ) ≤ k.factorial := by exact_mod_cast Nat.one_le_iff_ne_zero.mpr (Nat.factorial_ne_zero k)
  have hpos : (0 : ℝ) < k.factorial := by positivity
  apply div_le_div_of_nonneg_left (by positivity) hpos
  nlinarith

theorem summable_besselTerm {t : ℝ} (ht : 0 ≤ t) : Summable (besselTerm t) :=
  Summable.of_nonneg_of_le (besselTerm_nonneg ht) (besselTerm_le_div_factorial ht)
    (Real.summable_pow_div_factorial t)

theorem besselI0_eq_tsum (x : ℝ) : besselI0 x = ∑' k, besselTerm (x ^ 2 / 4) k := by
  unfold besselI0 besselTerm
  congr 1
  funext k
  rw [div_pow, ← pow_mul, mul_comm k 2, pow_mul]
  ring

/-- The tail from `K` is at most term `K` over one less the ratio at `K`. -/
theorem besselTerm_add_le {t : ℝ} (ht : 0 ≤ t) (K j : ℕ) :
    besselTerm t (K + j) ≤ besselTerm t K * (t / ((K + 1 : ℕ) : ℝ) ^ 2) ^ j := by
  induction j with
  | zero => simp
  | succ j ih =>
    rw [show K + (j + 1) = K + j + 1 by omega, besselTerm_succ]
    have hratio : t / ((K + j + 1 : ℕ) : ℝ) ^ 2 ≤ t / ((K + 1 : ℕ) : ℝ) ^ 2 := by
      apply div_le_div_of_nonneg_left ht (by positivity)
      have : ((K + 1 : ℕ) : ℝ) ≤ ((K + j + 1 : ℕ) : ℝ) := by exact_mod_cast (by omega)
      have h0 : (0 : ℝ) ≤ ((K + 1 : ℕ) : ℝ) := by positivity
      nlinarith
    calc besselTerm t (K + j) * (t / ((K + j + 1 : ℕ) : ℝ) ^ 2)
        ≤ (besselTerm t K * (t / ((K + 1 : ℕ) : ℝ) ^ 2) ^ j) * (t / ((K + 1 : ℕ) : ℝ) ^ 2) :=
          mul_le_mul ih hratio (by positivity) (by have := besselTerm_nonneg ht K; positivity)
      _ = besselTerm t K * (t / ((K + 1 : ℕ) : ℝ) ^ 2) ^ (j + 1) := by ring

theorem besselI0_between {x : ℝ} (K : ℕ) (hratio : x ^ 2 / 4 / ((K + 1 : ℕ) : ℝ) ^ 2 < 1) :
    ∑ k ∈ Finset.range K, besselTerm (x ^ 2 / 4) k ≤ besselI0 x ∧
      besselI0 x ≤ ∑ k ∈ Finset.range K, besselTerm (x ^ 2 / 4) k +
        besselTerm (x ^ 2 / 4) K / (1 - x ^ 2 / 4 / ((K + 1 : ℕ) : ℝ) ^ 2) := by
  set t := x ^ 2 / 4 with htdef
  have ht : 0 ≤ t := by positivity
  have hs := summable_besselTerm ht
  rw [besselI0_eq_tsum]
  refine ⟨hs.sum_le_tsum _ (fun k _ => besselTerm_nonneg ht k), ?_⟩
  rw [← hs.sum_add_tsum_nat_add K]
  gcongr
  set r := t / ((K + 1 : ℕ) : ℝ) ^ 2
  have hr0 : 0 ≤ r := by positivity
  have hgeom : HasSum (fun j => besselTerm t K * r ^ j) (besselTerm t K * (1 - r)⁻¹) :=
    (hasSum_geometric_of_lt_one hr0 hratio).mul_left _
  calc ∑' j, besselTerm t (j + K)
      ≤ ∑' j, besselTerm t K * r ^ j := by
        refine ((summable_nat_add_iff K).mpr hs).tsum_le_tsum (fun j => ?_) hgeom.summable
        rw [add_comm]; exact besselTerm_add_le ht K j
    _ = besselTerm t K / (1 - r) := by rw [hgeom.tsum_eq, div_eq_mul_inv]

/-! ## Bounds the kernel computes -/

/-- The terms of the Bessel series before `K` at a rational `t`. -/
def besselSum (t : ℚ) (K : ℕ) : ℚ := ∑ k ∈ Finset.range K, t ^ k / (k.factorial : ℚ) ^ 2

/-- The bound on the terms from `K` at `t`, for `t` below `(K + 1) ^ 2`. -/
def besselTail (t : ℚ) (K : ℕ) : ℚ := t ^ K / (K.factorial : ℚ) ^ 2 / (1 - t / ((K + 1 : ℕ) : ℚ) ^ 2)

theorem cast_besselSum (t : ℚ) (K : ℕ) :
    ((besselSum t K : ℚ) : ℝ) = ∑ k ∈ Finset.range K, besselTerm (t : ℝ) k := by
  unfold besselSum besselTerm; push_cast; rfl

theorem besselSum_mono {a b : ℝ} (ha : 0 ≤ a) (hab : a ≤ b) (K : ℕ) :
    ∑ k ∈ Finset.range K, besselTerm a k ≤ ∑ k ∈ Finset.range K, besselTerm b k := by
  apply Finset.sum_le_sum
  intro k _
  unfold besselTerm
  gcongr

theorem cast_besselTail (t : ℚ) (K : ℕ) :
    ((besselTail t K : ℚ) : ℝ) = besselTerm (t : ℝ) K / (1 - (t : ℝ) / ((K + 1 : ℕ) : ℝ) ^ 2) := by
  unfold besselTail besselTerm; push_cast; rfl

theorem besselUpper_mono {T H : ℝ} (hT : 0 ≤ T) (hTH : T ≤ H) (K : ℕ)
    (hH : H / ((K + 1 : ℕ) : ℝ) ^ 2 < 1) :
    ∑ k ∈ Finset.range K, besselTerm T k + besselTerm T K / (1 - T / ((K + 1 : ℕ) : ℝ) ^ 2) ≤
      ∑ k ∈ Finset.range K, besselTerm H k + besselTerm H K / (1 - H / ((K + 1 : ℕ) : ℝ) ^ 2) := by
  have hc : (0 : ℝ) < ((K + 1 : ℕ) : ℝ) ^ 2 := by positivity
  have hd : 0 < 1 - H / ((K + 1 : ℕ) : ℝ) ^ 2 := by linarith
  have hdd : 1 - H / ((K + 1 : ℕ) : ℝ) ^ 2 ≤ 1 - T / ((K + 1 : ℕ) : ℝ) ^ 2 := by
    have := div_le_div_of_nonneg_right hTH hc.le; linarith
  have hterm : besselTerm T K ≤ besselTerm H K := by unfold besselTerm; gcongr
  gcongr ?_ + ?_
  · exact besselSum_mono hT hTH K
  · exact div_le_div₀ (besselTerm_nonneg (le_trans hT hTH) K) hterm hd hdd

/-- The degree of the Bessel sums. -/
def besselDegree : ℕ := 40

/-- Bounds of the modified Bessel function at 3 π times the square root of `r`, for `r` from 0 to 1. -/
def kaiserBessel (r : ℚ) : ℚ × ℚ :=
  (besselSum (9 * piBounds.1 ^ 2 * r / 4) besselDegree,
    besselSum (9 * piBounds.2 ^ 2 * r / 4) besselDegree + besselTail (9 * piBounds.2 ^ 2 * r / 4) besselDegree)

theorem between_kaiserBessel {r : ℚ} (h0 : 0 ≤ r) (h1 : r ≤ 1) :
    Between (besselI0 (3 * Real.pi * Real.sqrt r)) (kaiserBessel r) := by
  have hr0 : (0 : ℝ) ≤ r := by exact_mod_cast h0
  have hpi := between_pi
  have hlo : (0 : ℝ) ≤ (piBounds.1 : ℝ) := by
    have : (0 : ℚ) ≤ piBounds.1 := by simp only [piBounds, sixthBelow]; norm_num
    exact_mod_cast this
  have hlo2 : (piBounds.1 : ℝ) ^ 2 ≤ Real.pi ^ 2 := pow_le_pow_left₀ hlo hpi.1 2
  have hhi2 : Real.pi ^ 2 ≤ (piBounds.2 : ℝ) ^ 2 := pow_le_pow_left₀ Real.pi_pos.le hpi.2 2
  have square : (3 * Real.pi * Real.sqrt r) ^ 2 / 4 = 9 * Real.pi ^ 2 * r / 4 := by
    rw [mul_pow, mul_pow, Real.sq_sqrt hr0]; ring
  have below : ((9 * piBounds.1 ^ 2 * r / 4 : ℚ) : ℝ) ≤ 9 * Real.pi ^ 2 * r / 4 := by
    push_cast; nlinarith
  have above : 9 * Real.pi ^ 2 * r / 4 ≤ ((9 * piBounds.2 ^ 2 * r / 4 : ℚ) : ℝ) := by
    push_cast; nlinarith
  have hdeg : ((9 * piBounds.2 ^ 2 * r / 4 : ℚ) : ℝ) / ((besselDegree + 1 : ℕ) : ℝ) ^ 2 < 1 := by
    have : (9 * piBounds.2 ^ 2 * r / 4 : ℚ) / ((besselDegree + 1 : ℕ) : ℚ) ^ 2 < 1 := by
      have big : (9 * piBounds.2 ^ 2 * r / 4 : ℚ) ≤ 9 * piBounds.2 ^ 2 / 4 := by
        have : (0 : ℚ) ≤ 9 * piBounds.2 ^ 2 / 4 := by positivity
        nlinarith
      rw [div_lt_one (by positivity)]
      calc (9 * piBounds.2 ^ 2 * r / 4 : ℚ) ≤ 9 * piBounds.2 ^ 2 / 4 := big
        _ < ((besselDegree + 1 : ℕ) : ℚ) ^ 2 := by simp only [piBounds, sixthAbove, besselDegree]; norm_num
    exact_mod_cast this
  have ratio : (3 * Real.pi * Real.sqrt r) ^ 2 / 4 / ((besselDegree + 1 : ℕ) : ℝ) ^ 2 < 1 := by
    rw [square]
    exact lt_of_le_of_lt (div_le_div_of_nonneg_right above (by positivity)) hdeg
  obtain ⟨lower, upper⟩ := besselI0_between besselDegree ratio
  rw [square] at lower upper
  have hT : (0 : ℝ) ≤ 9 * Real.pi ^ 2 * r / 4 := by positivity
  constructor
  · simp only [kaiserBessel]
    rw [cast_besselSum]
    have hq : (0 : ℝ) ≤ ((9 * piBounds.1 ^ 2 * r / 4 : ℚ) : ℝ) := by push_cast; positivity
    exact le_trans (besselSum_mono hq below _) lower
  · refine le_trans upper ?_
    simp only [kaiserBessel]
    rw [Rat.cast_add, cast_besselSum, cast_besselTail]
    exact besselUpper_mono hT above besselDegree hdeg

/-! ## The two windows -/

/-- `1 - (2 n / last - 1) ^ 2`, the square of the root in the argument of value `n` of a Kaiser window. -/
def kaiserRatio (last n : ℕ) : ℚ := 1 - (2 * (n : ℚ) / last - 1) ^ 2

theorem kaiserRatio_between {last n : ℕ} (hlast : 0 < last) (hn : n ≤ last) :
    0 ≤ kaiserRatio last n ∧ kaiserRatio last n ≤ 1 := by
  unfold kaiserRatio
  have hl : (0 : ℚ) < last := by exact_mod_cast hlast
  have hn' : (n : ℚ) ≤ last := by exact_mod_cast hn
  have h0 : (0 : ℚ) ≤ n := by positivity
  have hu1 : 2 * (n : ℚ) / last - 1 ≤ 1 := by
    rw [sub_le_iff_le_add, div_le_iff₀ hl]; linarith
  have hu0 : -1 ≤ 2 * (n : ℚ) / last - 1 := by
    have : 0 ≤ 2 * (n : ℚ) / last := by positivity
    linarith
  constructor <;> nlinarith [sq_nonneg (2 * (n : ℚ) / last - 1)]

/-- Bounds of each value of the Kaiser window of `last + 1` values. -/
def kaiserBounds (last : ℕ) : List (ℚ × ℚ) :=
  (List.range (last + 1)).map fun n => Bounds.div (kaiserBessel (kaiserRatio last n)) (kaiserBessel 1)

theorem window_kaiser (last : ℕ) :
    window 7 (last + 1) = (List.range (last + 1)).map fun n =>
      besselI0 (3 * Real.pi * Real.sqrt (kaiserRatio last n)) / besselI0 (3 * Real.pi * Real.sqrt (1 : ℚ)) := by
  simp only [window, List.bind_eq_flatMap, List.pure_def, ← List.map_eq_flatMap, List.map_map]
  congr 1
  funext n
  simp only [Function.comp_apply, kaiserRatio]
  push_cast
  simp

theorem between_window_kaiser {last : ℕ} (hlast : 0 < last) (positive : 0 < (kaiserBessel 1).1) :
    List.Forall₂ Between (window 7 (last + 1)) (kaiserBounds last) := by
  rw [window_kaiser, kaiserBounds, List.forall₂_map_left_iff, List.forall₂_map_right_iff]
  refine List.forall₂_same.mpr fun n hn => ?_
  have hn' : n ≤ last := Nat.lt_succ_iff.mp (List.mem_range.mp hn)
  obtain ⟨h0, h1⟩ := kaiserRatio_between hlast hn'
  exact between_div (between_kaiserBessel h0 h1) (between_kaiserBessel (by norm_num) le_rfl) positive

/-- The exponent of value `n` of the Gauss window of `last + 1` values. -/
def gaussExponent (last n : ℕ) : ℚ := -(1 / 2) * (((n : ℚ) - last / 2) / (2 / 5 * last / 2)) ^ 2

/-- A value of the Gauss window of `last + 1` values is between the two rationals at its place
of a table that holds the bounds of its exponential. -/
theorem between_window_gauss {last : ℕ} {table : List (ℚ × ℚ)}
    (h : List.Forall₂ (fun n b => b.1 ≤ (expBounds (gaussExponent last n)).1 ∧
      (expBounds (gaussExponent last n)).2 ≤ b.2) (List.range (last + 1)) table) :
    List.Forall₂ Between (window 0 (last + 1)) table := by
  simp only [window, List.bind_eq_flatMap, List.pure_def, ← List.map_eq_flatMap, List.map_map,
    List.forall₂_map_left_iff]
  refine h.imp fun n b hb => ?_
  have hexp := between_exp_rat (gaussExponent last n)
  have value : Real.exp ((gaussExponent last n : ℚ) : ℝ) = Real.exp
      (-(1 / 2) * (((n : ℝ) - (((last + 1 : ℕ) : ℝ) - 1) / 2) / (2 / 5 * (((last + 1 : ℕ) : ℝ) - 1) / 2)) ^ 2) := by
    simp only [gaussExponent]; push_cast; ring_nf
  simp only [Function.comp_apply]
  rw [← value]
  exact ⟨le_trans (by exact_mod_cast hb.1) hexp.1, le_trans hexp.2 (by exact_mod_cast hb.2)⟩

/-- The data times a window is within the expected values when the bounds of the products are. -/
theorem windowed_within_of {window : List ℝ} {bounds : List (ℚ × ℚ)} {qs : List ℚ}
    {expected : List (ℚ × ℚ)} (h : List.Forall₂ Between window bounds)
    (hd : BoundsWithin (List.zipWith (fun q b => Bounds.mul (Bounds.exactly q) b) qs bounds) expected) :
    EachWithin (windowed window (qs.map (↑) : List ℝ)) expected := by
  refine eachWithin_of_between ?_ hd
  rw [windowed, List.zipWith_map_left]
  exact between_zipWith_exactly h qs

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
