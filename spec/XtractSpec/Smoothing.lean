/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib

/-!
# Smoothing by a weighted recursion

The definitions in `src/features.json` of `ewma_average`, `ewma_variance` and
`smoothed`. The result of each has one value for each value of the series,
and each after the first is made from the one before it and the next value
of the series. `smoothed` first mixes each value with the one after it. A definition is stated over any field: over ℝ it is the
specification, and over ℚ it computes, which gives its values at a series of
doubles exactly.

A definition is stated for any weight or gain. The library refuses one below
zero or above one, and a series of no values.
-/

namespace XtractSpec

section Field

variable {α : Type*} [Field α]

/-- The averages that follow the one given: each is the one before it, plus the weight times
the difference of the next value from it. -/
def ewmaFrom (weight : α) : α → List α → List α
  | _, [] => []
  | average, x :: rest =>
    (average + weight * (x - average)) :: ewmaFrom weight (average + weight * (x - average)) rest

/-- The first value, then the averages that follow it. -/
def ewmaAverage : List α → α → List α
  | [], _ => []
  | x :: rest, weight => x :: ewmaFrom weight x rest

/-- The variances that follow the one given, `spread`, about the average given: each is the
one before it plus the weight times the square of the difference of the next value from the
average, all times one less the weight. The average moves as `ewmaFrom` moves it. -/
def ewmaVarianceFrom (weight : α) : α → α → List α → List α
  | _, _, [] => []
  | average, spread, x :: rest =>
    ((1 - weight) * (spread + weight * (x - average) ^ 2)) ::
      ewmaVarianceFrom weight (average + weight * (x - average))
        ((1 - weight) * (spread + weight * (x - average) ^ 2)) rest

/-- Zero, then the variances that follow it about the averages from the first value. -/
def ewmaVariance : List α → α → List α
  | [], _ => []
  | x :: rest, weight => 0 :: ewmaVarianceFrom weight x 0 rest

/-- Each value mixed with the one after it: the gain times the value, plus one less the gain
times the next. The last value is as it was. -/
def mixedWithNext (gain : α) : List α → List α
  | [] => []
  | [x] => [x]
  | x :: y :: rest => (gain * x + (1 - gain) * y) :: mixedWithNext gain (y :: rest)

/-- Each value mixed with the result before it, the first with `before`: the gain times the
value, plus one less the gain times that result. -/
def mixedWithBefore (gain : α) : α → List α → List α
  | _, [] => []
  | before, x :: rest =>
    (gain * x + (1 - gain) * before) :: mixedWithBefore gain (gain * x + (1 - gain) * before) rest

/-- The values mixed with the ones after them, and then each but the first of those mixed with
the result before it. -/
def smoothed (xs : List α) (gain : α) : List α :=
  match mixedWithNext gain xs with
  | [] => []
  | first :: rest => first :: mixedWithBefore gain first rest

end Field

/-! ## Evaluation over ℚ -/

theorem ewmaFrom_cast (weight : ℚ) (xs : List ℚ) :
    ∀ average : ℚ, ewmaFrom (weight : ℝ) (average : ℝ) (xs.map (↑)) =
      (ewmaFrom weight average xs).map (↑) := by
  induction xs with
  | nil => intro average; rfl
  | cons x rest ih =>
    intro average
    have next := ih (average + weight * (x - average))
    push_cast at next
    simp only [List.map_cons, ewmaFrom, next]
    push_cast
    rfl

theorem ewmaAverage_cast (xs : List ℚ) (weight : ℚ) :
    ewmaAverage (xs.map (↑) : List ℝ) (weight : ℝ) = (ewmaAverage xs weight).map (↑) := by
  cases xs with
  | nil => rfl
  | cons x rest => simp only [List.map_cons, ewmaAverage, ewmaFrom_cast]

theorem ewmaVarianceFrom_cast (weight : ℚ) (xs : List ℚ) :
    ∀ average spread : ℚ,
      ewmaVarianceFrom (weight : ℝ) (average : ℝ) (spread : ℝ) (xs.map (↑)) =
        (ewmaVarianceFrom weight average spread xs).map (↑) := by
  induction xs with
  | nil => intro average spread; rfl
  | cons x rest ih =>
    intro average spread
    have next := ih (average + weight * (x - average))
      ((1 - weight) * (spread + weight * (x - average) ^ 2))
    push_cast at next
    simp only [List.map_cons, ewmaVarianceFrom, next]
    push_cast
    rfl

