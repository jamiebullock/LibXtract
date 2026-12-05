/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Halves
import XtractSpec.Harmonics
import XtractSpec.Packed
import XtractSpec.Temporal

/-!
# The period of a series by its normalised square difference

The definitions in `src/features.json` of `periodicity`, `signal_confidence`
and `mcleod_f0` (McLeod and Wyvill 2005, sections 5 to 7). The normalised
square difference (NSDF) of a series at a lag is twice the sum of the
products of each value and the value that lag after it, over the sum of the
squares of the two; it is zero where that sum of squares is zero, or where
the magnitude of the sum of products is at most 4 N ε times the sum of the
squares of the series, with ε = 2⁻⁵². The lags run from 0 to L, the least of
⌊N/2⌋ + 1 and N - 1.

A run is a stretch of lags from 1 to L - 1 at which the NSDF is above zero,
after a lag at which it is not. Its key maximum is its first lag at which
the NSDF is largest, and a run whose largest is at L - 1 with the NSDF
larger at L has none. The parabola through the NSDF at a key maximum and at
the lags either side of it gives a height, at most 1, and the offset of its
vertex from the lag. `periodicity` is the highest height of a key maximum;
`signal_confidence` is the height of the first key maximum whose height is
at least 4/5 of the highest, and `mcleod_f0` the sample rate over that key
maximum's lag and offset, both where the highest is at least 1/100.

A definition that reads the NSDF takes its value at a lag and the count of
its lags. A feature gives it the values of the list `nsdf`, with zero past
the last lag.

A definition is stated over any ordered field with a floor: over ℝ it is
the specification, and over ℚ it computes, which gives its value at a
series of doubles exactly. A definition is the feature's only where the
feature gives a result: each is zero here where the library gives no
result.

The library computes the NSDF by its transform and compares rounded
numbers with the floor, with zero, with each other, with 1/100 and with 4/5
of the highest height, so a rounding can move a value across a comparison.
The generator of the reference values carries a bound through the library's
operations and asserts that each comparison of a record is decided by it,
on the side the definition takes.
-/

namespace XtractSpec

section Ordered

variable {α : Type*} [Field α] [LinearOrder α] [FloorRing α]

/-- The sum of the products of each value and the value `lag` after it. -/
def lagProduct (xs : List α) (lag : ℕ) : α :=
  ((xs.zip (xs.drop lag)).map fun pair => pair.1 * pair.2).sum

/-- The sum of the squares of each value and of the value `lag` after it. -/
def lagSquares (xs : List α) (lag : ℕ) : α :=
  ((xs.zip (xs.drop lag)).map fun pair => pair.1 ^ 2 + pair.2 ^ 2).sum

/-- 4 N ε times the sum of the squares of the values, with ε = 2⁻⁵²: a sum of products whose
magnitude is at most this counts as zero. -/
def crossTermFloor (xs : List α) : α :=
  4 * (xs.length : α) / 2 ^ 52 * (xs.map fun x => x ^ 2).sum

/-- The NSDF at a lag. -/
def nsdfAt (xs : List α) (lag : ℕ) : α :=
  if 0 < lagSquares xs lag ∧ crossTermFloor xs < |lagProduct xs lag| then
    2 * lagProduct xs lag / lagSquares xs lag
  else 0

/-- The last lag of the NSDF of `N` values. -/
def lastLag (N : ℕ) : ℕ :=
  min (N / 2 + 1) (N - 1)

/-- The NSDF at each lag from 0 to the last. -/
def nsdf (xs : List α) : List α :=
  (List.range (lastLag xs.length + 1)).map (nsdfAt xs)

