/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Fourier
import XtractSpec.Turns

/-!
# The spectrum by a split in two

The transform of `2 ^ p` values from the transform of the values at the even
places and that of the values at the odd places, so that the kernel does
about `N log N` products for `N` values where the sum of each bin does
`N ^ 2`. `transformWith` takes its three operations as arguments, and
`transform_eq` is about the complex numbers: with the powers of
`e^{-2πi/N}` it gives the value at each power of the polynomial whose
coefficients are the values, which is the sum of a bin.
`spectrum_between_of_split` carries any kind of bounds that the operations
keep through the same split, and `fixedSpectrum_within` does so for
`spectrum` with the integers of `Fixed.lean`: the bounds of `e^{-2πi/N}`
are those of `Turns.lean`, each power is the one before times them, and a
value is the integers either side of it at the scale.
-/

namespace XtractSpec

open LeanCert.Core

/-- The values at the even places (`true`) or at the odd places (`false`). -/
def pick {α : Type*} : Bool → List α → List α
  | _, [] => []
  | true, a :: l => a :: pick false l
  | false, _ :: l => pick true l

/-- The transform of `2 ^ p` values, with `turns` the first half of the powers of the root of
unity of that count. -/
def transformWith {α : Type*} (add sub mul : α → α → α) : ℕ → List α → List α → List α
  | 0, _, xs => xs
  | p + 1, turns, xs =>
    let even := transformWith add sub mul p (pick true turns) (pick true xs)
    let odd := List.zipWith mul turns (transformWith add sub mul p (pick true turns) (pick false xs))
    List.zipWith add even odd ++ List.zipWith sub even odd

section Lists

variable {α β : Type*}

theorem pick_true_cons (a : α) (l : List α) : pick true (a :: l) = a :: pick false l := by
  simp [pick]

theorem pick_false_cons (a : α) (l : List α) : pick false (a :: l) = pick true l := by
  simp [pick]

theorem pick_nil (flag : Bool) : pick flag ([] : List α) = [] := by
  cases flag <;> simp [pick]

theorem length_pick (l : List α) :
    (pick true l).length = (l.length + 1) / 2 ∧ (pick false l).length = l.length / 2 := by
  induction l with
  | nil => simp [pick_nil]
  | cons a l ih =>
    rw [pick_true_cons, pick_false_cons, List.length_cons, List.length_cons, ih.1, ih.2]
    omega

theorem forall₂_pick {R : α → β → Prop} {xs : List α} {ys : List β} (h : List.Forall₂ R xs ys)
    (flag : Bool) : List.Forall₂ R (pick flag xs) (pick flag ys) := by
  induction h generalizing flag with
  | nil => rw [pick_nil, pick_nil]; exact .nil
  | cons hab _ ih =>
    cases flag
    · rw [pick_false_cons, pick_false_cons]; exact ih true
    · rw [pick_true_cons, pick_true_cons]; exact .cons hab (ih false)

theorem forall₂_zipWith {R : α → β → Prop} {f : α → α → α} {g : β → β → β}
    (hf : ∀ {a a' : α} {b b' : β}, R a b → R a' b' → R (f a a') (g b b'))
    {l₁ l₁' : List α} {l₂ l₂' : List β} (h : List.Forall₂ R l₁ l₂) (h' : List.Forall₂ R l₁' l₂') :
    List.Forall₂ R (List.zipWith f l₁ l₁') (List.zipWith g l₂ l₂') := by
  induction h generalizing l₁' l₂' with
  | nil => simp
  | cons hab _ ih =>
    cases h' with
    | nil => simp
    | cons hab' h'' => exact .cons (hf hab hab') (ih h'')

