/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Interval
import XtractSpec.SpectralMoments

/-!
# The contrast of a spectrum

The definition in `src/features.json` of `spectral_contrast`. The data is the
coefficients of the bins of a spectrum, then the frequencies of the same
bins, which `bins` pairs. A band takes the bins whose frequency lies in it:
the first band runs from 0 Hz to the edge, each band after it starts where
the one before ends and is twice as wide, and the last has no upper end. The
contrast of a band is the logarithm of the mean of its largest coefficients
over the mean of its smallest, as many of each as a fraction of the count of
its coefficients gives, and one at least.

The ratio of the two means computes over ℚ, so the kernel has the ratio of
each band of a record's spectrum. A theorem about a record has a theorem for
the logarithm of each ratio, which the kernel places between two rationals
by the bounds of `LogarithmBounds.lean`.

A definition is the feature's only where the feature gives a result. The
library gives none when a band has no bin, or when the mean of the smallest
coefficients of a band is not above zero. It refuses a count of bands below
1, an edge that is not above zero and a fraction that is not from 0 to 1. `bins` of a
list of odd length leaves the last value out, and the library refuses such a
list.
-/

namespace XtractSpec

section Floor

variable {α : Type*} [Field α] [LinearOrder α] [FloorRing α]

/-- The coefficients of the bins of the band `j`, in the order of the bins: those whose
frequency is at least the lower end of the band, which is zero for the first band and the edge
times 2 to the power `j - 1` for another, and is below twice the edge times that power, or
has any such frequency when the band is the last, the band `bands`. -/
def bandCoefficients (xs : List α) (bands : ℕ) (edge : α) (j : ℕ) : List α :=
  ((bins xs).filter fun bin =>
    decide ((if j = 0 then 0 else edge * 2 ^ (j - 1)) ≤ bin.2) &&
      (decide (j = bands) || decide (bin.2 < edge * 2 ^ j))).map Prod.fst

/-- The count of the coefficients at each end of a band of `count` coefficients that are
averaged: the fraction of the count, to the nearest whole number, and one at least. -/
def averagedCount (fraction : α) (count : ℕ) : ℕ :=
  max 1 ⌊fraction * count + 1 / 2⌋.toNat

/-- The mean of the largest coefficients over the mean of the smallest, as many of each as
are averaged. -/
def contrastRatio (fraction : α) (coefficients : List α) : α :=
  (((coefficients.insertionSort (· ≤ ·)).drop
        (coefficients.length - averagedCount fraction coefficients.length)).sum /
      averagedCount fraction coefficients.length) /
    (((coefficients.insertionSort (· ≤ ·)).take
        (averagedCount fraction coefficients.length)).sum /
      averagedCount fraction coefficients.length)

/-- The ratio of each of the `bands + 1` bands, from the lowest. -/
def contrastRatios (xs : List α) (bands : ℕ) (edge fraction : α) : List α :=
  (List.range (bands + 1)).map fun j => contrastRatio fraction (bandCoefficients xs bands edge j)

end Floor

/-- The logarithm of the ratio of each band. -/
noncomputable def spectralContrast (xs : List ℝ) (bands : ℕ) (edge fraction : ℝ) : List ℝ :=
  (contrastRatios xs bands edge fraction).map Real.log

/-! ## Evaluation over ℚ -/

theorem bandCoefficients_cast (xs : List ℚ) (bands : ℕ) (edge : ℚ) (j : ℕ) :
    bandCoefficients (xs.map (↑) : List ℝ) bands (edge : ℝ) j =
      (bandCoefficients xs bands edge j).map (↑) := by
  unfold bandCoefficients
  rw [bins_map, List.filter_map, List.map_map, List.map_map]
  congr 1
  apply List.filter_congr
  intro bin _
  have lower : (((if j = 0 then (0 : ℝ) else (edge : ℝ) * 2 ^ (j - 1)) ≤ (bin.2 : ℝ)) ↔
      ((if j = 0 then (0 : ℚ) else edge * 2 ^ (j - 1)) ≤ bin.2)) := by
    split_ifs <;> exact_mod_cast Iff.rfl
  have upper : ((bin.2 : ℝ) < (edge : ℝ) * 2 ^ j) ↔ (bin.2 < edge * 2 ^ j) := by
    exact_mod_cast Iff.rfl
  simp [lower, upper]

theorem insertionSort_cast (w : List ℚ) :
    (w.map (↑) : List ℝ).insertionSort (· ≤ ·) = (w.insertionSort (· ≤ ·)).map (↑) := by
  apply List.Perm.eq_of_pairwise' (r := (· ≤ ·))
  · exact List.pairwise_insertionSort _ _
  · exact (List.pairwise_insertionSort (· ≤ ·) w).map _ fun _ _ le => Rat.cast_le.mpr le
  · exact (List.perm_insertionSort _ _).trans ((List.perm_insertionSort _ w).map _).symm

theorem averagedCount_cast (fraction : ℚ) (count : ℕ) :
    averagedCount (fraction : ℝ) count = averagedCount fraction count := by
  unfold averagedCount
  rw [← Rat.floor_cast (α := ℝ)]
  push_cast
  rfl

