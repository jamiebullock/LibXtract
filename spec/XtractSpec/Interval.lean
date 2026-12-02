/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate

/-!
# Bounds carried through arithmetic

A value that is no rational is known by two rationals that it is between.
`Between` states that, and `Bounds` has the pair of a sum, a difference, a
product, a quotient, a maximum and a minimum from the pairs of its operands,
with a theorem for each that the result is between them. `Bounds.outward`
widens a pair to a count of decimal places, which keeps the fractions of a
long sum short. A feature whose definition combines
several logarithms has a theorem for each logarithm, and a lemma of its own
that takes those to the bounds of its value: rationals, which the kernel
computes and compares with the expected value. `eachWithin_of_between` does
that comparison for a list of values, each with bounds of its own.
-/

namespace XtractSpec

/-- A real number is between the two rationals of a pair. -/
def Between (x : ℝ) (bounds : ℚ × ℚ) : Prop :=
  (bounds.1 : ℝ) ≤ x ∧ x ≤ (bounds.2 : ℝ)

namespace Bounds

/-- The bounds of a rational: itself, twice. -/
def exactly (q : ℚ) : ℚ × ℚ := (q, q)

def add (a b : ℚ × ℚ) : ℚ × ℚ := (a.1 + b.1, a.2 + b.2)

def neg (a : ℚ × ℚ) : ℚ × ℚ := (-a.2, -a.1)

def sub (a b : ℚ × ℚ) : ℚ × ℚ := (a.1 - b.2, a.2 - b.1)

/-- The least and the greatest of the four products of a bound of one pair by a bound of the
other. -/
def mul (a b : ℚ × ℚ) : ℚ × ℚ :=
  (min (min (a.1 * b.1) (a.1 * b.2)) (min (a.2 * b.1) (a.2 * b.2)),
    max (max (a.1 * b.1) (a.1 * b.2)) (max (a.2 * b.1) (a.2 * b.2)))

/-- The bounds of a quotient by a number whose lower bound is above 0. -/
def div (a b : ℚ × ℚ) : ℚ × ℚ := mul a (1 / b.2, 1 / b.1)

/-- The bounds of a sum of numbers, from the bounds of each. -/
def sum (bounds : List (ℚ × ℚ)) : ℚ × ℚ := bounds.foldr add (0, 0)

/-- The bounds of a number limited to the range from 0 to 1. -/
def unit (a : ℚ × ℚ) : ℚ × ℚ := (max 0 (min 1 a.1), max 0 (min 1 a.2))

def max (a b : ℚ × ℚ) : ℚ × ℚ := (Max.max a.1 b.1, Max.max a.2 b.2)

def min (a b : ℚ × ℚ) : ℚ × ℚ := (Min.min a.1 b.1, Min.min a.2 b.2)

/-- The bounds widened outward to `places` decimal places. -/
def outward (places : ℕ) (a : ℚ × ℚ) : ℚ × ℚ :=
  ((⌊a.1 * 10 ^ places⌋ : ℚ) / 10 ^ places, (⌈a.2 * 10 ^ places⌉ : ℚ) / 10 ^ places)

end Bounds

theorem between_exactly (q : ℚ) : Between (q : ℝ) (Bounds.exactly q) :=
  ⟨le_rfl, le_rfl⟩

theorem between_add {x y : ℝ} {a b : ℚ × ℚ} (hx : Between x a) (hy : Between y b) :
    Between (x + y) (Bounds.add a b) := by
  constructor
  · simp only [Bounds.add, Rat.cast_add]; linarith [hx.1, hy.1]
  · simp only [Bounds.add, Rat.cast_add]; linarith [hx.2, hy.2]

theorem between_neg {x : ℝ} {a : ℚ × ℚ} (hx : Between x a) : Between (-x) (Bounds.neg a) := by
  constructor
  · simp only [Bounds.neg, Rat.cast_neg]; linarith [hx.2]
  · simp only [Bounds.neg, Rat.cast_neg]; linarith [hx.1]