theorem ewmaVariance_cast (xs : List ℚ) (weight : ℚ) :
    ewmaVariance (xs.map (↑) : List ℝ) (weight : ℝ) = (ewmaVariance xs weight).map (↑) := by
  cases xs with
  | nil => rfl
  | cons x rest =>
    have rest_cast := ewmaVarianceFrom_cast weight rest x 0
    push_cast at rest_cast
    simp only [List.map_cons, ewmaVariance, rest_cast]
    push_cast
    rfl

theorem mixedWithNext_map {β : Type*} [Field β] (f : ℚ → β) (gain : ℚ)
    (mix : ∀ x y : ℚ, (f gain) * f x + (1 - f gain) * f y = f (gain * x + (1 - gain) * y)) :
    ∀ xs : List ℚ, mixedWithNext (f gain) (xs.map f) = (mixedWithNext gain xs).map f
  | [] => rfl
  | [_] => rfl
  | x :: y :: rest => by
    have ih := mixedWithNext_map f gain mix (y :: rest)
    simp only [List.map_cons, mixedWithNext] at ih ⊢
    rw [ih, mix]

theorem mixedWithNext_cast (gain : ℚ) (xs : List ℚ) :
    mixedWithNext (gain : ℝ) (xs.map (↑)) = (mixedWithNext gain xs).map (↑) :=
  mixedWithNext_map (fun q : ℚ => (q : ℝ)) gain (by intro x y; push_cast; rfl) xs

theorem mixedWithBefore_cast (gain : ℚ) (xs : List ℚ) :
    ∀ before : ℚ, mixedWithBefore (gain : ℝ) (before : ℝ) (xs.map (↑)) =
      (mixedWithBefore gain before xs).map (↑) := by
  induction xs with
  | nil => intro before; rfl
  | cons x rest ih =>
    intro before
    have next := ih (gain * x + (1 - gain) * before)
    push_cast at next
    simp only [List.map_cons, mixedWithBefore, next]
    push_cast
    rfl

theorem smoothed_cast (xs : List ℚ) (gain : ℚ) :
    smoothed (xs.map (↑) : List ℝ) (gain : ℝ) = (smoothed xs gain).map (↑) := by
  unfold smoothed
  rw [mixedWithNext_cast]
  cases mixedWithNext gain xs with
  | nil => rfl
  | cons first rest => simp only [List.map_cons, mixedWithBefore_cast]

/-!
## Invariance

The laws that `invariance` states for each feature in `src/features.json`.
-/

theorem ewmaFrom_offset (weight c : ℝ) (xs : List ℝ) :
    ∀ average : ℝ, ewmaFrom weight (average + c) (xs.map (· + c)) =
      (ewmaFrom weight average xs).map (· + c) := by
  induction xs with
  | nil => intro average; rfl
  | cons x rest ih =>
    intro average
    have step : average + c + weight * (x + c - (average + c)) =
        average + weight * (x - average) + c := by ring
    simp only [List.map_cons, ewmaFrom, step, ih]

theorem ewmaFrom_neg (weight : ℝ) (xs : List ℝ) :
    ∀ average : ℝ, ewmaFrom weight (-average) (xs.map (-·)) =
      (ewmaFrom weight average xs).map (-·) := by
  induction xs with
  | nil => intro average; rfl
  | cons x rest ih =>
    intro average
    have step : -average + weight * (-x - -average) = -(average + weight * (x - average)) := by
      ring
    simp only [List.map_cons, ewmaFrom, step, ih]

/-- `offset`: follows. -/
theorem ewmaAverage_offset (xs : List ℝ) (weight c : ℝ) :
    ewmaAverage (xs.map (· + c)) weight = (ewmaAverage xs weight).map (· + c) := by
  cases xs with
  | nil => rfl
  | cons x rest => simp only [List.map_cons, ewmaAverage, ewmaFrom_offset]

/-- `sign`: negated. -/
theorem ewmaAverage_neg (xs : List ℝ) (weight : ℝ) :
    ewmaAverage (xs.map (-·)) weight = (ewmaAverage xs weight).map (-·) := by
  cases xs with
  | nil => rfl
  | cons x rest => simp only [List.map_cons, ewmaAverage, ewmaFrom_neg]

