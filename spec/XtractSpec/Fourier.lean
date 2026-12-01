/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Interval
import XtractSpec.Statistics
import XtractSpec.Trigonometry

/-!
# The discrete Fourier transform of a series

The definition in `src/features.json` of `spectrum`: for each bin `m` below
half the count `N` of the values, the real part of the sum of each value
`x_n` times `e^{-2πimn/N}`, over `N`, then the imaginary part of each. The
real part is the sum of each value times the cosine of `2π m n / N` and the
imaginary part the opposite of the sum of each value times the sine.

A theorem about a record has a theorem for the cosine and one for the sine
of each part `k` of a turn of `N`, which places it between two decimals by
the Taylor enclosure of `Trigonometry.lean`, and `spectrum_within` carries
those through the sums: the angle of `m n` parts is that of the remainder of
`m n` after division by `N`, whole turns less.

The definition of `coherence`: the series is two frames of `M` values,
each cut into segments of `L` values that start half a segment apart, each
segment less its mean and times the Hann window, and for each bin `k` below
`L / 2` the squared magnitude of the sum over the segments of the bin of the
first frame times the conjugate of that of the second, over the product of
the sums of the squared magnitudes of each, limited to 1. A bin where either
sum is 0 has a coherence of 0, and the library gives no result when every bin
does. A theorem about a record places the window and the transform of each
segment by the same tables of cosines and sines, carries those through the
sums and the quotient, and needs the lower bound of each sum of squared
magnitudes above 0.

The library refuses a count that is not a power of two of at least 2, and
for `coherence` a segment length that is not a power of two of at least 2 or
a count below three segments of each frame.
-/

namespace XtractSpec

/-- The real part of bin `m` of the transform of the values, over their count: the sum of each
value times the cosine of `2π m n / N`, where `n` is its place, over the count `N`. -/
noncomputable def binReal (xs : List ℝ) (m : ℕ) : ℝ :=
  (xs.zipIdx.map fun p => p.1 * Real.cos (2 * Real.pi * (m * p.2 : ℕ) / xs.length)).sum /
    xs.length

/-- The imaginary part of bin `m` of the transform of the values, over their count: the
opposite of the sum of each value times the sine of `2π m n / N`, over the count `N`. -/
noncomputable def binImaginary (xs : List ℝ) (m : ℕ) : ℝ :=
  -(xs.zipIdx.map fun p => p.1 * Real.sin (2 * Real.pi * (m * p.2 : ℕ) / xs.length)).sum /
    xs.length

/-- The real part of each bin below half the count, then the imaginary part of each. -/
noncomputable def spectrum (xs : List ℝ) : List ℝ :=
  (List.range (xs.length / 2)).map (binReal xs) ++
    (List.range (xs.length / 2)).map (binImaginary xs)

/-!
## Laws

The level law and the law that `invariance` states for `spectrum` in
`src/features.json`.
-/

theorem binReal_scale (xs : List ℝ) (level : ℝ) (m : ℕ) :
    binReal (xs.map (level * ·)) m = level * binReal xs m := by
  simp only [binReal, List.length_map, List.zipIdx_map, List.map_map, Function.comp_def,
    Prod.map, id, mul_assoc, List.sum_map_mul_left, mul_div_assoc]

theorem binImaginary_scale (xs : List ℝ) (level : ℝ) (m : ℕ) :
    binImaginary (xs.map (level * ·)) m = level * binImaginary xs m := by
  simp only [binImaginary, List.length_map, List.zipIdx_map, List.map_map, Function.comp_def,
    Prod.map, id, mul_assoc, List.sum_map_mul_left]
  ring

/-- `level`: unit. -/
theorem spectrum_level (xs : List ℝ) (level : ℝ) :
    spectrum (xs.map (level * ·)) = (spectrum xs).map (level * ·) := by
  simp only [spectrum, List.length_map, List.map_append, List.map_map]
  congr 1 <;> apply List.map_congr_left <;> intro m _
  · exact binReal_scale xs level m
  · exact binImaginary_scale xs level m

/-- `sign`: negated. -/
theorem spectrum_neg (xs : List ℝ) : spectrum (xs.map (-·)) = (spectrum xs).map (-·) := by
  have negated : (fun x : ℝ => -x) = fun x => -1 * x := by
    funext x
    ring
  rw [negated]
  exact spectrum_level xs (-1)

/-! ## Bounds of a spectrum of rationals -/