theorem between_sub {x y : ℝ} {a b : ℚ × ℚ} (hx : Between x a) (hy : Between y b) :
    Between (x - y) (Bounds.sub a b) := by
  constructor
  · simp only [Bounds.sub, Rat.cast_sub]; linarith [hx.1, hy.2]
  · simp only [Bounds.sub, Rat.cast_sub]; linarith [hx.2, hy.1]

theorem between_mul {x y : ℝ} {a b : ℚ × ℚ} (hx : Between x a) (hy : Between y b) :
    Between (x * y) (Bounds.mul a b) := by
  obtain ⟨xl, xu⟩ := hx
  obtain ⟨yl, yu⟩ := hy
  simp only [Between, Bounds.mul, Rat.cast_min, Rat.cast_max, Rat.cast_mul]
  constructor
  · rcases le_total 0 y with hy0 | hy0
    · rcases le_total 0 (a.1 : ℝ) with ha | ha
      · exact le_trans (min_le_left _ _) (le_trans (min_le_left _ _) (by nlinarith))
      · exact le_trans (min_le_left _ _) (le_trans (min_le_right _ _) (by nlinarith))
    · rcases le_total 0 (a.2 : ℝ) with ha | ha
      · exact le_trans (min_le_right _ _) (le_trans (min_le_left _ _) (by nlinarith))
      · exact le_trans (min_le_right _ _) (le_trans (min_le_right _ _) (by nlinarith))
  · rcases le_total 0 y with hy0 | hy0
    · rcases le_total 0 (a.2 : ℝ) with ha | ha
      · exact le_trans (by nlinarith) (le_trans (le_max_right _ _) (le_max_right _ _))
      · exact le_trans (by nlinarith) (le_trans (le_max_left _ _) (le_max_right _ _))
    · rcases le_total 0 (a.1 : ℝ) with ha | ha
      · exact le_trans (by nlinarith) (le_trans (le_max_right _ _) (le_max_left _ _))
      · exact le_trans (by nlinarith) (le_trans (le_max_left _ _) (le_max_left _ _))

theorem between_div {x y : ℝ} {a b : ℚ × ℚ} (hx : Between x a) (hy : Between y b)
    (positive : 0 < b.1) : Between (x / y) (Bounds.div a b) := by
  have lower : (0 : ℝ) < b.1 := by exact_mod_cast positive
  have hy0 : 0 < y := lt_of_lt_of_le lower hy.1
  have upper : (0 : ℝ) < b.2 := lt_of_lt_of_le hy0 hy.2
  have inverse : Between y⁻¹ (1 / b.2, 1 / b.1) := by
    constructor
    · simp only [one_div, Rat.cast_inv]
      exact inv_anti₀ hy0 hy.2
    · simp only [one_div, Rat.cast_inv]
      exact inv_anti₀ lower hy.1
  rw [div_eq_mul_inv]
  exact between_mul hx inverse

theorem between_sum {xs : List ℝ} {bounds : List (ℚ × ℚ)}
    (h : List.Forall₂ Between xs bounds) : Between xs.sum (Bounds.sum bounds) := by
  induction h with
  | nil => simp [Between, Bounds.sum]
  | cons head _ ih => exact between_add head ih

theorem between_unit {x : ℝ} {a : ℚ × ℚ} (hx : Between x a) :
    Between (max 0 (min 1 x)) (Bounds.unit a) := by
  simp only [Between, Bounds.unit, Rat.cast_max, Rat.cast_min, Rat.cast_zero, Rat.cast_one]
  exact ⟨max_le_max le_rfl (min_le_min le_rfl hx.1), max_le_max le_rfl (min_le_min le_rfl hx.2)⟩

theorem between_max {x y : ℝ} {a b : ℚ × ℚ} (hx : Between x a) (hy : Between y b) :
    Between (max x y) (Bounds.max a b) := by
  simp only [Between, Bounds.max, Rat.cast_max]
  exact ⟨max_le_max hx.1 hy.1, max_le_max hx.2 hy.2⟩

