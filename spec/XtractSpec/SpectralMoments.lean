/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib

/-!
# Moments of a spectrum

The definitions in `src/features.json` of `spectral_centroid`,
`spectral_mean`, `spectral_variance`, `spread`, `spectral_standard_deviation`,
`spectral_skewness` and `spectral_kurtosis`. The data of each but the
standard deviation is one list: the amplitudes of the bins of a spectrum,
then the frequencies of the same bins in the same order. `bins` pairs each amplitude with its frequency, and a
definition without a square root is stated on the pairs, over any field: over
ℝ it is the specification, and over ℚ it computes, which gives its value at a
spectrum of doubles exactly.

A definition is the feature's only where the feature gives a result. Lean's
division by zero is zero, so `spectralCentroid` and `spectralVariance` of
amplitudes that sum to zero are zero here, where the library gives no result.
With amplitudes that sum to zero, or a standard deviation of zero,
`spectralSkewness` is zero and `spectralKurtosis` is -3, and the library
gives no result. `bins` of a list of odd length leaves the last value out,
and the library refuses such a list. Lean's square root of a negative number
is zero, so `spectralStandardDeviation` of a negative variance is zero, and
the library refuses it, as it does a negative standard deviation.
-/

namespace XtractSpec

/-- The amplitude and the frequency of each bin: each value of the first half of the list with
the value as far into the second half. -/
def bins {α : Type*} (xs : List α) : List (α × α) :=
  (xs.take (xs.length / 2)).zip (xs.drop (xs.length / 2))

/-- The bins of a list of amplitudes followed by as many frequencies are those amplitudes with
those frequencies. -/
theorem bins_append {α : Type*} {amplitudes frequencies : List α}
    (h : amplitudes.length = frequencies.length) :
    bins (amplitudes ++ frequencies) = amplitudes.zip frequencies := by
  have half : (amplitudes ++ frequencies).length / 2 = amplitudes.length := by
    rw [List.length_append, ← h]
    omega
  rw [bins, half, List.take_left, List.drop_left]

theorem bins_map {α β : Type*} (f : α → β) (xs : List α) :
    bins (xs.map f) = (bins xs).map (Prod.map f f) := by
  rw [bins, bins, List.length_map, ← List.map_take, ← List.map_drop, List.zip_map]

/-- The frequency that the library writes in an empty bin, with an amplitude of zero. -/
def emptyFrequency {α : Type*} [Field α] : α := -1

/-- The bins that are not empty: those whose frequency is not below zero. -/
def presentBins {α : Type*} [Field α] [LinearOrder α] (xs : List α) : List (α × α) :=
  (bins xs).filter fun bin => decide (0 ≤ bin.2)

theorem presentBins_cast (xs : List ℚ) :
    presentBins (xs.map (↑) : List ℝ) = (presentBins xs).map (Prod.map (↑) (↑)) := by
  unfold presentBins
  rw [bins_map, List.filter_map]
  congr 1
  apply List.filter_congr
  intro bin _
  simp

/-- The amplitudes of the bins that are not empty, in the order of the bins. -/
def presentAmplitudes {α : Type*} [Field α] [LinearOrder α] (xs : List α) : List α :=
  (presentBins xs).map Prod.fst

theorem presentAmplitudes_cast (xs : List ℚ) :
    presentAmplitudes (xs.map (↑) : List ℝ) = (presentAmplitudes xs).map (↑) := by
  unfold presentAmplitudes
  rw [presentBins_cast, List.map_map, List.map_map]
  rfl

/-- A reordering of the bins reorders those that are not empty. -/
theorem presentBins_perm {xs ys : List ℝ} (h : (bins xs).Perm (bins ys)) :
    (presentBins xs).Perm (presentBins ys) :=
  h.filter _

section Field

variable {α : Type*} [Field α]

/-- The sum of the products of each frequency and its amplitude, over the sum of the
amplitudes. -/
def spectralCentroid (xs : List α) : α :=
  ((bins xs).map fun bin => bin.2 * bin.1).sum / ((bins xs).map Prod.fst).sum

/-- The spectral centroid. -/
abbrev spectralMean (xs : List α) : α :=
  spectralCentroid xs

/-- The sum of the squared differences of each frequency from the mean given, `μ`, each times its
amplitude, over the sum of the amplitudes. -/
def spectralVariance (xs : List α) (μ : α) : α :=
  ((bins xs).map fun bin => (bin.2 - μ) ^ 2 * bin.1).sum / ((bins xs).map Prod.fst).sum

/-- The spectral variance. -/
abbrev spread (xs : List α) (μ : α) : α :=
  spectralVariance xs μ

/-- The sum of the cubed differences of each frequency from the mean given, `μ`, each times its
amplitude, over the cube of the standard deviation given, `σ`, times the sum of the amplitudes. -/
def spectralSkewness (xs : List α) (μ σ : α) : α :=
  ((bins xs).map fun bin => (bin.2 - μ) ^ 3 * bin.1).sum / (σ ^ 3 * ((bins xs).map Prod.fst).sum)