theorem ewmaVarianceFrom_offset (weight c : ℝ) (xs : List ℝ) :
    ∀ average spread : ℝ, ewmaVarianceFrom weight (average + c) spread (xs.map (· + c)) =
      ewmaVarianceFrom weight average spread xs := by
  induction xs with
  | nil => intro average spread; rfl
  | cons x rest ih =>
    intro average spread
    have difference : x + c - (average + c) = x - average := by ring
    have step : average + c + weight * (x - average) = average + weight * (x - average) + c := by
      ring
    simp only [List.map_cons, ewmaVarianceFrom, difference, step, ih]

theorem ewmaVarianceFrom_neg (weight : ℝ) (xs : List ℝ) :
    ∀ average spread : ℝ, ewmaVarianceFrom weight (-average) spread (xs.map (-·)) =
      ewmaVarianceFrom weight average spread xs := by
  induction xs with
  | nil => intro average spread; rfl
  | cons x rest ih =>
    intro average spread
    have square : (-x - -average) ^ 2 = (x - average) ^ 2 := by ring
    have step : -average + weight * (-x - -average) = -(average + weight * (x - average)) := by
      ring
    simp only [List.map_cons, ewmaVarianceFrom, square, step, ih]

/-- `offset`: unchanged. -/
theorem ewmaVariance_offset (xs : List ℝ) (weight c : ℝ) :
    ewmaVariance (xs.map (· + c)) weight = ewmaVariance xs weight := by
  cases xs with
  | nil => rfl
  | cons x rest => simp only [List.map_cons, ewmaVariance, ewmaVarianceFrom_offset]

/-- `sign`: unchanged. -/
theorem ewmaVariance_neg (xs : List ℝ) (weight : ℝ) :
    ewmaVariance (xs.map (-·)) weight = ewmaVariance xs weight := by
  cases xs with
  | nil => rfl
  | cons x rest => simp only [List.map_cons, ewmaVariance, ewmaVarianceFrom_neg]

theorem mixedWithNext_offset (gain c : ℝ) :
    ∀ xs : List ℝ, mixedWithNext gain (xs.map (· + c)) = (mixedWithNext gain xs).map (· + c)
  | [] => rfl
  | [_] => rfl
  | x :: y :: rest => by
    have ih := mixedWithNext_offset gain c (y :: rest)
    have step : gain * (x + c) + (1 - gain) * (y + c) = gain * x + (1 - gain) * y + c := by ring
    simp only [List.map_cons, mixedWithNext] at ih ⊢
    rw [ih, step]

theorem mixedWithNext_neg (gain : ℝ) :
    ∀ xs : List ℝ, mixedWithNext gain (xs.map (-·)) = (mixedWithNext gain xs).map (-·)
  | [] => rfl
  | [_] => rfl
  | x :: y :: rest => by
    have ih := mixedWithNext_neg gain (y :: rest)
    have step : gain * -x + (1 - gain) * -y = -(gain * x + (1 - gain) * y) := by ring
    simp only [List.map_cons, mixedWithNext] at ih ⊢
    rw [ih, step]

theorem mixedWithBefore_offset (gain c : ℝ) (xs : List ℝ) :
    ∀ before : ℝ, mixedWithBefore gain (before + c) (xs.map (· + c)) =
      (mixedWithBefore gain before xs).map (· + c) := by
  induction xs with
  | nil => intro before; rfl
  | cons x rest ih =>
    intro before
    have step : gain * (x + c) + (1 - gain) * (before + c) =
        gain * x + (1 - gain) * before + c := by ring
    simp only [List.map_cons, mixedWithBefore, step, ih]

theorem mixedWithBefore_neg (gain : ℝ) (xs : List ℝ) :
    ∀ before : ℝ, mixedWithBefore gain (-before) (xs.map (-·)) =
      (mixedWithBefore gain before xs).map (-·) := by
  induction xs with
  | nil => intro before; rfl
  | cons x rest ih =>
    intro before
    have step : gain * -x + (1 - gain) * -before = -(gain * x + (1 - gain) * before) := by ring
    simp only [List.map_cons, mixedWithBefore, step, ih]

/-- `offset`: follows. -/
theorem smoothed_offset (xs : List ℝ) (gain c : ℝ) :
    smoothed (xs.map (· + c)) gain = (smoothed xs gain).map (· + c) := by
  unfold smoothed
  rw [mixedWithNext_offset]
  cases mixedWithNext gain xs with
  | nil => rfl
  | cons first rest => simp only [List.map_cons, mixedWithBefore_offset]