theorem between_min {x y : ℝ} {a b : ℚ × ℚ} (hx : Between x a) (hy : Between y b) :
    Between (min x y) (Bounds.min a b) := by
  simp only [Between, Bounds.min, Rat.cast_min]
  exact ⟨min_le_min hx.1 hy.1, min_le_min hx.2 hy.2⟩

theorem between_outward {x : ℝ} {a : ℚ × ℚ} (places : ℕ) (hx : Between x a) :
    Between x (Bounds.outward places a) := by
  have scale : (0 : ℚ) < 10 ^ places := by positivity
  have below : (⌊a.1 * 10 ^ places⌋ : ℚ) / 10 ^ places ≤ a.1 := by
    rw [div_le_iff₀ scale]
    exact Int.floor_le _
  have above : a.2 ≤ (⌈a.2 * 10 ^ places⌉ : ℚ) / 10 ^ places := by
    rw [le_div_iff₀ scale]
    exact Int.le_ceil _
  have first : (Bounds.outward places a).1 ≤ a.1 := by
    simp only [Bounds.outward]
    exact below
  have second : a.2 ≤ (Bounds.outward places a).2 := by
    simp only [Bounds.outward]
    exact above
  exact ⟨le_trans (by exact_mod_cast first) hx.1, le_trans hx.2 (by exact_mod_cast second)⟩

/-- A number between two rationals is within a bound of an expected value that the two are
within the bound of. -/
theorem within_of_bounds {x : ℝ} {bounds : ℚ × ℚ} {d ε : ℚ} (h : Between x bounds)
    (hd : d - ε ≤ bounds.1 ∧ bounds.2 ≤ d + ε) : |x - (d : ℝ)| ≤ (ε : ℝ) := by
  have low : (d : ℝ) - ε ≤ bounds.1 := by exact_mod_cast hd.1
  have high : (bounds.2 : ℝ) ≤ d + ε := by exact_mod_cast hd.2
  rw [abs_le]
  constructor <;> linarith [h.1, h.2]

/-- A number between two rationals, each given with its comparison. -/
theorem between_of {x : ℝ} {lo hi : ℚ} (lower : (lo : ℝ) ≤ x) (upper : x ≤ (hi : ℝ)) :
    Between x (lo, hi) :=
  ⟨lower, upper⟩

/-- The logarithm of 1 is 0. -/
theorem between_log_one : Between (Real.log ((1 : ℚ) : ℝ)) (0, 0) := by
  simp [Between]

/-- The logarithm of a rational is between a lower bound of the logarithm of a rational
below it and an upper bound of the logarithm of a rational above it. -/
theorem between_log {q below above lo hi : ℚ} (positive : 0 < below)
    (enclosed : below ≤ q ∧ q ≤ above) (lower : (lo : ℝ) ≤ Real.log (below : ℝ))
    (upper : Real.log (above : ℝ) ≤ (hi : ℝ)) : Between (Real.log (q : ℝ)) (lo, hi) := by
  have least : (0 : ℝ) < below := by exact_mod_cast positive
  have middle : (0 : ℝ) < q := lt_of_lt_of_le least (by exact_mod_cast enclosed.1)
  exact ⟨le_trans lower (Real.log_le_log least (by exact_mod_cast enclosed.1)),
    le_trans (Real.log_le_log middle (by exact_mod_cast enclosed.2)) upper⟩

