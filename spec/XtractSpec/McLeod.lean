/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Harmonics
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

/-- The run of the NSDF `ns` that starts at the lag `s`: the lags from `s` that are before the
last lag, up to the first at which the NSDF is not above zero. -/
def runFrom (ns : List α) (s : ℕ) : List ℕ :=
  (List.range' s (ns.length - 1 - s)).takeWhile fun lag => decide (0 < ns.getD lag 0)

/-- The key maximum of the run that starts at `s`: its first lag at which the NSDF is largest,
unless that is the lag before the last and the NSDF is larger at the last. -/
def keyMaximumFrom (ns : List α) (s : ℕ) : Option ℕ :=
  (firstLargest (fun lag => ns.getD lag 0) (runFrom ns s)).filter fun lag =>
    !decide (lag + 2 = ns.length ∧ ns.getD lag 0 < ns.getD (lag + 1) 0)

/-- The key maxima of the NSDF `ns`, in order, one for each run: each run starts at a lag from
1 to the one before the last at which the NSDF is above zero and is not above zero at the lag
before. -/
def keyMaxima (ns : List α) : List ℕ :=
  ((List.range' 1 (ns.length - 2)).filter fun s =>
    decide (0 < ns.getD s 0 ∧ ns.getD (s - 1) 0 ≤ 0)).filterMap (keyMaximumFrom ns)

/-- The second difference of the NSDF `ns` at a lag. -/
def curvature (ns : List α) (lag : ℕ) : α :=
  ns.getD (lag - 1) 0 - 2 * ns.getD lag 0 + ns.getD (lag + 1) 0

/-- The height of the vertex of the parabola through the NSDF at a lag and at the lags either
side of it, at most 1, or the NSDF at the lag where the three lie on a line. -/
def peakHeight (ns : List α) (lag : ℕ) : α :=
  if curvature ns lag = 0 then ns.getD lag 0
  else
    min (ns.getD lag 0 - (ns.getD (lag - 1) 0 - ns.getD (lag + 1) 0) ^ 2 / (8 * curvature ns lag))
      1

/-- The distance from a lag to the vertex of that parabola, or zero where the three lie on a
line. -/
def peakOffset (ns : List α) (lag : ℕ) : α :=
  if curvature ns lag = 0 then 0
  else (ns.getD (lag - 1) 0 - ns.getD (lag + 1) 0) / (2 * curvature ns lag)

/-- The highest height of a key maximum, or zero where there is none. -/
def highestKeyHeight (ns : List α) : α :=
  ((keyMaxima ns).map (peakHeight ns)).foldl max 0

/-- The first key maximum whose height is at least 4/5 of the highest, where the highest is at
least 1/100. -/
def pitchLag (ns : List α) : Option ℕ :=
  if highestKeyHeight ns < 1 / 100 then none
  else (keyMaxima ns).find? fun lag => decide (4 / 5 * highestKeyHeight ns ≤ peakHeight ns lag)

/-- The highest height of a key maximum of the NSDF of the series. -/
def periodicity (xs : List α) : α :=
  highestKeyHeight (nsdf xs)

/-- The height of the first key maximum of the NSDF of the series whose height is at least 4/5
of the highest. -/
def signalConfidence (xs : List α) : α :=
  match pitchLag (nsdf xs) with
  | some lag => peakHeight (nsdf xs) lag
  | none => 0

/-- The sample rate over the lag of the first key maximum of the NSDF of the series whose
height is at least 4/5 of the highest, and the offset of its vertex. -/
def mcleodF0 (xs : List α) (sampleRate : α) : α :=
  match pitchLag (nsdf xs) with
  | some lag => sampleRate / ((lag : α) + peakOffset (nsdf xs) lag)
  | none => 0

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

theorem runFrom_cast (ns : List ℚ) (s : ℕ) : runFrom (ns.map (↑) : List ℝ) s = runFrom ns s := by
  unfold runFrom
  simp only [getD_cast, List.length_map, Rat.cast_pos]

theorem keyMaximumFrom_cast (ns : List ℚ) (s : ℕ) :
    keyMaximumFrom (ns.map (↑) : List ℝ) s = keyMaximumFrom ns s := by
  unfold keyMaximumFrom
  rw [runFrom_cast]
  simp only [getD_cast, firstLargest_cast, List.length_map, Rat.cast_lt]

theorem keyMaxima_cast (ns : List ℚ) : keyMaxima (ns.map (↑) : List ℝ) = keyMaxima ns := by
  unfold keyMaxima
  simp only [keyMaximumFrom_cast, getD_cast, List.length_map, Rat.cast_pos, Rat.cast_nonpos]

theorem curvature_cast (ns : List ℚ) (lag : ℕ) :
    curvature (ns.map (↑) : List ℝ) lag = ((curvature ns lag : ℚ) : ℝ) := by
  unfold curvature
  simp only [getD_cast]
  push_cast
  rfl

theorem peakHeight_cast (ns : List ℚ) (lag : ℕ) :
    peakHeight (ns.map (↑) : List ℝ) lag = ((peakHeight ns lag : ℚ) : ℝ) := by
  unfold peakHeight
  rw [curvature_cast]
  simp only [getD_cast, Rat.cast_eq_zero]
  split_ifs
  · rfl
  · push_cast
    rfl

theorem peakOffset_cast (ns : List ℚ) (lag : ℕ) :
    peakOffset (ns.map (↑) : List ℝ) lag = ((peakOffset ns lag : ℚ) : ℝ) := by
  unfold peakOffset
  rw [curvature_cast]
  simp only [getD_cast, Rat.cast_eq_zero]
  split_ifs
  · simp
  · push_cast
    rfl

theorem highestKeyHeight_cast (ns : List ℚ) :
    highestKeyHeight (ns.map (↑) : List ℝ) = ((highestKeyHeight ns : ℚ) : ℝ) := by
  have heights : (keyMaxima (ns.map (↑) : List ℝ)).map (peakHeight (ns.map (↑))) =
      ((keyMaxima ns).map (peakHeight ns)).map ((↑) : ℚ → ℝ) := by
    rw [keyMaxima_cast, List.map_map]
    apply List.map_congr_left
    intro lag _
    exact peakHeight_cast ns lag
  unfold highestKeyHeight
  rw [heights]
  exact_mod_cast foldl_max_cast _ 0

theorem pitchLag_cast (ns : List ℚ) : pitchLag (ns.map (↑) : List ℝ) = pitchLag ns := by
  have below : ((highestKeyHeight ns : ℚ) : ℝ) < 1 / 100 ↔ highestKeyHeight ns < 1 / 100 := by
    rw [show (1 / 100 : ℝ) = ((1 / 100 : ℚ) : ℝ) by push_cast; ring, Rat.cast_lt]
  have taken : ∀ lag, (4 / 5 * ((highestKeyHeight ns : ℚ) : ℝ) ≤ ((peakHeight ns lag : ℚ) : ℝ)) ↔
      (4 / 5 * highestKeyHeight ns ≤ peakHeight ns lag) := by
    intro lag
    rw [show (4 / 5 : ℝ) * ((highestKeyHeight ns : ℚ) : ℝ) = ((4 / 5 * highestKeyHeight ns : ℚ) : ℝ) by
      push_cast; ring, Rat.cast_le]
  unfold pitchLag
  simp only [highestKeyHeight_cast, keyMaxima_cast, peakHeight_cast, below, taken]

theorem periodicity_cast (xs : List ℚ) :
    periodicity (xs.map (↑) : List ℝ) = ((periodicity xs : ℚ) : ℝ) := by
  unfold periodicity
  rw [nsdf_cast, highestKeyHeight_cast]

theorem signalConfidence_cast (xs : List ℚ) :
    signalConfidence (xs.map (↑) : List ℝ) = ((signalConfidence xs : ℚ) : ℝ) := by
  unfold signalConfidence
  rw [nsdf_cast, pitchLag_cast]
  cases pitchLag (nsdf xs) with
  | none => simp
  | some lag => exact peakHeight_cast _ lag

theorem mcleodF0_cast (xs : List ℚ) (sampleRate : ℚ) :
    mcleodF0 (xs.map (↑) : List ℝ) (sampleRate : ℝ) = ((mcleodF0 xs sampleRate : ℚ) : ℝ) := by
  unfold mcleodF0
  rw [nsdf_cast, pitchLag_cast]
  cases pitchLag (nsdf xs) with
  | none => simp
  | some lag =>
    simp only [peakOffset_cast]
    push_cast
    rfl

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

end XtractSpec
