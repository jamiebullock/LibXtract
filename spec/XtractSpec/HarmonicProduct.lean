/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Harmonics
import XtractSpec.Interval
import XtractSpec.LogarithmBounds
import XtractSpec.Peaks
import XtractSpec.Statistics

/-!
# The fundamental of a spectrum by its harmonic product

The definition in `src/features.json` of `hps`. The data is the magnitudes
of the bins of a spectrum, then the frequencies of the same bins. A bin is a
candidate when it and its harmonics, as many as the setting gives, are bins
of the spectrum, and the bin chosen is the first candidate whose magnitudes
at its harmonics have the largest sum of logarithms. A magnitude below 2 to
the power -52 of the largest counts as that. The largest peak below the
chosen bin is the fundamental in its place when it is between 0.4 and 0.6 of
the chosen bin and has more than a tenth of its magnitude. The frequency is
that of the fundamental bin, moved to the vertex of the parabola through the
logarithms of its magnitude and those of its neighbours, by half a bin at
most.

A sum of logarithms is the logarithm of a product, and the logarithm keeps
the order of two products. `chosenBin_cast` therefore has the chosen bin of
a spectrum of rationals from the products, which the kernel compares, and
the peaks and the fundamental bin are comparisons of rationals too. The
products of the candidates are `harmonicProducts`, which takes the counted
magnitudes of one harmonic of every candidate in one pass over the list. A
theorem about a record then needs the three logarithms of the parabola, each
placed between two rationals by the bounds of `LogarithmBounds.lean`, which
the kernel computes, and `hps_within` takes those to two rationals that the
frequency is between. Where the frequency is not moved it is a rational,
which `hps_of_bin` gives, and `hps_of_equal_neighbours` gives it where the
bins either side of the fundamental bin have one counted magnitude.

The definition is the feature's only where the feature gives a result. The
library gives none when no magnitude is above zero, when fewer than two bins
are candidates, or when the magnitude of the chosen bin is not above zero.
It refuses fewer than 2 or more than 16 harmonics, and frequencies that do
not rise from zero in equal steps. The frequency here is the bin spacing,
the second frequency less the first, times the place of the vertex, which is
the frequency of a grid of exactly equal steps from zero. The library accepts
a frequency within a billionth of the bin spacing of its place on that grid,
and gives the stored frequency of the fundamental bin and the bin spacing
times the shift: the two agree on an exact grid, which the records have.
-/

namespace XtractSpec

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The magnitude of the bin `k` as it is counted: the magnitude, or 2 to the power -52 of the
largest magnitude where it is below that. -/
def countedMagnitude (magnitudes : List α) (k : ℕ) : α :=
  max (magnitudes.getD k 0) (1 / 2 ^ 52 * max 0 (highestValue magnitudes))

/-- The product of the counted magnitudes of the first `harmonics` harmonics of the bin
`k`. -/
def harmonicProduct (magnitudes : List α) (harmonics k : ℕ) : α :=
  ((List.range harmonics).map fun r => countedMagnitude magnitudes ((r + 1) * k)).prod

/-- The candidates among `count` bins: the bins from 1 whose harmonics are all bins. -/
def candidateBins (count harmonics : ℕ) : List ℕ :=
  (List.range ((count - 1) / harmonics)).map (· + 1)

/-- The values of the list at the places `step`, twice `step` and so on, `count` of them, with 0
for a place past its end. -/
def strided (step : ℕ) : ℕ → List α → List α
  | 0, _ => []
  | count + 1, xs => (xs.drop step).headD 0 :: strided step count (xs.drop step)

theorem strided_eq (step count : ℕ) (xs : List α) :
    strided step count xs = (List.range count).map fun j => xs.getD ((j + 1) * step) 0 := by
  induction count generalizing xs with
  | zero => rfl
  | succ count ih =>
    rw [strided, ih, List.range_succ_eq_map, List.map_cons, List.map_map]
    congr 1
    · simp [List.getD_eq_getElem?_getD, List.head?_drop]
    · apply List.map_congr_left
      intro j _
      simp only [Function.comp_apply, List.getD_eq_getElem?_getD, List.getElem?_drop]
      congr 2
      rw [Nat.succ_eq_add_one]
      ring