/-- The sum of the fourth powers of the differences of each frequency from the mean given, `μ`,
each times its amplitude, over the fourth power of the standard deviation given, `σ`, times the
sum of the amplitudes, less 3. -/
def spectralKurtosis (xs : List α) (μ σ : α) : α :=
  ((bins xs).map fun bin => (bin.2 - μ) ^ 4 * bin.1).sum / (σ ^ 4 * ((bins xs).map Prod.fst).sum) - 3

end Field

/-- The square root of the variance given. -/
noncomputable def spectralStandardDeviation (v : ℝ) : ℝ :=
  Real.sqrt v

/-! ## Evaluation over ℚ -/

theorem spectralCentroid_cast (xs : List ℚ) :
    spectralCentroid (xs.map (↑) : List ℝ) = ((spectralCentroid xs : ℚ) : ℝ) := by
  simp [spectralCentroid, bins_map, List.map_map, Function.comp_def]

theorem spectralVariance_cast (xs : List ℚ) (μ : ℚ) :
    spectralVariance (xs.map (↑) : List ℝ) (μ : ℝ) = ((spectralVariance xs μ : ℚ) : ℝ) := by
  simp [spectralVariance, bins_map, List.map_map, Function.comp_def]

theorem spectralSkewness_cast (xs : List ℚ) (μ σ : ℚ) :
    spectralSkewness (xs.map (↑) : List ℝ) (μ : ℝ) (σ : ℝ) = ((spectralSkewness xs μ σ : ℚ) : ℝ) := by
  simp [spectralSkewness, bins_map, List.map_map, Function.comp_def]

theorem spectralKurtosis_cast (xs : List ℚ) (μ σ : ℚ) :
    spectralKurtosis (xs.map (↑) : List ℝ) (μ : ℝ) (σ : ℝ) = ((spectralKurtosis xs μ σ : ℚ) : ℝ) := by
  simp [spectralKurtosis, bins_map, List.map_map, Function.comp_def]

/-!
## Invariance

The law that `invariance` states for each feature in `src/features.json`. The
order is that of the bins: each amplitude moves with its frequency. An
argument is a moment of the spectrum, which the order of the bins does not
change.
-/

/-- `order`: unchanged. -/
theorem spectralCentroid_perm {xs ys : List ℝ} (h : (bins xs).Perm (bins ys)) :
    spectralCentroid xs = spectralCentroid ys := by
  simp [spectralCentroid, (h.map _).sum_eq]

/-- `order`: unchanged. -/
theorem spectralMean_perm {xs ys : List ℝ} (h : (bins xs).Perm (bins ys)) :
    spectralMean xs = spectralMean ys :=
  spectralCentroid_perm h

/-- `order`: unchanged. -/
theorem spectralVariance_perm {xs ys : List ℝ} (μ : ℝ) (h : (bins xs).Perm (bins ys)) :
    spectralVariance xs μ = spectralVariance ys μ := by
  simp [spectralVariance, (h.map _).sum_eq]

/-- `order`: unchanged. -/
theorem spread_perm {xs ys : List ℝ} (μ : ℝ) (h : (bins xs).Perm (bins ys)) :
    spread xs μ = spread ys μ :=
  spectralVariance_perm μ h

/-- `order`: unchanged. -/
theorem spectralSkewness_perm {xs ys : List ℝ} (μ σ : ℝ) (h : (bins xs).Perm (bins ys)) :
    spectralSkewness xs μ σ = spectralSkewness ys μ σ := by
  simp [spectralSkewness, (h.map _).sum_eq]

/-- `order`: unchanged. -/
theorem spectralKurtosis_perm {xs ys : List ℝ} (μ σ : ℝ) (h : (bins xs).Perm (bins ys)) :
    spectralKurtosis xs μ σ = spectralKurtosis ys μ σ := by
  simp [spectralKurtosis, (h.map _).sum_eq]

/-!
## The level law

The level of the data moves the amplitudes of a spectrum and leaves its frequencies.
`spectral_standard_deviation` takes the variance in hertz squared and no data, which the level
leaves as they are.
-/

/-- The amplitudes of a spectrum times a level, and its frequencies as they were. -/
def amplitudesTimes {α : Type*} [Mul α] (level : α) (xs : List α) : List α :=
  (xs.take (xs.length / 2)).map (level * ·) ++ xs.drop (xs.length / 2)

theorem amplitudesTimes_append {α : Type*} [Mul α] (level : α) {amplitudes frequencies : List α}
    (h : amplitudes.length = frequencies.length) :
    amplitudesTimes level (amplitudes ++ frequencies) = amplitudes.map (level * ·) ++ frequencies := by
  have half : (amplitudes ++ frequencies).length / 2 = amplitudes.length := by
    rw [List.length_append, ← h]
    omega
  rw [amplitudesTimes, half, List.take_left, List.drop_left]

