/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.SpectralMoments

/-!
# The shape of a spectrum

The definitions in `src/features.json` of `tristimulus_1`, `tristimulus_2`,
`tristimulus_3`, `odd_even_ratio` and `irregularity_j`. The data of each is
the coefficients of the harmonics of a sound in the order of their numbers,
the first harmonic first, and `irregularity_j` takes the amplitudes of any
partials or bins in the order of their frequencies.

`rolloff` is defined here too. Its data is the power coefficients of the bins
of a spectrum from bin 0, and it is stated over an ordered field, since it
compares the running sum of the coefficients with a share of their sum.

`spectral_slope` takes the coefficients of the bins of a spectrum, then the
frequencies of the same bins, which `bins` pairs. Its line is fitted to the
bins that are not empty, those whose frequency is not below zero. A
definition is stated over any field: over ℝ it is the specification, and over
ℚ it computes, which gives its value at coefficients that are doubles
exactly.

A definition is the feature's only where the feature gives a result. Lean's
division by zero is zero, so a tristimulus is zero here when the coefficients
sum to zero, or when the coefficients it takes its share from do, and the
library gives no result in either case. `oddEvenRatio` is zero here when the
coefficients of the odd harmonics sum to zero, or those of the even harmonics
do, and the library gives no result in either case. `irregularityJ` of
amplitudes that are all zero is zero here, where the library gives no result.
When no running sum reaches the share, which takes a coefficient below zero,
`rolloff` counts every bin here and the library stops at the last.
`spectralSlope` is zero here when the coefficients sum to zero, or when every
point has one frequency, where the library gives no result.
-/

namespace XtractSpec

/-- Every second value of the list, from the first. -/
def alternate {α : Type*} : List α → List α
  | x :: _ :: rest => x :: alternate rest
  | xs => xs

theorem alternate_map {α β : Type*} (f : α → β) :
    ∀ xs : List α, alternate (xs.map f) = (alternate xs).map f
  | [] => rfl
  | [_] => rfl
  | x :: _ :: rest => by simp [alternate, alternate_map f rest]

section Field

variable {α : Type*} [Field α]

/-- The coefficient of the first harmonic over the sum of the coefficients. -/
def tristimulus1 (xs : List α) : α :=
  (xs.take 1).sum / xs.sum

/-- The sum of the coefficients of the second, third and fourth harmonics over the sum of the
coefficients. -/
def tristimulus2 (xs : List α) : α :=
  ((xs.drop 1).take 3).sum / xs.sum

/-- The sum of the coefficients of the fifth harmonic and of every one above it over the sum of
the coefficients. -/
def tristimulus3 (xs : List α) : α :=
  (xs.drop 4).sum / xs.sum

/-- The sum of the coefficients of the odd harmonics over the sum of those of the even
harmonics. -/
def oddEvenRatio (xs : List α) : α :=
  (alternate xs).sum / (alternate xs.tail).sum

/-- The sum of the squared differences between each value and the one after it, with 0 after the
last. -/
def stepSquares : List α → α
  | [] => 0
  | [x] => x ^ 2
  | x :: y :: rest => (x - y) ^ 2 + stepSquares (y :: rest)

/-- The sum of the squared differences between each amplitude and the next, with 0 after the
last, over the sum of the squares of the amplitudes. -/
def irregularityJ (xs : List α) : α :=
  stepSquares xs / (xs.map fun x => x ^ 2).sum

/-- The slope of the line fitted to a list of points of a coefficient and a frequency: the sum
of the products of the deviations of each frequency and each coefficient from their means, over
the sum of the squared deviations of the frequencies, over the sum of the coefficients. -/
def slopeOf (points : List (α × α)) : α :=
  1 / (points.map Prod.fst).sum *
    ((points.map fun point =>
        (point.2 - (points.map Prod.snd).sum / (points.length : α)) *
          (point.1 - (points.map Prod.fst).sum / (points.length : α))).sum /
      (points.map fun point =>
        (point.2 - (points.map Prod.snd).sum / (points.length : α)) ^ 2).sum)

/-- The slope of the line fitted to the bins of the spectrum that are not empty. -/
def spectralSlope [LinearOrder α] (xs : List α) : α :=
  slopeOf (presentBins xs)

/-- The three shares are of the whole: they sum to 1. -/
theorem tristimulus_sum (xs : List α) (h : xs.sum ≠ 0) :
    tristimulus1 xs + tristimulus2 xs + tristimulus3 xs = 1 := by
  have first := List.sum_take_add_sum_drop xs 1
  have rest := List.sum_take_add_sum_drop (xs.drop 1) 3
  rw [List.drop_drop] at rest
  simp only [tristimulus1, tristimulus2, tristimulus3]
  rw [← add_div, ← add_div, add_assoc, rest, first]
  exact div_self h

end Field

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The count of the values before the first at which the running sum, begun at `sum`, reaches
the target. -/
def reachIndex (target : α) : α → List α → ℕ
  | _, [] => 0
  | sum, x :: rest => if target ≤ sum + x then 0 else reachIndex target (sum + x) rest + 1