/-- The harmonic product of each bin from 1 to `count`, in order. The counted magnitudes of one
harmonic of every bin are taken in one pass over the magnitudes. -/
def harmonicProducts (magnitudes : List α) (harmonics count : ℕ) : List α :=
  (List.range harmonics).foldl
    (fun products r => List.zipWith (· * ·) products
      ((strided (r + 1) count magnitudes).map
        (max · (1 / 2 ^ 52 * max 0 (highestValue magnitudes)))))
    (List.replicate count 1)

theorem harmonicProducts_eq (magnitudes : List α) (harmonics count : ℕ) :
    harmonicProducts magnitudes harmonics count =
      ((List.range count).map (· + 1)).map (harmonicProduct magnitudes harmonics) := by
  unfold harmonicProducts
  induction harmonics with
  | zero =>
    rw [List.range_zero, List.foldl_nil, List.map_map]
    symm
    rw [List.eq_replicate_iff]
    simp [harmonicProduct]
  | succ h ih =>
    rw [List.range_succ, List.foldl_append, ih, List.foldl_cons, List.foldl_nil, strided_eq,
      List.map_map, List.map_map, List.zipWith_map, List.zipWith_self, List.map_map]
    apply List.map_congr_left
    intro j _
    simp only [Function.comp_apply, harmonicProduct, countedMagnitude, List.range_succ,
      List.map_append, List.prod_append, List.map_cons, List.map_nil, List.prod_cons,
      List.prod_nil, mul_one]
    rw [mul_comm (h + 1) (j + 1)]

/-- The first index with the largest key, from the keys in order. -/
theorem firstLargest_zip {ι : Type*} (key : ι → α) (ns : List ι) :
    (firstLargest Prod.snd (ns.zip (ns.map key))).map Prod.fst = firstLargest key ns := by
  rw [← List.map_prod_left_eq_zip, firstLargest_map, Option.map_map]
  simp [Function.comp_def]

/-- The first candidate with the largest harmonic product, from the products in order. -/
theorem firstLargest_harmonicProduct (magnitudes : List α) (harmonics : ℕ) :
    firstLargest (harmonicProduct magnitudes harmonics)
        (candidateBins magnitudes.length harmonics) =
      (firstLargest Prod.snd ((candidateBins magnitudes.length harmonics).zip
        (harmonicProducts magnitudes harmonics ((magnitudes.length - 1) / harmonics)))).map
        Prod.fst := by
  rw [harmonicProducts_eq]
  exact (firstLargest_zip _ _).symm

/-- The first bin of the run of equal magnitudes that ends at the bin `i`, bin 0 left out. -/
def runStart (magnitudes : List α) : ℕ → ℕ
  | 0 => 1
  | i + 1 =>
    if i = 0 ∨ magnitudes.getD (i + 1) 0 ≠ magnitudes.getD i 0 then i + 1
    else runStart magnitudes i

/-- The bin `i` is a peak: the last bin of a run of equal magnitudes that are above the
magnitudes either side of the run. -/
def IsRunPeak (magnitudes : List α) (i : ℕ) : Prop :=
  magnitudes.getD (runStart magnitudes i - 1) 0 < magnitudes.getD i 0 ∧
    magnitudes.getD (i + 1) 0 < magnitudes.getD i 0

instance (magnitudes : List α) (i : ℕ) : Decidable (IsRunPeak magnitudes i) := by
  unfold IsRunPeak
  infer_instance

/-- The largest peak below the bin `chosen`, the first of equal ones. -/
def largestPeakBelow (magnitudes : List α) (chosen : ℕ) : Option ℕ :=
  firstLargest (fun i => magnitudes.getD i 0)
    (((List.range (chosen - 1)).map (· + 1)).filter fun i => decide (IsRunPeak magnitudes i))

