/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib

/-!
# Certificates

A certificate states how far a stored expected value `d` is from the value `x`
that a definition gives: `x = d`, or `|x - d| ≤ ε`. The lemmas here reduce
such a statement over ℝ to comparisons of rationals, which the kernel decides.
A value that is no rational, such as a logarithm, is first placed between two
rationals, and `within_of_between` compares those with the expected value.
A definition that gives a list has one certificate for the list: `EachWithin`
states each expected value with its bound, and `EachSquareWithin` reduces it
to rationals for a list of square roots, as `EachSignedSquareWithin` does for
roots that have a sign.
-/

namespace XtractSpec

theorem eq_of_rat {x : ℝ} {q d : ℚ} (h : x = (q : ℝ)) (hq : q = d) : x = (d : ℝ) := by
  rw [h, hq]

theorem within_of_rat {x : ℝ} {q d ε : ℚ} (h : x = (q : ℝ)) (hq : |q - d| ≤ ε) :
    |x - (d : ℝ)| ≤ (ε : ℝ) := by
  rw [h]
  exact_mod_cast hq

theorem sqrt_eq_of_rat {x : ℝ} {v d : ℚ} (h : x = (v : ℝ)) (hd : 0 ≤ d) (hv : d ^ 2 = v) :
    Real.sqrt x = (d : ℝ) := by
  rw [h, ← hv]
  push_cast
  exact Real.sqrt_sq (by exact_mod_cast hd)

theorem sqrt_within_of_rat {x : ℝ} {v d ε : ℚ} (h : x = (v : ℝ)) (hε : 0 ≤ ε) (hd : 0 ≤ d - ε)
    (hlo : (d - ε) ^ 2 ≤ v) (hhi : v ≤ (d + ε) ^ 2) :
    |Real.sqrt x - (d : ℝ)| ≤ (ε : ℝ) := by
  have hsum : (0 : ℝ) ≤ (d : ℝ) + ε := by
    have : (0 : ℚ) ≤ d + ε := by linarith
    exact_mod_cast this
  have lower : (d : ℝ) - ε ≤ Real.sqrt x := by
    apply Real.le_sqrt_of_sq_le
    rw [h]
    exact_mod_cast hlo
  have upper : Real.sqrt x ≤ (d : ℝ) + ε := by
    rw [Real.sqrt_le_left hsum, h]
    exact_mod_cast hhi
  rw [abs_le]
  constructor <;> linarith

/-- A value between two rationals is within a bound of an expected value that the two are
within the bound of. -/
theorem within_of_between {x : ℝ} {d ε lo hi : ℚ} (lower : (lo : ℝ) ≤ x) (upper : x ≤ (hi : ℝ))
    (hd : d - ε ≤ lo ∧ hi ≤ d + ε) : |x - (d : ℝ)| ≤ (ε : ℝ) := by
  have low : (d : ℝ) - ε ≤ lo := by exact_mod_cast hd.1
  have high : (hi : ℝ) ≤ d + ε := by exact_mod_cast hd.2
  rw [abs_le]
  constructor <;> linarith

/-- There are as many values as expected values, and each value is within the bound of the
expected value at its place. An expected value is given with its bound, and a bound of zero says
that the two are equal. -/
def EachWithin {α : Type*} [Field α] [LinearOrder α] (xs : List α) (expected : List (ℚ × ℚ)) :
    Prop :=
  xs.length = expected.length ∧
    ∀ pair ∈ xs.zip expected, |pair.1 - (pair.2.1 : α)| ≤ (pair.2.2 : α)

instance (qs : List ℚ) (expected : List (ℚ × ℚ)) : Decidable (EachWithin qs expected) := by
  unfold EachWithin
  infer_instance

theorem eachWithin_of_rat {xs : List ℝ} {qs : List ℚ} {expected : List (ℚ × ℚ)}
    (h : xs = qs.map (↑)) (hq : EachWithin qs expected) : EachWithin xs expected := by
  subst h
  refine ⟨by simpa using hq.1, ?_⟩
  intro pair hpair
  rw [List.zip_map_left] at hpair
  obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hpair
  have bound := hq.2 p hp
  simp only [Prod.map_fst, Prod.map_snd, id]
  exact_mod_cast bound

