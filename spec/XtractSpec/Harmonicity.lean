/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.SpectralMoments
import XtractSpec.Statistics

/-!
# Partials against a fundamental

The definitions in `src/features.json` of `spectral_inharmonicity` and
`noisiness`. The data is the amplitudes of the peaks of a spectrum, then the
frequencies of the same peaks, which `bins` pairs. The harmonic nearest a
frequency has the number `⌊f / f₀ + 1/2⌋`: a frequency half way between two
harmonics goes to the upper one, as it does in the library. A definition is
stated over an ordered field with a floor: over ℝ it is the specification,
and over ℚ it computes, which gives its value at peaks that are doubles
exactly.

A harmonic takes one of the peaks that have its number. For
`spectralInharmonicity` that is the peak with the largest squared amplitude,
and the nearest to the harmonic of those that are as large.

A definition is the feature's only where the feature gives a result. Lean's
division by zero is zero, so `spectralInharmonicity` is zero here at a
fundamental of zero, and when the amplitudes of the peaks whose harmonic
number is at least 1 are all zero. The library gives no result in either
case, and refuses a fundamental below zero. A peak is a bin that is not
empty: `noisiness` passes over a bin whose frequency is below zero, and
such a bin has a harmonic number below 1 at any fundamental above zero. `noisiness` is zero here when the
coefficients of the peaks sum to zero, where the library gives no result.
For either feature the library refuses frequencies that fall.
-/

namespace XtractSpec

section Floor

variable {α : Type*} [Field α] [LinearOrder α] [FloorRing α]

/-- The number of the harmonic of the fundamental that is nearest the frequency, the upper one
of two that are as near. -/
def harmonicNumber (fundamental frequency : α) : ℤ :=
  ⌊frequency / fundamental + 1 / 2⌋

/-- The peaks whose harmonic number is at least 1. -/
def partials (xs : List α) (fundamental : α) : List (α × α) :=
  (bins xs).filter fun peak => decide (1 ≤ harmonicNumber fundamental peak.2)

/-- The distance of a frequency from its harmonic. -/
def harmonicDistance (fundamental frequency : α) : α :=
  |frequency - (harmonicNumber fundamental frequency : α) * fundamental|

/-- Of the partial that a harmonic has taken and another of its partials, the one with the
larger squared amplitude, and the nearer to the harmonic of two that are as large. -/
def largerPartial (fundamental : α) (taken peak : α × α) : α × α :=
  if taken.1 ^ 2 < peak.1 ^ 2 ∨ (taken.1 ^ 2 = peak.1 ^ 2 ∧
      harmonicDistance fundamental peak.2 < harmonicDistance fundamental taken.2) then peak
  else taken

/-- The partials whose harmonic number is the one given. -/
def partialsAt (xs : List α) (fundamental : α) (number : ℤ) : List (α × α) :=
  (partials xs fundamental).filter fun peak => decide (harmonicNumber fundamental peak.2 = number)

/-- The partial that the harmonic of the number given takes: the one with the largest squared
amplitude, and the nearest to the harmonic of those that are as large. A harmonic whose
partials all have an amplitude of zero takes a partial of zero at 0 Hz, which adds nothing to a
sum. -/
def harmonicPartial (xs : List α) (fundamental : α) (number : ℤ) : α × α :=
  (partialsAt xs fundamental number).foldl (largerPartial fundamental) (0, 0)

/-- The harmonic numbers of the partials, each once. -/
def partialNumbers (xs : List α) (fundamental : α) : List ℤ :=
  ((partials xs fundamental).map fun peak => harmonicNumber fundamental peak.2).dedup

/-- The partial that each harmonic takes. -/
def harmonicPartials (xs : List α) (fundamental : α) : List (α × α) :=
  (partialNumbers xs fundamental).map (harmonicPartial xs fundamental)

/-- Twice the sum, over the partials that the harmonics take, of the distance of each
frequency from its harmonic times the square of its amplitude, over the fundamental given
times the sum of the squares of the amplitudes. -/
def spectralInharmonicity (xs : List α) (fundamental : α) : α :=
  2 / fundamental *
    (((harmonicPartials xs fundamental).map fun peak =>
        harmonicDistance fundamental peak.2 * peak.1 ^ 2).sum /
      ((harmonicPartials xs fundamental).map fun peak => peak.1 ^ 2).sum)

/-- Whether the peak is at a harmonic: its harmonic number is at least 1, and the ratio of its
frequency to the fundamental is within the threshold of that number. -/
def isHarmonic (fundamental threshold : α) (peak : α × α) : Bool :=
  decide (1 ≤ harmonicNumber fundamental peak.2) &&
    decide (|peak.2 / fundamental - (harmonicNumber fundamental peak.2 : α)| ≤ threshold)