/-- The fundamental bin: the largest peak below the chosen bin when it is between 0.4 and 0.6
of the chosen bin and has more than a tenth of its magnitude, and the chosen bin otherwise. -/
def fundamentalBin (magnitudes : List α) (chosen : ℕ) : ℕ :=
  match largestPeakBelow magnitudes chosen with
  | some j =>
    if 2 / 5 * (chosen : α) < j ∧ (j : α) < 3 / 5 * chosen ∧
        1 / 10 * magnitudes.getD chosen 0 < magnitudes.getD j 0 then j
    else chosen
  | none => chosen

/-- The frequency of the bin `k` is moved: the bin is above bin 1 and below the last, and its
magnitude is below neither neighbour. -/
def IsMoved (magnitudes : List α) (k : ℕ) : Prop :=
  1 < k ∧ k + 1 < magnitudes.length ∧ magnitudes.getD (k - 1) 0 ≤ magnitudes.getD k 0 ∧
    magnitudes.getD (k + 1) 0 ≤ magnitudes.getD k 0

instance (magnitudes : List α) (k : ℕ) : Decidable (IsMoved magnitudes k) := by
  unfold IsMoved
  infer_instance

end Ordered

/-- The sum of the logarithms of the counted magnitudes of the first `harmonics` harmonics of
the bin `k`. -/
noncomputable def harmonicScore (magnitudes : List ℝ) (harmonics k : ℕ) : ℝ :=
  ((List.range harmonics).map fun r => Real.log (countedMagnitude magnitudes ((r + 1) * k))).sum

/-- The first candidate with the largest sum of logarithms. -/
noncomputable def chosenBin (magnitudes : List ℝ) (harmonics : ℕ) : ℕ :=
  (firstLargest (harmonicScore magnitudes harmonics)
    (candidateBins magnitudes.length harmonics)).getD 0

/-- How far the frequency of the bin `k` is moved, in bins: to the vertex of the parabola
through the logarithms of the counted magnitudes of the bin and its neighbours, by half a bin
at most, and not at all where `IsMoved` does not hold. A parabola through three equal
logarithms has no vertex, and the division by zero gives zero. -/
noncomputable def vertexShift (magnitudes : List ℝ) (k : ℕ) : ℝ :=
  if IsMoved magnitudes k then
    max (-(1 / 2)) (min (1 / 2) (vertexOffset (Real.log (countedMagnitude magnitudes (k - 1)))
      (Real.log (countedMagnitude magnitudes k)) (Real.log (countedMagnitude magnitudes (k + 1)))))
  else 0

/-- The bin spacing times the place of the vertex at the fundamental bin. -/
noncomputable def hps (xs : List ℝ) (harmonics : ℕ) : ℝ :=
  ((xs.drop (xs.length / 2)).getD 1 0 - (xs.drop (xs.length / 2)).getD 0 0) *
    ((fundamentalBin (xs.take (xs.length / 2))
        (chosenBin (xs.take (xs.length / 2)) harmonics) : ℝ) +
      vertexShift (xs.take (xs.length / 2))
        (fundamentalBin (xs.take (xs.length / 2)) (chosenBin (xs.take (xs.length / 2)) harmonics)))

/-! ## Evaluation over ℚ -/

theorem countedMagnitude_cast (magnitudes : List ℚ) (k : ℕ) :
    countedMagnitude (magnitudes.map (↑) : List ℝ) k =
      ((countedMagnitude magnitudes k : ℚ) : ℝ) := by
  unfold countedMagnitude
  rw [getD_cast, highestValue_cast]
  push_cast
  rfl

theorem countedMagnitude_pos {magnitudes : List ℚ} (positive : 0 < highestValue magnitudes)
    (k : ℕ) : 0 < countedMagnitude magnitudes k :=
  lt_max_of_lt_right (mul_pos (by positivity) (lt_max_of_lt_right positive))

theorem runStart_cast (magnitudes : List ℚ) (i : ℕ) :
    runStart (magnitudes.map (↑) : List ℝ) i = runStart magnitudes i := by
  induction i with
  | zero => rfl
  | succ i ih => simp only [runStart, getD_cast, ih, ne_eq, Rat.cast_inj]