/-- There are as many values as expected values, and each value, a whole number over a positive
whole number, is within the bound of the expected value at its place: the inequality of
`EachWithin` times every denominator. -/
def EachWithinWhole (values : List (ℤ × ℤ)) (expected : List (ℚ × ℚ)) : Prop :=
  values.length = expected.length ∧
    ∀ pair ∈ values.zip expected, 0 < pair.1.2 ∧
      |pair.1.1 * pair.2.1.den - pair.2.1.num * pair.1.2| * pair.2.2.den ≤
        pair.2.2.num * pair.1.2 * pair.2.1.den

instance (values : List (ℤ × ℤ)) (expected : List (ℚ × ℚ)) :
    Decidable (EachWithinWhole values expected) := by
  unfold EachWithinWhole
  infer_instance

theorem eachWithin_of_whole {xs : List ℝ} {values : List (ℤ × ℤ)} {expected : List (ℚ × ℚ)}
    (h : xs = values.map fun value => (value.1 : ℝ) / value.2)
    (hw : EachWithinWhole values expected) : EachWithin xs expected := by
  subst h
  refine ⟨by simpa using hw.1, ?_⟩
  intro pair hpair
  rw [List.zip_map_left] at hpair
  obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hpair
  obtain ⟨positive, bound⟩ := hw.2 p hp
  have denominator : (0 : ℝ) < p.1.2 := by exact_mod_cast positive
  have of_expected : (0 : ℝ) < p.2.1.den := by exact_mod_cast p.2.1.den_pos
  have of_bound : (0 : ℝ) < p.2.2.den := by exact_mod_cast p.2.2.den_pos
  have cleared : |(p.1.1 : ℝ) * p.2.1.den - p.2.1.num * p.1.2| * p.2.2.den ≤
      p.2.2.num * p.1.2 * p.2.1.den := by exact_mod_cast bound
  have difference : (p.1.1 : ℝ) / p.1.2 - p.2.1.num / p.2.1.den =
      (p.1.1 * p.2.1.den - p.2.1.num * p.1.2) / (p.1.2 * p.2.1.den) := by
    field_simp
  simp only [Prod.map_fst, Prod.map_snd, id]
  rw [Rat.cast_def p.2.1, Rat.cast_def p.2.2, difference, abs_div,
    abs_of_pos (mul_pos denominator of_expected),
    div_le_div_iff₀ (mul_pos denominator of_expected) of_bound,
    ← mul_assoc]
  exact cleared

/-- There are as many values as expected values, and the square of each expected value less its
bound and of the expected value and its bound have the value at its place between them. The
bound is at least zero and at most the expected value. -/
def EachSquareWithin (squares : List ℚ) (expected : List (ℚ × ℚ)) : Prop :=
  squares.length = expected.length ∧
    ∀ pair ∈ squares.zip expected, 0 ≤ pair.2.2 ∧ 0 ≤ pair.2.1 - pair.2.2 ∧
      (pair.2.1 - pair.2.2) ^ 2 ≤ pair.1 ∧ pair.1 ≤ (pair.2.1 + pair.2.2) ^ 2

instance (squares : List ℚ) (expected : List (ℚ × ℚ)) :
    Decidable (EachSquareWithin squares expected) := by
  unfold EachSquareWithin
  infer_instance

/-- The square roots of rationals are within the bounds of the expected values when the
rationals are between the squares that the bounds give. -/
theorem eachWithin_sqrt_of_rat {xs : List ℝ} {squares : List ℚ} {expected : List (ℚ × ℚ)}
    (h : xs = squares.map fun (v : ℚ) => Real.sqrt (v : ℝ)) (hq : EachSquareWithin squares expected) :
    EachWithin xs expected := by
  subst h
  refine ⟨by simpa using hq.1, ?_⟩
  intro pair hpair
  rw [List.zip_map_left] at hpair
  obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hpair
  obtain ⟨hε, hd, hlo, hhi⟩ := hq.2 p hp
  exact sqrt_within_of_rat rfl hε hd hlo hhi

