/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Spectra
import XtractSpec.Split

/-!
# The Welch estimate of a power spectral density

The definition in `src/features.json` of `welch_spectrum`. The series is read
in segments of `L` values that start half a segment apart, the segments of
`coherence`: each less its mean and times the Hann window of `L` places. The
density of a bin below half the segment length is the mean over the segments
of the squared magnitude of that bin of the transform of each, over the sum of
the squares of the window. The result is the density of each bin, then the
frequency of each, the sample rate over `L` apart.

A record takes `fixedWelch_within_of_bins`, with the bins of each segment by
the split of `Split.lean` over the integers of `Fixed.lean`, as a list that a
theorem about that segment shows them to be. The sums over the segments and
the sum of the squares of the window are sums of integers, and the quotient is
taken over the rationals that they stand for. The frequencies are rationals,
which the kernel compares with the expected values itself.

A definition is the feature's only where the feature gives a result. The
library refuses a segment length that is not a power of two of at least 2 or
that is longer than the series, and a sample rate that is not above 0.
-/

namespace XtractSpec

/-- The sum of the squares of the Hann window of `L` places. -/
noncomputable def hannSquares (L : ℕ) : ℝ :=
  ((List.range L).map fun n => hann L n ^ 2).sum

/-- The squared magnitude of bin `k` of each segment of `L` values. -/
noncomputable def segmentPowers (xs : List ℝ) (L k : ℕ) : List ℝ :=
  (segmentStarts xs.length L).map fun s =>
    (segmentBin (windowedSegment xs L s) L k).1 ^ 2 +
      (segmentBin (windowedSegment xs L s) L k).2 ^ 2

/-- The density of each bin below half the segment length: the mean over the segments of its
squared magnitude, over the sum of the squares of the window. -/
noncomputable def welchDensities (xs : List ℝ) (L : ℕ) : List ℝ :=
  (List.range (L / 2)).map fun k =>
    (segmentPowers xs L k).sum / ((segmentStarts xs.length L).length * hannSquares L)

/-- The density of each bin, then the frequency of each bin. -/
noncomputable def welchSpectrum (xs : List ℝ) (L : ℕ) (rate : ℝ) : List ℝ :=
  welchDensities xs L ++ binFrequencies (L / 2) (rate / L)

/-!
## The laws

The laws that `invariance` states for `welch_spectrum` in `src/features.json`,
and the law of its level. The level of the series moves both parts of every bin
of a segment, and so its squared magnitude by the square of the level; the
result keeps the frequencies of its bins. A value added to every element is in
the mean of every segment, which is taken off.
-/

theorem segmentPowers_scale (xs : List ℝ) (level : ℝ) (L k : ℕ) :
    segmentPowers (xs.map (level * ·)) L k = (segmentPowers xs L k).map (level ^ 2 * ·) := by
  simp only [segmentPowers, List.length_map, List.map_map, windowedSegment_scale,
    segmentBin_scale]
  apply List.map_congr_left
  intro s _
  simp only [Function.comp_apply]
  ring