theorem isRunPeak_cast (magnitudes : List ℚ) (i : ℕ) :
    IsRunPeak (magnitudes.map (↑) : List ℝ) i ↔ IsRunPeak magnitudes i := by
  simp only [IsRunPeak, runStart_cast, getD_cast, Rat.cast_lt]

theorem largestPeakBelow_cast (magnitudes : List ℚ) (chosen : ℕ) :
    largestPeakBelow (magnitudes.map (↑) : List ℝ) chosen =
      largestPeakBelow magnitudes chosen := by
  simp only [largestPeakBelow, isRunPeak_cast, getD_cast]
  exact firstLargest_cast _ _

theorem fundamentalBin_cast (magnitudes : List ℚ) (chosen : ℕ) :
    fundamentalBin (magnitudes.map (↑) : List ℝ) chosen = fundamentalBin magnitudes chosen := by
  unfold fundamentalBin
  rw [largestPeakBelow_cast]
  cases largestPeakBelow magnitudes chosen with
  | none => rfl
  | some j =>
    have lower : ((2 : ℝ) / 5 * (chosen : ℝ) < (j : ℝ)) ↔
        ((2 : ℚ) / 5 * (chosen : ℚ) < (j : ℚ)) := by
      rw [← Rat.cast_lt (K := ℝ)]
      push_cast
      rfl
    have upper : ((j : ℝ) < 3 / 5 * (chosen : ℝ)) ↔ ((j : ℚ) < 3 / 5 * (chosen : ℚ)) := by
      rw [← Rat.cast_lt (K := ℝ)]
      push_cast
      rfl
    have tenth : ∀ x y : ℚ,
        ((1 : ℝ) / 10 * (x : ℝ) < (y : ℝ)) ↔ ((1 : ℚ) / 10 * x < y) := by
      intro x y
      rw [← Rat.cast_lt (K := ℝ)]
      push_cast
      rfl
    simp only [getD_cast, lower, upper, tenth]

theorem isMoved_cast (magnitudes : List ℚ) (k : ℕ) :
    IsMoved (magnitudes.map (↑) : List ℝ) k ↔ IsMoved magnitudes k := by
  simp only [IsMoved, getD_cast, Rat.cast_le, List.length_map]

theorem harmonicScore_cast {magnitudes : List ℚ} (positive : 0 < highestValue magnitudes)
    (harmonics k : ℕ) :
    harmonicScore (magnitudes.map (↑) : List ℝ) harmonics k =
      Real.log ((harmonicProduct magnitudes harmonics k : ℚ) : ℝ) := by
  unfold harmonicScore harmonicProduct
  rw [← sum_log_eq_log_prod, List.map_map]
  · congr 1
    apply List.map_congr_left
    intro r _
    simp only [Function.comp_apply, countedMagnitude_cast]
  · intro q hq
    obtain ⟨r, _, rfl⟩ := List.mem_map.mp hq
    exact countedMagnitude_pos positive _

theorem harmonicProduct_pos {magnitudes : List ℚ} (positive : 0 < highestValue magnitudes)
    (harmonics k : ℕ) : 0 < harmonicProduct magnitudes harmonics k := by
  unfold harmonicProduct
  apply List.prod_pos
  intro q hq
  obtain ⟨r, _, rfl⟩ := List.mem_map.mp hq
  exact countedMagnitude_pos positive _

/-- Two keys that order every two indices alike have the same first largest. -/
theorem firstLargest_congr {key : ℕ → ℝ} {other : ℕ → ℚ}
    (h : ∀ a b, key a < key b ↔ other a < other b) (indices : List ℕ) :
    firstLargest key indices = firstLargest other indices := by
  cases indices with
  | nil => rfl
  | cons n rest => simp only [firstLargest, h]

/-- The chosen bin of a spectrum of rationals with a magnitude above zero is the first
candidate with the largest product. -/
theorem chosenBin_cast {magnitudes : List ℚ} (positive : 0 < highestValue magnitudes)
    (harmonics : ℕ) :
    chosenBin (magnitudes.map (↑) : List ℝ) harmonics =
      (firstLargest (harmonicProduct magnitudes harmonics)
        (candidateBins magnitudes.length harmonics)).getD 0 := by
  unfold chosenBin
  rw [List.length_map]
  congr 1
  apply firstLargest_congr
  intro a b
  rw [harmonicScore_cast positive, harmonicScore_cast positive,
    Real.log_lt_log_iff (by exact_mod_cast harmonicProduct_pos positive harmonics a)
      (by exact_mod_cast harmonicProduct_pos positive harmonics b), Rat.cast_lt]

