/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Interval
import XtractSpec.SpectralMoments

/-!
# The contrast and the valleys of a spectrum

The definitions in `src/features.json` of `spectral_contrast` and of
`spectral_valleys`. The data is the
coefficients of the bins of a spectrum, then the frequencies of the same
bins, which `bins` pairs. A band takes the bins whose frequency lies in it:
the first band runs from 0 Hz to the edge, each band after it starts where
the one before ends and is twice as wide, and the last has no upper end. The
contrast of a band is the logarithm of the mean of its largest coefficients
over the mean of its smallest, as many of each as a fraction of the count of
its coefficients gives, and one at least. The valley of a band is the logarithm
of the mean of its smallest coefficients, as many as the contrast averages.

The ratio of the two means computes over ℚ, so the kernel has the ratio of
each band of a record's spectrum, in one pass over the coefficients of the
band from two of them that the theorem names. A theorem about a record has a
theorem for the logarithm of each ratio, which the kernel places between two
rationals by the bounds of `LogarithmBounds.lean`. The mean of the smallest
coefficients of a band computes over ℚ in the same pass, and a theorem about
the valleys of a record has a theorem for the logarithm of each mean.

A definition is a feature's only where the feature gives a result. The
library gives none for either feature when a band has no bin, or when the mean of the smallest
coefficients of a band is not above zero. It refuses a coefficient below zero, a count of bands below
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

/-- The mean of the smallest coefficients, as many as are averaged. -/
def valleyMean (fraction : α) (coefficients : List α) : α :=
  ((coefficients.insertionSort (· ≤ ·)).take
      (averagedCount fraction coefficients.length)).sum /
    averagedCount fraction coefficients.length

/-- The mean of the smallest coefficients of each of the `bands + 1` bands, from the lowest. -/
def valleyMeans (xs : List α) (bands : ℕ) (edge fraction : α) : List α :=
  (List.range (bands + 1)).map fun j => valleyMean fraction (bandCoefficients xs bands edge j)

end Floor

/-- The logarithm of the ratio of each band. -/
noncomputable def spectralContrast (xs : List ℝ) (bands : ℕ) (edge fraction : ℝ) : List ℝ :=
  (contrastRatios xs bands edge fraction).map Real.log

/-- The logarithm of the mean of the smallest coefficients of each band. -/
noncomputable def spectralValleys (xs : List ℝ) (bands : ℕ) (edge fraction : ℝ) : List ℝ :=
  (valleyMeans xs bands edge fraction).map Real.log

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

theorem valleyMean_cast (fraction : ℚ) (coefficients : List ℚ) :
    valleyMean (fraction : ℝ) (coefficients.map (↑) : List ℝ) =
      ((valleyMean fraction coefficients : ℚ) : ℝ) := by
  unfold valleyMean
  rw [insertionSort_cast, List.length_map, averagedCount_cast, ← List.map_take]
  simp [Rat.cast_list_sum]

theorem valleyMeans_cast (xs : List ℚ) (bands : ℕ) (edge fraction : ℚ) :
    valleyMeans (xs.map (↑) : List ℝ) bands (edge : ℝ) (fraction : ℝ) =
      (valleyMeans xs bands edge fraction).map (↑) := by
  unfold valleyMeans
  rw [List.map_map]
  apply List.map_congr_left
  intro j _
  simp only [Function.comp_apply, bandCoefficients_cast, valleyMean_cast]

/-- The valley of each band is within its bound when the bounds of the logarithm of each mean
are. -/
theorem spectralValleys_within {qs : List ℚ} {bands : ℕ} {edge fraction : ℚ} {means : List ℚ}
    {bounds expected : List (ℚ × ℚ)} (hr : valleyMeans qs bands edge fraction = means)
    (h : List.Forall₂ (fun (mean : ℚ) (b : ℚ × ℚ) => Between (Real.log (mean : ℝ)) b)
      means bounds)
    (hd : BoundsWithin bounds expected) :
    EachWithin (spectralValleys (qs.map (↑) : List ℝ) bands (edge : ℝ) (fraction : ℝ))
      expected := by
  unfold spectralValleys
  rw [valleyMeans_cast, hr, List.map_map]
  refine eachWithin_of_between ?_ hd
  rw [List.forall₂_map_left_iff]
  exact h

/-!
## The ratio of a band in one pass

Putting the coefficients of a band in order takes the kernel a time that grows as the square of
their count. The sum of the smallest of them is the sum of those below one of them, and that
coefficient for each of the rest of the count, which takes one pass. The sum of the largest is
the sum of them all less the sum of the smallest of the others. A theorem about a record names
the two coefficients of each band, and the kernel checks each by two counts.
-/

