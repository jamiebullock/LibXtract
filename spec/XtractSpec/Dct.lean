/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Fourier
import XtractSpec.Interval
import XtractSpec.Split
import XtractSpec.Trigonometry

/-!
# The cosine transform of a series

The definition in `src/features.json` of `dct`: for each `k` below the count
`N` of the values, the sum of each value `x_n` times the cosine of
`π k (2n + 1) / (2N)`. That angle is `k (2n + 1)` parts of a turn of `4N`,
and whole turns less, the part that the remainder of `k (2n + 1)` after
division by `4N` gives.

A theorem about a record takes the table of `Turns.lean`, two rationals
either side of the cosine of each part of a turn of `4N`, and `dct_within`
carries those through the sums. For a count that is a power of two,
`fixedDct_within` takes the bounds from one transform of `Split.lean` over
the integers of `Fixed.lean`, so that the kernel does about `N log N`
products where the sums do `N ^ 2`. `dctFixedOf` is the sums over the
integers of a table of the cosines, for values of any count that are each
between two integers. The feature takes the table of the cosines that
`xtract_init_dct` builds, or no table, and gives the same values either way.

The library refuses a series of no values.
-/

namespace XtractSpec

/-- Coefficient `k` of the cosine transform: the sum of each value `x_n` times the cosine of
`π k (2n + 1) / (2N)`, for the count `N` of the values. -/
noncomputable def dctAt (xs : List ℝ) (k : ℕ) : ℝ :=
  (xs.zipIdx.map fun p => p.1 * Real.cos (Real.pi * k * (2 * p.2 + 1) / (2 * xs.length))).sum

/-- Every coefficient of the cosine transform, from 0. -/
noncomputable def dct (xs : List ℝ) : List ℝ :=
  (List.range xs.length).map (dctAt xs)

theorem dct_angle (k n count : ℕ) :
    Real.pi * k * (2 * n + 1) / (2 * count) = 2 * Real.pi * (k * (2 * n + 1) : ℕ) / (4 * count : ℕ) := by
  push_cast
  rcases Nat.eq_zero_or_pos count with rfl | positive
  · simp
  · have hc : (count : ℝ) ≠ 0 := by exact_mod_cast positive.ne'
    field_simp
    ring

/-! ## Evaluation over ℚ -/

/-- The bounds of coefficient `k` of values between the bounds `bs`: the bounds of each value
times those of the cosine at the remainder of `k (2n + 1)` after division by `4N`, which `table`
gives, summed. -/
def dctBoundsOf (bs : List (ℚ × ℚ)) (table : List (ℚ × ℚ)) (k : ℕ) : ℚ × ℚ :=
  Bounds.sum (bs.zipIdx.map fun p =>
    Bounds.mul p.1 (table.getD (k * (2 * p.2 + 1) % (4 * bs.length)) (0, 0)))

/-- The bounds of coefficient `k` of rationals. -/
def dctBounds (qs : List ℚ) (table : List (ℚ × ℚ)) (k : ℕ) : ℚ × ℚ :=
  dctBoundsOf (qs.map Bounds.exactly) table k

theorem between_dctSum {xs : List ℝ} {bs : List (ℚ × ℚ)} (h : List.Forall₂ Between xs bs)
    {table : List (ℚ × ℚ)} {count : ℕ}
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * j / (4 * count : ℕ))) b)
      (List.range (4 * count)) table) (positive : 0 < count) (k start : ℕ) :
    Between ((xs.zipIdx start).map fun p =>
        p.1 * Real.cos (Real.pi * k * (2 * p.2 + 1) / (2 * count))).sum
      (Bounds.sum ((bs.zipIdx start).map fun p =>
        Bounds.mul p.1 (table.getD (k * (2 * p.2 + 1) % (4 * count)) (0, 0)))) := by
  induction h generalizing start with
  | nil => simp [Between, Bounds.sum]
  | cons head _ ih =>
    simp only [List.zipIdx_cons, List.map_cons, List.sum_cons]
    have entry := between_of_table (f := fun j => Real.cos (2 * Real.pi * j / (4 * count : ℕ)))
      hcos (Nat.mod_lt (k * (2 * start + 1)) (by omega))
    have term := between_mul head entry
    rw [← cos_turn_mod _ _ (by omega), ← dct_angle] at term
    exact between_add term (ih (start + 1))