/-- The bin spacing given, `spacing`, times the number of the first bin at which the running sum
of the coefficients reaches the percentage given, `percent`, of their sum. -/
def rolloff (xs : List α) (spacing percent : α) : α :=
  spacing * (reachIndex (percent / 100 * xs.sum) 0 xs : α)

end Ordered

/-! ## Evaluation over ℚ -/

theorem tristimulus1_cast (xs : List ℚ) :
    tristimulus1 (xs.map (↑) : List ℝ) = ((tristimulus1 xs : ℚ) : ℝ) := by
  simp [tristimulus1, ← List.map_take]

theorem tristimulus2_cast (xs : List ℚ) :
    tristimulus2 (xs.map (↑) : List ℝ) = ((tristimulus2 xs : ℚ) : ℝ) := by
  unfold tristimulus2
  rw [← List.map_drop, ← List.map_take]
  simp

theorem tristimulus3_cast (xs : List ℚ) :
    tristimulus3 (xs.map (↑) : List ℝ) = ((tristimulus3 xs : ℚ) : ℝ) := by
  simp [tristimulus3, ← List.map_drop]

theorem oddEvenRatio_cast (xs : List ℚ) :
    oddEvenRatio (xs.map (↑) : List ℝ) = ((oddEvenRatio xs : ℚ) : ℝ) := by
  simp [oddEvenRatio, ← List.map_tail, alternate_map]

theorem stepSquares_cast : ∀ xs : List ℚ, stepSquares (xs.map (↑) : List ℝ) = ((stepSquares xs : ℚ) : ℝ)
  | [] => by simp [stepSquares]
  | [_] => by simp [stepSquares]
  | x :: y :: rest => by
    have ih := stepSquares_cast (y :: rest)
    simp only [List.map_cons, stepSquares] at ih ⊢
    rw [ih]
    push_cast
    rfl

theorem irregularityJ_cast (xs : List ℚ) :
    irregularityJ (xs.map (↑) : List ℝ) = ((irregularityJ xs : ℚ) : ℝ) := by
  simp [irregularityJ, stepSquares_cast, List.map_map, Function.comp_def]

theorem reachIndex_cast (target : ℚ) (xs : List ℚ) :
    ∀ sum : ℚ, reachIndex (target : ℝ) (sum : ℝ) (xs.map (↑)) = reachIndex target sum xs := by
  induction xs with
  | nil => intro sum; rfl
  | cons x rest ih =>
    intro sum
    have reached : ((target : ℝ) ≤ (sum : ℝ) + (x : ℝ)) ↔ (target ≤ sum + x) := by
      exact_mod_cast Iff.rfl
    have next := ih (sum + x)
    push_cast at next
    simp only [List.map_cons, reachIndex, reached, next]

theorem rolloff_cast (xs : List ℚ) (spacing percent : ℚ) :
    rolloff (xs.map (↑) : List ℝ) (spacing : ℝ) (percent : ℝ) =
      ((rolloff xs spacing percent : ℚ) : ℝ) := by
  have index := reachIndex_cast (percent / 100 * xs.sum) xs 0
  push_cast at index
  simp only [rolloff]
  rw [index]
  push_cast
  rfl

theorem slopeOf_cast (points : List (ℚ × ℚ)) :
    slopeOf (points.map (Prod.map (↑) (↑)) : List (ℝ × ℝ)) = ((slopeOf points : ℚ) : ℝ) := by
  simp [slopeOf, List.map_map, Function.comp_def]

theorem spectralSlope_cast (xs : List ℚ) :
    spectralSlope (xs.map (↑) : List ℝ) = ((spectralSlope xs : ℚ) : ℝ) := by
  unfold spectralSlope
  rw [presentBins_cast, slopeOf_cast]

/-!
## Invariance

The law that `invariance` states for `spectral_slope` in `src/features.json`.
The order is that of the bins, each coefficient with its frequency.
-/

theorem slopeOf_perm {ps qs : List (ℝ × ℝ)} (h : ps.Perm qs) : slopeOf ps = slopeOf qs := by
  simp [slopeOf, (h.map _).sum_eq, h.length_eq]

/-- `order`: unchanged. -/
theorem spectralSlope_perm {xs ys : List ℝ} (h : (bins xs).Perm (bins ys)) :
    spectralSlope xs = spectralSlope ys :=
  slopeOf_perm (presentBins_perm h)

/-!
## The level law

The level of the data moves each coefficient, and the frequencies of the bins of
`spectral_slope` stay as they were.
-/