/-! ## The frequency of a spectrum of rationals -/

/-- The fundamental bin of a spectrum of rationals, from the products. -/
def rationalFundamentalBin (xs : List ℚ) (harmonics : ℕ) : ℕ :=
  fundamentalBin (xs.take (xs.length / 2))
    (((firstLargest Prod.snd ((candidateBins (xs.take (xs.length / 2)).length harmonics).zip
      (harmonicProducts (xs.take (xs.length / 2)) harmonics
        (((xs.take (xs.length / 2)).length - 1) / harmonics)))).map Prod.fst).getD 0)

/-- The bin spacing of a spectrum: its second frequency less its first. -/
def binSpacing (xs : List ℚ) : ℚ :=
  (xs.drop (xs.length / 2)).getD 1 0 - (xs.drop (xs.length / 2)).getD 0 0

theorem hps_cast {xs : List ℚ} (positive : 0 < highestValue (xs.take (xs.length / 2)))
    (harmonics : ℕ) :
    hps (xs.map (↑) : List ℝ) harmonics =
      (binSpacing xs : ℝ) * ((rationalFundamentalBin xs harmonics : ℝ) +
        vertexShift ((xs.take (xs.length / 2)).map (↑) : List ℝ)
          (rationalFundamentalBin xs harmonics)) := by
  unfold hps rationalFundamentalBin binSpacing
  rw [← firstLargest_harmonicProduct, List.length_map, ← List.map_take, ← List.map_drop, chosenBin_cast positive,
    fundamentalBin_cast, getD_cast, getD_cast]
  push_cast
  rfl

/-- The frequency where it is not moved: the bin spacing times the fundamental bin. -/
theorem hps_of_bin {xs : List ℚ} {harmonics k : ℕ}
    (positive : 0 < highestValue (xs.take (xs.length / 2)))
    (bin : rationalFundamentalBin xs harmonics = k)
    (still : ¬IsMoved (xs.take (xs.length / 2)) k) :
    hps (xs.map (↑) : List ℝ) harmonics = ((binSpacing xs * k : ℚ) : ℝ) := by
  have unmoved : ¬IsMoved ((xs.take (xs.length / 2)).map (↑) : List ℝ) k :=
    fun h => still ((isMoved_cast _ _).mp h)
  rw [hps_cast positive, bin, vertexShift]
  simp only [unmoved, ↓reduceIte, add_zero]
  push_cast
  rfl

/-- The frequency where the bins either side of the fundamental bin have one counted
magnitude: the bin spacing times the fundamental bin. The parabola through their two
logarithms has its vertex at the bin, or is level and has none. -/
theorem hps_of_equal_neighbours {xs : List ℚ} {harmonics k : ℕ}
    (positive : 0 < highestValue (xs.take (xs.length / 2)))
    (bin : rationalFundamentalBin xs harmonics = k)
    (level : countedMagnitude (xs.take (xs.length / 2)) (k - 1) =
      countedMagnitude (xs.take (xs.length / 2)) (k + 1)) :
    hps (xs.map (↑) : List ℝ) harmonics = ((binSpacing xs * k : ℚ) : ℝ) := by
  have shift : vertexShift ((xs.take (xs.length / 2)).map (↑) : List ℝ) k = 0 := by
    unfold vertexShift
    split_ifs
    · rw [countedMagnitude_cast, countedMagnitude_cast, countedMagnitude_cast, level, vertexOffset,
        sub_self, zero_div, mul_zero]
      norm_num
    · rfl
  rw [hps_cast positive, bin, shift, add_zero]
  push_cast
  rfl

namespace Bounds

/-- The two of a number limited to half a bin either way. -/
def half (a : ℚ × ℚ) : ℚ × ℚ :=
  (Max.max (-(1 / 2)) (Min.min (1 / 2) a.1), Max.max (-(1 / 2)) (Min.min (1 / 2) a.2))