/-- The squares of two lists, one after the other, are between the squares that the bounds give
when those of each list are. -/
theorem eachSquareWithin_append {xs ys : List ℚ} {first second : List (ℚ × ℚ)}
    (hx : EachSquareWithin xs first) (hy : EachSquareWithin ys second) :
    EachSquareWithin (xs ++ ys) (first ++ second) := by
  refine ⟨by rw [List.length_append, List.length_append, hx.1, hy.1], ?_⟩
  intro pair hpair
  rw [List.zip_append hx.1, List.mem_append] at hpair
  rcases hpair with h | h
  · exact hx.2 pair h
  · exact hy.2 pair h

/-- A certificate of two lists, one after the other, from a certificate of each. -/
theorem eachWithin_append {α : Type*} [Field α] [LinearOrder α] {xs ys : List α}
    {first second : List (ℚ × ℚ)} (hx : EachWithin xs first) (hy : EachWithin ys second) :
    EachWithin (xs ++ ys) (first ++ second) := by
  refine ⟨by rw [List.length_append, List.length_append, hx.1, hy.1], ?_⟩
  intro pair hpair
  rw [List.zip_append hx.1, List.mem_append] at hpair
  rcases hpair with h | h
  · exact hx.2 pair h
  · exact hy.2 pair h

/-- The expected values and their bounds, each times a factor. -/
def scaled (factor : ℚ) (expected : List (ℚ × ℚ)) : List (ℚ × ℚ) :=
  expected.map fun pair => (factor * pair.1, factor * pair.2)

/-- A certificate of values that are each a factor times a certified value: the expected values
and the bounds are that factor times the certified ones. A feature's level law gives its
values at data times a level in this form. -/
theorem eachWithin_scaled {xs scaled_xs : List ℝ} {expected : List (ℚ × ℚ)} {factor : ℚ}
    (law : scaled_xs = xs.map ((factor : ℝ) * ·)) (h : 0 ≤ factor) (hx : EachWithin xs expected) :
    EachWithin scaled_xs (scaled factor expected) := by
  subst law
  refine ⟨by simp [scaled, hx.1], ?_⟩
  intro pair hpair
  rw [scaled, List.zip_map] at hpair
  obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hpair
  have bound := hx.2 p hp
  have nonneg : (0 : ℝ) ≤ (factor : ℝ) := by exact_mod_cast h
  simp only [Prod.map_fst, Prod.map_snd, Rat.cast_mul]
  rw [← mul_sub, abs_mul, abs_of_nonneg nonneg]
  exact mul_le_mul_of_nonneg_left bound nonneg

/-- Doubles times a factor, as reals: the reals times the factor. -/
theorem map_cast_times (factor : ℚ) (xs : List ℚ) :
    ((xs.map (factor * ·)).map (↑) : List ℝ) = (xs.map (↑)).map ((factor : ℝ) * ·) := by
  simp [List.map_map, Function.comp_def]

/-- Doubles over a divisor, as reals: the reals times the reciprocal of the divisor. -/
theorem map_cast_over (divisor : ℚ) (xs : List ℚ) :
    ((xs.map (· / divisor)).map (↑) : List ℝ) = (xs.map (↑)).map (((1 / divisor : ℚ) : ℝ) * ·) := by
  simp [List.map_map, Function.comp_def, div_eq_inv_mul]

/-- A rational as a real: its numerator over its denominator. -/
theorem cast_eq_num_over_den (q : ℚ) : (q : ℝ) = (q.num : ℝ) / ((q.den : ℤ) : ℝ) := by
  rw [Int.cast_natCast]
  exact Rat.cast_def q

/-- Whole numbers over a whole number, as reals: the whole numbers times its reciprocal. -/
theorem map_cast_over_whole (K : ℕ) (Xs : List ℤ) :
    ((Xs.map fun X : ℤ => (X : ℚ) / K).map (↑) : List ℝ) =
      (Xs.map (↑) : List ℝ).map ((1 / K : ℝ) * ·) := by
  rw [List.map_map, List.map_map]
  refine List.map_congr_left fun X _ => ?_
  simp [Function.comp, div_eq_inv_mul]