/-- The peaks that are at a harmonic. -/
def harmonicPeaks (xs : List α) (fundamental threshold : α) : List (α × α) :=
  (presentBins xs).filter (isHarmonic fundamental threshold)

/-- The largest coefficient among the peaks at the harmonic of the number given. -/
def keptCoefficient (xs : List α) (fundamental threshold : α) (number : ℤ) : α :=
  highestValue (((harmonicPeaks xs fundamental threshold).filter fun peak =>
    decide (harmonicNumber fundamental peak.2 = number)).map Prod.fst)

/-- The harmonic numbers of the peaks at a harmonic, each once. -/
def harmonicNumbers (xs : List α) (fundamental threshold : α) : List ℤ :=
  ((harmonicPeaks xs fundamental threshold).map fun peak => harmonicNumber fundamental peak.2).dedup

/-- The sum of the coefficients of the peaks, less the largest coefficient at each harmonic,
over the sum of the coefficients of the peaks. -/
def noisiness (xs : List α) (fundamental threshold : α) : α :=
  (((presentBins xs).map Prod.fst).sum -
      ((harmonicNumbers xs fundamental threshold).map
        (keptCoefficient xs fundamental threshold)).sum) /
    ((presentBins xs).map Prod.fst).sum

end Floor

/-! ## Evaluation over ℚ -/

theorem harmonicNumber_cast (fundamental frequency : ℚ) :
    harmonicNumber (fundamental : ℝ) (frequency : ℝ) = harmonicNumber fundamental frequency := by
  unfold harmonicNumber
  rw [← Rat.floor_cast (α := ℝ)]
  push_cast
  rfl

theorem partials_cast (xs : List ℚ) (fundamental : ℚ) :
    partials (xs.map (↑) : List ℝ) (fundamental : ℝ) =
      (partials xs fundamental).map (Prod.map (↑) (↑)) := by
  unfold partials
  rw [bins_map, List.filter_map]
  congr 1
  apply List.filter_congr
  intro peak _
  simp [harmonicNumber_cast]

theorem harmonicDistance_cast (fundamental frequency : ℚ) :
    harmonicDistance (fundamental : ℝ) (frequency : ℝ) =
      ((harmonicDistance fundamental frequency : ℚ) : ℝ) := by
  simp [harmonicDistance, harmonicNumber_cast]

theorem largerPartial_cast (fundamental : ℚ) (taken peak : ℚ × ℚ) :
    largerPartial (fundamental : ℝ) (Prod.map (↑) (↑) taken) (Prod.map (↑) (↑) peak) =
      Prod.map (↑) (↑) (largerPartial fundamental taken peak) := by
  have same : ((taken.1 : ℝ) ^ 2 < (peak.1 : ℝ) ^ 2 ∨ ((taken.1 : ℝ) ^ 2 = (peak.1 : ℝ) ^ 2 ∧
      harmonicDistance (fundamental : ℝ) (peak.2 : ℝ) <
        harmonicDistance (fundamental : ℝ) (taken.2 : ℝ))) ↔
      (taken.1 ^ 2 < peak.1 ^ 2 ∨ (taken.1 ^ 2 = peak.1 ^ 2 ∧
        harmonicDistance fundamental peak.2 < harmonicDistance fundamental taken.2)) := by
    rw [harmonicDistance_cast, harmonicDistance_cast]
    exact_mod_cast Iff.rfl
  unfold largerPartial
  simp only [Prod.map_fst, Prod.map_snd]
  by_cases larger : taken.1 ^ 2 < peak.1 ^ 2 ∨ (taken.1 ^ 2 = peak.1 ^ 2 ∧
      harmonicDistance fundamental peak.2 < harmonicDistance fundamental taken.2)
  · rw [ite_eq_left larger, ite_eq_left (same.mpr larger)]
  · rw [ite_eq_right larger, ite_eq_right fun real => larger (same.mp real)]

theorem foldl_largerPartial_cast (fundamental : ℚ) (peaks : List (ℚ × ℚ)) (taken : ℚ × ℚ) :
    (peaks.map (Prod.map (↑) (↑) : ℚ × ℚ → ℝ × ℝ)).foldl (largerPartial (fundamental : ℝ))
        (Prod.map (↑) (↑) taken) =
      Prod.map (↑) (↑) (peaks.foldl (largerPartial fundamental) taken) := by
  induction peaks generalizing taken with
  | nil => rfl
  | cons peak rest ih =>
    rw [List.map_cons, List.foldl_cons, List.foldl_cons, largerPartial_cast]
    exact ih _