/-- `sign`: negated. -/
theorem smoothed_neg (xs : List ℝ) (gain : ℝ) :
    smoothed (xs.map (-·)) gain = (smoothed xs gain).map (-·) := by
  unfold smoothed
  rw [mixedWithNext_neg]
  cases mixedWithNext gain xs with
  | nil => rfl
  | cons first rest => simp only [List.map_cons, mixedWithBefore_neg]

/-! ## The level law -/

theorem ewmaFrom_scale (weight level : ℝ) (xs : List ℝ) :
    ∀ average : ℝ, ewmaFrom weight (level * average) (xs.map (level * ·)) =
      (ewmaFrom weight average xs).map (level * ·) := by
  induction xs with
  | nil => intro average; rfl
  | cons x rest ih =>
    intro average
    have step : level * average + weight * (level * x - level * average) =
        level * (average + weight * (x - average)) := by ring
    simp only [List.map_cons, ewmaFrom, step, ih]

/-- `level`: unit. -/
theorem ewmaAverage_level (xs : List ℝ) (weight level : ℝ) :
    ewmaAverage (xs.map (level * ·)) weight = (ewmaAverage xs weight).map (level * ·) := by
  cases xs with
  | nil => rfl
  | cons x rest => simp only [List.map_cons, ewmaAverage, ewmaFrom_scale]

theorem ewmaVarianceFrom_scale (weight level : ℝ) (xs : List ℝ) :
    ∀ average spread : ℝ, ewmaVarianceFrom weight (level * average) (level ^ 2 * spread)
        (xs.map (level * ·)) = (ewmaVarianceFrom weight average spread xs).map (level ^ 2 * ·) := by
  induction xs with
  | nil => intro average spread; rfl
  | cons x rest ih =>
    intro average spread
    have value : (1 - weight) * (level ^ 2 * spread + weight * (level * x - level * average) ^ 2) =
        level ^ 2 * ((1 - weight) * (spread + weight * (x - average) ^ 2)) := by ring
    have step : level * average + weight * (level * x - level * average) =
        level * (average + weight * (x - average)) := by ring
    simp only [List.map_cons, ewmaVarianceFrom, value, step, ih]

/-- `level`: unit. -/
theorem ewmaVariance_level (xs : List ℝ) (weight level : ℝ) :
    ewmaVariance (xs.map (level * ·)) weight = (ewmaVariance xs weight).map (level ^ 2 * ·) := by
  cases xs with
  | nil => rfl
  | cons x rest =>
    have scaled := ewmaVarianceFrom_scale weight level rest x 0
    rw [mul_zero] at scaled
    simp only [List.map_cons, ewmaVariance, scaled, mul_zero]

theorem mixedWithNext_scale (gain level : ℝ) :
    ∀ xs : List ℝ, mixedWithNext gain (xs.map (level * ·)) = (mixedWithNext gain xs).map (level * ·)
  | [] => rfl
  | [_] => rfl
  | x :: y :: rest => by
    have ih := mixedWithNext_scale gain level (y :: rest)
    have step : gain * (level * x) + (1 - gain) * (level * y) =
        level * (gain * x + (1 - gain) * y) := by ring
    simp only [List.map_cons, mixedWithNext] at ih ⊢
    rw [ih, step]

theorem mixedWithBefore_scale (gain level : ℝ) (xs : List ℝ) :
    ∀ before : ℝ, mixedWithBefore gain (level * before) (xs.map (level * ·)) =
      (mixedWithBefore gain before xs).map (level * ·) := by
  induction xs with
  | nil => intro before; rfl
  | cons x rest ih =>
    intro before
    have step : gain * (level * x) + (1 - gain) * (level * before) =
        level * (gain * x + (1 - gain) * before) := by ring
    simp only [List.map_cons, mixedWithBefore, step, ih]

/-- `level`: unit. -/
theorem smoothed_level (xs : List ℝ) (gain level : ℝ) :
    smoothed (xs.map (level * ·)) gain = (smoothed xs gain).map (level * ·) := by
  unfold smoothed
  rw [mixedWithNext_scale]
  cases mixedWithNext gain xs with
  | nil => rfl
  | cons first rest => simp only [List.map_cons, mixedWithBefore_scale]

/-!
## Evaluation in whole numbers