/-- The logarithm of a rational that is between two others, each a number times a power of
2, is between a lower bound and an upper bound of the logarithms of those. -/
theorem between_log_scaled {q below above lo hi : ℚ} {e : ℕ} (positive : 0 < below)
    (enclosed : below * 2 ^ e ≤ q ∧ q ≤ above * 2 ^ e)
    (lower : (lo : ℝ) ≤ Real.log (below : ℝ) + e * Real.log 2)
    (upper : Real.log (above : ℝ) + e * Real.log 2 ≤ (hi : ℝ)) :
    Between (Real.log (q : ℝ)) (lo, hi) := by
  have product : ∀ m : ℚ, 0 < m →
      Real.log ((m * 2 ^ e : ℚ) : ℝ) = Real.log (m : ℝ) + e * Real.log 2 := by
    intro m hm
    push_cast
    rw [Real.log_mul (by exact_mod_cast hm.ne') (by positivity), Real.log_pow]
  have least : (0 : ℚ) < below * 2 ^ e := by positivity
  have middle : (0 : ℚ) < q := lt_of_lt_of_le least enclosed.1
  have most : (0 : ℚ) < above :=
    (mul_pos_iff_of_pos_right (by positivity)).mp (lt_of_lt_of_le middle enclosed.2)
  constructor
  · refine le_trans lower ?_
    rw [← product below positive]
    exact Real.log_le_log (by exact_mod_cast least) (by exact_mod_cast enclosed.1)
  · refine le_trans ?_ upper
    rw [← product above most]
    exact Real.log_le_log (by exact_mod_cast middle) (by exact_mod_cast enclosed.2)

/-- The sum of each weight times the logarithm of the rational paired with it is between the
sum of the bounds of those products. -/
theorem between_weighted_logs {terms : List (ℚ × ℚ)} {bounds : List (ℚ × ℚ)}
    (h : List.Forall₂ (fun (t : ℚ × ℚ) (b : ℚ × ℚ) => Between (Real.log (t.2 : ℝ)) b) terms
      bounds) :
    Between ((terms.map fun (t : ℚ × ℚ) => (t.1 : ℝ) * Real.log (t.2 : ℝ)).sum)
      (Bounds.sum ((terms.zip bounds).map fun t => Bounds.mul (Bounds.exactly t.1.1) t.2)) := by
  induction h with
  | nil => simp [Between, Bounds.sum]
  | cons head _ ih => exact between_add (between_mul (between_exactly _) head) ih

/-- There are as many bounds as expected values, and the two bounds at each place are within
the bound of the expected value at that place. -/
def BoundsWithin (bounds : List (ℚ × ℚ)) (expected : List (ℚ × ℚ)) : Prop :=
  bounds.length = expected.length ∧
    ∀ pair ∈ bounds.zip expected,
      pair.2.1 - pair.2.2 ≤ pair.1.1 ∧ pair.1.2 ≤ pair.2.1 + pair.2.2

instance (bounds expected : List (ℚ × ℚ)) : Decidable (BoundsWithin bounds expected) := by
  unfold BoundsWithin
  infer_instance

/-- Values that are each between two rationals are within the bounds of the expected values
that those rationals are within. -/
theorem eachWithin_of_between {xs : List ℝ} {bounds expected : List (ℚ × ℚ)}
    (h : List.Forall₂ Between xs bounds) (hd : BoundsWithin bounds expected) :
    EachWithin xs expected := by
  induction h generalizing expected with
  | nil =>
    cases expected with
    | nil => exact ⟨rfl, by simp⟩
    | cons _ _ => simp [BoundsWithin] at hd
  | @cons x b xs' bounds' head _ ih =>
    cases expected with
    | nil => simp [BoundsWithin] at hd
    | cons e rest =>
      obtain ⟨count, each⟩ := hd
      have first := each (b, e) (by simp)
      have others : BoundsWithin bounds' rest :=
        ⟨by simpa using count, fun pair hp => each pair (by simp [hp])⟩
      obtain ⟨restCount, restEach⟩ := ih others
      refine ⟨by simp [restCount], ?_⟩
      intro pair hpair
      simp only [List.zip_cons_cons, List.mem_cons] at hpair
      rcases hpair with rfl | later
      · exact within_of_bounds head first
      · exact restEach pair later

end XtractSpec