section Smallest

variable {α : Type*} [Field α] [LinearOrder α]

/-- The sum of the `count` smallest of the values, where at most `count` of them are below `v`
and at least `count` are at most `v`: the sum of those below `v`, and `v` for each of the rest
of the count. -/
def smallestSum (values : List α) (count : ℕ) (v : α) : α :=
  (values.filter fun x => decide (x < v)).sum +
    ((count - values.countP fun x => decide (x < v) : ℕ) : α) * v

/-- At most `count` of the values are below `v` and at least `count` are at most `v`. -/
def PlacedAt (values : List α) (count : ℕ) (v : α) : Prop :=
  values.countP (fun x => decide (x < v)) ≤ count ∧
    count ≤ values.countP (fun x => decide (x ≤ v))

instance (values : List α) (count : ℕ) (v : α) : Decidable (PlacedAt values count v) := by
  unfold PlacedAt
  infer_instance

theorem sum_take_of_pairwise {s : List α} (hs : s.Pairwise (· ≤ ·)) {count : ℕ} {v : α}
    (h : PlacedAt s count v) : (s.take count).sum = smallestSum s count v := by
  obtain ⟨below, atMost⟩ := h
  induction s generalizing count with
  | nil =>
    have : count = 0 := by simpa using atMost
    subst this
    simp [smallestSum]
  | cons x t ih =>
    obtain ⟨first, rest⟩ := List.pairwise_cons.mp hs
    cases count with
    | zero =>
      have none : (x :: t).countP (fun y => decide (y < v)) = 0 := Nat.le_zero.mp below
      have empty : (x :: t).filter (fun y => decide (y < v)) = [] :=
        List.filter_eq_nil_iff.mpr (List.countP_eq_zero.mp none)
      simp [smallestSum, empty, none]
    | succ k =>
      by_cases hx : x < v
      · have below' : t.countP (fun y => decide (y < v)) ≤ k := by
          simpa [List.countP_cons, hx] using below
        have atMost' : k ≤ t.countP (fun y => decide (y ≤ v)) := by
          simpa [List.countP_cons, hx.le] using atMost
        have step := ih rest below' atMost'
        simp only [smallestSum] at step ⊢
        rw [List.take_succ_cons, List.sum_cons, step]
        simp [hx]
        ring
      · have none : ∀ y ∈ t, ¬decide (y < v) = true := by
          intro y hy
          simpa using le_trans (not_lt.mp hx) (first y hy)
        have zero : t.countP (fun y => decide (y < v)) = 0 := List.countP_eq_zero.mpr none
        have empty : t.filter (fun y => decide (y < v)) = [] := List.filter_eq_nil_iff.mpr none
        have hxv : x ≤ v := by
          by_contra hnot
          have : (x :: t).countP (fun y => decide (y ≤ v)) = 0 := by
            apply List.countP_eq_zero.mpr
            intro y hy
            rcases List.mem_cons.mp hy with rfl | hy
            · simpa using hnot
            · simpa using lt_of_lt_of_le (not_le.mp hnot) (first y hy)
          omega
        have eq : x = v := le_antisymm hxv (not_lt.mp hx)
        have atMost' : k ≤ t.countP (fun y => decide (y ≤ v)) := by
          simpa [List.countP_cons, hxv] using atMost
        have step := ih rest (by omega) atMost'
        simp only [smallestSum] at step ⊢
        rw [List.take_succ_cons, List.sum_cons, step]
        simp [empty, zero, eq]
        ring

omit [Field α] in
theorem placedAt_insertionSort {values : List α} {count : ℕ} {v : α}
    (h : PlacedAt values count v) : PlacedAt (values.insertionSort (· ≤ ·)) count v := by
  unfold PlacedAt
  rw [(List.perm_insertionSort (· ≤ ·) values).countP_eq,
    (List.perm_insertionSort (· ≤ ·) values).countP_eq]
  exact h

theorem sum_take_insertionSort {values : List α} {count : ℕ} {v : α}
    (h : PlacedAt values count v) :
    ((values.insertionSort (· ≤ ·)).take count).sum = smallestSum values count v := by
  have perm := List.perm_insertionSort (· ≤ ·) values
  rw [sum_take_of_pairwise (List.pairwise_insertionSort _ _) (placedAt_insertionSort h)]
  unfold smallestSum
  rw [(perm.filter _).sum_eq, perm.countP_eq]

theorem sum_drop_insertionSort {values : List α} {count : ℕ} {v : α}
    (h : PlacedAt values count v) :
    ((values.insertionSort (· ≤ ·)).drop count).sum = values.sum - smallestSum values count v := by
  rw [← sum_take_insertionSort h, ← (List.perm_insertionSort (· ≤ ·) values).sum_eq,
    ← List.sum_take_add_sum_drop (values.insertionSort (· ≤ ·)) count]
  ring