theorem contrastRatio_cast (fraction : ℚ) (coefficients : List ℚ) :
    contrastRatio (fraction : ℝ) (coefficients.map (↑) : List ℝ) =
      ((contrastRatio fraction coefficients : ℚ) : ℝ) := by
  unfold contrastRatio
  rw [insertionSort_cast, List.length_map, averagedCount_cast, ← List.map_drop, ← List.map_take]
  simp [Rat.cast_list_sum]

theorem contrastRatios_cast (xs : List ℚ) (bands : ℕ) (edge fraction : ℚ) :
    contrastRatios (xs.map (↑) : List ℝ) bands (edge : ℝ) (fraction : ℝ) =
      (contrastRatios xs bands edge fraction).map (↑) := by
  unfold contrastRatios
  rw [List.map_map]
  apply List.map_congr_left
  intro j _
  simp only [Function.comp_apply, bandCoefficients_cast, contrastRatio_cast]

/-- The contrast of each band is within its bound when the bounds of the logarithm of each
ratio are. -/
theorem spectralContrast_within {qs : List ℚ} {bands : ℕ} {edge fraction : ℚ} {ratios : List ℚ}
    {bounds expected : List (ℚ × ℚ)} (hr : contrastRatios qs bands edge fraction = ratios)
    (h : List.Forall₂ (fun (ratio : ℚ) (b : ℚ × ℚ) => Between (Real.log (ratio : ℝ)) b)
      ratios bounds)
    (hd : BoundsWithin bounds expected) :
    EachWithin (spectralContrast (qs.map (↑) : List ℝ) bands (edge : ℝ) (fraction : ℝ))
      expected := by
  unfold spectralContrast
  rw [contrastRatios_cast, hr, List.map_map]
  refine eachWithin_of_between ?_ hd
  rw [List.forall₂_map_left_iff]
  exact h

/-!
## Invariance

The law that `invariance` states for `spectral_contrast` in `src/features.json`.
The order is that of the bins, each coefficient with its frequency: a band
takes its bins by their frequencies, and its coefficients are put in order.
-/

theorem insertionSort_perm {v w : List ℝ} (h : v.Perm w) :
    v.insertionSort (· ≤ ·) = w.insertionSort (· ≤ ·) :=
  List.Perm.eq_of_pairwise' (r := (· ≤ ·)) (List.pairwise_insertionSort _ _)
    (List.pairwise_insertionSort _ _)
    ((List.perm_insertionSort _ v).trans (h.trans (List.perm_insertionSort _ w).symm))

/-- `order`: unchanged. -/
theorem spectralContrast_perm {xs ys : List ℝ} (bands : ℕ) (edge fraction : ℝ)
    (h : (bins xs).Perm (bins ys)) :
    spectralContrast xs bands edge fraction = spectralContrast ys bands edge fraction := by
  unfold spectralContrast contrastRatios
  congr 1
  apply List.map_congr_left
  intro j _
  have band : (bandCoefficients xs bands edge j).Perm (bandCoefficients ys bands edge j) :=
    (h.filter _).map _
  unfold contrastRatio
  rw [insertionSort_perm band, band.length_eq]

/-!
## The level law

The level of the data moves every coefficient of a band, which keeps their order and leaves
the ratio of the averages.
-/

theorem insertionSort_scale (v : List ℝ) {level : ℝ} (h : 0 < level) :
    (v.map (level * ·)).insertionSort (· ≤ ·) = (v.insertionSort (· ≤ ·)).map (level * ·) :=
  List.Perm.eq_of_pairwise' (r := (· ≤ ·)) (List.pairwise_insertionSort _ _)
    ((List.pairwise_insertionSort _ v).map _ fun _ _ hab => mul_le_mul_of_nonneg_left hab h.le)
    ((List.perm_insertionSort _ _).trans ((List.perm_insertionSort _ v).symm.map _))

theorem contrastRatio_scale (fraction : ℝ) (coefficients : List ℝ) {level : ℝ} (h : 0 < level) :
    contrastRatio fraction (coefficients.map (level * ·)) = contrastRatio fraction coefficients := by
  have ratio : ∀ a b n : ℝ, level * a / n / (level * b / n) = a / n / (b / n) := by
    intro a b n
    rw [mul_div_assoc level a n, mul_div_assoc level b n, mul_div_mul_left _ _ h.ne']
  unfold contrastRatio
  rw [List.length_map, insertionSort_scale _ h, ← List.map_drop, ← List.map_take,
    List.sum_map_mul_left, List.sum_map_mul_left, List.map_id', List.map_id', ratio]

theorem bandCoefficients_scale (xs : List ℝ) (bands : ℕ) (edge level : ℝ) (j : ℕ) :
    bandCoefficients (amplitudesTimes level xs) bands edge j =
      (bandCoefficients xs bands edge j).map (level * ·) := by
  unfold bandCoefficients
  rw [bins_amplitudesTimes, List.filter_map, List.map_map, List.map_map]
  rfl

/-- `level`: unit. -/
theorem spectralContrast_level (xs : List ℝ) (bands : ℕ) (edge fraction : ℝ) {level : ℝ}
    (h : 0 < level) :
    spectralContrast (amplitudesTimes level xs) bands edge fraction =
      spectralContrast xs bands edge fraction := by
  unfold spectralContrast contrastRatios
  congr 1
  apply List.map_congr_left
  intro j _
  rw [bandCoefficients_scale, contrastRatio_scale _ _ h]

end XtractSpec