/-- A coefficient of values between their bounds is between the bounds that the table of the
cosines of the parts of a turn of `4N` gives. -/
theorem between_dctAt_of {xs : List ℝ} {bs table : List (ℚ × ℚ)} (h : List.Forall₂ Between xs bs)
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * j / (4 * bs.length : ℕ))) b)
      (List.range (4 * bs.length)) table) (k : ℕ) :
    Between (dctAt xs k) (dctBoundsOf bs table k) := by
  rcases Nat.eq_zero_or_pos bs.length with empty | positive
  · rw [List.length_eq_zero_iff] at empty
    subst empty
    rw [List.forall₂_nil_right_iff] at h
    subst h
    simp [dctAt, dctBoundsOf, Between, Bounds.sum]
  · unfold dctAt dctBoundsOf
    rw [h.length_eq]
    exact between_dctSum h hcos positive k 0

/-- The integers either side of coefficient `k` of values between the integers `bs`, by the sum
of `dctBoundsOf` over the integers of a table. -/
def dctFixedOf (bs table : List FixedBounds) (k : ℕ) : FixedBounds :=
  FixedBounds.sum (bs.zipIdx.map fun p =>
    FixedBounds.mul p.1 (table.getD (k * (2 * p.2 + 1) % (4 * bs.length)) (0, 0)))

theorem fixed_dctSum {xs : List ℝ} {bs : List FixedBounds} (h : List.Forall₂ Fixed xs bs)
    {table : List FixedBounds} {count : ℕ}
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : FixedBounds) => Fixed (Real.cos (2 * Real.pi * j / (4 * count : ℕ))) b)
      (List.range (4 * count)) table) (positive : 0 < count) (k start : ℕ) :
    Fixed ((xs.zipIdx start).map fun p =>
        p.1 * Real.cos (Real.pi * k * (2 * p.2 + 1) / (2 * count))).sum
      (FixedBounds.sum ((bs.zipIdx start).map fun p =>
        FixedBounds.mul p.1 (table.getD (k * (2 * p.2 + 1) % (4 * count)) (0, 0)))) := by
  induction h generalizing start with
  | nil => exact fixed_zero
  | cons head _ ih =>
    simp only [List.zipIdx_cons, List.map_cons, List.sum_cons]
    have entry := fixed_of_table (f := fun j => Real.cos (2 * Real.pi * j / (4 * count : ℕ)))
      hcos (Nat.mod_lt (k * (2 * start + 1)) (by omega))
    have term := fixed_mul head entry
    rw [← cos_turn_mod _ _ (by omega), ← dct_angle] at term
    exact fixed_add term (ih (start + 1))

/-- A coefficient of values between their integers is between the integers that the table of
the cosines of the parts of a turn of `4N` gives. -/
theorem fixed_dctAt_of {xs : List ℝ} {bs table : List FixedBounds} (h : List.Forall₂ Fixed xs bs)
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : FixedBounds) =>
        Fixed (Real.cos (2 * Real.pi * j / (4 * bs.length : ℕ))) b)
      (List.range (4 * bs.length)) table) (k : ℕ) :
    Fixed (dctAt xs k) (dctFixedOf bs table k) := by
  rcases Nat.eq_zero_or_pos bs.length with empty | positive
  · rw [List.length_eq_zero_iff] at empty
    subst empty
    rw [List.forall₂_nil_right_iff] at h
    subst h
    exact fixed_zero
  · unfold dctAt dctFixedOf
    rw [h.length_eq]
    exact fixed_dctSum h hcos positive k 0

