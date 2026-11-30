/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Harmonics
import XtractSpec.Interval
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
the peaks and the fundamental bin are comparisons of rationals too. A
theorem about a record then needs the three logarithms of the parabola,
each placed between two rationals by LeanCert, by interval arithmetic that
the kernel checks, and `hps_within` takes those to two rationals that the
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

/-- The sum of the logarithms of rationals above zero is the logarithm of their product. -/
theorem sum_log_eq_log_prod {qs : List ℚ} (positive : ∀ q ∈ qs, 0 < q) :
    (qs.map fun q : ℚ => Real.log (q : ℝ)).sum = Real.log ((qs.prod : ℚ) : ℝ) := by
  induction qs with
  | nil => simp
  | cons q rest ih =>
    have first : (0 : ℝ) < (q : ℝ) := by exact_mod_cast positive q (by simp)
    have others : (0 : ℝ) < ((rest.prod : ℚ) : ℝ) := by
      exact_mod_cast List.prod_pos fun x hx => positive x (by simp [hx])
    rw [List.map_cons, List.sum_cons, List.prod_cons, Rat.cast_mul,
      Real.log_mul first.ne' others.ne', ih fun x hx => positive x (by simp [hx])]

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
    ((firstLargest (harmonicProduct (xs.take (xs.length / 2)) harmonics)
      (candidateBins (xs.take (xs.length / 2)).length harmonics)).getD 0)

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
  rw [List.length_map, ← List.map_take, ← List.map_drop, chosenBin_cast positive,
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
  (max (-(1 / 2)) (min (1 / 2) a.1), max (-(1 / 2)) (min (1 / 2) a.2))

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

end XtractSpec
