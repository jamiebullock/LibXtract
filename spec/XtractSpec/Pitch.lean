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

/-!
## The search of the lags over natural numbers

The sums of the distances of a series of rationals at every lag are sums of rationals. Where no
lag has a sum below the sum at a lag of 1, the kernel has to compute them all, and it adds
natural numbers many times faster: a theorem about such a series states each value as a natural
number less a shift, over a scale, and the kernel searches the numbers.
-/

/-- The sum of the distances between the numbers of two lists at each place, added to `sum`. -/
def distanceSum : List ℕ → List ℕ → ℕ → ℕ
  | a :: as, b :: bs, sum => distanceSum as bs (sum + ((a - b) + (b - a)))
  | _, _, sum => sum

/-- Whether the sum of the distances between `first` and each of `lags` lists is at least
`atOne`: the lists are `tail` and what follows each number of it in turn. -/
def noLagBelow (first : List ℕ) (atOne : ℕ) : ℕ → List ℕ → Bool
  | 0, _ => true
  | lags + 1, tail =>
    !(decide (distanceSum first tail 0 < atOne)) && noLagBelow first atOne lags tail.tail

theorem distanceSum_eq (as : List ℕ) : ∀ (bs : List ℕ) (sum : ℕ),
    distanceSum as bs sum = sum + ((as.zip bs).map fun p => p.1 - p.2 + (p.2 - p.1)).sum := by
  induction as with
  | nil => intro bs sum; simp [distanceSum]
  | cons a as ih =>
    intro bs sum
    cases bs with
    | nil => simp [distanceSum]
    | cons b bs =>
      rw [distanceSum, ih]
      simp [add_assoc]

theorem not_lt_of_noLagBelow {first : List ℕ} {atOne : ℕ} : ∀ {lags : ℕ} {tail : List ℕ},
    noLagBelow first atOne lags tail = true → ∀ j < lags,
      ¬distanceSum first (tail.drop j) 0 < atOne := by
  intro lags
  induction lags with
  | zero => intro _ _ j hj; omega
  | succ lags ih =>
    intro tail h j hj
    rw [noLagBelow, Bool.and_eq_true, Bool.not_eq_true', decide_eq_false_iff_not] at h
    cases j with
    | zero => simpa using h.1
    | succ j =>
      have rest := ih h.2 j (by omega)
      rwa [List.drop_tail] at rest

theorem cast_distance (a b : ℕ) : ((a - b + (b - a) : ℕ) : ℚ) = |(a : ℚ) - (b : ℚ)| := by
  rcases le_total a b with hab | hab
  · rw [Nat.sub_eq_zero_of_le hab, zero_add, Nat.cast_sub hab,
      abs_of_nonpos (sub_nonpos.mpr (by exact_mod_cast hab))]
    ring
  · rw [Nat.sub_eq_zero_of_le hab, add_zero, Nat.cast_sub hab,
      abs_of_nonneg (sub_nonneg.mpr (by exact_mod_cast hab))]

/-- The sum of the distances at a lag of a series of natural numbers less `shift`, over
`scale`: the sum of the distances of the numbers, over the scale. -/
theorem halfDifference_of_nat (ws : List ℕ) (shift : ℕ) {scale : ℕ} (hscale : 0 < scale)
    (lag : ℕ) :
    halfDifference (ws.map fun w : ℕ => ((w : ℚ) - shift) / scale) lag =
      ((distanceSum (ws.take (ws.length / 2)) (ws.drop lag) 0 : ℕ) : ℚ) / scale := by
  have positive : (0 : ℚ) < scale := by exact_mod_cast hscale
  unfold halfDifference
  rw [List.length_map, ← List.map_take, ← List.map_drop, List.zip_map, List.map_map,
    distanceSum_eq, zero_add, Nat.cast_list_sum, List.map_map, div_eq_mul_inv,
    ← List.sum_map_mul_right]
  congr 1
  apply List.map_congr_left
  intro pair _
  simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd]
  rw [cast_distance, ← sub_div, abs_div, abs_of_pos positive, div_eq_mul_inv]
  congr 2
  ring