/-- The bounds of the sum of each value times the function of its angle, for bin `m`: the bounds
of the function at the part `m n` of a turn of the count, which `table` gives at the remainder
of `m n` after division by the count. -/
def turnSumBounds (qs : List ℚ) (table : List (ℚ × ℚ)) (m : ℕ) : ℚ × ℚ :=
  Bounds.sum (qs.zipIdx.map fun p =>
    Bounds.mul (Bounds.exactly p.1) (table.getD (m * p.2 % qs.length) (0, 0)))

/-- The bounds of the real part of each bin, then those of the imaginary part of each, from the
bounds of the cosine and of the sine of each part of a turn of the count. -/
def spectrumBounds (qs : List ℚ) (cosines sines : List (ℚ × ℚ)) : List (ℚ × ℚ) :=
  (List.range (qs.length / 2)).map (fun m =>
      Bounds.mul (turnSumBounds qs cosines m) (Bounds.exactly (1 / qs.length))) ++
    (List.range (qs.length / 2)).map (fun m =>
      Bounds.neg (Bounds.mul (turnSumBounds qs sines m) (Bounds.exactly (1 / qs.length))))

theorem between_of_table {f : ℕ → ℝ} {table : List (ℚ × ℚ)} {count : ℕ}
    (h : List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (f k) b) (List.range count) table)
    {k : ℕ} (hk : k < count) : Between (f k) (table.getD k (0, 0)) := by
  have lengths := h.length_eq
  rw [List.length_range] at lengths
  have pointwise := List.forall₂_iff_get.mp h
  have entry := pointwise.2 k (by simpa using hk) (by omega)
  rw [List.getD_eq_getElem _ _ (show k < table.length by omega)]
  simpa using entry

/-- The sum of each value times a function of its angle that a whole number of turns leaves
unchanged is between the bounds that a table of the function at each part of a turn gives. -/
theorem between_turnSum {qs : List ℚ} {table : List (ℚ × ℚ)} (f : ℝ → ℝ)
    (periodic : ∀ j : ℕ, 0 < qs.length →
      f (2 * Real.pi * j / qs.length) = f (2 * Real.pi * (j % qs.length : ℕ) / qs.length))
    (h : List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (f (2 * Real.pi * k / qs.length)) b)
      (List.range qs.length) table) (m : ℕ) :
    Between ((qs.map (↑) : List ℝ).zipIdx.map fun p =>
        p.1 * f (2 * Real.pi * (m * p.2 : ℕ) / (qs.map (↑) : List ℝ).length)).sum
      (turnSumBounds qs table m) := by
  unfold turnSumBounds
  apply between_sum
  rw [List.length_map, List.zipIdx_map, List.map_map, List.forall₂_map_left_iff,
    List.forall₂_map_right_iff, List.forall₂_same]
  intro p hp
  have inside := List.mem_zipIdx' (x := p.1) (i := p.2) hp
  have positive : 0 < qs.length := by omega
  have entry := between_of_table (f := fun k => f (2 * Real.pi * k / qs.length)) h
    (Nat.mod_lt (m * p.2) positive)
  simp only [Function.comp_apply, Prod.map, id]
  rw [periodic _ positive]
  exact between_mul (between_exactly p.1) entry

/-- The real part of a bin is between the bounds that the table of the cosines gives. -/
theorem between_binReal {qs : List ℚ} {cosines : List (ℚ × ℚ)}
    (hcos : List.Forall₂
      (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * k / qs.length)) b)
      (List.range qs.length) cosines) (m : ℕ) :
    Between (binReal (qs.map (↑) : List ℝ) m)
      (Bounds.mul (turnSumBounds qs cosines m) (Bounds.exactly (1 / qs.length))) := by
  have sum := between_turnSum Real.cos (fun j hj => cos_turn_mod j qs.length hj) hcos m
  have scaled := between_mul sum (between_exactly (1 / qs.length))
  unfold binReal
  rw [div_eq_mul_inv]
  simpa using scaled

/-- The imaginary part of a bin is between the bounds that the table of the sines gives. -/
theorem between_binImaginary {qs : List ℚ} {sines : List (ℚ × ℚ)}
    (hsin : List.Forall₂
      (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.sin (2 * Real.pi * k / qs.length)) b)
      (List.range qs.length) sines) (m : ℕ) :
    Between (binImaginary (qs.map (↑) : List ℝ) m)
      (Bounds.neg (Bounds.mul (turnSumBounds qs sines m) (Bounds.exactly (1 / qs.length)))) := by
  have sum := between_turnSum Real.sin (fun j hj => sin_turn_mod j qs.length hj) hsin m
  have scaled := between_neg (between_mul sum (between_exactly (1 / qs.length)))
  unfold binImaginary
  rw [neg_div, div_eq_mul_inv]
  simpa using scaled