With the weight a whole number `W` over `D` and each value a whole number, the average after `n`
steps is a whole number over `D ^ n`, and the variance one over the square of that. These
definitions carry the whole number and the power, and give each result as its numerator with
its denominator.
-/

/-- The averages that follow the one given, `A` over `R`, at a weight of `W` over `D`: each as a
whole number with the whole number that it is over. -/
def ewmaFromWhole (W D : ℤ) : ℤ → ℤ → List ℤ → List (ℤ × ℤ)
  | _, _, [] => []
  | A, R, X :: rest =>
    (D * A + W * (X * R - A), D * R) :: ewmaFromWhole W D (D * A + W * (X * R - A)) (D * R) rest

/-- The first value over one, then the averages that follow it. -/
def ewmaAverageWhole (W D : ℤ) : List ℤ → List (ℤ × ℤ)
  | [] => []
  | X :: rest => (X, 1) :: ewmaFromWhole W D X 1 rest

/-- The variances that follow the one given, `S` over the square of `R`, about the average `A`
over `R`, at a weight of `W` over `D`: each as a whole number with the whole number that it is
over. -/
def ewmaVarianceFromWhole (W D : ℤ) : ℤ → ℤ → ℤ → List ℤ → List (ℤ × ℤ)
  | _, _, _, [] => []
  | A, R, S, X :: rest =>
    ((D - W) * (D * S + W * (X * R - A) ^ 2), (D * R) ^ 2) ::
      ewmaVarianceFromWhole W D (D * A + W * (X * R - A)) (D * R)
        ((D - W) * (D * S + W * (X * R - A) ^ 2)) rest

/-- Zero over one, then the variances that follow it about the averages from the first value. -/
def ewmaVarianceWhole (W D : ℤ) : List ℤ → List (ℤ × ℤ)
  | [] => []
  | X :: rest => (0, 1) :: ewmaVarianceFromWhole W D X 1 0 rest

/-- Each value mixed with the one after it at a gain of `G` over `D`, as whole numbers over `D`. -/
def mixedWithNextWhole (G D : ℤ) : List ℤ → List ℤ
  | [] => []
  | [X] => [D * X]
  | X :: Y :: rest => (G * X + (D - G) * Y) :: mixedWithNextWhole G D (Y :: rest)

theorem ewmaFrom_whole (W D : ℤ) (hD : D ≠ 0) (xs : List ℤ) :
    ∀ A R : ℤ, R ≠ 0 → ewmaFrom ((W : ℝ) / D) ((A : ℝ) / R) (xs.map (↑)) =
      (ewmaFromWhole W D A R xs).map fun value => (value.1 : ℝ) / value.2 := by
  induction xs with
  | nil => intro A R _; rfl
  | cons X rest ih =>
    intro A R hR
    have hD' : (D : ℝ) ≠ 0 := by exact_mod_cast hD
    have hR' : (R : ℝ) ≠ 0 := by exact_mod_cast hR
    have step : (A : ℝ) / R + (W : ℝ) / D * ((X : ℝ) - (A : ℝ) / R) =
        ((D * A + W * (X * R - A) : ℤ) : ℝ) / ((D * R : ℤ) : ℝ) := by
      push_cast
      field_simp
    simp only [List.map_cons, ewmaFrom, ewmaFromWhole, step]
    rw [ih _ _ (mul_ne_zero hD hR)]

theorem ewmaAverage_whole (W D : ℤ) (hD : D ≠ 0) (xs : List ℤ) :
    ewmaAverage (xs.map (↑) : List ℝ) ((W : ℝ) / D) =
      (ewmaAverageWhole W D xs).map fun value => (value.1 : ℝ) / value.2 := by
  cases xs with
  | nil => rfl
  | cons X rest =>
    have from_first := ewmaFrom_whole W D hD rest X 1 one_ne_zero
    simp only [Int.cast_one, div_one] at from_first
    simp only [List.map_cons, ewmaAverage, ewmaAverageWhole, from_first, Int.cast_one, div_one]

