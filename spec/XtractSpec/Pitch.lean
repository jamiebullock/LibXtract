/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Statistics

/-!
# The fundamental frequency of a series and its pitch

The definitions in `src/features.json` of `f0` and `midicent`. For `f0` the
series is limited to 0.8
of its largest magnitude and moved towards zero by 0.3 of it, and the result
is the sample rate over a period: the first lag from 2 at which the sum of
the distances between each value of the first half and the value that lag
after it is below the sum at a lag of 1, and the ratio of the two sums. The
definition is stated over any ordered field: over ℝ it is the specification,
and over ℚ it computes, which gives its value at a series of doubles exactly.
The largest magnitude is found without a search: it is the magnitude of a
value that the magnitude of no value passes, and comparing is what the
kernel checks on a series of rationals.

`midicent` takes a frequency as its argument and no data, and its value is a
whole number of cents that a logarithm to the base 2 places. A certificate
needs no logarithm: the pitch is within half a cent of a whole number when
the power 2400 of the frequency over 440 is between two powers of 2, which
is a comparison of rationals. A theorem is about the exact value of the
definition. The library rounds a sum of its own to the whole number, and a
sum within its rounding of a half comes out a cent away: the generator of
the reference values asserts that the pitch of each frequency it stores is
within 0.4 of a whole number.

A definition is the feature's only where the feature gives a result. `f0` is
zero here when no lag has a sum below the sum at a lag of 1, where the
library gives no result. `midicent` is defined here for every frequency: the
library refuses a frequency below zero, and gives no result at a frequency
of zero or at a pitch below 0 or above 12700.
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

/-! ## The pitch of a frequency -/

/-- The whole number nearest a value, with a half taken away from zero. -/
noncomputable def roundHalfAway (x : ℝ) : ℤ :=
  if 0 ≤ x then ⌊x + 1 / 2⌋ else -⌊-x + 1 / 2⌋

/-- The pitch of a frequency in cents, with 440 Hz at 6900 and 1200 cents to the octave, to the
nearest whole cent. -/
noncomputable def midicent (frequency : ℝ) : ℝ :=
  (roundHalfAway (6900 + 1200 * Real.logb 2 (frequency / 440)) : ℝ)

/-- A value within half of a whole number rounds to it. -/
theorem roundHalfAway_eq {x : ℝ} {m : ℤ} (hlow : (m : ℝ) - 1 / 2 < x) (hhigh : x < (m : ℝ) + 1 / 2) :
    roundHalfAway x = m := by
  unfold roundHalfAway
  split_ifs
  · rw [Int.floor_eq_iff]
    constructor <;> linarith
  · have : ⌊-x + 1 / 2⌋ = -m := by
      rw [Int.floor_eq_iff]
      push_cast
      constructor <;> linarith
    rw [this, neg_neg]

/-- The logarithm to the base 2 of a positive value is below a fraction when the power of the
value by the denominator is below the power of 2 by the numerator. The numerator is the
difference of two counts of doublings. -/
theorem logb_two_lt_of_pow {x : ℝ} (hx : 0 < x) {p : ℤ} {q a b : ℕ} (hq : 0 < q)
    (hp : (b : ℤ) - a = p) (h : x ^ q * 2 ^ a < 2 ^ b) : Real.logb 2 x < (p : ℝ) / q := by
  have hq' : (0 : ℝ) < q := by exact_mod_cast hq
  have logs : Real.logb 2 (x ^ q * 2 ^ a) < Real.logb 2 (2 ^ b) :=
    Real.logb_lt_logb (by norm_num) (by positivity) h
  rw [Real.logb_mul (by positivity) (by positivity), Real.logb_pow, Real.logb_pow, Real.logb_pow,
    Real.logb_self_eq_one (by norm_num)] at logs
  rw [lt_div_iff₀ hq']
  have : (p : ℝ) = (b : ℝ) - a := by
    rw [← hp]
    push_cast
    ring
  rw [this]
  linarith

/-- The logarithm to the base 2 of a positive value is above a fraction when the power of the
value by the denominator is above the power of 2 by the numerator. -/
theorem lt_logb_two_of_pow {x : ℝ} (hx : 0 < x) {p : ℤ} {q a b : ℕ} (hq : 0 < q)
    (hp : (b : ℤ) - a = p) (h : 2 ^ b < x ^ q * 2 ^ a) : (p : ℝ) / q < Real.logb 2 x := by
  have hq' : (0 : ℝ) < q := by exact_mod_cast hq
  have logs : Real.logb 2 (2 ^ b) < Real.logb 2 (x ^ q * 2 ^ a) :=
    Real.logb_lt_logb (by norm_num) (by positivity) h
  rw [Real.logb_mul (by positivity) (by positivity), Real.logb_pow, Real.logb_pow, Real.logb_pow,
    Real.logb_self_eq_one (by norm_num)] at logs
  rw [div_lt_iff₀ hq']
  have : (p : ℝ) = (b : ℝ) - a := by
    rw [← hp]
    push_cast
    ring
  rw [this]
  linarith

/-- The pitch of a rational frequency is the whole number of cents `m` when the power 2400 of
the frequency over 440 is between the powers of 2 that half a cent either side of `m` gives.
Each power of 2 is given as two counts of doublings, one on each side of the comparison. -/
theorem midicent_eq_of_rat {f : ℚ} {m : ℤ} {q a b c d : ℕ} (hq : q = 2400) (hf : 0 < f)
    (hupper : (b : ℤ) - a = 2 * (m - 6900) + 1) (hlower : (d : ℤ) - c = 2 * (m - 6900) - 1)
    (hlt : (f / 440) ^ q * 2 ^ a < 2 ^ b) (hgt : 2 ^ d < (f / 440) ^ q * 2 ^ c) :
    midicent (f : ℝ) = ((m : ℚ) : ℝ) := by
  have hx : (0 : ℝ) < (f : ℝ) / 440 := by
    have : (0 : ℝ) < f := by exact_mod_cast hf
    positivity
  have hlt' : ((f : ℝ) / 440) ^ q * 2 ^ a < 2 ^ b := by exact_mod_cast hlt
  have hgt' : (2 : ℝ) ^ d < ((f : ℝ) / 440) ^ q * 2 ^ c := by exact_mod_cast hgt
  have positive : 0 < q := by omega
  have upper := logb_two_lt_of_pow hx positive hupper hlt'
  have lower := lt_logb_two_of_pow hx positive hlower hgt'
  have count : (q : ℝ) = 2400 := by
    rw [hq]
    norm_num
  rw [count] at upper lower
  push_cast at upper lower
  unfold midicent
  rw [roundHalfAway_eq (m := m)]
  · push_cast
    rfl
  · linarith
  · linarith

/-- A frequency of 440 Hz is at 6900 cents. -/
theorem midicent_reference : midicent 440 = 6900 := by
  unfold midicent
  rw [div_self (by norm_num), Real.logb_one, mul_zero, add_zero,
    roundHalfAway_eq (m := 6900) (by norm_num) (by norm_num)]
  norm_num

end XtractSpec