/-- The spectrum is within the expected values when the bounds that the tables of the cosines
and the sines give are. -/
theorem spectrum_within {qs : List ℚ} {count : ℕ} {cosines sines expected : List (ℚ × ℚ)}
    (hcount : qs.length = count)
    (hcos : List.Forall₂
      (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * k / count)) b)
      (List.range count) cosines)
    (hsin : List.Forall₂
      (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.sin (2 * Real.pi * k / count)) b)
      (List.range count) sines)
    (hd : BoundsWithin (spectrumBounds qs cosines sines) expected) :
    EachWithin (spectrum (qs.map (↑) : List ℝ)) expected := by
  subst hcount
  refine eachWithin_of_between ?_ hd
  unfold spectrum spectrumBounds
  rw [List.length_map]
  apply List.rel_append
  · rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
    intro m _
    exact between_binReal hcos m
  · rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
    intro m _
    exact between_binImaginary hsin m

/-! ## Sums over the parts of a turn of values with bounds -/

/-- The sum of each value times a function of its angle, from place `start` on, is between the
bounds that a table of the function at each part of a turn gives, for values each between bounds
of their own. -/
theorem between_turnSum_from {vs : List ℝ} {bs : List (ℚ × ℚ)} (hv : List.Forall₂ Between vs bs)
    {table : List (ℚ × ℚ)} {L : ℕ} (f : ℝ → ℝ)
    (periodic : ∀ j : ℕ, f (2 * Real.pi * j / L) = f (2 * Real.pi * (j % L : ℕ) / L))
    (htable : List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (f (2 * Real.pi * k / L)) b)
      (List.range L) table) (positive : 0 < L) (k start : ℕ) :
    Between ((vs.zipIdx start).map fun p => p.1 * f (2 * Real.pi * (k * p.2 : ℕ) / L)).sum
      (Bounds.sum ((bs.zipIdx start).map fun p =>
        Bounds.mul p.1 (table.getD (k * p.2 % L) (0, 0)))) := by
  induction hv generalizing start with
  | nil => simp [Between, Bounds.sum]
  | cons head _ ih =>
    simp only [List.zipIdx_cons, List.map_cons, List.sum_cons]
    have entry := between_of_table (f := fun j => f (2 * Real.pi * j / L)) htable
      (Nat.mod_lt (k * start) positive)
    have term := between_mul head entry
    rw [← periodic] at term
    exact between_add term (ih (start + 1))

/-! ## Coherence -/

/-- The Hann window of `L` places at place `n`: 1/2 less 1/2 times the cosine of `2π n / L`. -/
noncomputable def hann (L n : ℕ) : ℝ := 1 / 2 - 1 / 2 * Real.cos (2 * Real.pi * n / L)

/-- The `L` values from place `start`, each less their mean and times the window at its place. -/
noncomputable def windowedSegment (xs : List ℝ) (L start : ℕ) : List ℝ :=
  ((xs.drop start).take L).zipIdx.map fun p =>
    (p.1 - mean ((xs.drop start).take L)) * hann L p.2

/-- The real and the imaginary part of bin `k` of the transform of a segment of `L` values. -/
noncomputable def segmentBin (segment : List ℝ) (L k : ℕ) : ℝ × ℝ :=
  ((segment.zipIdx.map fun p => p.1 * Real.cos (2 * Real.pi * (k * p.2 : ℕ) / L)).sum,
    -(segment.zipIdx.map fun p => p.1 * Real.sin (2 * Real.pi * (k * p.2 : ℕ) / L)).sum)

/-- The starts of the segments of `L` values, half a segment apart, that `M` values hold. -/
def segmentStarts (M L : ℕ) : List ℕ :=
  (List.range (2 * (M - L) / L + 1)).map (· * (L / 2))

/-- For each segment, bin `k` of the first frame and bin `k` of the second, where the first
frame is the first half of the values and the second the rest. -/
noncomputable def segmentPairs (xs : List ℝ) (L k : ℕ) : List ((ℝ × ℝ) × (ℝ × ℝ)) :=
  (segmentStarts (xs.length / 2) L).map fun s =>
    (segmentBin (windowedSegment xs L s) L k,
      segmentBin (windowedSegment (xs.drop (xs.length / 2)) L s) L k)