/-- A sign of `1` or `-1` times the square root of a rational is within a bound of a rational
when the rational under the root is between the squares that the bound gives for the expected
value times the sign. -/
theorem signed_sqrt_within_of_rat {s v d ε : ℚ} (hs : s = 1 ∨ s = -1) (hε : 0 ≤ ε)
    (hd : 0 ≤ s * d - ε) (hlo : (s * d - ε) ^ 2 ≤ v) (hhi : v ≤ (s * d + ε) ^ 2) :
    |(s : ℝ) * Real.sqrt (v : ℝ) - (d : ℝ)| ≤ (ε : ℝ) := by
  have within : |Real.sqrt (v : ℝ) - ((s * d : ℚ) : ℝ)| ≤ (ε : ℝ) :=
    sqrt_within_of_rat rfl hε hd hlo hhi
  rcases hs with h | h <;> subst h
  · simpa using within
  · have turned : ((-1 : ℚ) : ℝ) * Real.sqrt (v : ℝ) - (d : ℝ) =
        -(Real.sqrt (v : ℝ) - (((-1 * d : ℚ)) : ℝ)) := by
      push_cast
      ring
    rw [turned, abs_neg]
    exact within

/-- There are as many signed squares as expected values, each sign is `1` or `-1`, and each
square is between the squares that the bound gives for the expected value times the sign. -/
def EachSignedSquareWithin (signed : List (ℚ × ℚ)) (expected : List (ℚ × ℚ)) : Prop :=
  signed.length = expected.length ∧
    ∀ pair ∈ signed.zip expected, (pair.1.1 = 1 ∨ pair.1.1 = -1) ∧ 0 ≤ pair.2.2 ∧
      0 ≤ pair.1.1 * pair.2.1 - pair.2.2 ∧ (pair.1.1 * pair.2.1 - pair.2.2) ^ 2 ≤ pair.1.2 ∧
      pair.1.2 ≤ (pair.1.1 * pair.2.1 + pair.2.2) ^ 2

instance (signed : List (ℚ × ℚ)) (expected : List (ℚ × ℚ)) :
    Decidable (EachSignedSquareWithin signed expected) := by
  unfold EachSignedSquareWithin
  infer_instance

/-- Signs times the square roots of rationals are within the bounds of the expected values. -/
theorem eachWithin_signed_sqrt_of_rat {xs : List ℝ} {signed : List (ℚ × ℚ)}
    {expected : List (ℚ × ℚ)}
    (h : xs = signed.map fun (p : ℚ × ℚ) => (p.1 : ℝ) * Real.sqrt (p.2 : ℝ))
    (hq : EachSignedSquareWithin signed expected) : EachWithin xs expected := by
  subst h
  refine ⟨by simpa using hq.1, ?_⟩
  intro pair hpair
  rw [List.zip_map_left] at hpair
  obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hpair
  obtain ⟨hs, hε, hd, hlo, hhi⟩ := hq.2 p hp
  exact signed_sqrt_within_of_rat hs hε hd hlo hhi

/-!
## A sum and a count over places read from the last
-/

theorem range_map_reflect (s : ℕ) :
    (List.range s).map (fun j => s - 1 - j) = (List.range s).reverse := by
  rw [List.range_eq_range', List.reverse_range']
  simp [List.range_eq_range']

theorem countP_range_reflect (p : ℕ → Bool) (s : ℕ) :
    (List.range s).countP (fun j => p (s - 1 - j)) = (List.range s).countP p := by
  have composed : (List.range s).countP (fun j => p (s - 1 - j)) =
      ((List.range s).map fun j => s - 1 - j).countP p := by
    rw [List.countP_map]
    rfl
  rw [composed, range_map_reflect, List.countP_reverse]

theorem sum_range_reflect (f : ℕ → ℝ) (s : ℕ) :
    ((List.range s).map fun j => f (s - 1 - j)).sum = ((List.range s).map f).sum := by
  rw [← List.sum_reverse ((List.range s).map f), ← List.map_reverse, ← range_map_reflect,
    List.map_map]
  rfl

end XtractSpec