theorem welchDensities_scale (xs : List ℝ) (level : ℝ) (L : ℕ) :
    welchDensities (xs.map (level * ·)) L = (welchDensities xs L).map (level ^ 2 * ·) := by
  unfold welchDensities
  rw [List.map_map]
  apply List.map_congr_left
  intro k _
  simp only [Function.comp_apply, segmentPowers_scale, List.length_map]
  rw [List.sum_map_mul_left, List.map_id', mul_div_assoc]

/-- `level`: unit. -/
theorem welchSpectrum_level (xs : List ℝ) (L : ℕ) (rate level : ℝ) :
    welchSpectrum (xs.map (level * ·)) L rate =
      amplitudesTimes (level ^ 2) (welchSpectrum xs L rate) := by
  unfold welchSpectrum
  rw [amplitudesTimes_append _ (by simp [welchDensities, binFrequencies]), welchDensities_scale]

/-- `sign`: unchanged. -/
theorem welchSpectrum_neg (xs : List ℝ) (L : ℕ) (rate : ℝ) :
    welchSpectrum (xs.map (-·)) L rate = welchSpectrum xs L rate := by
  have negated : (fun x : ℝ => -x) = fun x => -1 * x := by
    funext x
    ring
  unfold welchSpectrum
  rw [negated, welchDensities_scale]
  simp

theorem windowedSegment_offset (xs : List ℝ) (c : ℝ) (L start : ℕ) :
    windowedSegment (xs.map (· + c)) L start = windowedSegment xs L start := by
  unfold windowedSegment
  rw [← List.map_drop, ← List.map_take]
  by_cases h : (xs.drop start).take L = []
  · simp [h]
  · rw [mean_offset _ c h, List.zipIdx_map, List.map_map]
    apply List.map_congr_left
    intro p _
    simp only [Function.comp_apply, Prod.map, id]
    ring

/-- `offset`: unchanged. -/
theorem welchSpectrum_offset (xs : List ℝ) (c : ℝ) (L : ℕ) (rate : ℝ) :
    welchSpectrum (xs.map (· + c)) L rate = welchSpectrum xs L rate := by
  simp only [welchSpectrum, welchDensities, segmentPowers, List.length_map,
    windowedSegment_offset]

/-!
## The densities of a series of rationals
-/

/-- The integers either side of the sum of the squares of a window. -/
def fixedWindowSquares (window : List FixedBounds) : FixedBounds :=
  FixedBounds.sum (window.map fun w => FixedBounds.mul w w)

theorem fixedWindowSquares_hold (L : ℕ) :
    Fixed (hannSquares L) (fixedWindowSquares (fixedHann L)) := by
  unfold hannSquares fixedWindowSquares
  refine fixed_sum_map (fixedHann_hold L) _ _ fun n b hb => ?_
  rw [sq]
  exact fixed_mul hb hb

/-- The two rationals either side of the count of the segments times the sum of the squares of
the window. -/
def fixedWelchDivisor (window : List FixedBounds) (segments : ℕ) : ℚ × ℚ :=
  Bounds.mul (Bounds.exactly (segments : ℚ)) (fixedWindowSquares window).toRat

/-- The integers either side of the sum of the squared magnitudes of bin `k` of each segment. -/
def fixedPower (tables : List (List ComplexFixed)) (k : ℕ) : FixedBounds :=
  FixedBounds.sum (tables.map fun bins =>
    FixedBounds.add
      (FixedBounds.mul (bins.getD k ((0, 0), (0, 0))).1 (bins.getD k ((0, 0), (0, 0))).1)
      (FixedBounds.mul (bins.getD k ((0, 0), (0, 0))).2 (bins.getD k ((0, 0), (0, 0))).2))

/-- The two rationals either side of the density of bin `k`, from the bins of each segment. -/
def fixedDensityBounds (window : List FixedBounds) (tables : List (List ComplexFixed)) (k : ℕ) :
    ℚ × ℚ :=
  Bounds.div (fixedPower tables k).toRat (fixedWelchDivisor window tables.length)

/-- For each segment of a series, the bounds of its bins. -/
def fixedWelchBins (p : ℕ) (qs : List ℚ) : List (List ComplexFixed) :=
  (segmentStarts qs.length (2 ^ p)).map fun s =>
    fixedBins p (fixedWindowed qs (fixedHann (2 ^ p)) (2 ^ p) s)

/-- The densities of a series of rationals, with segments of `2 ^ (q + 1)` values, are between
the bounds that the split computes, when the lower bound of the divisor is above 0. -/
theorem between_welchDensities {qs : List ℚ} {q : ℕ} (hfit : 2 ^ (q + 1) ≤ qs.length)
    (positive : 0 < (fixedWelchDivisor (fixedHann (2 ^ (q + 1)))
      (fixedWelchBins (q + 1) qs).length).1) :
    List.Forall₂ Between (welchDensities (qs.map (↑) : List ℝ) (2 ^ (q + 1)))
      ((List.range (2 ^ (q + 1) / 2)).map
        (fixedDensityBounds (fixedHann (2 ^ (q + 1))) (fixedWelchBins (q + 1) qs))) := by
  have hhalf : 2 ^ (q + 1) / 2 = 2 ^ q := by rw [pow_succ]; exact Nat.mul_div_cancel _ (by norm_num)
  have segments : (fixedWelchBins (q + 1) qs).length =
      (segmentStarts qs.length (2 ^ (q + 1))).length := by
    simp [fixedWelchBins]
  unfold welchDensities
  rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  intro k hk
  rw [hhalf, List.mem_range] at hk
  have power : Fixed (segmentPowers (qs.map (↑) : List ℝ) (2 ^ (q + 1)) k).sum
      (fixedPower (fixedWelchBins (q + 1) qs) k) := by
    unfold segmentPowers fixedPower fixedWelchBins
    rw [List.length_map, List.map_map]
    refine fixed_sum ?_
    rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
    intro s hs
    have bin := fixedBins_segment (qs := qs) (q := q) (start := s)
      (segmentStart_add_le hfit hs) hk
    rw [sq, sq]
    exact fixed_add (fixed_mul bin.1 bin.1) (fixed_mul bin.2 bin.2)
  have count : Between ((segmentStarts (qs.map (↑) : List ℝ).length (2 ^ (q + 1))).length : ℝ)
      (Bounds.exactly (((fixedWelchBins (q + 1) qs).length : ℕ) : ℚ)) := by
    rw [List.length_map, segments]
    simpa using between_exactly (((segmentStarts qs.length (2 ^ (q + 1))).length : ℕ) : ℚ)
  exact between_div power (between_mul count (fixedWindowSquares_hold (2 ^ (q + 1)))) positive

/-- The Welch spectrum of a series of rationals, with segments of `L` values, a power of two,
is within the stated bounds of the expected values when the bounds of the densities are that
the lists of the bins of each segment give, and the frequencies are. `tables` has a list for
each segment, which a theorem for each shows to be the bins that the split computes, and
`window` is the list that the window is. -/
theorem fixedWelch_within_of_bins {qs : List ℚ} {p L : ℕ} {rate : ℚ}
    {expected frequencies : List (ℚ × ℚ)} {starts : List ℕ} {window : List FixedBounds}
    {tables : List (List ComplexFixed)}
    (hp : 0 < p) (hL : L = 2 ^ p) (hfit : L ≤ qs.length)
    (hstarts : segmentStarts qs.length L = starts) (hwindow : fixedHann L = window)
    (htables : List.Forall₂
      (fun s table => fixedBins p (fixedWindowed qs (fixedHann L) L s) = table) starts tables)
    (positive : 0 < (fixedWelchDivisor window tables.length).1)
    (hd : BoundsWithin ((List.range (L / 2)).map (fixedDensityBounds window tables)) expected)
    (hf : EachWithin (binFrequencies (L / 2) (rate / L)) frequencies) :
    EachWithin (welchSpectrum (qs.map (↑) : List ℝ) L (rate : ℝ)) (expected ++ frequencies) := by
  subst hL hwindow
  obtain ⟨q, rfl⟩ := Nat.exists_eq_add_one_of_ne_zero (Nat.pos_iff_ne_zero.mp hp)
  have bins : fixedWelchBins (q + 1) qs = tables := by
    unfold fixedWelchBins
    rw [hstarts]
    exact map_eq_of_forall₂ htables
  subst bins
  unfold welchSpectrum
  refine eachWithin_append (eachWithin_of_between (between_welchDensities hfit positive) hd) ?_
  refine eachWithin_of_rat ?_ hf
  rw [← binFrequencies_cast]
  push_cast
  rfl

end XtractSpec