theorem partialsAt_cast (xs : List ℚ) (fundamental : ℚ) (number : ℤ) :
    partialsAt (xs.map (↑) : List ℝ) (fundamental : ℝ) number =
      (partialsAt xs fundamental number).map (Prod.map (↑) (↑)) := by
  unfold partialsAt
  rw [partials_cast, List.filter_map]
  congr 1
  apply List.filter_congr
  intro peak _
  simp [harmonicNumber_cast]

theorem harmonicPartial_cast (xs : List ℚ) (fundamental : ℚ) (number : ℤ) :
    harmonicPartial (xs.map (↑) : List ℝ) (fundamental : ℝ) number =
      Prod.map (↑) (↑) (harmonicPartial xs fundamental number) := by
  unfold harmonicPartial
  rw [partialsAt_cast, ← foldl_largerPartial_cast]
  simp

theorem partialNumbers_cast (xs : List ℚ) (fundamental : ℚ) :
    partialNumbers (xs.map (↑) : List ℝ) (fundamental : ℝ) = partialNumbers xs fundamental := by
  unfold partialNumbers
  rw [partials_cast, List.map_map]
  congr 2
  funext peak
  simp [harmonicNumber_cast]

theorem harmonicPartials_cast (xs : List ℚ) (fundamental : ℚ) :
    harmonicPartials (xs.map (↑) : List ℝ) (fundamental : ℝ) =
      (harmonicPartials xs fundamental).map (Prod.map (↑) (↑)) := by
  unfold harmonicPartials
  rw [partialNumbers_cast, List.map_map]
  apply List.map_congr_left
  intro number _
  exact harmonicPartial_cast xs fundamental number

theorem spectralInharmonicity_cast (xs : List ℚ) (fundamental : ℚ) :
    spectralInharmonicity (xs.map (↑) : List ℝ) (fundamental : ℝ) =
      ((spectralInharmonicity xs fundamental : ℚ) : ℝ) := by
  unfold spectralInharmonicity
  rw [harmonicPartials_cast]
  simp [List.map_map, Function.comp_def, harmonicDistance, harmonicNumber_cast]

theorem isHarmonic_cast (fundamental threshold : ℚ) (peak : ℚ × ℚ) :
    isHarmonic (fundamental : ℝ) (threshold : ℝ) (Prod.map (↑) (↑) peak) =
      isHarmonic fundamental threshold peak := by
  have near : (|(peak.2 : ℝ) / (fundamental : ℝ) - ((harmonicNumber fundamental peak.2 : ℤ) : ℝ)| ≤
      (threshold : ℝ)) ↔ (|peak.2 / fundamental - ((harmonicNumber fundamental peak.2 : ℤ) : ℚ)| ≤
      threshold) := by
    exact_mod_cast Iff.rfl
  simp only [isHarmonic, Prod.map_snd, harmonicNumber_cast, near]

theorem harmonicPeaks_cast (xs : List ℚ) (fundamental threshold : ℚ) :
    harmonicPeaks (xs.map (↑) : List ℝ) (fundamental : ℝ) (threshold : ℝ) =
      (harmonicPeaks xs fundamental threshold).map (Prod.map (↑) (↑)) := by
  unfold harmonicPeaks
  rw [presentBins_cast, List.filter_map]
  congr 1
  apply List.filter_congr
  intro peak _
  exact isHarmonic_cast fundamental threshold peak

theorem keptCoefficient_cast (xs : List ℚ) (fundamental threshold : ℚ) (number : ℤ) :
    keptCoefficient (xs.map (↑) : List ℝ) (fundamental : ℝ) (threshold : ℝ) number =
      ((keptCoefficient xs fundamental threshold number : ℚ) : ℝ) := by
  unfold keptCoefficient
  rw [harmonicPeaks_cast, List.filter_map, List.map_map, ← highestValue_cast, List.map_map]
  congr 1
  have same : (fun peak : ℚ × ℚ => decide (harmonicNumber (fundamental : ℝ) (Prod.map (↑) (↑) peak : ℝ × ℝ).2 = number)) =
      fun peak => decide (harmonicNumber fundamental peak.2 = number) := by
    funext peak
    simp [harmonicNumber_cast]
  simp only [Function.comp_def, same]
  rfl

theorem harmonicNumbers_cast (xs : List ℚ) (fundamental threshold : ℚ) :
    harmonicNumbers (xs.map (↑) : List ℝ) (fundamental : ℝ) (threshold : ℝ) =
      harmonicNumbers xs fundamental threshold := by
  unfold harmonicNumbers
  rw [harmonicPeaks_cast, List.map_map]
  congr 2
  funext peak
  simp [harmonicNumber_cast]

