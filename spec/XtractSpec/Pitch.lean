/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Statistics

/-!
# The fundamental frequency of a series

The definition in `src/features.json` of `f0`. The series is limited to 0.8
of its largest magnitude and moved towards zero by 0.3 of it, and the result
is the sample rate over a period: the first lag from 2 at which the sum of
the distances between each value of the first half and the value that lag
after it is below the sum at a lag of 1, and the ratio of the two sums. The
definition is stated over any ordered field: over ℝ it is the specification,
and over ℚ it computes, which gives its value at a series of doubles exactly.
The largest magnitude is found without a search: it is the magnitude of a
value that the magnitude of no value passes, and comparing is what the
kernel checks on a series of rationals.

A definition is the feature's only where the feature gives a result. `f0` is
zero here when no lag has a sum below the sum at a lag of 1, where the
library gives no result.
-/

namespace XtractSpec

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The value limited to the range from `-limit` to `limit`. -/
def peakClipped (limit x : α) : α :=
  min (max x (-limit)) limit

/-- The value moved towards zero by `width`, or zero for a value within `width` of zero. -/
def centreClipped (width y : α) : α :=
  (SignType.sign y : α) * max (|y| - width) 0

/-- Each value limited to 0.8 of the largest magnitude given, `c`, and then moved towards zero
by 0.3 of it. -/
def clipped (c : α) (xs : List α) : List α :=
  xs.map fun x => centreClipped (3 / 10 * c) (peakClipped (4 / 5 * c) x)

/-- The sum of the distances between each value of the first half and the value `lag` after
it. -/
def halfDifference (zs : List α) (lag : ℕ) : α :=
  (((zs.take (zs.length / 2)).zip (zs.drop lag)).map fun pair => |pair.1 - pair.2|).sum

/-- The first lag, from 2 to the last below half the count of the values, at which the sum of
the distances is below the sum at a lag of 1. -/
def firstLagBelow (zs : List α) : Option ℕ :=
  (List.range' 2 (zs.length / 2 - 2)).find? fun (lag : ℕ) =>
    decide (halfDifference zs lag < halfDifference zs 1)

/-- The sample rate over the period: the first lag whose sum is below the sum at a lag of 1,
and the ratio of the two sums. -/
def periodFrequency (zs : List α) (sampleRate : α) : α :=
  match firstLagBelow zs with
  | some lag => sampleRate / ((lag : α) + halfDifference zs lag / halfDifference zs 1)
  | none => 0

/-- The largest of the magnitudes of the values. -/
def largestMagnitude (xs : List α) : α :=
  highestValue (xs.map fun x => |x|)

/-- The frequency of the period of the series clipped about its largest magnitude. -/
def f0 (xs : List α) (sampleRate : α) : α :=
  periodFrequency (clipped (largestMagnitude xs) xs) sampleRate

end Ordered

/-! ## Evaluation over ℚ -/

theorem sign_cast (q : ℚ) : ((SignType.sign (q : ℝ) : SignType) : ℝ) = ((SignType.sign q : ℚ) : ℝ) := by
  rcases lt_trichotomy q 0 with h | h | h
  · have hr : (q : ℝ) < 0 := by exact_mod_cast h
    simp [sign_neg h, sign_neg hr]
  · subst h
    simp
  · have hr : (0 : ℝ) < q := by exact_mod_cast h
    simp [sign_pos h, sign_pos hr]

theorem clipped_cast (c : ℚ) (xs : List ℚ) :
    clipped (c : ℝ) (xs.map (↑) : List ℝ) = (clipped c xs).map (↑) := by
  unfold clipped
  rw [List.map_map, List.map_map]
  apply List.map_congr_left
  intro x _
  simp only [Function.comp_apply, centreClipped, peakClipped]
  have limited : min (max (x : ℝ) (-(4 / 5 * (c : ℝ)))) (4 / 5 * (c : ℝ)) =
      ((min (max x (-(4 / 5 * c))) (4 / 5 * c) : ℚ) : ℝ) := by
    push_cast
    rfl
  rw [limited, sign_cast]
  push_cast
  rfl

theorem halfDifference_cast (zs : List ℚ) (lag : ℕ) :
    halfDifference (zs.map (↑) : List ℝ) lag = ((halfDifference zs lag : ℚ) : ℝ) := by
  unfold halfDifference
  rw [List.length_map, ← List.map_take, ← List.map_drop, List.zip_map, List.map_map]
  simp [Function.comp_def]

theorem firstLagBelow_cast (zs : List ℚ) :
    firstLagBelow (zs.map (↑) : List ℝ) = firstLagBelow zs := by
  unfold firstLagBelow
  rw [List.length_map]
  congr 1
  funext lag
  rw [halfDifference_cast, halfDifference_cast]
  simp

theorem periodFrequency_cast (zs : List ℚ) (sampleRate : ℚ) :
    periodFrequency (zs.map (↑) : List ℝ) (sampleRate : ℝ) =
      ((periodFrequency zs sampleRate : ℚ) : ℝ) := by
  unfold periodFrequency
  rw [firstLagBelow_cast]
  cases firstLagBelow zs with
  | none => simp
  | some lag => simp [halfDifference_cast]

/-- The largest magnitude is a magnitude of the series that no magnitude passes. -/
theorem largestMagnitude_eq_of_rat {qs : List ℚ} {c : ℚ} (hmem : c ∈ qs.map fun q => |q|)
    (hub : ∀ q ∈ qs, |q| ≤ c) : largestMagnitude (qs.map (↑) : List ℝ) = (c : ℝ) := by
  unfold largestMagnitude
  have magnitudes : ((qs.map (↑) : List ℝ).map fun x => |x|) = ((qs.map fun q => |q|).map (↑) : List ℝ) := by
    rw [List.map_map, List.map_map]
    apply List.map_congr_left
    intro q _
    simp
  rw [magnitudes]
  apply highestValue_eq_of_rat hmem
  intro y hy
  obtain ⟨q, hq, rfl⟩ := List.mem_map.mp hy
  exact hub q hq

/-- The value at a series of rationals whose largest magnitude is given: the rational that the
definition gives for the series clipped about that magnitude. -/
theorem f0_eq_of_rat {qs : List ℚ} {c : ℚ} (sampleRate : ℚ) (hmem : c ∈ qs.map fun q => |q|)
    (hub : ∀ q ∈ qs, |q| ≤ c) :
    f0 (qs.map (↑) : List ℝ) (sampleRate : ℝ) =
      ((periodFrequency (clipped c qs) sampleRate : ℚ) : ℝ) := by
  unfold f0
  rw [largestMagnitude_eq_of_rat hmem hub, clipped_cast, periodFrequency_cast]

end XtractSpec