/-- The squared magnitude of the sum of each bin of the first frame times the conjugate of the
bin of the second, over the product of the sums of the squared magnitudes of each, limited to 1,
and 0 when either sum is 0. -/
noncomputable def pairCoherence (pairs : List ((ℝ × ℝ) × (ℝ × ℝ))) : ℝ :=
  if (pairs.map fun b => b.1.1 ^ 2 + b.1.2 ^ 2).sum = 0 ∨
      (pairs.map fun b => b.2.1 ^ 2 + b.2.2 ^ 2).sum = 0 then 0
  else min 1 ((((pairs.map fun b => b.1.1 * b.2.1 + b.1.2 * b.2.2).sum) ^ 2 +
      ((pairs.map fun b => b.1.2 * b.2.1 - b.1.1 * b.2.2).sum) ^ 2) /
    ((pairs.map fun b => b.1.1 ^ 2 + b.1.2 ^ 2).sum * (pairs.map fun b => b.2.1 ^ 2 + b.2.2 ^ 2).sum))

/-- The coherence of each bin below half the segment length. -/
noncomputable def coherence (xs : List ℝ) (L : ℕ) : List ℝ :=
  (List.range (L / 2)).map fun k => pairCoherence (segmentPairs xs L k)

/-! ### Laws -/

theorem mean_scale (xs : List ℝ) (level : ℝ) : mean (xs.map (level * ·)) = level * mean xs := by
  have total : (xs.map (level * ·)).sum = level * xs.sum := by
    induction xs with
    | nil => simp
    | cons x rest ih =>
      simp only [List.map_cons, List.sum_cons, ih]
      ring
  simp only [mean, List.length_map, total, mul_div_assoc]

theorem windowedSegment_scale (xs : List ℝ) (level : ℝ) (L start : ℕ) :
    windowedSegment (xs.map (level * ·)) L start = (windowedSegment xs L start).map (level * ·) := by
  simp only [windowedSegment, ← List.map_drop, ← List.map_take, List.zipIdx_map, List.map_map,
    mean_scale]
  apply List.map_congr_left
  intro p _
  simp only [Function.comp_apply, Prod.map, id]
  ring

theorem segmentBin_scale (segment : List ℝ) (level : ℝ) (L k : ℕ) :
    segmentBin (segment.map (level * ·)) L k =
      (level * (segmentBin segment L k).1, level * (segmentBin segment L k).2) := by
  simp only [segmentBin, List.zipIdx_map, List.map_map, Function.comp_def, Prod.map, id,
    mul_assoc, List.sum_map_mul_left]
  ext
  · rfl
  · simp only
    ring

theorem pairCoherence_scale (pairs : List ((ℝ × ℝ) × (ℝ × ℝ))) {level : ℝ} (h : level ≠ 0) :
    pairCoherence (pairs.map fun b =>
        ((level * b.1.1, level * b.1.2), (level * b.2.1, level * b.2.2))) =
      pairCoherence pairs := by
  have square : level ^ 2 ≠ 0 := pow_ne_zero 2 h
  have first : ((pairs.map fun b =>
        ((level * b.1.1, level * b.1.2), (level * b.2.1, level * b.2.2))).map
          fun b => b.1.1 ^ 2 + b.1.2 ^ 2).sum = level ^ 2 * (pairs.map fun b => b.1.1 ^ 2 + b.1.2 ^ 2).sum := by
    rw [List.map_map, ← List.sum_map_mul_left]
    congr 1
    apply List.map_congr_left
    intro b _
    simp only [Function.comp_apply]
    ring
  have second : ((pairs.map fun b =>
        ((level * b.1.1, level * b.1.2), (level * b.2.1, level * b.2.2))).map
          fun b => b.2.1 ^ 2 + b.2.2 ^ 2).sum = level ^ 2 * (pairs.map fun b => b.2.1 ^ 2 + b.2.2 ^ 2).sum := by
    rw [List.map_map, ← List.sum_map_mul_left]
    congr 1
    apply List.map_congr_left
    intro b _
    simp only [Function.comp_apply]
    ring
  have real : ((pairs.map fun b =>
        ((level * b.1.1, level * b.1.2), (level * b.2.1, level * b.2.2))).map
          fun b => b.1.1 * b.2.1 + b.1.2 * b.2.2).sum =
      level ^ 2 * (pairs.map fun b => b.1.1 * b.2.1 + b.1.2 * b.2.2).sum := by
    rw [List.map_map, ← List.sum_map_mul_left]
    congr 1
    apply List.map_congr_left
    intro b _
    simp only [Function.comp_apply]
    ring
  have imaginary : ((pairs.map fun b =>
        ((level * b.1.1, level * b.1.2), (level * b.2.1, level * b.2.2))).map
          fun b => b.1.2 * b.2.1 - b.1.1 * b.2.2).sum =
      level ^ 2 * (pairs.map fun b => b.1.2 * b.2.1 - b.1.1 * b.2.2).sum := by
    rw [List.map_map, ← List.sum_map_mul_left]
    congr 1
    apply List.map_congr_left
    intro b _
    simp only [Function.comp_apply]
    ring
  unfold pairCoherence
  rw [first, second, real, imaginary]
  simp only [mul_eq_zero, square, false_or]
  split_ifs
  · rfl
  · congr 1
    field_simp