theorem noisiness_cast (xs : List ℚ) (fundamental threshold : ℚ) :
    noisiness (xs.map (↑) : List ℝ) (fundamental : ℝ) (threshold : ℝ) =
      ((noisiness xs fundamental threshold : ℚ) : ℝ) := by
  have kept : (harmonicNumbers xs fundamental threshold).map
      (keptCoefficient (xs.map (↑) : List ℝ) (fundamental : ℝ) (threshold : ℝ)) =
      ((harmonicNumbers xs fundamental threshold).map
        (keptCoefficient xs fundamental threshold)).map (↑) := by
    rw [List.map_map]
    apply List.map_congr_left
    intro number _
    exact keptCoefficient_cast xs fundamental threshold number
  unfold noisiness
  rw [harmonicNumbers_cast, kept, presentBins_cast]
  simp [List.map_map, Function.comp_def]

/-!
## The level law

The level of the data moves the coefficients of the peaks and leaves their frequencies.
-/

theorem partials_scale (xs : List ℝ) (fundamental level : ℝ) :
    partials (amplitudesTimes level xs) fundamental =
      (partials xs fundamental).map (Prod.map (level * ·) id) := by
  unfold partials
  rw [bins_amplitudesTimes, List.filter_map]
  rfl

theorem largerPartial_scale (fundamental : ℝ) {level : ℝ} (h : 0 < level) (taken peak : ℝ × ℝ) :
    largerPartial fundamental (Prod.map (level * ·) id taken) (Prod.map (level * ·) id peak) =
      Prod.map (level * ·) id (largerPartial fundamental taken peak) := by
  have positive : 0 < level ^ 2 := pow_pos h 2
  have squared : ∀ a : ℝ, (level * a) ^ 2 = level ^ 2 * a ^ 2 := fun a => by ring
  have below : ∀ a b : ℝ, level ^ 2 * a < level ^ 2 * b ↔ a < b := fun a b =>
    ⟨fun scaled => lt_of_mul_lt_mul_left scaled positive.le,
      fun plain => mul_lt_mul_of_pos_left plain positive⟩
  have same : ((level * taken.1) ^ 2 < (level * peak.1) ^ 2 ∨
      ((level * taken.1) ^ 2 = (level * peak.1) ^ 2 ∧
        harmonicDistance fundamental peak.2 < harmonicDistance fundamental taken.2)) ↔
      (taken.1 ^ 2 < peak.1 ^ 2 ∨ (taken.1 ^ 2 = peak.1 ^ 2 ∧
        harmonicDistance fundamental peak.2 < harmonicDistance fundamental taken.2)) := by
    rw [squared, squared, below, mul_right_inj' positive.ne']
  unfold largerPartial
  simp only [Prod.map_fst, Prod.map_snd, id_eq]
  by_cases larger : taken.1 ^ 2 < peak.1 ^ 2 ∨ (taken.1 ^ 2 = peak.1 ^ 2 ∧
      harmonicDistance fundamental peak.2 < harmonicDistance fundamental taken.2)
  · rw [ite_eq_left larger, ite_eq_left (same.mpr larger)]
  · rw [ite_eq_right larger, ite_eq_right fun scaled => larger (same.mp scaled)]

theorem foldl_largerPartial_scale (fundamental : ℝ) {level : ℝ} (h : 0 < level)
    (peaks : List (ℝ × ℝ)) (taken : ℝ × ℝ) :
    (peaks.map (Prod.map (level * ·) id)).foldl (largerPartial fundamental)
        (Prod.map (level * ·) id taken) =
      Prod.map (level * ·) id (peaks.foldl (largerPartial fundamental) taken) := by
  induction peaks generalizing taken with
  | nil => rfl
  | cons peak rest ih =>
    rw [List.map_cons, List.foldl_cons, List.foldl_cons, largerPartial_scale fundamental h]
    exact ih _

theorem partialsAt_scale (xs : List ℝ) (fundamental level : ℝ) (number : ℤ) :
    partialsAt (amplitudesTimes level xs) fundamental number =
      (partialsAt xs fundamental number).map (Prod.map (level * ·) id) := by
  unfold partialsAt
  rw [partials_scale, List.filter_map]
  rfl

theorem harmonicPartial_scale (xs : List ℝ) (fundamental : ℝ) {level : ℝ} (h : 0 < level)
    (number : ℤ) :
    harmonicPartial (amplitudesTimes level xs) fundamental number =
      Prod.map (level * ·) id (harmonicPartial xs fundamental number) := by
  unfold harmonicPartial
  rw [partialsAt_scale, ← foldl_largerPartial_scale fundamental h]
  simp