end Bounds

theorem between_half {x : ℝ} {a : ℚ × ℚ} (hx : Between x a) :
    Between (max (-(1 / 2)) (min (1 / 2) x)) (Bounds.half a) := by
  obtain ⟨lower, upper⟩ := hx
  constructor
  · simp only [Bounds.half, Rat.cast_max, Rat.cast_min, Rat.cast_neg, Rat.cast_div, Rat.cast_one,
      Rat.cast_ofNat]
    exact max_le_max le_rfl (min_le_min le_rfl lower)
  · simp only [Bounds.half, Rat.cast_max, Rat.cast_min, Rat.cast_neg, Rat.cast_div, Rat.cast_one,
      Rat.cast_ofNat]
    exact max_le_max le_rfl (min_le_min le_rfl upper)

/-- The two rationals that the frequency is between when the three logarithms of the parabola
at the bin `k` are between `below`, `middle` and `above`, for a bin spacing of `spacing`. They
have the frequency between them only where the upper of the two rationals of the second
difference, `below - 2 * middle + above`, is below zero, which `hps_within` requires: the
quotient is taken with the reciprocals of the two of that difference. -/
def hpsBounds (spacing : ℚ) (k : ℕ) (below middle above : ℚ × ℚ) : ℚ × ℚ :=
  Bounds.mul (Bounds.exactly spacing)
    (Bounds.add (Bounds.exactly k)
      (Bounds.half
        (Bounds.mul (Bounds.exactly (1 / 2))
          (Bounds.div (Bounds.neg (Bounds.sub below above))
            (Bounds.neg
              (Bounds.add (Bounds.sub below (Bounds.mul (Bounds.exactly 2) middle)) above))))))

/-- The frequency where it is moved is within a bound of an expected value when the three
logarithms of the parabola are between rationals that give the frequency two rationals which
the expected value less the bound and the expected value and the bound have between them. The
parabola opens downwards: the upper of the two rationals of its second difference is below
zero. -/
theorem hps_within {xs : List ℚ} {harmonics k : ℕ} {lower centre upper : ℚ}
    {below middle above : ℚ × ℚ} {d ε : ℚ}
    (positive : 0 < highestValue (xs.take (xs.length / 2)))
    (bin : rationalFundamentalBin xs harmonics = k)
    (moved : IsMoved (xs.take (xs.length / 2)) k)
    (hl : countedMagnitude (xs.take (xs.length / 2)) (k - 1) = lower)
    (hc : countedMagnitude (xs.take (xs.length / 2)) k = centre)
    (hu : countedMagnitude (xs.take (xs.length / 2)) (k + 1) = upper)
    (hb : Between (Real.log (lower : ℝ)) below) (hm : Between (Real.log (centre : ℝ)) middle)
    (ha : Between (Real.log (upper : ℝ)) above)
    (curved :
      (Bounds.add (Bounds.sub below (Bounds.mul (Bounds.exactly 2) middle)) above).2 < 0)
    (hd : d - ε ≤ (hpsBounds (binSpacing xs) k below middle above).1 ∧
      (hpsBounds (binSpacing xs) k below middle above).2 ≤ d + ε) :
    |hps (xs.map (↑) : List ℝ) harmonics - (d : ℝ)| ≤ (ε : ℝ) := by
  have isMoved : IsMoved ((xs.take (xs.length / 2)).map (↑) : List ℝ) k :=
    (isMoved_cast _ _).mpr moved
  have difference := between_neg (between_sub hb ha)
  have second := between_neg
    (between_add (between_sub hb (between_mul (between_exactly 2) hm)) ha)
  have ratio := between_div difference second (by simpa [Bounds.neg] using curved)
  have vertex := between_half (between_mul (between_exactly (1 / 2)) ratio)
  have place := between_mul (between_exactly (binSpacing xs))
    (between_add (between_exactly (k : ℚ)) vertex)
  rw [hps_cast positive, bin, vertexShift]
  simp only [isMoved, ↓reduceIte, countedMagnitude_cast, hl, hc, hu, vertexOffset]
  refine within_of_bounds ?_ hd
  have same : (Real.log (lower : ℝ) - Real.log (upper : ℝ)) /
      (Real.log (lower : ℝ) - 2 * Real.log (centre : ℝ) + Real.log (upper : ℝ)) =
      -(Real.log (lower : ℝ) - Real.log (upper : ℝ)) /
        -(Real.log (lower : ℝ) - ((2 : ℚ) : ℝ) * Real.log (centre : ℝ) +
          Real.log (upper : ℝ)) := by
    rw [neg_div_neg_eq]
    norm_num
  rw [same]
  have halfCast : (((1 / 2 : ℚ) : ℚ) : ℝ) = 1 / 2 := by norm_num
  rw [halfCast] at place
  exact_mod_cast place