theorem coherence_scale (xs : List ℝ) (L : ℕ) {level : ℝ} (h : level ≠ 0) :
    coherence (xs.map (level * ·)) L = coherence xs L := by
  unfold coherence
  apply List.map_congr_left
  intro k _
  have pairs : segmentPairs (xs.map (level * ·)) L k = (segmentPairs xs L k).map fun b =>
      ((level * b.1.1, level * b.1.2), (level * b.2.1, level * b.2.2)) := by
    simp only [segmentPairs, List.length_map, List.map_map, ← List.map_drop, windowedSegment_scale,
      segmentBin_scale]
    rfl
  rw [pairs, pairCoherence_scale _ h]

/-- `level`: unit. -/
theorem coherence_level (xs : List ℝ) (L : ℕ) {level : ℝ} (h : 0 < level) :
    coherence (xs.map (level * ·)) L = coherence xs L :=
  coherence_scale xs L h.ne'

/-- `sign`: unchanged. -/
theorem coherence_neg (xs : List ℝ) (L : ℕ) : coherence (xs.map (-·)) L = coherence xs L := by
  have negated : (fun x : ℝ => -x) = fun x => -1 * x := by
    funext x
    ring
  rw [negated]
  exact coherence_scale xs L (by norm_num)

/-- Every segment of `L` values ends within the `M` values when `L` is at most `M`. -/
theorem segmentStart_add_le {M L s : ℕ} (hL : L ≤ M) (hs : s ∈ segmentStarts M L) :
    s + L ≤ M := by
  simp only [segmentStarts, List.mem_map, List.mem_range] at hs
  obtain ⟨i, hi, rfl⟩ := hs
  have hq : i ≤ 2 * (M - L) / L := by omega
  have halves : i * (L / 2) * 2 ≤ i * L := by
    rw [Nat.mul_assoc]
    exact Nat.mul_le_mul_left i (Nat.div_mul_le_self L 2)
  have whole : i * L ≤ 2 * (M - L) :=
    le_trans (Nat.mul_le_mul_right L hq) (Nat.div_mul_le_self _ L)
  generalize i * (L / 2) = a at halves ⊢
  generalize i * L = b at halves whole
  omega

theorem windowedSegment_append {xs ys : List ℝ} {L s : ℕ} (fits : s + L ≤ xs.length) :
    windowedSegment (xs ++ ys) L s = windowedSegment xs L s := by
  have within : L ≤ (xs.drop s).length := by
    rw [List.length_drop]
    omega
  unfold windowedSegment
  rw [List.drop_append_of_le_length (by omega), List.take_append_of_le_length within]

theorem pairCoherence_swap (pairs : List ((ℝ × ℝ) × (ℝ × ℝ))) :
    pairCoherence (pairs.map fun b => (b.2, b.1)) = pairCoherence pairs := by
  have real : ((pairs.map fun b => (b.2, b.1)).map fun b => b.1.1 * b.2.1 + b.1.2 * b.2.2).sum =
      (pairs.map fun b => b.1.1 * b.2.1 + b.1.2 * b.2.2).sum := by
    rw [List.map_map]
    congr 1
    apply List.map_congr_left
    intro b _
    simp only [Function.comp_apply]
    ring
  have imaginary :
      ((pairs.map fun b => (b.2, b.1)).map fun b => b.1.2 * b.2.1 - b.1.1 * b.2.2).sum =
        -(pairs.map fun b => b.1.2 * b.2.1 - b.1.1 * b.2.2).sum := by
    clear real
    induction pairs with
    | nil => simp
    | cons b rest ih =>
      simp only [List.map_cons, List.sum_cons, ih]
      ring
  unfold pairCoherence
  rw [real, imaginary]
  simp only [List.map_map, Function.comp_def, neg_sq]
  split_ifs with first second second
  · rfl
  · exact absurd first.symm second
  · exact absurd second.symm first
  · rw [mul_comm]