end Smallest

section InOnePass

variable {α : Type*} [Field α] [LinearOrder α] [FloorRing α]

/-- The ratio of a band from two of its coefficients: the largest of the smallest that are
averaged, and the largest of those that are not among the largest averaged, or the smallest of
all where every coefficient is. -/
def contrastRatioAt (fraction : α) (coefficients : List α) (marks : α × α) : α :=
  ((coefficients.sum - smallestSum coefficients
        (coefficients.length - averagedCount fraction coefficients.length) marks.2) /
      averagedCount fraction coefficients.length) /
    (smallestSum coefficients (averagedCount fraction coefficients.length) marks.1 /
      averagedCount fraction coefficients.length)

/-- The two coefficients are where the counts of a band put them. -/
def BandPlaced (fraction : α) (coefficients : List α) (marks : α × α) : Prop :=
  PlacedAt coefficients (averagedCount fraction coefficients.length) marks.1 ∧
    PlacedAt coefficients (coefficients.length - averagedCount fraction coefficients.length)
      marks.2

instance (fraction : α) (coefficients : List α) (marks : α × α) :
    Decidable (BandPlaced fraction coefficients marks) := by
  unfold BandPlaced
  infer_instance

theorem contrastRatio_eq_at {fraction : α} {coefficients : List α} {marks : α × α}
    (h : BandPlaced fraction coefficients marks) :
    contrastRatio fraction coefficients = contrastRatioAt fraction coefficients marks := by
  unfold contrastRatio contrastRatioAt
  rw [sum_take_insertionSort h.1, sum_drop_insertionSort h.2]

/-- The ratio of each of the `bands + 1` bands, from the two coefficients given for each. -/
def contrastRatiosAt (xs : List α) (bands : ℕ) (edge fraction : α) (marks : List (α × α)) :
    List α :=
  (List.range (bands + 1)).map fun j =>
    contrastRatioAt fraction (bandCoefficients xs bands edge j) (marks.getD j (0, 0))

/-- The two coefficients given for each band are where its counts put them. -/
def BandsPlaced (xs : List α) (bands : ℕ) (edge fraction : α) (marks : List (α × α)) : Prop :=
  ∀ j ∈ List.range (bands + 1),
    BandPlaced fraction (bandCoefficients xs bands edge j) (marks.getD j (0, 0))

instance (xs : List α) (bands : ℕ) (edge fraction : α) (marks : List (α × α)) :
    Decidable (BandsPlaced xs bands edge fraction marks) := by
  unfold BandsPlaced
  infer_instance

theorem contrastRatios_eq_at {xs : List α} {bands : ℕ} {edge fraction : α}
    {marks : List (α × α)} (h : BandsPlaced xs bands edge fraction marks) :
    contrastRatios xs bands edge fraction = contrastRatiosAt xs bands edge fraction marks :=
  List.map_congr_left fun j hj => contrastRatio_eq_at (h j hj)

/-- The mean of the smallest coefficients of a band from the largest of them. -/
def valleyMeanAt (fraction : α) (coefficients : List α) (mark : α) : α :=
  smallestSum coefficients (averagedCount fraction coefficients.length) mark /
    averagedCount fraction coefficients.length

theorem valleyMean_eq_at {fraction : α} {coefficients : List α} {mark : α}
    (h : PlacedAt coefficients (averagedCount fraction coefficients.length) mark) :
    valleyMean fraction coefficients = valleyMeanAt fraction coefficients mark := by
  unfold valleyMean valleyMeanAt
  rw [sum_take_insertionSort h]

/-- The mean of the smallest coefficients of each of the `bands + 1` bands, from the
coefficient given for each. -/
def valleyMeansAt (xs : List α) (bands : ℕ) (edge fraction : α) (marks : List α) : List α :=
  (List.range (bands + 1)).map fun j =>
    valleyMeanAt fraction (bandCoefficients xs bands edge j) (marks.getD j 0)

/-- The coefficient given for each band is where the count of the band puts it. -/
def ValleysPlaced (xs : List α) (bands : ℕ) (edge fraction : α) (marks : List α) : Prop :=
  ∀ j ∈ List.range (bands + 1),
    PlacedAt (bandCoefficients xs bands edge j)
      (averagedCount fraction (bandCoefficients xs bands edge j).length) (marks.getD j 0)

instance (xs : List α) (bands : ℕ) (edge fraction : α) (marks : List α) :
    Decidable (ValleysPlaced xs bands edge fraction marks) := by
  unfold ValleysPlaced
  infer_instance