theorem forall₂_transform {R : α → β → Prop} {add sub mul : α → α → α} {add' sub' mul' : β → β → β}
    (hadd : ∀ {a a' : α} {b b' : β}, R a b → R a' b' → R (add a a') (add' b b'))
    (hsub : ∀ {a a' : α} {b b' : β}, R a b → R a' b' → R (sub a a') (sub' b b'))
    (hmul : ∀ {a a' : α} {b b' : β}, R a b → R a' b' → R (mul a a') (mul' b b'))
    (p : ℕ) : ∀ {turns : List α} {turns' : List β} {xs : List α} {xs' : List β},
      List.Forall₂ R turns turns' → List.Forall₂ R xs xs' →
      List.Forall₂ R (transformWith add sub mul p turns xs) (transformWith add' sub' mul' p turns' xs') := by
  induction p with
  | zero => intro _ _ _ _ _ hx; exact hx
  | succ p ih =>
    intro turns turns' xs xs' ht hx
    have even := ih (forall₂_pick ht true) (forall₂_pick hx true)
    have odd := forall₂_zipWith hmul ht (ih (forall₂_pick ht true) (forall₂_pick hx false))
    exact List.rel_append (forall₂_zipWith hadd even odd) (forall₂_zipWith hsub even odd)

theorem zipWith_map_map (h : β → β → β) (f g : α → β) (l : List α) :
    List.zipWith h (l.map f) (l.map g) = l.map fun a => h (f a) (g a) := by
  induction l with
  | nil => simp
  | cons a l ih => simp [ih]

end Lists

/-!
## The complex numbers
-/

/-- The value at `z` of the polynomial whose coefficients are the values, lowest power first. -/
def polyEval (xs : List ℂ) (z : ℂ) : ℂ := xs.foldr (fun a acc => a + z * acc) 0

@[simp] theorem polyEval_nil (z : ℂ) : polyEval [] z = 0 := rfl

@[simp] theorem polyEval_cons (a : ℂ) (xs : List ℂ) (z : ℂ) :
    polyEval (a :: xs) z = a + z * polyEval xs z := rfl

/-- The split: a polynomial is that of its even coefficients at the square, plus the variable
times that of its odd coefficients at the square. -/
theorem polyEval_split (xs : List ℂ) (z : ℂ) :
    polyEval xs z = polyEval (pick true xs) (z * z) + z * polyEval (pick false xs) (z * z) := by
  induction xs with
  | nil => simp [pick_nil]
  | cons a l ih =>
    rw [pick_true_cons, pick_false_cons, polyEval_cons, polyEval_cons, ih]
    ring

abbrev powersC (ω : ℂ) (count : ℕ) (z : ℂ) : List ℂ := powersFrom (· * ·) ω count z

theorem powersC_succ (ω : ℂ) (count : ℕ) (z : ℂ) :
    powersC ω (count + 1) z = z :: powersC ω count (z * ω) := rfl

theorem powersC_scale (ω c : ℂ) (count : ℕ) : ∀ z : ℂ,
    powersC ω count (c * z) = (powersC ω count z).map (c * ·) := by
  induction count with
  | zero => intro z; rfl
  | succ count ih => intro z; rw [powersC_succ, powersC_succ, mul_assoc, ih]; rfl

theorem powersC_append (ω : ℂ) (a b : ℕ) : ∀ z : ℂ,
    powersC ω (a + b) z = powersC ω a z ++ powersC ω b (z * ω ^ a) := by
  induction a with
  | zero => intro z; simp [powersC, powersFrom]
  | succ a ih =>
    intro z
    rw [show a + 1 + b = a + b + 1 by omega, powersC_succ, powersC_succ, ih, pow_succ']
    simp [mul_assoc]

theorem pick_powersC (ω : ℂ) (count : ℕ) : ∀ z : ℂ,
    pick true (powersC ω (2 * count) z) = powersC (ω * ω) count z := by
  induction count with
  | zero => intro z; rfl
  | succ count ih =>
    intro z
    rw [show 2 * (count + 1) = 2 * count + 1 + 1 by omega, powersC_succ, powersC_succ,
      pick_true_cons, pick_false_cons, ih, powersC_succ, mul_assoc]

theorem powersC_square (ω : ℂ) (count : ℕ) : ∀ z : ℂ,
    powersC (ω * ω) count (z * z) = (powersC ω count z).map fun z => z * z := by
  induction count with
  | zero => intro z; rfl
  | succ count ih =>
    intro z
    rw [powersC_succ, powersC_succ, show z * z * (ω * ω) = z * ω * (z * ω) by ring, ih]
    rfl

theorem powersC_eq_range (ω : ℂ) (count : ℕ) : ∀ z : ℂ,
    powersC ω count z = (List.range count).map fun k => z * ω ^ k := by
  induction count with
  | zero => intro z; rfl
  | succ count ih =>
    intro z
    rw [powersC_succ, ih, List.range_succ_eq_map, List.map_cons, List.map_map]
    simp [pow_succ', mul_assoc]

/-- The transform by the split is the polynomial of the values at each power of the root. -/
theorem transform_eq (p : ℕ) : ∀ (ω : ℂ) (xs turns : List ℂ), xs.length = 2 ^ p →
    (∀ q, p = q + 1 → turns = powersC ω (2 ^ q) 1 ∧ ω ^ 2 ^ q = -1) →
    transformWith (· + ·) (· - ·) (· * ·) p turns xs = (powersC ω (2 ^ p) 1).map (polyEval xs) := by
  induction p with
  | zero =>
    intro ω xs turns hlen _
    match xs, hlen with
    | [a], _ => simp [transformWith, powersC, powersFrom]
  | succ p ih =>
    intro ω xs turns hlen h
    obtain ⟨rfl, hneg⟩ := h p rfl
    have hsub : ∀ q, p = q + 1 →
        pick true (powersC ω (2 ^ p) 1) = powersC (ω * ω) (2 ^ q) 1 ∧ (ω * ω) ^ 2 ^ q = -1 := by
      intro q hq
      subst hq
      refine ⟨?_, ?_⟩
      · rw [pow_succ, mul_comm, pick_powersC]
      · rw [← pow_two, ← pow_mul, ← pow_succ']; exact hneg
    have hlen' : xs.length = 2 * 2 ^ p := by rw [hlen, pow_succ, mul_comm]
    have heven := ih (ω * ω) (pick true xs) (pick true (powersC ω (2 ^ p) 1))
      (by rw [(length_pick xs).1]; omega) hsub
    have hodd := ih (ω * ω) (pick false xs) (pick true (powersC ω (2 ^ p) 1))
      (by rw [(length_pick xs).2]; omega) hsub
    have hsq : powersC (ω * ω) (2 ^ p) 1 = (powersC ω (2 ^ p) 1).map fun z => z * z := by
      have := powersC_square ω (2 ^ p) 1
      rwa [mul_one] at this
    have hfull : powersC ω (2 ^ (p + 1)) 1 =
        powersC ω (2 ^ p) 1 ++ (powersC ω (2 ^ p) 1).map fun z => -z := by
      have := powersC_scale ω (-1) (2 ^ p) 1
      rw [pow_succ, mul_two, powersC_append, one_mul, hneg, ← mul_one (-1 : ℂ), this]
      simp
    show List.zipWith (· + ·) _ (List.zipWith (· * ·) _ _) ++
      List.zipWith (· - ·) _ (List.zipWith (· * ·) _ _) = _
    rw [heven, hodd, hsq, hfull, List.map_append, List.map_map, List.map_map, List.map_map]
    have hodd' : List.zipWith (· * ·) (powersC ω (2 ^ p) 1)
        ((powersC ω (2 ^ p) 1).map (polyEval (pick false xs) ∘ fun z => z * z)) =
        (powersC ω (2 ^ p) 1).map fun z => z * polyEval (pick false xs) (z * z) := by
      have := zipWith_map_map (· * ·) id (polyEval (pick false xs) ∘ fun z => z * z)
        (powersC ω (2 ^ p) 1)
      simpa using this
    rw [hodd', zipWith_map_map, zipWith_map_map]
    congr 1
    · apply List.map_congr_left
      intro z _
      simp [polyEval_split xs z]
    · apply List.map_congr_left
      intro z _
      simp [polyEval_split xs (-z)]
      ring

/-- The root of the count `2 ^ (q + 1)`, to the power of half the count, is -1. -/
theorem turnRoot_half (q : ℕ) : turnRoot (2 ^ (q + 1)) ^ 2 ^ q = -1 := by
  rw [turnRoot_pow]
  have : (-(2 * Real.pi * (2 ^ q : ℕ) / (2 ^ (q + 1) : ℕ)) : ℝ) = -Real.pi := by
    push_cast
    field_simp
    ring
  rw [this]
  push_cast
  rw [neg_mul, Complex.exp_neg, Complex.exp_pi_mul_I]
  norm_num

/-!
## The spectrum
-/

theorem re_polyEval (xs : List ℝ) (z : ℂ) : ∀ k : ℕ,
    (z ^ k * polyEval (xs.map (↑)) z).re = ((xs.zipIdx k).map fun p => p.1 * (z ^ p.2).re).sum := by
  induction xs with
  | nil => intro k; simp
  | cons a l ih =>
    intro k
    rw [List.map_cons, polyEval_cons, List.zipIdx_cons, List.map_cons, List.sum_cons, ← ih (k + 1),
      show z ^ k * ((a : ℂ) + z * polyEval (l.map (↑)) z) =
        (a : ℂ) * z ^ k + z ^ (k + 1) * polyEval (l.map (↑)) z by ring,
      Complex.add_re, Complex.re_ofReal_mul]

theorem im_polyEval (xs : List ℝ) (z : ℂ) : ∀ k : ℕ,
    (z ^ k * polyEval (xs.map (↑)) z).im = ((xs.zipIdx k).map fun p => p.1 * (z ^ p.2).im).sum := by
  induction xs with
  | nil => intro k; simp
  | cons a l ih =>
    intro k
    rw [List.map_cons, polyEval_cons, List.zipIdx_cons, List.map_cons, List.sum_cons, ← ih (k + 1),
      show z ^ k * ((a : ℂ) + z * polyEval (l.map (↑)) z) =
        (a : ℂ) * z ^ k + z ^ (k + 1) * polyEval (l.map (↑)) z by ring,
      Complex.add_im, Complex.im_ofReal_mul]

theorem binReal_eq (xs : List ℝ) (m : ℕ) :
    binReal xs m = (polyEval (xs.map (↑)) (turnRoot xs.length ^ m)).re / xs.length := by
  have h := re_polyEval xs (turnRoot xs.length ^ m) 0
  rw [pow_zero, one_mul] at h
  rw [h, binReal]
  congr 2
  apply List.map_congr_left
  intro p _
  rw [← pow_mul, turnRoot_pow_re]

theorem sum_mul_neg {ι : Type*} (l : List ι) (f g : ι → ℝ) :
    (l.map fun p => f p * -g p).sum = -(l.map fun p => f p * g p).sum := by
  induction l with
  | nil => simp
  | cons a l ih => rw [List.map_cons, List.sum_cons, ih, List.map_cons, List.sum_cons]; ring

theorem binImaginary_eq (xs : List ℝ) (m : ℕ) :
    binImaginary xs m = (polyEval (xs.map (↑)) (turnRoot xs.length ^ m)).im / xs.length := by
  have h := im_polyEval xs (turnRoot xs.length ^ m) 0
  rw [pow_zero, one_mul] at h
  rw [h, binImaginary, ← sum_mul_neg]
  congr 2
  apply List.map_congr_left
  intro p _
  rw [← pow_mul, turnRoot_pow_im]

/-- The spectrum of `2 ^ (q + 1)` rationals from the split over any kind of bounds: `R` relates
a complex number to its bounds and the three operations keep it, `rootBounds` are bounds of the
root of unity, and `re` and `im` give bounds of the two parts of a bin over the count. -/
theorem spectrum_between_of_split {β : Type*} {R : ℂ → β → Prop} {add' sub' mul' : β → β → β}
    (hadd : ∀ {a a' : ℂ} {b b' : β}, R a b → R a' b' → R (a + a') (add' b b'))
    (hsub : ∀ {a a' : ℂ} {b b' : β}, R a b → R a' b' → R (a - a') (sub' b b'))
    (hmul : ∀ {a a' : ℂ} {b b' : β}, R a b → R a' b' → R (a * a') (mul' b b'))
    {one' rootBounds : β} (hone : R 1 one') {q : ℕ} (hroot : R (turnRoot (2 ^ (q + 1))) rootBounds)
    {re im : β → ℚ × ℚ}
    (hre : ∀ {z : ℂ} {b : β}, R z b → Between (z.re / ((2 ^ (q + 1) : ℕ) : ℝ)) (re b))
    (him : ∀ {z : ℂ} {b : β}, R z b → Between (z.im / ((2 ^ (q + 1) : ℕ) : ℝ)) (im b))
    {qs : List ℚ} {xs' : List β} (hlen : qs.length = 2 ^ (q + 1))
    (hxs : List.Forall₂ R ((qs.map (↑) : List ℝ).map (↑)) xs') :
    List.Forall₂ Between (spectrum (qs.map (↑) : List ℝ))
      (((transformWith add' sub' mul' (q + 1) (powersFrom mul' rootBounds (2 ^ q) one') xs').take
          (2 ^ q)).map re ++
        ((transformWith add' sub' mul' (q + 1) (powersFrom mul' rootBounds (2 ^ q) one') xs').take
          (2 ^ q)).map im) := by
  have hhalf : 2 ^ (q + 1) / 2 = 2 ^ q := by rw [pow_succ]; exact Nat.mul_div_cancel _ (by norm_num)
  have hlenR : (qs.map (↑) : List ℝ).length = 2 ^ (q + 1) := by rw [List.length_map, hlen]
  have hturns : List.Forall₂ R (powersC (turnRoot (2 ^ (q + 1))) (2 ^ q) 1)
      (powersFrom mul' rootBounds (2 ^ q) one') :=
    forall₂_powers (R := R) (mul := (· * ·)) (mul' := mul') hmul hroot (2 ^ q) hone
  have heq := transform_eq (q + 1) (turnRoot (2 ^ (q + 1))) ((qs.map (↑) : List ℝ).map (↑))
    (powersC (turnRoot (2 ^ (q + 1))) (2 ^ q) 1) (by rw [List.length_map, hlenR])
    (fun q' hq' => by cases Nat.succ.inj hq'; exact ⟨rfl, turnRoot_half q⟩)
  have hin : List.Forall₂ R
      (transformWith (· + ·) (· - ·) (· * ·) (q + 1) (powersC (turnRoot (2 ^ (q + 1))) (2 ^ q) 1)
        ((qs.map (↑) : List ℝ).map (↑)))
      (transformWith add' sub' mul' (q + 1) (powersFrom mul' rootBounds (2 ^ q) one') xs') :=
    forall₂_transform (R := R) hadd hsub hmul (q + 1) hturns hxs
  rw [heq, powersC_eq_range] at hin
  have htake := List.forall₂_take (2 ^ q) hin
  rw [← List.map_take, ← List.map_take, List.take_range,
    min_eq_left (Nat.pow_le_pow_right (by norm_num) (Nat.le_succ q)), List.map_map,
    List.forall₂_map_left_iff] at htake
  rw [spectrum, hlenR, hhalf]
  refine List.rel_append ?_ ?_
  · rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff]
    refine htake.imp fun m b hb => ?_
    rw [binReal_eq, hlenR]
    simpa using hre hb
  · rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff]
    refine htake.imp fun m b hb => ?_
    rw [binImaginary_eq, hlenR]
    simpa using him hb

/-!
## A constant series
-/

theorem polyEval_replicate (c z : ℂ) (n : ℕ) :
    (z - 1) * polyEval (List.replicate n c) z = c * (z ^ n - 1) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [List.replicate_succ, polyEval_cons]
    linear_combination z * ih

theorem polyEval_replicate_one (c : ℂ) (n : ℕ) : polyEval (List.replicate n c) 1 = n * c := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [List.replicate_succ, polyEval_cons, ih]
    push_cast
    ring

theorem turnRoot_pow_count {N : ℕ} (hN : 0 < N) : turnRoot N ^ N = 1 := by
  have hN' : (N : ℝ) ≠ 0 := by exact_mod_cast hN.ne'
  rw [turnRoot_pow]
  have angle : (-(2 * Real.pi * N / N) : ℝ) = -(2 * Real.pi) := by field_simp
  rw [angle]
  push_cast
  rw [neg_mul, Complex.exp_neg, Complex.exp_two_pi_mul_I, inv_one]

theorem turnRoot_pow_ne_one {N m : ℕ} (hm : 0 < m) (hmN : m < N) : turnRoot N ^ m ≠ 1 := by
  intro h
  have hre := turnRoot_pow_re N m
  rw [h, Complex.one_re] at hre
  obtain ⟨k, hk⟩ := (Real.cos_eq_one_iff _).mp hre.symm
  have hN : (N : ℝ) ≠ 0 := by exact_mod_cast (lt_trans hm hmN).ne'
  have turns : (k : ℝ) * (2 * Real.pi) * N = 2 * Real.pi * m := by rw [hk]; field_simp
  have whole : (k : ℝ) * N = m :=
    mul_left_cancel₀ (show (2 * Real.pi) ≠ 0 by positivity) (by linear_combination turns)
  have parts : k * (N : ℤ) = m := by exact_mod_cast whole
  have hm' : (0 : ℤ) < m := by exact_mod_cast hm
  have hmN' : (m : ℤ) < N := by exact_mod_cast hmN
  rcases le_or_gt k 0 with below | above
  · have : k * (N : ℤ) ≤ 0 := mul_nonpos_of_nonpos_of_nonneg below (by positivity)
    linarith
  · have : (N : ℤ) ≤ k * N := le_mul_of_one_le_left (by positivity) above
    linarith

/-- The polynomial of a value taken `N` times at a power of the root of `N` below `N`: `N`
times the value at the power 0, and 0 at each other. -/
theorem polyEval_constant (c : ℂ) {N m : ℕ} (hm : m < N) :
    polyEval (List.replicate N c) (turnRoot N ^ m) = if m = 0 then (N : ℂ) * c else 0 := by
  split_ifs with zero
  · rw [zero, pow_zero, polyEval_replicate_one]
  · have product := polyEval_replicate c (turnRoot N ^ m) N
    rw [← pow_mul, mul_comm m N, pow_mul, turnRoot_pow_count (lt_of_le_of_lt (Nat.zero_le m) hm),
      one_pow, sub_self, mul_zero] at product
    exact (mul_eq_zero.mp product).resolve_left
      (sub_ne_zero.mpr (turnRoot_pow_ne_one (Nat.pos_of_ne_zero zero) hm))

theorem binReal_replicate (c : ℝ) {N m : ℕ} (hm : m < N) :
    binReal (List.replicate N c) m = if m = 0 then c else 0 := by
  have hN : (N : ℝ) ≠ 0 := by exact_mod_cast (lt_of_le_of_lt (Nat.zero_le m) hm).ne'
  rw [binReal_eq, List.map_replicate, List.length_replicate, polyEval_constant _ hm]
  split_ifs
  · rw [← Complex.ofReal_natCast, ← Complex.ofReal_mul, Complex.ofReal_re]
    field_simp
  · simp

theorem binImaginary_replicate (c : ℝ) {N m : ℕ} (hm : m < N) :
    binImaginary (List.replicate N c) m = 0 := by
  rw [binImaginary_eq, List.map_replicate, List.length_replicate, polyEval_constant _ hm]
  split_ifs
  · rw [← Complex.ofReal_natCast, ← Complex.ofReal_mul, Complex.ofReal_im, zero_div]
  · simp

/-- The spectrum of a rational taken `N` times, for `N` of at least 2: the rational for the
real part of bin 0, and 0 for the real part of each other bin and for every imaginary part. -/
theorem spectrum_constant {qs : List ℚ} {c : ℚ} {N : ℕ} (hqs : qs = List.replicate N c)
    (hN : 2 ≤ N) :
    spectrum (qs.map (↑) : List ℝ) =
      ((c :: List.replicate (N / 2 - 1) 0 ++ List.replicate (N / 2) 0 : List ℚ).map (↑) :
        List ℝ) := by
  subst hqs
  obtain ⟨h, hh⟩ : ∃ h, N / 2 = h + 1 := ⟨N / 2 - 1, by omega⟩
  rw [spectrum, List.map_replicate, List.length_replicate, hh, Nat.add_sub_cancel,
    List.range_succ_eq_map]
  simp only [List.map_append, List.map_cons, List.map_map, List.map_replicate, List.cons_append,
    Rat.cast_zero]
  congr 1
  · rw [binReal_replicate _ (by omega)]
    simp
  congr 1
  · rw [List.eq_replicate_iff]
    refine ⟨by simp, fun b hb => ?_⟩
    obtain ⟨m, hm, rfl⟩ := List.mem_map.mp hb
    rw [List.mem_range] at hm
    rw [Function.comp_apply, binReal_replicate _ (by omega)]
    simp
  · rw [List.eq_replicate_iff]
    refine ⟨by simp, fun b hb => ?_⟩
    rcases List.mem_cons.mp hb with rfl | hb
    · exact binImaginary_replicate _ (by omega)
    · obtain ⟨m, hm, rfl⟩ := List.mem_map.mp hb
      rw [List.mem_range] at hm
      rw [Function.comp_apply, binImaginary_replicate _ (by omega)]

/-- The bounds of the spectrum of `2 ^ p` rationals: the real part of each bin below half the
count over the count, then the imaginary part of each. -/
def fixedSpectrumBounds (p : ℕ) (qs : List ℚ) : List (ℚ × ℚ) :=
  ((transformWith ComplexFixed.add ComplexFixed.sub ComplexFixed.mul p
      (powersFrom ComplexFixed.mul (fixedOneTurn (2 ^ p)) (2 ^ p / 2) ComplexFixed.one)
      (qs.map fun q => (FixedBounds.ofBounds (q, q), (0, 0)))).take (2 ^ p / 2)).map
      (fun z => FixedBounds.overCount (2 ^ p) z.1) ++
    ((transformWith ComplexFixed.add ComplexFixed.sub ComplexFixed.mul p
      (powersFrom ComplexFixed.mul (fixedOneTurn (2 ^ p)) (2 ^ p / 2) ComplexFixed.one)
      (qs.map fun q => (FixedBounds.ofBounds (q, q), (0, 0)))).take (2 ^ p / 2)).map
      (fun z => FixedBounds.overCount (2 ^ p) z.2)

/-- The spectrum of `2 ^ (q + 1)` rationals is between the bounds that the split computes. -/
theorem fixedSpectrum_between {qs : List ℚ} {q : ℕ} (hlen : qs.length = 2 ^ (q + 1)) :
    List.Forall₂ Between (spectrum (qs.map (↑) : List ℝ)) (fixedSpectrumBounds (q + 1) qs) := by
  have hhalf : 2 ^ (q + 1) / 2 = 2 ^ q := by rw [pow_succ]; exact Nat.mul_div_cancel _ (by norm_num)
  have hxs : List.Forall₂ InFixed ((qs.map (↑) : List ℝ).map (↑))
      (qs.map fun q => (FixedBounds.ofBounds (q, q), ((0 : ℤ), (0 : ℤ)))) := by
    rw [List.map_map, List.forall₂_map_left_iff, List.forall₂_map_right_iff]
    exact List.forall₂_same.2 fun q _ => inFixed_ofReal q
  rw [fixedSpectrumBounds, hhalf]
  exact spectrum_between_of_split (R := InFixed) inFixed_add inFixed_sub inFixed_mul inFixed_one
    (inFixed_turnRoot (2 ^ (q + 1))) (fun hb => between_over _ hb.1) (fun hb => between_over _ hb.2)
    hlen hxs

/-- The spectrum of `2 ^ (q + 1)` rationals is within the stated bounds of the expected values
when the bounds that the split computes are. -/
theorem fixedSpectrum_within {qs : List ℚ} {q : ℕ} {expected : List (ℚ × ℚ)}
    (hlen : qs.length = 2 ^ (q + 1)) (hd : BoundsWithin (fixedSpectrumBounds (q + 1) qs) expected) :
    EachWithin (spectrum (qs.map (↑) : List ℝ)) expected :=
  eachWithin_of_between (fixedSpectrum_between hlen) hd

end XtractSpec