/-- The run that starts at the lag `s` of an NSDF of `count` lags, with `value` its value at a
lag: the lags from `s` that are before the last lag, up to the first at which the NSDF is not
above zero. -/
def runFrom (value : ℕ → α) (count s : ℕ) : List ℕ :=
  (List.range' s (count - 1 - s)).takeWhile fun lag => decide (0 < value lag)

/-- The key maximum of the run that starts at `s`: its first lag at which the NSDF is largest,
unless that is the lag before the last and the NSDF is larger at the last. -/
def keyMaximumFrom (value : ℕ → α) (count s : ℕ) : Option ℕ :=
  (firstLargest value (runFrom value count s)).filter fun lag =>
    !decide (lag + 2 = count ∧ value lag < value (lag + 1))

/-- The key maxima of an NSDF of `count` lags, in order, one for each run: each run starts at a
lag from 1 to the one before the last at which the NSDF is above zero and is not above zero at
the lag before. -/
def keyMaxima (value : ℕ → α) (count : ℕ) : List ℕ :=
  ((List.range' 1 (count - 2)).filter fun s =>
    decide (0 < value s ∧ value (s - 1) ≤ 0)).filterMap (keyMaximumFrom value count)

/-- The second difference of an NSDF at a lag. -/
def curvature (value : ℕ → α) (lag : ℕ) : α :=
  value (lag - 1) - 2 * value lag + value (lag + 1)

/-- The height of the vertex of the parabola through an NSDF at a lag and at the lags either
side of it, at most 1, or the NSDF at the lag where the three lie on a line. -/
def peakHeight (value : ℕ → α) (lag : ℕ) : α :=
  if curvature value lag = 0 then value lag
  else min (value lag - (value (lag - 1) - value (lag + 1)) ^ 2 / (8 * curvature value lag)) 1

/-- The distance from a lag to the vertex of that parabola, or zero where the three lie on a
line. -/
def peakOffset (value : ℕ → α) (lag : ℕ) : α :=
  if curvature value lag = 0 then 0
  else (value (lag - 1) - value (lag + 1)) / (2 * curvature value lag)

/-- The highest height of a key maximum, or zero where there is none. -/
def highestKeyHeight (value : ℕ → α) (count : ℕ) : α :=
  ((keyMaxima value count).map (peakHeight value)).foldl max 0

/-- The first key maximum whose height is at least 4/5 of the highest, where the highest is at
least 1/100. -/
def pitchLag (value : ℕ → α) (count : ℕ) : Option ℕ :=
  if highestKeyHeight value count < 1 / 100 then none
  else (keyMaxima value count).find? fun lag =>
    decide (4 / 5 * highestKeyHeight value count ≤ peakHeight value lag)

/-- The height of the first key maximum whose height is at least 4/5 of the highest, or zero
where there is none. -/
def pitchHeight (value : ℕ → α) (count : ℕ) : α :=
  match pitchLag value count with
  | some lag => peakHeight value lag
  | none => 0

/-- `sampleRate` over the lag of the first key maximum whose height is at least 4/5 of the
highest, and the offset of its vertex, or zero where there is none. -/
def pitchRate (value : ℕ → α) (count : ℕ) (sampleRate : α) : α :=
  match pitchLag value count with
  | some lag => sampleRate / ((lag : α) + peakOffset value lag)
  | none => 0

/-- The highest height of a key maximum of the NSDF of the series. -/
def periodicity (xs : List α) : α :=
  highestKeyHeight (fun lag => (nsdf xs).getD lag 0) (nsdf xs).length

/-- The height of the first key maximum of the NSDF of the series whose height is at least 4/5
of the highest. -/
def signalConfidence (xs : List α) : α :=
  pitchHeight (fun lag => (nsdf xs).getD lag 0) (nsdf xs).length

/-- The sample rate over the lag of the first key maximum of the NSDF of the series whose
height is at least 4/5 of the highest, and the offset of its vertex. -/
def mcleodF0 (xs : List α) (sampleRate : α) : α :=
  pitchRate (fun lag => (nsdf xs).getD lag 0) (nsdf xs).length sampleRate

end Ordered

/-! ## Evaluation over ℚ -/

theorem lagProduct_cast (xs : List ℚ) (lag : ℕ) :
    lagProduct (xs.map (↑) : List ℝ) lag = ((lagProduct xs lag : ℚ) : ℝ) := by
  unfold lagProduct
  rw [← List.map_drop, List.zip_map, List.map_map]
  push_cast
  simp [Function.comp_def]

theorem lagSquares_cast (xs : List ℚ) (lag : ℕ) :
    lagSquares (xs.map (↑) : List ℝ) lag = ((lagSquares xs lag : ℚ) : ℝ) := by
  unfold lagSquares
  rw [← List.map_drop, List.zip_map, List.map_map]
  push_cast
  simp [Function.comp_def]

theorem crossTermFloor_cast (xs : List ℚ) :
    crossTermFloor (xs.map (↑) : List ℝ) = ((crossTermFloor xs : ℚ) : ℝ) := by
  unfold crossTermFloor
  push_cast
  simp [Function.comp_def]

theorem nsdfAt_cast (xs : List ℚ) (lag : ℕ) :
    nsdfAt (xs.map (↑) : List ℝ) lag = ((nsdfAt xs lag : ℚ) : ℝ) := by
  have kept : (0 < ((lagSquares xs lag : ℚ) : ℝ) ∧
      ((crossTermFloor xs : ℚ) : ℝ) < |((lagProduct xs lag : ℚ) : ℝ)|) ↔
      (0 < lagSquares xs lag ∧ crossTermFloor xs < |lagProduct xs lag|) := by
    rw [← Rat.cast_abs]
    exact_mod_cast Iff.rfl
  unfold nsdfAt
  rw [lagProduct_cast, lagSquares_cast, crossTermFloor_cast]
  simp only [kept]
  split_ifs <;> push_cast <;> rfl

theorem nsdf_cast (xs : List ℚ) : nsdf (xs.map (↑) : List ℝ) = (nsdf xs).map (↑) := by
  unfold nsdf
  rw [List.length_map, List.map_map]
  apply List.map_congr_left
  intro lag _
  exact nsdfAt_cast xs lag

theorem runFrom_cast (value : ℕ → ℚ) (count s : ℕ) :
    runFrom (fun lag => ((value lag : ℚ) : ℝ)) count s = runFrom value count s := by
  unfold runFrom
  simp only [Rat.cast_pos]

theorem keyMaximumFrom_cast (value : ℕ → ℚ) (count s : ℕ) :
    keyMaximumFrom (fun lag => ((value lag : ℚ) : ℝ)) count s = keyMaximumFrom value count s := by
  unfold keyMaximumFrom
  rw [runFrom_cast]
  simp only [firstLargest_cast, Rat.cast_lt]

theorem keyMaxima_cast (value : ℕ → ℚ) (count : ℕ) :
    keyMaxima (fun lag => ((value lag : ℚ) : ℝ)) count = keyMaxima value count := by
  unfold keyMaxima
  simp only [keyMaximumFrom_cast, Rat.cast_pos, Rat.cast_nonpos]

theorem curvature_cast (value : ℕ → ℚ) (lag : ℕ) :
    curvature (fun lag => ((value lag : ℚ) : ℝ)) lag = ((curvature value lag : ℚ) : ℝ) := by
  unfold curvature
  push_cast
  rfl

theorem peakHeight_cast (value : ℕ → ℚ) (lag : ℕ) :
    peakHeight (fun lag => ((value lag : ℚ) : ℝ)) lag = ((peakHeight value lag : ℚ) : ℝ) := by
  unfold peakHeight
  rw [curvature_cast]
  simp only [Rat.cast_eq_zero]
  split_ifs
  · rfl
  · push_cast
    rfl

theorem peakOffset_cast (value : ℕ → ℚ) (lag : ℕ) :
    peakOffset (fun lag => ((value lag : ℚ) : ℝ)) lag = ((peakOffset value lag : ℚ) : ℝ) := by
  unfold peakOffset
  rw [curvature_cast]
  simp only [Rat.cast_eq_zero]
  split_ifs
  · simp
  · push_cast
    rfl

theorem highestKeyHeight_cast (value : ℕ → ℚ) (count : ℕ) :
    highestKeyHeight (fun lag => ((value lag : ℚ) : ℝ)) count =
      ((highestKeyHeight value count : ℚ) : ℝ) := by
  have heights : (keyMaxima (fun lag => ((value lag : ℚ) : ℝ)) count).map
      (peakHeight fun lag => ((value lag : ℚ) : ℝ)) =
      ((keyMaxima value count).map (peakHeight value)).map ((↑) : ℚ → ℝ) := by
    rw [keyMaxima_cast, List.map_map]
    apply List.map_congr_left
    intro lag _
    exact peakHeight_cast value lag
  unfold highestKeyHeight
  rw [heights]
  exact_mod_cast foldl_max_cast _ 0

theorem pitchLag_cast (value : ℕ → ℚ) (count : ℕ) :
    pitchLag (fun lag => ((value lag : ℚ) : ℝ)) count = pitchLag value count := by
  have below : ((highestKeyHeight value count : ℚ) : ℝ) < 1 / 100 ↔
      highestKeyHeight value count < 1 / 100 := by
    rw [show (1 / 100 : ℝ) = ((1 / 100 : ℚ) : ℝ) by push_cast; ring, Rat.cast_lt]
  have taken : ∀ lag, (4 / 5 * ((highestKeyHeight value count : ℚ) : ℝ) ≤
      ((peakHeight value lag : ℚ) : ℝ)) ↔
      (4 / 5 * highestKeyHeight value count ≤ peakHeight value lag) := by
    intro lag
    rw [show (4 / 5 : ℝ) * ((highestKeyHeight value count : ℚ) : ℝ) =
      ((4 / 5 * highestKeyHeight value count : ℚ) : ℝ) by push_cast; ring, Rat.cast_le]
  unfold pitchLag
  simp only [highestKeyHeight_cast, keyMaxima_cast, peakHeight_cast, below, taken]

theorem pitchHeight_cast (value : ℕ → ℚ) (count : ℕ) :
    pitchHeight (fun lag => ((value lag : ℚ) : ℝ)) count = ((pitchHeight value count : ℚ) : ℝ) := by
  unfold pitchHeight
  rw [pitchLag_cast]
  cases pitchLag value count with
  | none => simp
  | some lag => exact peakHeight_cast _ lag

theorem pitchRate_cast (value : ℕ → ℚ) (count : ℕ) (sampleRate : ℚ) :
    pitchRate (fun lag => ((value lag : ℚ) : ℝ)) count (sampleRate : ℝ) =
      ((pitchRate value count sampleRate : ℚ) : ℝ) := by
  unfold pitchRate
  rw [pitchLag_cast]
  cases pitchLag value count with
  | none => simp
  | some lag =>
    simp only [peakOffset_cast]
    push_cast
    rfl

/-- The value at each lag of a list of rationals as reals. -/
theorem getD_map_cast (ns : List ℚ) :
    (fun lag => (ns.map (↑) : List ℝ).getD lag 0) = fun lag => ((ns.getD lag 0 : ℚ) : ℝ) :=
  funext (getD_cast ns)

theorem periodicity_cast (xs : List ℚ) :
    periodicity (xs.map (↑) : List ℝ) = ((periodicity xs : ℚ) : ℝ) := by
  unfold periodicity
  rw [nsdf_cast, List.length_map, getD_map_cast, highestKeyHeight_cast]

theorem signalConfidence_cast (xs : List ℚ) :
    signalConfidence (xs.map (↑) : List ℝ) = ((signalConfidence xs : ℚ) : ℝ) := by
  unfold signalConfidence
  rw [nsdf_cast, List.length_map, getD_map_cast, pitchHeight_cast]

theorem mcleodF0_cast (xs : List ℚ) (sampleRate : ℚ) :
    mcleodF0 (xs.map (↑) : List ℝ) (sampleRate : ℝ) = ((mcleodF0 xs sampleRate : ℚ) : ℝ) := by
  unfold mcleodF0
  rw [nsdf_cast, List.length_map, getD_map_cast, pitchRate_cast]

/-!
## Invariance

The laws that `invariance` states for each feature in `src/features.json`. Each feature reads
its series only through the NSDF, which is the same for the series times a level other than
zero and for the series reversed.
-/

theorem lagProduct_scale (xs : List ℝ) (level : ℝ) (lag : ℕ) :
    lagProduct (xs.map (level * ·)) lag = level ^ 2 * lagProduct xs lag := by
  unfold lagProduct
  rw [← List.map_drop, List.zip_map, List.map_map, ← List.sum_map_mul_left]
  congr 1
  apply List.map_congr_left
  intro pair _
  simp only [Function.comp_apply, Prod.map]
  ring

theorem lagSquares_scale (xs : List ℝ) (level : ℝ) (lag : ℕ) :
    lagSquares (xs.map (level * ·)) lag = level ^ 2 * lagSquares xs lag := by
  unfold lagSquares
  rw [← List.map_drop, List.zip_map, List.map_map, ← List.sum_map_mul_left]
  congr 1
  apply List.map_congr_left
  intro pair _
  simp only [Function.comp_apply, Prod.map]
  ring

theorem crossTermFloor_scale (xs : List ℝ) (level : ℝ) :
    crossTermFloor (xs.map (level * ·)) = level ^ 2 * crossTermFloor xs := by
  unfold crossTermFloor
  rw [List.length_map, List.map_map]
  have squared : ((fun x : ℝ => x ^ 2) ∘ fun x => level * x) = fun x => level ^ 2 * x ^ 2 := by
    funext x
    simp only [Function.comp_apply]
    ring
  rw [squared, List.sum_map_mul_left]
  ring

theorem nsdfAt_scale (xs : List ℝ) {level : ℝ} (h : level ≠ 0) (lag : ℕ) :
    nsdfAt (xs.map (level * ·)) lag = nsdfAt xs lag := by
  have positive : 0 < level ^ 2 := by positivity
  unfold nsdfAt
  rw [lagProduct_scale, lagSquares_scale, crossTermFloor_scale]
  simp only [abs_mul, abs_of_pos positive, mul_lt_mul_iff_of_pos_left positive,
    mul_pos_iff_of_pos_left positive]
  split_ifs
  · field_simp
  · rfl

/-- The NSDF of a series times a level other than zero is the NSDF of the series. -/
theorem nsdf_scale (xs : List ℝ) {level : ℝ} (h : level ≠ 0) :
    nsdf (xs.map (level * ·)) = nsdf xs := by
  unfold nsdf
  rw [List.length_map]
  apply List.map_congr_left
  intro lag _
  exact nsdfAt_scale xs h lag

/-- The NSDF of a series reversed is the NSDF of the series. -/
theorem nsdf_reverse (xs : List ℝ) : nsdf xs.reverse = nsdf xs := by
  have product : ∀ lag, lagProduct xs.reverse lag = lagProduct xs lag := by
    intro lag
    unfold lagProduct
    rw [zip_drop_reverse, List.map_reverse, List.sum_reverse, List.map_map]
    simp [Function.comp_def, mul_comm]
  have squares : ∀ lag, lagSquares xs.reverse lag = lagSquares xs lag := by
    intro lag
    unfold lagSquares
    rw [zip_drop_reverse, List.map_reverse, List.sum_reverse, List.map_map]
    simp [Function.comp_def, add_comm]
  have floor : crossTermFloor xs.reverse = crossTermFloor xs := by
    unfold crossTermFloor
    rw [List.length_reverse, List.map_reverse, List.sum_reverse]
  unfold nsdf
  rw [List.length_reverse]
  apply List.map_congr_left
  intro lag _
  unfold nsdfAt
  rw [product, squares, floor]

theorem negated_as_scaled : (fun x : ℝ => -x) = fun x => -1 * x := by
  funext x
  ring

theorem periodicity_scale (xs : List ℝ) {level : ℝ} (h : level ≠ 0) :
    periodicity (xs.map (level * ·)) = periodicity xs := by
  unfold periodicity
  rw [nsdf_scale xs h]

/-- `level`: unit. -/
theorem periodicity_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    periodicity (xs.map (level * ·)) = periodicity xs :=
  periodicity_scale xs h.ne'

/-- `sign`: unchanged. -/
theorem periodicity_neg (xs : List ℝ) : periodicity (xs.map (-·)) = periodicity xs := by
  rw [negated_as_scaled]
  exact periodicity_scale xs (by norm_num)

/-- `reversal`: unchanged. -/
theorem periodicity_reverse (xs : List ℝ) : periodicity xs.reverse = periodicity xs := by
  unfold periodicity
  rw [nsdf_reverse]

theorem signalConfidence_scale (xs : List ℝ) {level : ℝ} (h : level ≠ 0) :
    signalConfidence (xs.map (level * ·)) = signalConfidence xs := by
  unfold signalConfidence
  rw [nsdf_scale xs h]

/-- `level`: unit. -/
theorem signalConfidence_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    signalConfidence (xs.map (level * ·)) = signalConfidence xs :=
  signalConfidence_scale xs h.ne'

/-- `sign`: unchanged. -/
theorem signalConfidence_neg (xs : List ℝ) :
    signalConfidence (xs.map (-·)) = signalConfidence xs := by
  rw [negated_as_scaled]
  exact signalConfidence_scale xs (by norm_num)

/-- `reversal`: unchanged. -/
theorem signalConfidence_reverse (xs : List ℝ) :
    signalConfidence xs.reverse = signalConfidence xs := by
  unfold signalConfidence
  rw [nsdf_reverse]

theorem mcleodF0_scale (xs : List ℝ) (sampleRate : ℝ) {level : ℝ} (h : level ≠ 0) :
    mcleodF0 (xs.map (level * ·)) sampleRate = mcleodF0 xs sampleRate := by
  unfold mcleodF0
  rw [nsdf_scale xs h]

/-- `level`: unit. -/
theorem mcleodF0_level (xs : List ℝ) (sampleRate : ℝ) {level : ℝ} (h : 0 < level) :
    mcleodF0 (xs.map (level * ·)) sampleRate = mcleodF0 xs sampleRate :=
  mcleodF0_scale xs sampleRate h.ne'

/-- `sign`: unchanged. -/
theorem mcleodF0_neg (xs : List ℝ) (sampleRate : ℝ) :
    mcleodF0 (xs.map (-·)) sampleRate = mcleodF0 xs sampleRate := by
  rw [negated_as_scaled]
  exact mcleodF0_scale xs sampleRate (by norm_num)

/-- `reversal`: unchanged. -/
theorem mcleodF0_reverse (xs : List ℝ) (sampleRate : ℝ) :
    mcleodF0 xs.reverse sampleRate = mcleodF0 xs sampleRate := by
  unfold mcleodF0
  rw [nsdf_reverse]

/-!
## Evaluation in whole numbers

The values of a series of doubles are each a whole number over one power of two, and the NSDF
of the series is the NSDF of the whole numbers. The sums of their products at every lag are the
digits of one product of two integers (`Packed.lean`), and the sum of their squares at a lag is
a difference of the sums of the squares from each place to the end, so the kernel takes each
sum of the NSDF once. A feature reads the value at a lag through the halves of that list
(`Halves.lean`).
-/

/-- The sum of the values from each place to the end, and 0 after the last. -/
def sumsFrom : List ℤ → List ℤ
  | [] => [0]
  | a :: l => (a + (sumsFrom l).headD 0) :: sumsFrom l

theorem getD_sumsFrom : ∀ (l : List ℤ) (k : ℕ), (sumsFrom l).getD k 0 = (l.drop k).sum
  | [], k => by cases k <;> simp [sumsFrom]
  | a :: l, 0 => by
    have first := getD_sumsFrom l 0
    rw [List.drop_zero] at first
    rw [sumsFrom, List.getD_cons_zero, List.drop_zero, List.sum_cons, ← first]
    cases sumsFrom l <;> rfl
  | a :: l, k + 1 => by
    rw [sumsFrom, List.getD_cons_succ, List.drop_succ_cons]
    exact getD_sumsFrom l k

theorem length_sumsFrom : ∀ l : List ℤ, (sumsFrom l).length = l.length + 1
  | [] => rfl
  | a :: l => by rw [sumsFrom, List.length_cons, length_sumsFrom l, List.length_cons]

/-- For each lag, the sum of the squares of each whole number and of the one that lag after
it, from the sums `sums` of the squares from each place to the end: the sum from the lag, and
the sum of them all less the sum from the count less the lag. -/
def lagSquaresOfSums (sums : List ℤ) : List ℤ :=
  List.zipWith (fun after before => after + (sums.headD 0 - before)) sums sums.reverse

theorem sum_zip_squares (Xs : List ℤ) (lag : ℕ) :
    ((Xs.zip (Xs.drop lag)).map fun pair => pair.1 ^ 2 + pair.2 ^ 2).sum =
      ((Xs.map (· ^ 2)).take (Xs.length - lag)).sum + ((Xs.map (· ^ 2)).drop lag).sum := by
  have shorter : Xs.zip (Xs.drop lag) = (Xs.take (Xs.length - lag)).zip (Xs.drop lag) := by
    rw [List.zip_eq_zip_take_min, List.length_drop, Nat.min_eq_right (Nat.sub_le _ _),
      List.take_of_length_le (l := Xs.drop lag) (by simp)]
  have first : ∀ pairs : List (ℤ × ℤ),
      (pairs.map fun pair => pair.1 ^ 2) = (pairs.map Prod.fst).map (· ^ 2) := by
    intro pairs
    rw [List.map_map]
    rfl
  have second : ∀ pairs : List (ℤ × ℤ),
      (pairs.map fun pair => pair.2 ^ 2) = (pairs.map Prod.snd).map (· ^ 2) := by
    intro pairs
    rw [List.map_map]
    rfl
  rw [shorter, List.sum_map_add, first, second, List.map_fst_zip (by simp),
    List.map_snd_zip (by simp), List.map_take, List.map_drop]

theorem getD_lagSquaresOfSums (Xs : List ℤ) {lag : ℕ} (h : lag ≤ Xs.length) :
    (lagSquaresOfSums (sumsFrom (Xs.map (· ^ 2)))).getD lag 0 =
      ((Xs.zip (Xs.drop lag)).map fun pair => pair.1 ^ 2 + pair.2 ^ 2).sum := by
  have count : (sumsFrom (Xs.map (· ^ 2))).length = Xs.length + 1 := by
    rw [length_sumsFrom, List.length_map]
  have first : (sumsFrom (Xs.map (· ^ 2))).headD 0 = (sumsFrom (Xs.map (· ^ 2))).getD 0 0 := by
    cases sumsFrom (Xs.map (· ^ 2)) <;> rfl
  have split := List.sum_take_add_sum_drop (Xs.map (· ^ 2)) (Xs.length - lag)
  unfold lagSquaresOfSums
  rw [List.getD_eq_getElem _ 0 (by simp [count]; omega), List.getElem_zipWith, List.getElem_reverse,
    ← List.getD_eq_getElem _ 0, ← List.getD_eq_getElem _ 0, first, getD_sumsFrom, getD_sumsFrom,
    getD_sumsFrom, List.drop_zero, count, sum_zip_squares, ← split]
  rw [show Xs.length + 1 - 1 - lag = Xs.length - lag by omega]
  ring

/-- The NSDF at each lag from 0 to the last of `count` whole numbers whose squares sum to
`total`, from the sums of their products and of their squares at every lag. -/
def nsdfOfSums (count : ℕ) (total : ℤ) (products squares : List ℤ) : List ℚ :=
  (List.zipWith
    (fun product square : ℤ =>
      if 0 < square ∧ 4 * (count : ℤ) * total < 2 ^ 52 * |product| then (2 * product : ℚ) / square
      else 0)
    products squares).take (lastLag count + 1)

/-- The NSDF of at most `2 ^ depth` whole numbers, with the sums of their products at every lag
by one product of two integers at the half base `H`. -/
def nsdfWhole (H : ℤ) (depth : ℕ) (Xs : List ℤ) : List ℚ :=
  nsdfOfSums Xs.length (Xs.map (· ^ 2)).sum (lagSumsPacked H depth Xs)
    (lagSquaresOfSums (sumsFrom (Xs.map (· ^ 2))))

theorem nsdfAt_whole (Xs : List ℤ) (lag : ℕ) :
    nsdfAt (Xs.map (↑) : List ℚ) lag =
      if 0 < ((Xs.zip (Xs.drop lag)).map fun pair => pair.1 ^ 2 + pair.2 ^ 2).sum ∧
          4 * (Xs.length : ℤ) * (Xs.map (· ^ 2)).sum <
            2 ^ 52 * |((Xs.zip (Xs.drop lag)).map fun pair => pair.1 * pair.2).sum| then
        (2 * (((Xs.zip (Xs.drop lag)).map fun pair => pair.1 * pair.2).sum : ℤ) : ℚ) /
          (((Xs.zip (Xs.drop lag)).map fun pair => pair.1 ^ 2 + pair.2 ^ 2).sum : ℤ)
      else 0 := by
  have product : lagProduct (Xs.map (↑) : List ℚ) lag =
      ((((Xs.zip (Xs.drop lag)).map fun pair => pair.1 * pair.2).sum : ℤ) : ℚ) := by
    unfold lagProduct
    rw [← List.map_drop, List.zip_map, List.map_map]
    push_cast
    simp [Function.comp_def]
  have squares : lagSquares (Xs.map (↑) : List ℚ) lag =
      ((((Xs.zip (Xs.drop lag)).map fun pair => pair.1 ^ 2 + pair.2 ^ 2).sum : ℤ) : ℚ) := by
    unfold lagSquares
    rw [← List.map_drop, List.zip_map, List.map_map]
    push_cast
    simp [Function.comp_def]
  have floor : crossTermFloor (Xs.map (↑) : List ℚ) =
      ((4 * (Xs.length : ℤ) * (Xs.map (· ^ 2)).sum : ℤ) : ℚ) / 2 ^ 52 := by
    unfold crossTermFloor
    push_cast
    simp [Function.comp_def]
    ring
  have kept : ∀ square floored product : ℤ,
      (0 < (square : ℚ) ∧ (floored : ℚ) / 2 ^ 52 < |(product : ℚ)|) ↔
        (0 < square ∧ floored < 2 ^ 52 * |product|) := by
    intro square floored product
    rw [← Int.cast_abs, div_lt_iff₀ (by positivity), Int.cast_pos, mul_comm]
    exact_mod_cast Iff.rfl
  unfold nsdfAt
  rw [product, squares, floor]
  simp only [kept]

/-- The NSDF of whole numbers, by one product of two integers for the sums of the products at
every lag. -/
theorem nsdf_whole (Xs : List ℤ) {H M : ℤ} {depth : ℕ} (some : 0 < Xs.length)
    (fits : Xs.length ≤ 2 ^ depth) (hM : ∀ X ∈ Xs, |X| ≤ M) (hH : Xs.length * (M * M) < H) :
    nsdf (Xs.map (↑) : List ℚ) = nsdfWhole H depth Xs := by
  have last : lastLag Xs.length + 1 ≤ Xs.length := by
    unfold lastLag
    omega
  have squares : (lagSquaresOfSums (sumsFrom (Xs.map (· ^ 2)))).length = Xs.length + 1 := by
    unfold lagSquaresOfSums
    rw [List.length_zipWith, List.length_reverse, length_sumsFrom, List.length_map, min_self]
  unfold nsdf nsdfWhole nsdfOfSums
  rw [← lagSums_eq_packed Xs fits hM hH, List.length_map]
  refine List.ext_getElem ?_ fun lag h₁ h₂ => ?_
  · simp only [List.length_map, List.length_range, List.length_take, List.length_zipWith, squares]
    omega
  · have hlag : lag < lastLag Xs.length + 1 := by simpa using h₁
    rw [List.getElem_map, List.getElem_range, List.getElem_take, List.getElem_zipWith,
      List.getElem_map, List.getElem_range, ← List.getD_eq_getElem _ 0,
      getD_lagSquaresOfSums Xs (by omega)]
    exact nsdfAt_whole Xs lag

/-- The NSDF of doubles that are each a whole number over `K`, which is above zero, from the
numerators of the doubles times `K`. -/
theorem nsdf_cast_whole (xs : List ℚ) (K depth : ℕ) {H M : ℤ} (positive : 0 < K)
    (some : 0 < xs.length) (fits : xs.length ≤ 2 ^ depth)
    (whole : xs = (xs.map fun x : ℚ => (x * K).num).map fun X : ℤ => (X : ℚ) / K)
    (hM : ∀ X ∈ xs.map (fun x : ℚ => (x * K).num), |X| ≤ M)
    (hH : (xs.length : ℤ) * (M * M) < H) :
    nsdf (xs.map (↑) : List ℝ) =
      (nsdfWhole H depth (xs.map fun x : ℚ => (x * K).num)).map (↑) := by
  have level : (1 / K : ℝ) ≠ 0 := by positivity
  have count : (xs.map fun x : ℚ => (x * K).num).length = xs.length := List.length_map _
  rw [← count] at some hH fits
  generalize xs.map (fun x : ℚ => (x * K).num) = Xs at whole hM hH some fits ⊢
  subst whole
  rw [map_cast_over_whole, nsdf_scale _ level,
    show (Xs.map (↑) : List ℝ) = ((Xs.map (↑) : List ℚ).map (↑) : List ℝ) by simp, nsdf_cast,
    nsdf_whole Xs some fits hM hH]

/-- What a feature reads of the NSDF of doubles that are each a whole number over `K`: its
value at each lag, through the halves of the NSDF of the numerators of the doubles times `K`,
and the count of its lags. -/
theorem nsdf_reader_whole (xs : List ℚ) (K depth : ℕ) {H M : ℤ} (positive : 0 < K)
    (some : 0 < xs.length) (fits : xs.length ≤ 2 ^ depth)
    (whole : xs = (xs.map fun x : ℚ => (x * K).num).map fun X : ℤ => (X : ℚ) / K)
    (hM : ∀ X ∈ xs.map (fun x : ℚ => (x * K).num), |X| ≤ M)
    (hH : (xs.length : ℤ) * (M * M) < H) :
    (fun lag => (nsdf (xs.map (↑) : List ℝ)).getD lag 0) =
        (fun lag =>
          ((Halves.reader 0 depth (nsdfWhole H depth (xs.map fun x : ℚ => (x * K).num)) lag : ℚ) : ℝ)) ∧
      (nsdf (xs.map (↑) : List ℝ)).length = lastLag xs.length + 1 := by
  have count : (nsdf (xs.map (↑) : List ℝ)).length = lastLag xs.length + 1 := by
    rw [nsdf, List.length_map, List.length_range, List.length_map]
  have last : lastLag xs.length + 1 ≤ xs.length := by
    unfold lastLag
    omega
  refine ⟨?_, count⟩
  rw [nsdf_cast_whole xs K depth positive some fits whole hM hH] at count ⊢
  rw [List.length_map] at count
  rw [getD_map_cast, Halves.reader_eq 0 (by omega)]

theorem periodicity_cast_whole (xs : List ℚ) (K depth : ℕ) {H M : ℤ} (positive : 0 < K)
    (some : 0 < xs.length) (fits : xs.length ≤ 2 ^ depth)
    (whole : xs = (xs.map fun x : ℚ => (x * K).num).map fun X : ℤ => (X : ℚ) / K)
    (hM : ∀ X ∈ xs.map (fun x : ℚ => (x * K).num), |X| ≤ M)
    (hH : (xs.length : ℤ) * (M * M) < H) :
    periodicity (xs.map (↑) : List ℝ) =
      ((highestKeyHeight (Halves.reader 0 depth (nsdfWhole H depth (xs.map fun x : ℚ => (x * K).num)))
        (lastLag xs.length + 1) : ℚ) : ℝ) := by
  obtain ⟨values, count⟩ := nsdf_reader_whole xs K depth positive some fits whole hM hH
  unfold periodicity
  rw [values, count, highestKeyHeight_cast]

theorem signalConfidence_cast_whole (xs : List ℚ) (K depth : ℕ) {H M : ℤ} (positive : 0 < K)
    (some : 0 < xs.length) (fits : xs.length ≤ 2 ^ depth)
    (whole : xs = (xs.map fun x : ℚ => (x * K).num).map fun X : ℤ => (X : ℚ) / K)
    (hM : ∀ X ∈ xs.map (fun x : ℚ => (x * K).num), |X| ≤ M)
    (hH : (xs.length : ℤ) * (M * M) < H) :
    signalConfidence (xs.map (↑) : List ℝ) =
      ((pitchHeight (Halves.reader 0 depth (nsdfWhole H depth (xs.map fun x : ℚ => (x * K).num)))
        (lastLag xs.length + 1) : ℚ) : ℝ) := by
  obtain ⟨values, count⟩ := nsdf_reader_whole xs K depth positive some fits whole hM hH
  unfold signalConfidence
  rw [values, count, pitchHeight_cast]

theorem mcleodF0_cast_whole (xs : List ℚ) (K depth : ℕ) (sampleRate : ℚ) {H M : ℤ}
    (positive : 0 < K) (some : 0 < xs.length) (fits : xs.length ≤ 2 ^ depth)
    (whole : xs = (xs.map fun x : ℚ => (x * K).num).map fun X : ℤ => (X : ℚ) / K)
    (hM : ∀ X ∈ xs.map (fun x : ℚ => (x * K).num), |X| ≤ M)
    (hH : (xs.length : ℤ) * (M * M) < H) :
    mcleodF0 (xs.map (↑) : List ℝ) (sampleRate : ℝ) =
      ((pitchRate (Halves.reader 0 depth (nsdfWhole H depth (xs.map fun x : ℚ => (x * K).num)))
        (lastLag xs.length + 1) sampleRate : ℚ) : ℝ) := by
  obtain ⟨values, count⟩ := nsdf_reader_whole xs K depth positive some fits whole hM hH
  unfold mcleodF0
  rw [values, count, pitchRate_cast]

end XtractSpec