theorem partialNumbers_scale (xs : List ℝ) (fundamental level : ℝ) :
    partialNumbers (amplitudesTimes level xs) fundamental = partialNumbers xs fundamental := by
  unfold partialNumbers
  rw [partials_scale, List.map_map]
  rfl

theorem harmonicPartials_scale (xs : List ℝ) (fundamental : ℝ) {level : ℝ} (h : 0 < level) :
    harmonicPartials (amplitudesTimes level xs) fundamental =
      (harmonicPartials xs fundamental).map (Prod.map (level * ·) id) := by
  unfold harmonicPartials
  rw [partialNumbers_scale, List.map_map]
  apply List.map_congr_left
  intro number _
  exact harmonicPartial_scale xs fundamental h number

/-- `level`: unit. -/
theorem spectralInharmonicity_level (xs : List ℝ) (fundamental : ℝ) {level : ℝ} (h : 0 < level) :
    spectralInharmonicity (amplitudesTimes level xs) fundamental =
      spectralInharmonicity xs fundamental := by
  have weighted : ((fun peak : ℝ × ℝ =>
      harmonicDistance fundamental peak.2 * peak.1 ^ 2) ∘ Prod.map (level * ·) id) = fun peak =>
      level ^ 2 * (harmonicDistance fundamental peak.2 * peak.1 ^ 2) := by
    funext peak
    simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd, id_eq]
    ring
  have squared : ((fun peak : ℝ × ℝ => peak.1 ^ 2) ∘ Prod.map (level * ·) id) =
      fun peak => level ^ 2 * peak.1 ^ 2 := by
    funext peak
    simp only [Function.comp_apply, Prod.map_fst]
    ring
  unfold spectralInharmonicity
  rw [harmonicPartials_scale xs fundamental h, List.map_map, List.map_map, weighted, squared,
    List.sum_map_mul_left,
    List.sum_map_mul_left, mul_div_mul_left _ _ (pow_ne_zero 2 h.ne')]

theorem harmonicPeaks_scale (xs : List ℝ) (fundamental threshold level : ℝ) :
    harmonicPeaks (amplitudesTimes level xs) fundamental threshold =
      (harmonicPeaks xs fundamental threshold).map (Prod.map (level * ·) id) := by
  unfold harmonicPeaks
  rw [presentBins_amplitudesTimes, List.filter_map]
  rfl

theorem harmonicNumbers_scale (xs : List ℝ) (fundamental threshold level : ℝ) :
    harmonicNumbers (amplitudesTimes level xs) fundamental threshold =
      harmonicNumbers xs fundamental threshold := by
  unfold harmonicNumbers
  rw [harmonicPeaks_scale, List.map_map]
  rfl

theorem keptCoefficient_scale (xs : List ℝ) (fundamental threshold : ℝ) {level : ℝ} (h : 0 < level)
    (number : ℤ) :
    keptCoefficient (amplitudesTimes level xs) fundamental threshold number =
      level * keptCoefficient xs fundamental threshold number := by
  have kept : (((harmonicPeaks xs fundamental threshold).map (Prod.map (level * ·) id)).filter
      fun peak => decide (harmonicNumber fundamental peak.2 = number)).map Prod.fst =
      (((harmonicPeaks xs fundamental threshold).filter
        fun peak => decide (harmonicNumber fundamental peak.2 = number)).map Prod.fst).map
        (level * ·) := by
    rw [List.filter_map, List.map_map, List.map_map]
    rfl
  unfold keptCoefficient
  rw [harmonicPeaks_scale, kept, highestValue_scale _ h.le]

/-- `level`: unit. -/
theorem noisiness_level (xs : List ℝ) (fundamental threshold : ℝ) {level : ℝ} (h : 0 < level) :
    noisiness (amplitudesTimes level xs) fundamental threshold =
      noisiness xs fundamental threshold := by
  have kept : ((harmonicNumbers xs fundamental threshold).map
      (keptCoefficient (amplitudesTimes level xs) fundamental threshold)).sum =
      level * ((harmonicNumbers xs fundamental threshold).map
        (keptCoefficient xs fundamental threshold)).sum := by
    rw [← List.sum_map_mul_left]
    congr 1
    apply List.map_congr_left
    intro number _
    exact keptCoefficient_scale xs fundamental threshold h number
  unfold noisiness
  rw [harmonicNumbers_scale, kept, presentBins_amplitudesTimes, amplitudeSum_scale, ← mul_sub,
    mul_div_mul_left _ _ h.ne']

end XtractSpec