/-!
## The level law

The level of the data moves the magnitudes and leaves the frequencies. Each counted magnitude
follows the level, so that its logarithm moves by the logarithm of the level where the largest
magnitude is above zero, and is zero at every level where it is not: the scores of the
candidates move together, and the parabola through three logarithms keeps its vertex.
-/

theorem countedMagnitude_scale (magnitudes : List ℝ) {level : ℝ} (h : 0 < level) (k : ℕ) :
    countedMagnitude (magnitudes.map (level * ·)) k = level * countedMagnitude magnitudes k := by
  have floor : max 0 (level * highestValue magnitudes) = level * max 0 (highestValue magnitudes) := by
    rcases le_total (highestValue magnitudes) 0 with hn | hn
    · rw [max_eq_left (mul_nonpos_of_nonneg_of_nonpos h.le hn), max_eq_left hn, mul_zero]
    · rw [max_eq_right (mul_nonneg h.le hn), max_eq_right hn]
  unfold countedMagnitude
  rw [getD_scale, highestValue_scale _ h.le, floor, mul_left_comm, ← mul_max_of_nonneg _ _ h.le]

theorem countedMagnitude_pos_real {magnitudes : List ℝ} (positive : 0 < highestValue magnitudes)
    (k : ℕ) : 0 < countedMagnitude magnitudes k :=
  lt_max_of_lt_right (mul_pos (by positivity) (lt_max_of_lt_right positive))

theorem countedMagnitude_zero {magnitudes : List ℝ} (nonpositive : highestValue magnitudes ≤ 0)
    (k : ℕ) : countedMagnitude magnitudes k = 0 := by
  unfold countedMagnitude
  rw [max_eq_left nonpositive, mul_zero]
  apply max_eq_right
  rw [List.getD_eq_getElem?_getD]
  cases hk : magnitudes[k]? with
  | none => simp
  | some x =>
    simp only [Option.getD_some]
    exact le_trans (le_highestValue (List.mem_of_getElem? hk)) nonpositive

/-- The logarithm of each counted magnitude of the magnitudes times a level moves by one amount,
whatever the bin. -/
theorem log_countedMagnitude_scale (magnitudes : List ℝ) {level : ℝ} (h : 0 < level) :
    ∃ shift : ℝ, ∀ k, Real.log (countedMagnitude (magnitudes.map (level * ·)) k) =
      shift + Real.log (countedMagnitude magnitudes k) := by
  by_cases positive : 0 < highestValue magnitudes
  · refine ⟨Real.log level, fun k => ?_⟩
    rw [countedMagnitude_scale _ h, Real.log_mul h.ne' (countedMagnitude_pos_real positive k).ne']
  · refine ⟨0, fun k => ?_⟩
    have nonpositive := not_lt.mp positive
    have scaled : highestValue (magnitudes.map (level * ·)) ≤ 0 := by
      rw [highestValue_scale _ h.le]
      exact mul_nonpos_of_nonneg_of_nonpos h.le nonpositive
    rw [countedMagnitude_zero scaled, countedMagnitude_zero nonpositive, zero_add]

theorem firstLargest_shift (key : ℕ → ℝ) (shift : ℝ) (indices : List ℕ) :
    firstLargest (fun n => shift + key n) indices = firstLargest key indices := by
  cases indices with
  | nil => rfl
  | cons n rest => simp only [firstLargest, add_lt_add_iff_left]