/-- `level`: unit. -/
theorem tristimulus1_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    tristimulus1 (xs.map (level * ·)) = tristimulus1 xs := by
  unfold tristimulus1
  rw [← List.map_take, List.sum_map_mul_left, List.sum_map_mul_left, List.map_id', List.map_id',
    mul_div_mul_left _ _ h.ne']

/-- `level`: unit. -/
theorem tristimulus2_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    tristimulus2 (xs.map (level * ·)) = tristimulus2 xs := by
  unfold tristimulus2
  rw [← List.map_drop, ← List.map_take, List.sum_map_mul_left, List.sum_map_mul_left, List.map_id',
    List.map_id', mul_div_mul_left _ _ h.ne']

/-- `level`: unit. -/
theorem tristimulus3_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    tristimulus3 (xs.map (level * ·)) = tristimulus3 xs := by
  unfold tristimulus3
  rw [← List.map_drop, List.sum_map_mul_left, List.sum_map_mul_left, List.map_id', List.map_id',
    mul_div_mul_left _ _ h.ne']

/-- `level`: unit. -/
theorem oddEvenRatio_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    oddEvenRatio (xs.map (level * ·)) = oddEvenRatio xs := by
  have tails : (xs.map (level * ·)).tail = xs.tail.map (level * ·) := by
    cases xs <;> rfl
  unfold oddEvenRatio
  rw [tails, alternate_map, alternate_map, List.sum_map_mul_left, List.sum_map_mul_left,
    List.map_id', List.map_id', mul_div_mul_left _ _ h.ne']

theorem stepSquares_scale (level : ℝ) :
    ∀ xs : List ℝ, stepSquares (xs.map (level * ·)) = level ^ 2 * stepSquares xs
  | [] => by simp [stepSquares]
  | [x] => by
    simp only [List.map_cons, List.map_nil, stepSquares]
    ring
  | x :: y :: rest => by
    have ih := stepSquares_scale level (y :: rest)
    simp only [List.map_cons, stepSquares] at ih ⊢
    rw [ih]
    ring

/-- `level`: unit. -/
theorem irregularityJ_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    irregularityJ (xs.map (level * ·)) = irregularityJ xs := by
  have squared : ((fun x => x ^ 2) ∘ (level * ·)) = fun x : ℝ => level ^ 2 * x ^ 2 := by
    funext x
    simp only [Function.comp_apply]
    ring
  unfold irregularityJ
  rw [stepSquares_scale, List.map_map, squared, List.sum_map_mul_left,
    mul_div_mul_left _ _ (pow_ne_zero 2 h.ne')]

theorem reachIndex_scale (target : ℝ) (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    ∀ sum : ℝ, reachIndex (level * target) (level * sum) (xs.map (level * ·)) =
      reachIndex target sum xs := by
  induction xs with
  | nil => intro sum; rfl
  | cons x rest ih =>
    intro sum
    have reached : (level * target ≤ level * sum + level * x) ↔ (target ≤ sum + x) := by
      rw [← mul_add]
      exact mul_le_mul_iff_of_pos_left h
    have next := ih (sum + x)
    rw [mul_add] at next
    simp only [List.map_cons, reachIndex, reached, next]

/-- `level`: unit. -/
theorem rolloff_level (xs : List ℝ) (spacing percent : ℝ) {level : ℝ} (h : 0 < level) :
    rolloff (xs.map (level * ·)) spacing percent = rolloff xs spacing percent := by
  have index := reachIndex_scale (percent / 100 * xs.sum) xs h 0
  rw [mul_zero] at index
  unfold rolloff
  rw [List.sum_map_mul_left, List.map_id', mul_left_comm, index]

theorem slopeOf_scale (points : List (ℝ × ℝ)) {level : ℝ} (h : 0 < level) :
    slopeOf (points.map (Prod.map (level * ·) id)) = slopeOf points := by
  have firsts : ((points.map (Prod.map (level * ·) id)).map Prod.fst).sum =
      level * (points.map Prod.fst).sum := by
    rw [List.map_map, ← List.sum_map_mul_left]
    rfl
  have seconds : (points.map (Prod.map (level * ·) id)).map Prod.snd = points.map Prod.snd := by
    rw [List.map_map]
    rfl
  have products : ∀ c d n : ℝ, ((points.map (Prod.map (level * ·) id)).map fun point =>
      (point.2 - c) * (point.1 - level * d / n)).sum =
      level * (points.map fun point => (point.2 - c) * (point.1 - d / n)).sum := by
    intro c d n
    rw [List.map_map, ← List.sum_map_mul_left]
    congr 1
    apply List.map_congr_left
    intro point _
    simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd, id]
    ring
  have squares : ((points.map (Prod.map (level * ·) id)).map fun point =>
      (point.2 - (points.map Prod.snd).sum / (points.length : ℝ)) ^ 2).sum =
      (points.map fun point => (point.2 - (points.map Prod.snd).sum / (points.length : ℝ)) ^ 2).sum := by
    rw [List.map_map]
    rfl
  have cancel : ∀ a x : ℝ, 1 / (level * a) * (level * x) = 1 / a * x := by
    intro a x
    have hl := h.ne'
    by_cases ha : a = 0
    · simp [ha]
    · field_simp
  unfold slopeOf
  rw [List.length_map, firsts, seconds, products, squares, mul_div_assoc, cancel]

/-- `level`: unit. -/
theorem spectralSlope_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    spectralSlope (amplitudesTimes level xs) = spectralSlope xs := by
  unfold spectralSlope
  rw [presentBins_amplitudesTimes, slopeOf_scale _ h]

end XtractSpec