theorem ewmaVarianceFrom_whole (W D : ℤ) (hD : D ≠ 0) (xs : List ℤ) :
    ∀ A R S : ℤ, R ≠ 0 →
      ewmaVarianceFrom ((W : ℝ) / D) ((A : ℝ) / R) ((S : ℝ) / (R : ℝ) ^ 2) (xs.map (↑)) =
        (ewmaVarianceFromWhole W D A R S xs).map fun value => (value.1 : ℝ) / value.2 := by
  induction xs with
  | nil => intro A R S _; rfl
  | cons X rest ih =>
    intro A R S hR
    have hD' : (D : ℝ) ≠ 0 := by exact_mod_cast hD
    have hR' : (R : ℝ) ≠ 0 := by exact_mod_cast hR
    have value :
        (1 - (W : ℝ) / D) * ((S : ℝ) / (R : ℝ) ^ 2 + (W : ℝ) / D * ((X : ℝ) - (A : ℝ) / R) ^ 2) =
          (((D - W) * (D * S + W * (X * R - A) ^ 2) : ℤ) : ℝ) / (((D * R : ℤ) : ℝ)) ^ 2 := by
      push_cast
      field_simp
    have step : (A : ℝ) / R + (W : ℝ) / D * ((X : ℝ) - (A : ℝ) / R) =
        ((D * A + W * (X * R - A) : ℤ) : ℝ) / ((D * R : ℤ) : ℝ) := by
      push_cast
      field_simp
    simp only [List.map_cons, ewmaVarianceFrom, ewmaVarianceFromWhole, value, step]
    rw [ih _ _ _ (mul_ne_zero hD hR)]
    push_cast
    rfl

theorem ewmaVariance_whole (W D : ℤ) (hD : D ≠ 0) (xs : List ℤ) :
    ewmaVariance (xs.map (↑) : List ℝ) ((W : ℝ) / D) =
      (ewmaVarianceWhole W D xs).map fun value => (value.1 : ℝ) / value.2 := by
  cases xs with
  | nil => rfl
  | cons X rest =>
    have from_first := ewmaVarianceFrom_whole W D hD rest X 1 0 one_ne_zero
    simp only [Int.cast_one, Int.cast_zero, div_one, one_pow] at from_first
    simp only [List.map_cons, ewmaVariance, ewmaVarianceWhole, from_first, Int.cast_one,
      Int.cast_zero, div_one]

theorem mixedWithNext_whole (G D : ℤ) (hD : D ≠ 0) :
    ∀ xs : List ℤ, mixedWithNext ((G : ℝ) / D) (xs.map (↑)) =
      ((mixedWithNextWhole G D xs).map (↑) : List ℝ).map ((1 / D : ℝ) * ·)
  | [] => rfl
  | [X] => by
    have hD' : (D : ℝ) ≠ 0 := by exact_mod_cast hD
    simp only [List.map_cons, List.map_nil, mixedWithNext, mixedWithNextWhole]
    push_cast
    field_simp
  | X :: Y :: rest => by
    have hD' : (D : ℝ) ≠ 0 := by exact_mod_cast hD
    have ih := mixedWithNext_whole G D hD (Y :: rest)
    have step : (G : ℝ) / D * X + (1 - (G : ℝ) / D) * Y =
        1 / D * ((G * X + (D - G) * Y : ℤ) : ℝ) := by
      push_cast
      field_simp
    simp only [List.map_cons, mixedWithNext, mixedWithNextWhole] at ih ⊢
    rw [ih, step]

theorem mixedWithBefore_eq_ewmaFrom {α : Type*} [Field α] (gain : α) (xs : List α) :
    ∀ before : α, mixedWithBefore gain before xs = ewmaFrom gain before xs := by
  induction xs with
  | nil => intro before; rfl
  | cons x rest ih =>
    intro before
    have step : gain * x + (1 - gain) * before = before + gain * (x - before) := by ring
    simp only [mixedWithBefore, ewmaFrom, step, ih]

/-- The second pass of `smoothed` is the recursion of `ewmaAverage` at the gain. -/
theorem smoothed_eq_ewmaAverage {α : Type*} [Field α] (xs : List α) (gain : α) :
    smoothed xs gain = ewmaAverage (mixedWithNext gain xs) gain := by
  unfold smoothed
  cases mixedWithNext gain xs with
  | nil => rfl
  | cons first rest => simp only [ewmaAverage, mixedWithBefore_eq_ewmaFrom]

theorem cast_eq_num_over_den (q : ℚ) : (q : ℝ) = (q.num : ℝ) / ((q.den : ℤ) : ℝ) := by
  rw [Int.cast_natCast]
  exact Rat.cast_def q