theorem chosenBin_scale (magnitudes : List ℝ) {level : ℝ} (h : 0 < level) (harmonics : ℕ) :
    chosenBin (magnitudes.map (level * ·)) harmonics = chosenBin magnitudes harmonics := by
  obtain ⟨shift, logs⟩ := log_countedMagnitude_scale magnitudes h
  have scores : harmonicScore (magnitudes.map (level * ·)) harmonics =
      fun k => harmonics * shift + harmonicScore magnitudes harmonics k := by
    funext k
    unfold harmonicScore
    simp only [logs, List.sum_map_add, List.map_const', List.sum_replicate, List.length_range,
      nsmul_eq_mul]
  unfold chosenBin
  rw [scores, firstLargest_shift, List.length_map]

theorem runStart_scale (magnitudes : List ℝ) {level : ℝ} (h : 0 < level) (i : ℕ) :
    runStart (magnitudes.map (level * ·)) i = runStart magnitudes i := by
  induction i with
  | zero => rfl
  | succ i ih => simp only [runStart, getD_scale, ih, ne_eq, mul_right_inj' h.ne']

theorem isRunPeak_scale (magnitudes : List ℝ) {level : ℝ} (h : 0 < level) (i : ℕ) :
    IsRunPeak (magnitudes.map (level * ·)) i ↔ IsRunPeak magnitudes i := by
  simp only [IsRunPeak, runStart_scale _ h, getD_scale, mul_lt_mul_iff_of_pos_left h]

theorem largestPeakBelow_scale (magnitudes : List ℝ) {level : ℝ} (h : 0 < level) (chosen : ℕ) :
    largestPeakBelow (magnitudes.map (level * ·)) chosen = largestPeakBelow magnitudes chosen := by
  have values : (fun i => (magnitudes.map (level * ·)).getD i 0) =
      fun i => level * magnitudes.getD i 0 := by
    funext i
    exact getD_scale magnitudes level i
  unfold largestPeakBelow
  rw [values, firstLargest_scale _ h]
  simp only [isRunPeak_scale _ h]

theorem fundamentalBin_scale (magnitudes : List ℝ) {level : ℝ} (h : 0 < level) (chosen : ℕ) :
    fundamentalBin (magnitudes.map (level * ·)) chosen = fundamentalBin magnitudes chosen := by
  unfold fundamentalBin
  rw [largestPeakBelow_scale _ h]
  cases largestPeakBelow magnitudes chosen with
  | none => rfl
  | some j =>
    simp only [getD_scale, mul_left_comm (1 / 10 : ℝ) level, mul_lt_mul_iff_of_pos_left h]

theorem isMoved_scale (magnitudes : List ℝ) {level : ℝ} (h : 0 < level) (k : ℕ) :
    IsMoved (magnitudes.map (level * ·)) k ↔ IsMoved magnitudes k := by
  simp only [IsMoved, getD_scale, mul_le_mul_iff_of_pos_left h, List.length_map]

theorem vertexOffset_shift (below middle above shift : ℝ) :
    vertexOffset (shift + below) (shift + middle) (shift + above) =
      vertexOffset below middle above := by
  unfold vertexOffset
  congr 2 <;> ring

theorem vertexShift_scale (magnitudes : List ℝ) {level : ℝ} (h : 0 < level) (k : ℕ) :
    vertexShift (magnitudes.map (level * ·)) k = vertexShift magnitudes k := by
  obtain ⟨shift, logs⟩ := log_countedMagnitude_scale magnitudes h
  unfold vertexShift
  simp only [isMoved_scale _ h, logs, vertexOffset_shift]

/-- `level`: unit. -/
theorem hps_level (xs : List ℝ) (harmonics : ℕ) {level : ℝ} (h : 0 < level) :
    hps (amplitudesTimes level xs) harmonics = hps xs harmonics := by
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
  unfold hps
  rw [half, taken, dropped, chosenBin_scale _ h, fundamentalBin_scale _ h, vertexShift_scale _ h]

end XtractSpec
