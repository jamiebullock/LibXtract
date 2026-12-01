/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Statistics

/-!
# The bands of a series

The definition in `src/features.json` of `subbands`. A band is a run of the
elements of a series, given by its first element and its count, and the
result has one value for each band: a feature of the elements of the band,
or zero for a band that ends after the series does. The bands of the linear
scale have one width and follow one another, and each band of the octave
scale starts where the one before ends and is as wide as everything before
it. A definition is stated over any type with a zero, so that the feature of
a band may be one over a field or over ℝ.

The library refuses a count of bands of zero, a start that is not an element
of the series, linear bands that are more than the elements from the start,
and octave bands from a start of zero.
-/

namespace XtractSpec

/-- The first element and the count of each of the bands of the linear scale: `bands` bands
from the element `start` of `count` elements, each as wide as the elements from `start` over
the bands, rounded down. -/
def linearBands (count bands start : ℕ) : List (ℕ × ℕ) :=
  (List.range bands).map fun (b : ℕ) =>
    (start + b * ((count - start) / bands), (count - start) / bands)

/-- The first element and the count of each of the bands of the octave scale: band `b` starts
at element `2 ^ b * start` and has as many elements. -/
def octaveBands (bands start : ℕ) : List (ℕ × ℕ) :=
  (List.range bands).map fun (b : ℕ) => (2 ^ b * start, 2 ^ b * start)

/-- For each band, the feature `reduce` of its elements, or zero for a band that ends after
the series does. -/
def subbands {α : Type*} [Zero α] (reduce : List α → α) (xs : List α)
    (layout : List (ℕ × ℕ)) : List α :=
  layout.map fun band =>
    if band.1 + band.2 ≤ xs.length then reduce ((xs.drop band.1).take band.2) else 0

/-- The result has a value for each band. -/
theorem length_subbands {α : Type*} [Zero α] (reduce : List α → α) (xs : List α)
    (layout : List (ℕ × ℕ)) : (subbands reduce xs layout).length = layout.length := by
  simp [subbands]

theorem length_linearBands (count bands start : ℕ) :
    (linearBands count bands start).length = bands := by
  simp [linearBands]

theorem length_octaveBands (bands start : ℕ) : (octaveBands bands start).length = bands := by
  simp [octaveBands]

/-- Every band of the linear scale ends within the series when the start does. -/
theorem linearBands_within {count bands start : ℕ} (h : start ≤ count) :
    ∀ band ∈ linearBands count bands start, band.1 + band.2 ≤ count := by
  intro band hband
  obtain ⟨b, hb, rfl⟩ := List.mem_map.mp hband
  have below : b + 1 ≤ bands := List.mem_range.mp hb
  have fits : (b + 1) * ((count - start) / bands) ≤ count - start :=
    le_trans (Nat.mul_le_mul_right _ below) (Nat.mul_div_le _ _)
  simp only
  rw [Nat.add_mul, Nat.one_mul] at fits
  omega

/-! ## Evaluation over ℚ -/

/-- A feature whose value at rationals is a rational gives the bands of rationals as
rationals. -/
theorem subbands_cast (rational : List ℚ → ℚ) (real : List ℝ → ℝ)
    (same : ∀ qs : List ℚ, real (qs.map (↑)) = ((rational qs : ℚ) : ℝ)) (xs : List ℚ)
    (layout : List (ℕ × ℕ)) :
    subbands real (xs.map (↑) : List ℝ) layout = (subbands rational xs layout).map (↑) := by
  unfold subbands
  rw [List.map_map, List.length_map]
  apply List.map_congr_left
  intro band _
  simp only [Function.comp_apply]
  split_ifs
  · rw [← List.map_drop, ← List.map_take, same]
  · simp

/-- The root mean square of each band of rationals is the square root of the mean of its
squares, a rational, and the zero of a band that ends after the series is the root of zero. -/
theorem subbands_rmsAmplitude_cast (xs : List ℚ) (layout : List (ℕ × ℕ)) :
    subbands rmsAmplitude (xs.map (↑) : List ℝ) layout =
      (subbands meanSquare xs layout).map fun (v : ℚ) => Real.sqrt (v : ℝ) := by
  unfold subbands
  rw [List.map_map, List.length_map]
  apply List.map_congr_left
  intro band _
  simp only [Function.comp_apply]
  split_ifs
  · rw [← List.map_drop, ← List.map_take, rmsAmplitude, meanSquare_cast]
  · simp

/-! ## The level law -/

/-- `level`: unit, for a feature of a band that follows the level, as `mean`, `sum`,
`rms_amplitude` and `highest_value` do. -/
theorem subbands_level (reduce : List ℝ → ℝ) (xs : List ℝ) (layout : List (ℕ × ℕ)) (level : ℝ)
    (follows : ∀ ys : List ℝ, reduce (ys.map (level * ·)) = level * reduce ys) :
    subbands reduce (xs.map (level * ·)) layout = (subbands reduce xs layout).map (level * ·) := by
  unfold subbands
  rw [List.map_map, List.length_map]
  apply List.map_congr_left
  intro band _
  simp only [Function.comp_apply]
  split_ifs
  · rw [← List.map_drop, ← List.map_take, follows]
  · ring

end XtractSpec