/-- `swap`: unchanged. -/
theorem coherence_swap {first second : List ℝ} (h : first.length = second.length) {L : ℕ}
    (hL : L ≤ first.length) : coherence (second ++ first) L = coherence (first ++ second) L := by
  have half : (second ++ first).length / 2 = first.length := by
    rw [List.length_append, h]
    omega
  have half' : (first ++ second).length / 2 = first.length := by
    rw [List.length_append, h]
    omega
  unfold coherence
  apply List.map_congr_left
  intro k _
  have pairs : segmentPairs (second ++ first) L k =
      (segmentPairs (first ++ second) L k).map fun b => (b.2, b.1) := by
    unfold segmentPairs
    rw [half, half', List.map_map]
    apply List.map_congr_left
    intro s hs
    have fits := segmentStart_add_le hL hs
    simp only [Function.comp_apply]
    rw [List.drop_left' h.symm, List.drop_left' rfl, windowedSegment_append (by omega),
      windowedSegment_append fits]
  rw [pairs, pairCoherence_swap]

/-! ### Bounds of the coherence of a series of rationals -/

/-- The bounds of the window at place `n`, from the bounds of the cosine of `n` parts of a
turn. -/
def hannBounds (cosines : List (ℚ × ℚ)) (n : ℕ) : ℚ × ℚ :=
  Bounds.sub (Bounds.exactly (1 / 2)) (Bounds.mul (Bounds.exactly (1 / 2)) (cosines.getD n (0, 0)))

/-- The bounds of each value of the windowed segment from place `start`. -/
def windowedBounds (qs : List ℚ) (cosines : List (ℚ × ℚ)) (L start : ℕ) : List (ℚ × ℚ) :=
  ((qs.drop start).take L).zipIdx.map fun p =>
    Bounds.mul (Bounds.exactly (p.1 - mean ((qs.drop start).take L))) (hannBounds cosines p.2)

/-- The bounds of the real and the imaginary part of bin `k` of a segment with bounds. -/
def segmentBinBounds (segment : List (ℚ × ℚ)) (cosines sines : List (ℚ × ℚ)) (L k : ℕ) :
    (ℚ × ℚ) × (ℚ × ℚ) :=
  (Bounds.sum (segment.zipIdx.map fun p => Bounds.mul p.1 (cosines.getD (k * p.2 % L) (0, 0))),
    Bounds.neg (Bounds.sum (segment.zipIdx.map fun p =>
      Bounds.mul p.1 (sines.getD (k * p.2 % L) (0, 0)))))

/-- The bounds of each pair of bins that `segmentPairs` gives. -/
def segmentPairBounds (qs : List ℚ) (cosines sines : List (ℚ × ℚ)) (L k : ℕ) :
    List (((ℚ × ℚ) × (ℚ × ℚ)) × ((ℚ × ℚ) × (ℚ × ℚ))) :=
  (segmentStarts (qs.length / 2) L).map fun s =>
    (segmentBinBounds (windowedBounds qs cosines L s) cosines sines L k,
      segmentBinBounds (windowedBounds (qs.drop (qs.length / 2)) cosines L s) cosines sines L k)

/-- The bounds of the sum of the squared magnitudes of the bins of the first frame. -/
def firstPowerBounds (pairs : List (((ℚ × ℚ) × (ℚ × ℚ)) × ((ℚ × ℚ) × (ℚ × ℚ)))) : ℚ × ℚ :=
  Bounds.sum (pairs.map fun b => Bounds.add (Bounds.mul b.1.1 b.1.1) (Bounds.mul b.1.2 b.1.2))

/-- The bounds of the sum of the squared magnitudes of the bins of the second frame. -/
def secondPowerBounds (pairs : List (((ℚ × ℚ) × (ℚ × ℚ)) × ((ℚ × ℚ) × (ℚ × ℚ)))) : ℚ × ℚ :=
  Bounds.sum (pairs.map fun b => Bounds.add (Bounds.mul b.2.1 b.2.1) (Bounds.mul b.2.2 b.2.2))

/-- The bounds of the coherence of the pairs of bins, when the lower bound of the product of the
sums of the squared magnitudes is above 0. -/
def pairCoherenceBounds (pairs : List (((ℚ × ℚ) × (ℚ × ℚ)) × ((ℚ × ℚ) × (ℚ × ℚ)))) : ℚ × ℚ :=
  let real := Bounds.sum (pairs.map fun b =>
    Bounds.add (Bounds.mul b.1.1 b.2.1) (Bounds.mul b.1.2 b.2.2))
  let imaginary := Bounds.sum (pairs.map fun b =>
    Bounds.sub (Bounds.mul b.1.2 b.2.1) (Bounds.mul b.1.1 b.2.2))
  let ratio := Bounds.div (Bounds.add (Bounds.mul real real) (Bounds.mul imaginary imaginary))
    (Bounds.mul (firstPowerBounds pairs) (secondPowerBounds pairs))
  (min 1 ratio.1, min 1 ratio.2)

/-- The lower bounds of both sums of squared magnitudes and of their product are above 0. -/
def PowersAbove (pairs : List (((ℚ × ℚ) × (ℚ × ℚ)) × ((ℚ × ℚ) × (ℚ × ℚ)))) : Prop :=
  0 < (firstPowerBounds pairs).1 ∧ 0 < (secondPowerBounds pairs).1 ∧
    0 < (Bounds.mul (firstPowerBounds pairs) (secondPowerBounds pairs)).1

instance (pairs : List (((ℚ × ℚ) × (ℚ × ℚ)) × ((ℚ × ℚ) × (ℚ × ℚ)))) :
    Decidable (PowersAbove pairs) := by
  unfold PowersAbove
  infer_instance

/-- The bounds of the coherence of each bin, each with the condition its bounds need. -/
def coherenceBounds (qs : List ℚ) (cosines sines : List (ℚ × ℚ)) (L : ℕ) :
    List (ℚ × ℚ) :=
  (List.range (L / 2)).map fun k => pairCoherenceBounds (segmentPairBounds qs cosines sines L k)

/-- Both parts of a bin are between their bounds. -/
def BetweenBin (z : ℝ × ℝ) (b : (ℚ × ℚ) × (ℚ × ℚ)) : Prop :=
  Between z.1 b.1 ∧ Between z.2 b.2

theorem between_sum_map {α β : Type*} {xs : List α} {ys : List β} {R : α → β → Prop}
    (h : List.Forall₂ R xs ys) (f : α → ℝ) (g : β → ℚ × ℚ)
    (hfg : ∀ a b, R a b → Between (f a) (g b)) : Between (xs.map f).sum (Bounds.sum (ys.map g)) :=
  between_sum (by
    rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff]
    exact h.imp hfg)