/-- A coefficient is between the bounds that the table of the cosines of the parts of a turn of
`4N` gives. -/
theorem between_dctAt {qs : List ℚ} {table : List (ℚ × ℚ)}
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * j / (4 * qs.length : ℕ))) b)
      (List.range (4 * qs.length)) table) (k : ℕ) :
    Between (dctAt (qs.map (↑) : List ℝ) k) (dctBounds qs table k) := by
  have exact : List.Forall₂ Between (qs.map (↑) : List ℝ) (qs.map Bounds.exactly) := by
    rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
    exact fun q _ => between_exactly q
  rw [← List.length_map (f := Bounds.exactly)] at hcos
  exact between_dctAt_of exact hcos k

/-- The cosine transform is within the expected values when the bounds that the table of the
cosines gives are. -/
theorem dct_within {qs : List ℚ} {count : ℕ} {table expected : List (ℚ × ℚ)}
    (hcount : qs.length = count)
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * j / (4 * count : ℕ))) b)
      (List.range (4 * count)) table)
    (hd : BoundsWithin ((List.range count).map (dctBounds qs table)) expected) :
    EachWithin (dct (qs.map (↑) : List ℝ)) expected := by
  subst hcount
  refine eachWithin_of_between ?_ hd
  unfold dct
  rw [List.length_map, List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  intro k _
  exact between_dctAt hcos k

/-!
## The transform by a split

Coefficient `k` is the real part of `ζ ^ k` times the value at `ζ ^ (4 k)` of a polynomial, for
`ζ = e^{-2πi/(4N)}`: the one whose coefficients are the values at the even places and then the
values at the odd places from the last. Its values at the powers of `ζ ^ 4` are the transform of
`Split.lean` of those coefficients, so a count that is a power of two takes one split of `N`
values and `N` products.
-/

/-- The sum of each value times the weight of its place. -/
def weighted : (ℕ → ℝ) → List ℝ → ℝ
  | _, [] => 0
  | g, a :: xs => a * g 0 + weighted (fun j => g (j + 1)) xs

theorem weighted_eq_sum (g : ℕ → ℝ) (xs : List ℝ) : ∀ start : ℕ,
    ((xs.zipIdx start).map fun p => p.1 * g p.2).sum = weighted (fun j => g (start + j)) xs := by
  induction xs with
  | nil => intro start; simp [weighted]
  | cons a l ih =>
    intro start
    rw [List.zipIdx_cons, List.map_cons, List.sum_cons, ih (start + 1), weighted, add_zero]
    congr 2
    funext j
    congr 1
    omega

theorem weighted_congr {g g' : ℕ → ℝ} {xs : List ℝ} (h : ∀ j < xs.length, g j = g' j) :
    weighted g xs = weighted g' xs := by
  induction xs generalizing g g' with
  | nil => rfl
  | cons a l ih =>
    rw [weighted, weighted, h 0 (by simp), ih fun j hj => h (j + 1) (by simpa using hj)]

theorem weighted_append (g : ℕ → ℝ) (l₁ l₂ : List ℝ) :
    weighted g (l₁ ++ l₂) = weighted g l₁ + weighted (fun j => g (l₁.length + j)) l₂ := by
  induction l₁ generalizing g with
  | nil => simp [weighted]
  | cons a l ih =>
    rw [List.cons_append, weighted, weighted, ih, add_assoc]
    refine congrArg _ (congrArg _ (weighted_congr fun j _ => ?_))
    rw [List.length_cons]
    congr 1
    omega

theorem weighted_reverse (g : ℕ → ℝ) (l : List ℝ) :
    weighted g l.reverse = weighted (fun j => g (l.length - 1 - j)) l := by
  induction l generalizing g with
  | nil => rfl
  | cons a l ih =>
    rw [List.reverse_cons, weighted_append, ih, weighted, weighted, weighted, List.length_reverse,
      List.length_cons, add_zero, add_zero, add_comm]
    refine congrArg₂ _ (by simp) (weighted_congr fun j _ => ?_)
    congr 1
    omega

theorem weighted_pick (g : ℕ → ℝ) (xs : List ℝ) :
    weighted g xs = weighted (fun i => g (2 * i)) (pick true xs) +
      weighted (fun i => g (2 * i + 1)) (pick false xs) := by
  induction xs generalizing g with
  | nil => simp [pick_nil, weighted]
  | cons a l ih =>
    rw [pick_true_cons, pick_false_cons, weighted, weighted, ih, mul_zero, add_assoc,
      add_comm (weighted _ (pick false l))]
    refine congrArg _ (congrArg₂ _ (weighted_congr fun i _ => ?_) (weighted_congr fun i _ => ?_))
    · congr 1
    · congr 1

theorem re_mul_polyEval (xs : List ℝ) (z : ℂ) : ∀ w : ℂ,
    (w * polyEval (xs.map (↑)) z).re = weighted (fun j => (w * z ^ j).re) xs := by
  induction xs with
  | nil => intro w; simp [weighted]
  | cons a l ih =>
    intro w
    rw [List.map_cons, polyEval_cons, weighted, pow_zero, mul_one,
      show w * ((a : ℂ) + z * polyEval (l.map (↑)) z) = (a : ℂ) * w + w * z * polyEval (l.map (↑)) z by
        ring,
      Complex.add_re, Complex.re_ofReal_mul, ih (w * z)]
    refine congrArg _ (weighted_congr fun j _ => ?_)
    rw [pow_succ', mul_assoc]

theorem pick_map {α β : Type*} (f : α → β) (flag : Bool) (l : List α) :
    pick flag (l.map f) = (pick flag l).map f := by
  induction l generalizing flag with
  | nil => simp [pick_nil]
  | cons a l ih =>
    cases flag
    · rw [List.map_cons, pick_false_cons, pick_false_cons, ih]
    · rw [List.map_cons, pick_true_cons, pick_true_cons, List.map_cons, ih]

/-- Two powers of the root of a count whose exponents sum to whole turns have one real part. -/
theorem turnRoot_pow_re_of_add {count a b turns : ℕ} (hc : 0 < count) (h : a + b = turns * count) :
    (turnRoot count ^ a).re = (turnRoot count ^ b).re := by
  have hc' : (count : ℝ) ≠ 0 := by exact_mod_cast hc.ne'
  have cast : (a : ℝ) = turns * count - b := by
    have := congrArg (Nat.cast : ℕ → ℝ) h
    push_cast at this
    linarith
  rw [turnRoot_pow_re, turnRoot_pow_re, cast,
    show 2 * Real.pi * ((turns : ℝ) * count - b) / count = turns * (2 * Real.pi) - 2 * Real.pi * b / count by
      field_simp,
    Real.cos_nat_mul_two_pi_sub]

/-- The root of twice a count, squared, is the root of the count. -/
theorem turnRoot_sq (count : ℕ) : turnRoot (2 * count) ^ 2 = turnRoot count := by
  rw [turnRoot_pow, turnRoot]
  congr 3
  push_cast
  rw [mul_comm (2 : ℝ) (count : ℝ), mul_div_mul_right _ _ two_ne_zero]

/-- The values at the even places, then the values at the odd places from the last. -/
def reordered {α : Type*} (xs : List α) : List α := pick true xs ++ (pick false xs).reverse

theorem length_reordered {α : Type*} (xs : List α) : (reordered xs).length = xs.length := by
  rw [reordered, List.length_append, List.length_reverse, (length_pick xs).1, (length_pick xs).2]
  omega

theorem dctAt_eq (xs : List ℝ) (k : ℕ) :
    dctAt xs k = (turnRoot (4 * xs.length) ^ k *
      polyEval ((reordered xs).map (↑)) (turnRoot (4 * xs.length) ^ (4 * k))).re := by
  rcases Nat.eq_zero_or_pos xs.length with empty | positive
  · rw [List.length_eq_zero_iff] at empty
    subst empty
    simp [dctAt, reordered, pick_nil]
  have lengths := length_pick xs
  have terms : dctAt xs k = weighted (fun m => (turnRoot (4 * xs.length) ^ (k * (2 * m + 1))).re) xs := by
    have sum := weighted_eq_sum (fun m => (turnRoot (4 * xs.length) ^ (k * (2 * m + 1))).re) xs 0
    simp only [zero_add] at sum
    rw [← sum, dctAt]
    congr 1
    apply List.map_congr_left
    intro p _
    rw [turnRoot_pow_re, dct_angle]
  rw [terms, re_mul_polyEval, reordered, weighted_append, weighted_reverse, weighted_pick]
  refine congrArg₂ _ (weighted_congr fun j _ => ?_) (weighted_congr fun j hj => ?_)
  · rw [← pow_mul, ← pow_add]
    congr 2
    ring
  · rw [← pow_mul, ← pow_add]
    refine (turnRoot_pow_re_of_add (turns := k) (by omega) ?_).symm
    have place : (pick true xs).length + ((pick false xs).length - 1 - j) + j + 1 = xs.length := by
      rw [lengths.1, lengths.2] at *
      omega
    calc k + 4 * k * ((pick true xs).length + ((pick false xs).length - 1 - j)) + k * (2 * (2 * j + 1) + 1)
        = k * (4 * ((pick true xs).length + ((pick false xs).length - 1 - j) + j + 1)) := by ring
      _ = k * (4 * xs.length) := by rw [place]

/-- The bounds of the cosine transform of `2 ^ q` rationals: the transform by the split of the
values at the even places and then those at the odd places from the last, then the real part of
each of its values times a power of the root of four times the count. -/
def fixedDctBounds (q : ℕ) (qs : List ℚ) : List (ℚ × ℚ) :=
  (List.zipWith ComplexFixed.mul
    (powersFrom ComplexFixed.mul (fixedOneTurn (2 ^ (q + 2))) (2 ^ q) ComplexFixed.one)
    (transformWith ComplexFixed.add ComplexFixed.sub ComplexFixed.mul q
      (powersFrom ComplexFixed.mul (fixedOneTurn (2 ^ q)) (2 ^ q / 2) ComplexFixed.one)
      ((reordered qs).map fun q => (FixedBounds.ofBounds (q, q), (0, 0))))).map fun z => z.1.toRat

/-- The cosine transform of `2 ^ q` rationals is between the bounds that the split computes. -/
theorem fixedDct_between {qs : List ℚ} {q : ℕ} (hlen : qs.length = 2 ^ q) :
    List.Forall₂ Between (dct (qs.map (↑) : List ℝ)) (fixedDctBounds q qs) := by
  have hlenR : (qs.map (↑) : List ℝ).length = 2 ^ q := by rw [List.length_map, hlen]
  have hreordered : ((reordered (qs.map (↑) : List ℝ)).map (↑) : List ℂ) =
      ((reordered qs).map (↑) : List ℝ).map (↑) := by
    rw [reordered, reordered, pick_map, pick_map, ← List.map_reverse, ← List.map_append]
  have hxs : List.Forall₂ InFixed (((reordered qs).map (↑) : List ℝ).map (↑))
      ((reordered qs).map fun q => (FixedBounds.ofBounds (q, q), ((0 : ℤ), (0 : ℤ)))) := by
    rw [List.map_map, List.forall₂_map_left_iff, List.forall₂_map_right_iff]
    exact List.forall₂_same.2 fun q _ => inFixed_ofReal q
  have hturns := forall₂_powers (R := InFixed) (mul := (· * ·)) (mul' := ComplexFixed.mul)
    inFixed_mul (inFixed_turnRoot (2 ^ q)) (2 ^ q / 2) inFixed_one
  have hquarter := forall₂_powers (R := InFixed) (mul := (· * ·)) (mul' := ComplexFixed.mul)
    inFixed_mul (inFixed_turnRoot (2 ^ (q + 2))) (2 ^ q) inFixed_one
  have heq := transform_eq q (turnRoot (2 ^ q)) (((reordered qs).map (↑) : List ℝ).map (↑))
    (powersC (turnRoot (2 ^ q)) (2 ^ q / 2) 1)
    (by rw [List.length_map, List.length_map, length_reordered, hlen])
    (fun q' hq' => by
      subst hq'
      rw [pow_succ, Nat.mul_div_cancel _ (by norm_num)]
      exact ⟨rfl, turnRoot_half q'⟩)
  have hin := forall₂_transform (R := InFixed) inFixed_add inFixed_sub inFixed_mul q hturns hxs
  rw [heq, powersC_eq_range, List.map_map] at hin
  rw [powersFrom_mul] at hquarter
  have hproducts := forall₂_zipWith (R := InFixed) (f := (· * ·)) (g := ComplexFixed.mul)
    inFixed_mul hquarter hin
  rw [zipWith_map_map, List.forall₂_map_left_iff] at hproducts
  rw [dct, fixedDctBounds, hlenR, List.forall₂_map_left_iff, List.forall₂_map_right_iff]
  refine hproducts.imp fun k b hb => ?_
  have hfourth : turnRoot (2 ^ (q + 2)) ^ (4 * k) = turnRoot (2 ^ q) ^ k := by
    rw [pow_mul, show (4 : ℕ) = 2 * 2 by norm_num, pow_mul,
      show 2 ^ (q + 2) = 2 * (2 * 2 ^ q) by ring, turnRoot_sq, turnRoot_sq]
  rw [dctAt_eq, hlenR, show 4 * 2 ^ q = 2 ^ (q + 2) by ring, hfourth, hreordered]
  simp only [Function.comp_apply, one_mul] at hb
  exact hb.1

/-- The cosine transform of `2 ^ q` rationals is within the stated bounds of the expected values
when the bounds that the split computes are. -/
theorem fixedDct_within {qs : List ℚ} {q : ℕ} {expected : List (ℚ × ℚ)} (hlen : qs.length = 2 ^ q)
    (hd : BoundsWithin (fixedDctBounds q qs) expected) :
    EachWithin (dct (qs.map (↑) : List ℝ)) expected :=
  eachWithin_of_between (fixedDct_between hlen) hd

/-!
## A constant series
-/

/-- Twice the sine of an angle times the cosines of its odd multiples, summed, is a difference
of two sines of its even multiples. -/
theorem sin_mul_sum_cos_odd (c θ : ℝ) : ∀ count start : ℕ,
    2 * Real.sin θ *
        (((List.replicate count c).zipIdx start).map fun p => p.1 * Real.cos ((2 * p.2 + 1) * θ)).sum =
      c * (Real.sin (2 * (start + count : ℕ) * θ) - Real.sin (2 * start * θ)) := by
  intro count
  induction count with
  | zero => intro start; simp
  | succ count ih =>
    intro start
    have step := ih (start + 1)
    have sum := Real.sin_add ((2 * start + 1) * θ) θ
    have difference := Real.sin_sub ((2 * start + 1) * θ) θ
    rw [show (2 * (start : ℝ) + 1) * θ + θ = 2 * ((start + 1 : ℕ) : ℝ) * θ by push_cast; ring] at sum
    rw [show (2 * (start : ℝ) + 1) * θ - θ = 2 * start * θ by ring] at difference
    rw [List.replicate_succ, List.zipIdx_cons, List.map_cons, List.sum_cons, mul_add, step,
      show start + (count + 1) = start + 1 + count by omega, sum, difference]
    ring

/-- A coefficient after the first of a constant series is 0. -/
theorem dctAt_replicate (c : ℝ) {count k : ℕ} (hk : 0 < k) (hkc : k < count) :
    dctAt (List.replicate count c) k = 0 := by
  have hc : (0 : ℝ) < count := by exact_mod_cast lt_trans hk hkc
  have hk' : (0 : ℝ) < k := by exact_mod_cast hk
  have hkc' : (k : ℝ) < count := by exact_mod_cast hkc
  have angle : 0 < Real.pi * k / (2 * count) ∧ Real.pi * k / (2 * count) < Real.pi := by
    refine ⟨by positivity, ?_⟩
    rw [div_lt_iff₀ (by positivity)]
    nlinarith [Real.pi_pos]
  have product := sin_mul_sum_cos_odd c (Real.pi * k / (2 * count)) count 0
  rw [Nat.zero_add, show 2 * (count : ℝ) * (Real.pi * k / (2 * count)) = k * Real.pi by field_simp,
    Real.sin_nat_mul_pi, Nat.cast_zero, mul_zero, zero_mul, Real.sin_zero, sub_zero, mul_zero] at product
  have sine := (Real.sin_pos_of_pos_of_lt_pi angle.1 angle.2).ne'
  rw [dctAt, List.length_replicate]
  rcases mul_eq_zero.mp product with zero | zero
  · exact absurd ((mul_eq_zero.mp zero).resolve_left two_ne_zero) sine
  · refine Eq.trans (congrArg List.sum (List.map_congr_left fun p _ => ?_)) zero
    congr 2
    ring

/-- The cosine transform of a rational taken `count` times: the count times the rational, then
0 for each other coefficient. -/
theorem dct_constant {qs : List ℚ} {c : ℚ} {count : ℕ} (hqs : qs = List.replicate (count + 1) c) :
    dct (qs.map (↑) : List ℝ) =
      (((count + 1 : ℕ) * c :: List.replicate count 0 : List ℚ).map (↑) : List ℝ) := by
  subst hqs
  rw [dct, List.map_replicate, List.length_replicate, List.range_succ_eq_map]
  simp only [List.map_cons, List.map_map, List.map_replicate, Rat.cast_zero]
  congr 1
  · have terms : ((List.replicate (count + 1) (c : ℝ)).zipIdx.map fun p =>
        p.1 * Real.cos (Real.pi * (0 : ℕ) * (2 * p.2 + 1) /
          (2 * (List.replicate (count + 1) (c : ℝ)).length))) =
        (List.replicate (count + 1) (c : ℝ)).zipIdx.map Prod.fst := by
      apply List.map_congr_left
      intro p _
      simp
    rw [dctAt, terms, List.zipIdx_map_fst, List.sum_replicate, nsmul_eq_mul]
    push_cast
    ring
  · rw [List.eq_replicate_iff]
    refine ⟨by simp, fun b hb => ?_⟩
    obtain ⟨m, hm, rfl⟩ := List.mem_map.mp hb
    rw [List.mem_range] at hm
    exact dctAt_replicate _ (Nat.succ_pos m) (by omega)

/-!
## Invariance

The law that `invariance` states for `dct` in `src/features.json`, and the
level law: each coefficient is a sum of the values times fixed cosines.
-/

theorem dctAt_scale (xs : List ℝ) (level : ℝ) (k : ℕ) :
    dctAt (xs.map (level * ·)) k = level * dctAt xs k := by
  unfold dctAt
  rw [List.length_map, List.zipIdx_map, List.map_map, ← List.sum_map_mul_left]
  congr 1
  apply List.map_congr_left
  intro p _
  simp only [Function.comp_apply, Prod.map, id]
  ring

/-- `level`: unit. -/
theorem dct_level (xs : List ℝ) (level : ℝ) :
    dct (xs.map (level * ·)) = (dct xs).map (level * ·) := by
  unfold dct
  rw [List.length_map, List.map_map]
  apply List.map_congr_left
  intro k _
  exact dctAt_scale xs level k

/-- `sign`: negated. -/
theorem dct_neg (xs : List ℝ) : dct (xs.map (-·)) = (dct xs).map (-·) := by
  have negated : (xs.map (-·)) = xs.map ((-1 : ℝ) * ·) := by
    apply List.map_congr_left
    intro x _
    ring
  rw [negated, dct_level]
  apply List.map_congr_left
  intro x _
  ring

end XtractSpec