theorem bins_amplitudesTimes {α : Type*} [Mul α] (level : α) (xs : List α) :
    bins (amplitudesTimes level xs) = (bins xs).map (Prod.map (level * ·) id) := by
  have half : (amplitudesTimes level xs).length / 2 = xs.length / 2 := by
    simp only [amplitudesTimes, List.length_append, List.length_map, List.length_take,
      List.length_drop]
    omega
  have taken : (amplitudesTimes level xs).take (xs.length / 2) =
      (xs.take (xs.length / 2)).map (level * ·) := by
    unfold amplitudesTimes
    exact List.take_left' (by simp; omega)
  have dropped : (amplitudesTimes level xs).drop (xs.length / 2) = xs.drop (xs.length / 2) := by
    unfold amplitudesTimes
    exact List.drop_left' (by simp; omega)
  rw [bins, half, taken, dropped, List.zip_map_left, bins]

theorem presentBins_amplitudesTimes (level : ℝ) (xs : List ℝ) :
    presentBins (amplitudesTimes level xs) = (presentBins xs).map (Prod.map (level * ·) id) := by
  unfold presentBins
  rw [bins_amplitudesTimes, List.filter_map]
  rfl

theorem presentAmplitudes_amplitudesTimes (level : ℝ) (xs : List ℝ) :
    presentAmplitudes (amplitudesTimes level xs) = (presentAmplitudes xs).map (level * ·) := by
  unfold presentAmplitudes
  rw [presentBins_amplitudesTimes, List.map_map, List.map_map]
  rfl

theorem amplitudeSum_scale (bins : List (ℝ × ℝ)) (level : ℝ) :
    ((bins.map (Prod.map (level * ·) id)).map Prod.fst).sum = level * (bins.map Prod.fst).sum := by
  rw [List.map_map, ← List.sum_map_mul_left]
  rfl

theorem weightedSum_scale (bins : List (ℝ × ℝ)) (level : ℝ) (weight : ℝ → ℝ) :
    ((bins.map (Prod.map (level * ·) id)).map fun bin => weight bin.2 * bin.1).sum =
      level * (bins.map fun bin => weight bin.2 * bin.1).sum := by
  rw [List.map_map, ← List.sum_map_mul_left]
  congr 1
  apply List.map_congr_left
  intro bin _
  simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd, id]
  ring

/-- `level`: unit. -/
theorem spectralCentroid_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    spectralCentroid (amplitudesTimes level xs) = spectralCentroid xs := by
  unfold spectralCentroid
  have weighted := weightedSum_scale (bins xs) level fun f => f
  beta_reduce at weighted
  rw [bins_amplitudesTimes, amplitudeSum_scale, weighted]
  exact mul_div_mul_left _ _ h.ne'

/-- `level`: unit. -/
theorem spectralMean_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    spectralMean (amplitudesTimes level xs) = spectralMean xs :=
  spectralCentroid_level xs h

/-- `level`: unit. -/
theorem spectralVariance_level (xs : List ℝ) (μ : ℝ) {level : ℝ} (h : 0 < level) :
    spectralVariance (amplitudesTimes level xs) μ = spectralVariance xs μ := by
  unfold spectralVariance
  have weighted := weightedSum_scale (bins xs) level fun f => (f - μ) ^ 2
  beta_reduce at weighted
  rw [bins_amplitudesTimes, amplitudeSum_scale, weighted]
  exact mul_div_mul_left _ _ h.ne'

/-- `level`: unit. -/
theorem spread_level (xs : List ℝ) (μ : ℝ) {level : ℝ} (h : 0 < level) :
    spread (amplitudesTimes level xs) μ = spread xs μ :=
  spectralVariance_level xs μ h

/-- `level`: unit. -/
theorem spectralSkewness_level (xs : List ℝ) (μ σ : ℝ) {level : ℝ} (h : 0 < level) :
    spectralSkewness (amplitudesTimes level xs) μ σ = spectralSkewness xs μ σ := by
  unfold spectralSkewness
  have weighted := weightedSum_scale (bins xs) level fun f => (f - μ) ^ 3
  beta_reduce at weighted
  rw [bins_amplitudesTimes, amplitudeSum_scale, weighted, mul_left_comm, mul_div_mul_left _ _ h.ne']

/-- `level`: unit. -/
theorem spectralKurtosis_level (xs : List ℝ) (μ σ : ℝ) {level : ℝ} (h : 0 < level) :
    spectralKurtosis (amplitudesTimes level xs) μ σ = spectralKurtosis xs μ σ := by
  unfold spectralKurtosis
  have weighted := weightedSum_scale (bins xs) level fun f => (f - μ) ^ 4
  beta_reduce at weighted
  rw [bins_amplitudesTimes, amplitudeSum_scale, weighted, mul_left_comm, mul_div_mul_left _ _ h.ne']

end XtractSpec