theorem between_pairCoherence {pairs : List ((ℝ × ℝ) × (ℝ × ℝ))}
    {bounds : List (((ℚ × ℚ) × (ℚ × ℚ)) × ((ℚ × ℚ) × (ℚ × ℚ)))}
    (h : List.Forall₂ (fun z b => BetweenBin z.1 b.1 ∧ BetweenBin z.2 b.2) pairs bounds)
    (above : PowersAbove bounds) : Between (pairCoherence pairs) (pairCoherenceBounds bounds) := by
  have first : Between (pairs.map fun b => b.1.1 ^ 2 + b.1.2 ^ 2).sum (firstPowerBounds bounds) := by
    refine between_sum_map h _ _ fun z b hzb => ?_
    rw [sq, sq]
    exact between_add (between_mul hzb.1.1 hzb.1.1) (between_mul hzb.1.2 hzb.1.2)
  have second : Between (pairs.map fun b => b.2.1 ^ 2 + b.2.2 ^ 2).sum
      (secondPowerBounds bounds) := by
    refine between_sum_map h _ _ fun z b hzb => ?_
    rw [sq, sq]
    exact between_add (between_mul hzb.2.1 hzb.2.1) (between_mul hzb.2.2 hzb.2.2)
  have real : Between (pairs.map fun b => b.1.1 * b.2.1 + b.1.2 * b.2.2).sum
      (Bounds.sum (bounds.map fun b =>
        Bounds.add (Bounds.mul b.1.1 b.2.1) (Bounds.mul b.1.2 b.2.2))) :=
    between_sum_map h _ _ fun z b hzb =>
      between_add (between_mul hzb.1.1 hzb.2.1) (between_mul hzb.1.2 hzb.2.2)
  have imaginary : Between (pairs.map fun b => b.1.2 * b.2.1 - b.1.1 * b.2.2).sum
      (Bounds.sum (bounds.map fun b =>
        Bounds.sub (Bounds.mul b.1.2 b.2.1) (Bounds.mul b.1.1 b.2.2))) :=
    between_sum_map h _ _ fun z b hzb =>
      between_sub (between_mul hzb.1.2 hzb.2.1) (between_mul hzb.1.1 hzb.2.2)
  have positive_first : (0 : ℝ) < (pairs.map fun b => b.1.1 ^ 2 + b.1.2 ^ 2).sum :=
    lt_of_lt_of_le (by exact_mod_cast above.1) first.1
  have positive_second : (0 : ℝ) < (pairs.map fun b => b.2.1 ^ 2 + b.2.2 ^ 2).sum :=
    lt_of_lt_of_le (by exact_mod_cast above.2.1) second.1
  have ratio := between_div
    (between_add (between_mul real real) (between_mul imaginary imaginary))
    (between_mul first second) above.2.2
  have nonzero : ¬((pairs.map fun b => b.1.1 ^ 2 + b.1.2 ^ 2).sum = 0 ∨
      (pairs.map fun b => b.2.1 ^ 2 + b.2.2 ^ 2).sum = 0) := by
    rintro (zero | zero) <;> linarith
  unfold pairCoherence pairCoherenceBounds
  simp only [nonzero, ↓reduceIte]
  simp only [Between, Rat.cast_min, Rat.cast_one] at ratio ⊢
  rw [sq, sq]
  exact ⟨min_le_min le_rfl ratio.1, min_le_min le_rfl ratio.2⟩

