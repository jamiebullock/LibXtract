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

The theorem that a record of `spectrum` takes is in `Split.lean`.
`between_binReal` and `between_binImaginary` place one bin by the tables of
`Turns.lean`, two rationals either side of the cosine and of the sine of
each part `k` of a turn of `N`, carried through the sum: the angle of `m n`
parts is that of the remainder of `m n` after division by `N`, whole turns
less.

The definition of `coherence`: the series is two frames of `M` values,
each cut into segments of `L` values that start half a segment apart, each
segment less its mean and times the Hann window, and for each bin `k` below
`L / 2` the squared magnitude of the sum over the segments of the bin of the
first frame times the conjugate of that of the second, over the product of
the sums of the squared magnitudes of each, limited to 1. A bin where either
sum is 0 has a coherence of 0 here, and the library gives no result when some
bin does. The theorem that a record of `coherence` takes is in `Split.lean` too.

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

/-! ## Bounds of a bin of rationals -/

/-- The bounds of the sum of each value times the function of its angle, for bin `m`: the bounds
of the function at the part `m n` of a turn of the count, which `table` gives at the remainder
of `m n` after division by the count. -/
def turnSumBounds (qs : List ℚ) (table : List (ℚ × ℚ)) (m : ℕ) : ℚ × ℚ :=
  Bounds.sum (qs.zipIdx.map fun p =>
    Bounds.mul (Bounds.exactly p.1) (table.getD (m * p.2 % qs.length) (0, 0)))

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

end XtractSpec