/-- No lag has a sum below the sum at a lag of 1 where the values are natural numbers less
`shift`, over `scale`, and the search of those numbers finds none. -/
theorem firstLagBelow_eq_none_of_nat {zs : List ℚ} {ws : List ℕ} {shift scale atOne : ℕ}
    (hscale : 0 < scale) (hz : zs = ws.map fun w : ℕ => ((w : ℚ) - shift) / scale)
    (hone : distanceSum (ws.take (ws.length / 2)) (ws.drop 1) 0 = atOne)
    (h : noLagBelow (ws.take (ws.length / 2)) atOne (ws.length / 2 - 2) (ws.drop 2) = true) :
    firstLagBelow zs = none := by
  have positive : (0 : ℚ) < scale := by exact_mod_cast hscale
  subst hz
  unfold firstLagBelow
  rw [List.find?_eq_none]
  intro lag hlag
  rw [List.length_map, List.mem_range'_1] at hlag
  have none := not_lt_of_noLagBelow h (lag - 2) (by omega)
  rw [List.drop_drop, show 2 + (lag - 2) = lag by omega] at none
  rw [halfDifference_of_nat ws shift hscale, halfDifference_of_nat ws shift hscale, hone,
    decide_eq_true_eq, div_lt_div_iff_of_pos_right positive, Nat.cast_lt]
  exact none

/-!
## The level law

`f0` takes no `invariance` in `src/features.json` other than the level, which leaves a
frequency unchanged. `midicent` takes a frequency and no data, which the level does not
reach, so it has no theorem for its level law.
-/

theorem peakClipped_scale (limit x : ℝ) {level : ℝ} (h : 0 < level) :
    peakClipped (level * limit) (level * x) = level * peakClipped limit x := by
  unfold peakClipped
  rw [← mul_neg, ← mul_max_of_nonneg _ _ h.le, ← mul_min_of_nonneg _ _ h.le]

theorem centreClipped_scale (width y : ℝ) {level : ℝ} (h : 0 < level) :
    centreClipped (level * width) (level * y) = level * centreClipped width y := by
  have signs : ((SignType.sign (level * y) : SignType) : ℝ) = SignType.sign y := by
    rw [sign_mul, sign_pos h, one_mul]
  have kept : max (|level * y| - level * width) 0 = level * max (|y| - width) 0 := by
    rw [abs_mul, abs_of_pos h, ← mul_sub]
    rcases le_total (|y| - width) 0 with hw | hw
    · rw [max_eq_right hw, max_eq_right (mul_nonpos_of_nonneg_of_nonpos h.le hw), mul_zero]
    · rw [max_eq_left hw, max_eq_left (mul_nonneg h.le hw)]
  unfold centreClipped
  rw [signs, kept]
  ring

theorem largestMagnitude_scale (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    largestMagnitude (xs.map (level * ·)) = level * largestMagnitude xs := by
  unfold largestMagnitude
  have magnitudes : ((xs.map (level * ·)).map fun x => |x|) = (xs.map fun x => |x|).map (level * ·) := by
    rw [List.map_map, List.map_map]
    apply List.map_congr_left
    intro x _
    simp [abs_mul, abs_of_pos h]
  rw [magnitudes, highestValue_scale _ h.le]

theorem clipped_scale (c : ℝ) (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    clipped (level * c) (xs.map (level * ·)) = (clipped c xs).map (level * ·) := by
  unfold clipped
  rw [List.map_map, List.map_map]
  apply List.map_congr_left
  intro x _
  simp only [Function.comp_apply]
  rw [mul_left_comm (4 / 5), mul_left_comm (3 / 10), peakClipped_scale _ _ h, centreClipped_scale _ _ h]

theorem halfDifference_scale (zs : List ℝ) {level : ℝ} (h : 0 < level) (lag : ℕ) :
    halfDifference (zs.map (level * ·)) lag = level * halfDifference zs lag := by
  unfold halfDifference
  rw [List.length_map, ← List.map_take, ← List.map_drop, List.zip_map, List.map_map,
    ← List.sum_map_mul_left]
  congr 1
  apply List.map_congr_left
  intro pair _
  simp only [Function.comp_apply, Prod.map]
  rw [← mul_sub, abs_mul, abs_of_pos h]

theorem firstLagBelow_scale (zs : List ℝ) {level : ℝ} (h : 0 < level) :
    firstLagBelow (zs.map (level * ·)) = firstLagBelow zs := by
  unfold firstLagBelow
  rw [List.length_map]
  congr 1
  funext lag
  rw [halfDifference_scale zs h, halfDifference_scale zs h]
  simp only [mul_lt_mul_iff_of_pos_left h]

theorem periodFrequency_scale (zs : List ℝ) (sampleRate : ℝ) {level : ℝ} (h : 0 < level) :
    periodFrequency (zs.map (level * ·)) sampleRate = periodFrequency zs sampleRate := by
  unfold periodFrequency
  rw [firstLagBelow_scale zs h]
  cases firstLagBelow zs with
  | none => rfl
  | some lag =>
    simp only
    rw [halfDifference_scale zs h, halfDifference_scale zs h, mul_div_mul_left _ _ h.ne']

/-- The period of the series times a level above zero is the period of the series. -/
theorem f0_scale (xs : List ℝ) (sampleRate : ℝ) {level : ℝ} (h : 0 < level) :
    f0 (xs.map (level * ·)) sampleRate = f0 xs sampleRate := by
  unfold f0
  rw [largestMagnitude_scale xs h, clipped_scale _ xs h, periodFrequency_scale _ _ h]

/-- `level`: unit. -/
theorem f0_level (xs : List ℝ) (sampleRate : ℝ) {level : ℝ} (h : 0 < level) :
    f0 (xs.map (level * ·)) sampleRate = f0 xs sampleRate :=
  f0_scale xs sampleRate h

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