theorem between_windowed {qs : List ℚ} {cosines : List (ℚ × ℚ)} {L : ℕ}
    (hcos : List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * k / L)) b)
      (List.range L) cosines) (start : ℕ) :
    List.Forall₂ Between (windowedSegment (qs.map (↑) : List ℝ) L start)
      (windowedBounds qs cosines L start) := by
  unfold windowedSegment windowedBounds
  rw [← List.map_drop, ← List.map_take, mean_cast, List.zipIdx_map, List.map_map,
    List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  intro p hp
  have inside := List.mem_zipIdx' (x := p.1) (i := p.2) hp
  have place : p.2 < L := lt_of_lt_of_le inside.1 (List.length_take_le _ _)
  have entry := between_of_table (f := fun k => Real.cos (2 * Real.pi * k / L)) hcos place
  have window := between_sub (between_exactly (1 / 2)) (between_mul (between_exactly (1 / 2)) entry)
  have value := between_exactly (p.1 - mean ((qs.drop start).take L))
  push_cast at window value
  simp only [Function.comp_apply, Prod.map, id, hann]
  exact between_mul value window

theorem betweenBin_segment {vs : List ℝ} {bs : List (ℚ × ℚ)} (hv : List.Forall₂ Between vs bs)
    {cosines sines : List (ℚ × ℚ)} {L : ℕ}
    (hcos : List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * k / L)) b)
      (List.range L) cosines)
    (hsin : List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.sin (2 * Real.pi * k / L)) b)
      (List.range L) sines)
    (positive : 0 < L) (k : ℕ) :
    BetweenBin (segmentBin vs L k) (segmentBinBounds bs cosines sines L k) :=
  ⟨between_turnSum_from hv Real.cos (fun j => cos_turn_mod j L positive) hcos positive k 0,
    between_neg
      (between_turnSum_from hv Real.sin (fun j => sin_turn_mod j L positive) hsin positive k 0)⟩

/-- The coherence is within the expected values when the bounds that the tables of the cosines
and the sines of the parts of a turn of the segment length give are, and the lower bounds of the
sums of squared magnitudes of every bin are above 0. -/
theorem coherence_within {qs : List ℚ} {cosines sines expected : List (ℚ × ℚ)} {L : ℕ}
    (hcos : List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * k / L)) b)
      (List.range L) cosines)
    (hsin : List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.sin (2 * Real.pi * k / L)) b)
      (List.range L) sines)
    (positive : 0 < L)
    (above : ∀ k ∈ List.range (L / 2), PowersAbove (segmentPairBounds qs cosines sines L k))
    (hd : BoundsWithin (coherenceBounds qs cosines sines L) expected) :
    EachWithin (coherence (qs.map (↑) : List ℝ) L) expected := by
  refine eachWithin_of_between ?_ hd
  unfold coherence coherenceBounds
  rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  intro k hk
  apply between_pairCoherence _ (above k hk)
  unfold segmentPairs segmentPairBounds
  rw [List.length_map, List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  intro s _
  rw [← List.map_drop]
  exact ⟨betweenBin_segment (between_windowed hcos s) hcos hsin positive k,
    betweenBin_segment (between_windowed hcos s) hcos hsin positive k⟩

end XtractSpec