theorem valleyMeans_eq_at {xs : List α} {bands : ℕ} {edge fraction : α} {marks : List α}
    (h : ValleysPlaced xs bands edge fraction marks) :
    valleyMeans xs bands edge fraction = valleyMeansAt xs bands edge fraction marks :=
  List.map_congr_left fun j hj => valleyMean_eq_at (h j hj)

end InOnePass

/-- The valley of each band is within its bound when the bounds of the logarithm of each mean
are, with the mean of each band from the coefficient given for it. -/
theorem spectralValleys_within_at {qs : List ℚ} {bands : ℕ} {edge fraction : ℚ}
    {marks : List ℚ} {means : List ℚ} {bounds expected : List (ℚ × ℚ)}
    (hp : ValleysPlaced qs bands edge fraction marks)
    (hr : valleyMeansAt qs bands edge fraction marks = means)
    (h : List.Forall₂ (fun (mean : ℚ) (b : ℚ × ℚ) => Between (Real.log (mean : ℝ)) b)
      means bounds)
    (hd : BoundsWithin bounds expected) :
    EachWithin (spectralValleys (qs.map (↑) : List ℝ) bands (edge : ℝ) (fraction : ℝ))
      expected :=
  spectralValleys_within ((valleyMeans_eq_at hp).trans hr) h hd

/-- The contrast of each band is within its bound when the bounds of the logarithm of each
ratio are, with the ratio of each band from the two coefficients given for it. -/
theorem spectralContrast_within_at {qs : List ℚ} {bands : ℕ} {edge fraction : ℚ}
    {marks : List (ℚ × ℚ)} {ratios : List ℚ} {bounds expected : List (ℚ × ℚ)}
    (hp : BandsPlaced qs bands edge fraction marks)
    (hr : contrastRatiosAt qs bands edge fraction marks = ratios)
    (h : List.Forall₂ (fun (ratio : ℚ) (b : ℚ × ℚ) => Between (Real.log (ratio : ℝ)) b)
      ratios bounds)
    (hd : BoundsWithin bounds expected) :
    EachWithin (spectralContrast (qs.map (↑) : List ℝ) bands (edge : ℝ) (fraction : ℝ))
      expected :=
  spectralContrast_within ((contrastRatios_eq_at hp).trans hr) h hd

/-!
## Invariance

The law that `invariance` states for `spectral_contrast` and for
`spectral_valleys` in `src/features.json`. The order is that of the bins, each coefficient with its frequency: a band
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

/-- `order`: unchanged. -/
theorem spectralValleys_perm {xs ys : List ℝ} (bands : ℕ) (edge fraction : ℝ)
    (h : (bins xs).Perm (bins ys)) :
    spectralValleys xs bands edge fraction = spectralValleys ys bands edge fraction := by
  unfold spectralValleys valleyMeans
  congr 1
  apply List.map_congr_left
  intro j _
  have band : (bandCoefficients xs bands edge j).Perm (bandCoefficients ys bands edge j) :=
    (h.filter _).map _
  unfold valleyMean
  rw [insertionSort_perm band, band.length_eq]

/-!
## The level law

The level of the data moves every coefficient of a band, which keeps their order and leaves
the ratio of the averages. It moves the mean of the smallest coefficients with them, which
adds the logarithm of the level to a valley, for data that has a result: the mean of the
smallest coefficients of every band is above zero.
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

theorem valleyMean_scale (fraction : ℝ) (coefficients : List ℝ) {level : ℝ} (h : 0 < level) :
    valleyMean fraction (coefficients.map (level * ·)) = level * valleyMean fraction coefficients := by
  unfold valleyMean
  rw [List.length_map, insertionSort_scale _ h, ← List.map_take, List.sum_map_mul_left,
    List.map_id', mul_div_assoc]

/-- `level`: log. -/
theorem spectralValleys_level (xs : List ℝ) (bands : ℕ) (edge fraction : ℝ) {level : ℝ}
    (h : 0 < level) (result : ∀ mean ∈ valleyMeans xs bands edge fraction, 0 < mean) :
    spectralValleys (amplitudesTimes level xs) bands edge fraction =
      (spectralValleys xs bands edge fraction).map (Real.log level + ·) := by
  unfold spectralValleys valleyMeans at *
  rw [List.map_map, List.map_map, List.map_map]
  apply List.map_congr_left
  intro j hj
  simp only [Function.comp_apply]
  rw [bandCoefficients_scale, valleyMean_scale _ _ h,
    Real.log_mul h.ne' (result _ (List.mem_map_of_mem hj)).ne']

end XtractSpec
