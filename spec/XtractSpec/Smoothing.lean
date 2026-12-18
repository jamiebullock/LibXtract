/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate

/-!
# Smoothing by a weighted recursion

The definitions in `src/features.json` of `ewma_average`, `ewma_variance` and
`smoothed`. The result of each has one value for each value of the series.
Each value of the first two after the first is made from the one before it
and the next value of the series, and `smoothed` joins the averages taken
from the start of the series with those taken from its end. A definition is
stated over any field: over ℝ it is the specification, and over ℚ it
computes, which gives its values at a series of doubles exactly.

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

/-- The averages of the series taken from its end, each at the place of its value. -/
def ewmaFromEnd (xs : List α) (weight : α) : List α :=
  (ewmaAverage xs.reverse weight).reverse

/-- At each value, the average from the start plus the average from the end, less the gain
times the value, which both averages count, all over two less the gain. -/
def smoothed (xs : List α) (gain : α) : List α :=
  (((ewmaAverage xs gain).zip (ewmaFromEnd xs gain)).zip xs).map fun at_value =>
    (at_value.1.1 + at_value.1.2 - gain * at_value.2) / (2 - gain)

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

/-- What a law of `ewmaAverage` under a map of the values gives for the averages from the
end. -/
theorem ewmaFromEnd_of_map {β γ : Type*} [Field β] [Field γ] (f : β → γ) (weight : β) (weight' : γ)
    (average : ∀ xs : List β, ewmaAverage (xs.map f) weight' = (ewmaAverage xs weight).map f)
    (xs : List β) : ewmaFromEnd (xs.map f) weight' = (ewmaFromEnd xs weight).map f := by
  unfold ewmaFromEnd
  have reversed : (xs.map f).reverse = xs.reverse.map f := by simp
  rw [reversed, average]
  simp

/-- What a law of `ewmaAverage` under a map of the values gives for `smoothed`, where the map
goes through the last step. -/
theorem smoothed_of_map {β γ : Type*} [Field β] [Field γ] (f : β → γ) (gain : β) (gain' : γ)
    (average : ∀ xs : List β, ewmaAverage (xs.map f) gain' = (ewmaAverage xs gain).map f)
    (step : ∀ a b x : β,
      (f a + f b - gain' * f x) / (2 - gain') = f ((a + b - gain * x) / (2 - gain)))
    (xs : List β) : smoothed (xs.map f) gain' = (smoothed xs gain).map f := by
  unfold smoothed
  rw [average, ewmaFromEnd_of_map f gain gain' average, List.zip_map, List.zip_map, List.map_map,
    List.map_map]
  refine List.map_congr_left fun at_value _ => ?_
  simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd]
  exact step _ _ _

theorem smoothed_cast (xs : List ℚ) (gain : ℚ) :
    smoothed (xs.map (↑) : List ℝ) (gain : ℝ) = (smoothed xs gain).map (↑) :=
  smoothed_of_map (fun q : ℚ => (q : ℝ)) gain (gain : ℝ) (fun xs => ewmaAverage_cast xs gain)
    (by intro a b x; push_cast; ring) xs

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

/-- `offset`: follows. -/
theorem smoothed_offset (xs : List ℝ) (gain c : ℝ) (below : 2 - gain ≠ 0) :
    smoothed (xs.map (· + c)) gain = (smoothed xs gain).map (· + c) :=
  smoothed_of_map (· + c) gain gain (fun xs => ewmaAverage_offset xs gain c)
    (by intro a b x; field_simp; ring) xs

/-- `sign`: negated. -/
theorem smoothed_neg (xs : List ℝ) (gain : ℝ) :
    smoothed (xs.map (-·)) gain = (smoothed xs gain).map (-·) :=
  smoothed_of_map (-·) gain gain (fun xs => ewmaAverage_neg xs gain) (by intro a b x; ring) xs

theorem ewmaFrom_length (weight average : ℝ) (xs : List ℝ) :
    (ewmaFrom weight average xs).length = xs.length := by
  induction xs generalizing average with
  | nil => rfl
  | cons x rest ih => simp [ewmaFrom, ih]

theorem ewmaAverage_length (xs : List ℝ) (weight : ℝ) :
    (ewmaAverage xs weight).length = xs.length := by
  cases xs with
  | nil => rfl
  | cons x rest => simp [ewmaAverage, ewmaFrom_length]

/-- `reversal`: reversed. -/
theorem smoothed_reverse (xs : List ℝ) (gain : ℝ) :
    smoothed xs.reverse gain = (smoothed xs gain).reverse := by
  have from_end : ewmaFromEnd xs.reverse gain = (ewmaAverage xs gain).reverse := by
    rw [ewmaFromEnd, List.reverse_reverse]
  have from_start : ewmaAverage xs.reverse gain = (ewmaFromEnd xs gain).reverse := by
    rw [ewmaFromEnd, List.reverse_reverse]
  have averages : (ewmaAverage xs gain).length = xs.length := ewmaAverage_length xs gain
  have from_end_length : (ewmaFromEnd xs gain).length = xs.length := by
    rw [ewmaFromEnd, List.length_reverse, ewmaAverage_length, List.length_reverse]
  unfold smoothed
  rw [from_end, from_start]
  apply List.ext_getElem
  · simp [averages, from_end_length]
  · intro i h₁ h₂
    simp only [List.getElem_map, List.getElem_zip, List.getElem_reverse, List.length_map,
      List.length_zip, averages, from_end_length, min_self]
    ring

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

/-- `level`: unit. -/
theorem smoothed_level (xs : List ℝ) (gain level : ℝ) :
    smoothed (xs.map (level * ·)) gain = (smoothed xs gain).map (level * ·) :=
  smoothed_of_map (level * ·) gain gain (fun xs => ewmaAverage_level xs gain level)
    (by intro a b x; ring) xs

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

/-- The smoothed values at a gain of `G` over `D`, each as a whole number with the whole number
that it is over, from the averages from the start and from the end, each a whole number over
its own. -/
def smoothedWhole (G D : ℤ) (Xs : List ℤ) : List (ℤ × ℤ) :=
  (((ewmaAverageWhole G D Xs).zip (ewmaAverageWhole G D Xs.reverse).reverse).zip Xs).map
    fun at_value =>
      (at_value.1.1.1 * at_value.1.2.2 * D + at_value.1.2.1 * at_value.1.1.2 * D -
          G * at_value.2 * at_value.1.1.2 * at_value.1.2.2,
        at_value.1.1.2 * at_value.1.2.2 * (2 * D - G))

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

theorem ewmaFromWhole_over (W D : ℤ) (hD : D ≠ 0) (xs : List ℤ) :
    ∀ A R : ℤ, R ≠ 0 → ∀ value ∈ ewmaFromWhole W D A R xs, value.2 ≠ 0 := by
  induction xs with
  | nil => intro A R _ value member; simp [ewmaFromWhole] at member
  | cons X rest ih =>
    intro A R hR value member
    simp only [ewmaFromWhole, List.mem_cons] at member
    rcases member with rfl | member
    · exact mul_ne_zero hD hR
    · exact ih _ _ (mul_ne_zero hD hR) value member

/-- Every average of the recursion in whole numbers is over a whole number that is not zero. -/
theorem ewmaAverageWhole_over (W D : ℤ) (hD : D ≠ 0) (xs : List ℤ) :
    ∀ value ∈ ewmaAverageWhole W D xs, value.2 ≠ 0 := by
  cases xs with
  | nil => intro value member; simp [ewmaAverageWhole] at member
  | cons X rest =>
    intro value member
    simp only [ewmaAverageWhole, List.mem_cons] at member
    rcases member with rfl | member
    · exact one_ne_zero
    · exact ewmaFromWhole_over W D hD rest X 1 one_ne_zero value member

theorem smoothed_whole (G D : ℤ) (hD : D ≠ 0) (below : 2 * D - G ≠ 0) (Xs : List ℤ) :
    smoothed (Xs.map (↑) : List ℝ) ((G : ℝ) / D) =
      (smoothedWhole G D Xs).map fun value => (value.1 : ℝ) / value.2 := by
  have from_end : ewmaFromEnd (Xs.map (↑) : List ℝ) ((G : ℝ) / D) =
      (ewmaAverageWhole G D Xs.reverse).reverse.map fun value => (value.1 : ℝ) / value.2 := by
    unfold ewmaFromEnd
    have reversed : (Xs.map ((↑) : ℤ → ℝ)).reverse = Xs.reverse.map (↑) := by simp
    rw [reversed, ewmaAverage_whole G D hD]
    simp
  unfold smoothed smoothedWhole
  rw [from_end, ewmaAverage_whole G D hD, List.zip_map, List.zip_map, List.map_map, List.map_map]
  refine List.map_congr_left fun at_value member => ?_
  obtain ⟨⟨⟨A, R⟩, ⟨B, Q⟩⟩, X⟩ := at_value
  have averages := (List.of_mem_zip member).1
  have hR : (R : ℝ) ≠ 0 := by
    exact_mod_cast ewmaAverageWhole_over G D hD Xs (A, R) (List.of_mem_zip averages).1
  have hQ : (Q : ℝ) ≠ 0 := by
    exact_mod_cast ewmaAverageWhole_over G D hD Xs.reverse (B, Q)
      (List.mem_reverse.mp (List.of_mem_zip averages).2)
  have hD' : (D : ℝ) ≠ 0 := by exact_mod_cast hD
  have hG : (2 : ℝ) * D - G ≠ 0 := by exact_mod_cast below
  have two : (2 : ℝ) - (G : ℝ) / D = (2 * D - G) / D := by field_simp
  simp only [Function.comp_apply, Prod.map_apply, two]
  push_cast
  field_simp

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

/-- The smoothed values of doubles that are each a whole number over `K`, from the averages in
whole numbers at the numerators of the doubles times `K`. -/
theorem smoothed_cast_whole (xs : List ℚ) (gain : ℚ) (K : ℕ)
    (whole : xs = (xs.map fun x : ℚ => (x * K).num).map fun X : ℤ => (X : ℚ) / K)
    (below : 2 * (gain.den : ℤ) - gain.num ≠ 0) :
    smoothed (xs.map (↑) : List ℝ) (gain : ℝ) =
      ((smoothedWhole gain.num gain.den (xs.map fun x : ℚ => (x * K).num)).map
        fun value : ℤ × ℤ => ((value.1, (K : ℤ) * value.2) : ℤ × ℤ)).map
          fun value => (value.1 : ℝ) / value.2 := by
  generalize xs.map (fun x : ℚ => (x * K).num) = Xs at whole ⊢
  subst whole
  rw [map_cast_over_whole, smoothed_level, cast_eq_num_over_den gain,
    smoothed_whole _ _ (by exact_mod_cast gain.den_nz) below, List.map_map, List.map_map]
  refine List.map_congr_left fun value _ => ?_
  simp only [Function.comp]
  push_cast
  rw [div_mul_div_comm, one_mul]

end XtractSpec