theorem map_cast_over_whole (K : ℕ) (Xs : List ℤ) :
    ((Xs.map fun X : ℤ => (X : ℚ) / K).map (↑) : List ℝ) =
      (Xs.map (↑) : List ℝ).map ((1 / K : ℝ) * ·) := by
  rw [List.map_map, List.map_map]
  refine List.map_congr_left fun X _ => ?_
  simp [Function.comp, div_eq_inv_mul]

/-- The averages of doubles that are each a whole number over `K`, from the recursion in whole
numbers at the numerators of the doubles times `K`. -/
theorem ewmaAverage_cast_whole (xs : List ℚ) (weight : ℚ) (K : ℕ)
    (whole : xs = (xs.map fun x : ℚ => (x * K).num).map fun X : ℤ => (X : ℚ) / K) :
    ewmaAverage (xs.map (↑) : List ℝ) (weight : ℝ) =
      ((ewmaAverageWhole weight.num weight.den (xs.map fun x : ℚ => (x * K).num)).map
        fun value : ℤ × ℤ => ((value.1, (K : ℤ) * value.2) : ℤ × ℤ)).map
          fun value => (value.1 : ℝ) / value.2 := by
  generalize xs.map (fun x : ℚ => (x * K).num) = Xs at whole ⊢
  subst whole
  rw [map_cast_over_whole, ewmaAverage_level, cast_eq_num_over_den weight,
    ewmaAverage_whole _ _ (by exact_mod_cast weight.den_nz), List.map_map, List.map_map]
  refine List.map_congr_left fun value _ => ?_
  simp only [Function.comp]
  push_cast
  rw [div_mul_div_comm, one_mul]

/-- The variances of doubles that are each a whole number over `K`, from the recursion in whole
numbers at the numerators of the doubles times `K`. -/
theorem ewmaVariance_cast_whole (xs : List ℚ) (weight : ℚ) (K : ℕ)
    (whole : xs = (xs.map fun x : ℚ => (x * K).num).map fun X : ℤ => (X : ℚ) / K) :
    ewmaVariance (xs.map (↑) : List ℝ) (weight : ℝ) =
      ((ewmaVarianceWhole weight.num weight.den (xs.map fun x : ℚ => (x * K).num)).map
        fun value : ℤ × ℤ => ((value.1, (K : ℤ) ^ 2 * value.2) : ℤ × ℤ)).map
          fun value => (value.1 : ℝ) / value.2 := by
  generalize xs.map (fun x : ℚ => (x * K).num) = Xs at whole ⊢
  subst whole
  rw [map_cast_over_whole, ewmaVariance_level, cast_eq_num_over_den weight,
    ewmaVariance_whole _ _ (by exact_mod_cast weight.den_nz), List.map_map, List.map_map]
  refine List.map_congr_left fun value _ => ?_
  simp only [Function.comp]
  push_cast
  rw [one_div, inv_pow, ← one_div, div_mul_div_comm, one_mul]

/-- The smoothed values of doubles that are each a whole number over `K`, from the two passes in
whole numbers at the numerators of the doubles times `K`. -/
theorem smoothed_cast_whole (xs : List ℚ) (gain : ℚ) (K : ℕ)
    (whole : xs = (xs.map fun x : ℚ => (x * K).num).map fun X : ℤ => (X : ℚ) / K) :
    smoothed (xs.map (↑) : List ℝ) (gain : ℝ) =
      ((ewmaAverageWhole gain.num gain.den
        (mixedWithNextWhole gain.num gain.den (xs.map fun x : ℚ => (x * K).num))).map
        fun value : ℤ × ℤ => ((value.1, (K : ℤ) * gain.den * value.2) : ℤ × ℤ)).map
          fun value => (value.1 : ℝ) / value.2 := by
  generalize xs.map (fun x : ℚ => (x * K).num) = Xs at whole ⊢
  subst whole
  have den : (gain.den : ℤ) ≠ 0 := by exact_mod_cast gain.den_nz
  rw [map_cast_over_whole, smoothed_level, smoothed_eq_ewmaAverage, cast_eq_num_over_den gain,
    mixedWithNext_whole _ _ den, ewmaAverage_level, ewmaAverage_whole _ _ den, List.map_map,
    List.map_map, List.map_map]
  refine List.map_congr_left fun value _ => ?_
  simp only [Function.comp]
  push_cast
  rw [div_mul_div_comm, div_mul_div_comm, one_mul, one_mul, mul_assoc]

end XtractSpec
