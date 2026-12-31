/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Interval
import XtractSpec.LogarithmBounds
import XtractSpec.SpectralMoments
import XtractSpec.Statistics

/-!
# The peaks of a spectrum

The definition in `src/features.json` of `peak_spectrum`. Its data is the
coefficients of a spectrum in the order of their bins, and its result has an
amplitude for each bin and then a frequency for each bin. The amplitude of a
peak is that of the vertex of the parabola through its coefficient and the
coefficients either side of it. Its frequency is that of the vertex of the
parabola through the logarithms of the three, where a coefficient below 2 to
the power -52 of the largest counts as that.

The peaks and their amplitudes are stated over an ordered field, and over ℚ
they compute, which gives them at a spectrum of doubles exactly. A frequency
has logarithms: a theorem about a record places each between two rationals
that the kernel computes by the bounds of `LogarithmBounds.lean`, in one walk
of the list.

`peakSpectrum` is stated for any bin spacing and any threshold. The library
refuses a bin spacing that is not above zero and a threshold that is not
from 0 to 100. An empty bin has an amplitude of zero and the
frequency `emptyFrequency`. Every bin of a spectrum with no peak is empty
here, and the library gives no result.
-/

namespace XtractSpec

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- Where the parabola through three values at neighbouring places has its vertex, in places
from the middle one. -/
def vertexOffset (below middle above : α) : α :=
  1 / 2 * ((below - above) / (below - 2 * middle + above))

/-- The magnitude of the bin `k` as it is counted: the magnitude, or 2 to the power -52 of the
largest magnitude where it is below that. -/
def countedMagnitude (magnitudes : List α) (k : ℕ) : α :=
  max (magnitudes.getD k 0) (1 / 2 ^ 52 * max 0 (highestValue magnitudes))

/-- The share given, in hundredths, of the largest of the values after the first, or zero when
that is below zero. -/
def peakLimit (xs : List α) (threshold : α) : α :=
  threshold / 100 * max 0 (highestValue (xs.drop 1))

/-- The value at the index `n` is a peak: it has a value on either side, it is at least the
limit, and it is above both of those values. -/
def IsPeakAt (xs : List α) (limit : α) (n : ℕ) : Prop :=
  1 ≤ n ∧ n + 1 < xs.length ∧ limit ≤ xs.getD n 0 ∧ xs.getD (n - 1) 0 < xs.getD n 0 ∧
    xs.getD (n + 1) 0 < xs.getD n 0

instance (xs : List α) (limit : α) (n : ℕ) : Decidable (IsPeakAt xs limit n) := by
  unfold IsPeakAt
  infer_instance

/-- The amplitude at the vertex of the parabola through a peak and the values either side of
it, and zero where the value at the index `n` is not a peak. -/
def peakAmplitude (xs : List α) (limit : α) (n : ℕ) : α :=
  if IsPeakAt xs limit n then
    xs.getD n 0 - 1 / 4 * (xs.getD (n - 1) 0 - xs.getD (n + 1) 0) *
      vertexOffset (xs.getD (n - 1) 0) (xs.getD n 0) (xs.getD (n + 1) 0)
  else 0

end Ordered

/-- Where the parabola through the logarithms of the counted magnitudes of the bin `n` and of the
bins either side of it has its vertex, in bins from `n`. A parabola through three equal
logarithms has no vertex, and the division by zero gives zero. -/
noncomputable def logVertexOffset (xs : List ℝ) (n : ℕ) : ℝ :=
  vertexOffset (Real.log (countedMagnitude xs (n - 1))) (Real.log (countedMagnitude xs n))
    (Real.log (countedMagnitude xs (n + 1)))

/-- The frequency of the vertex of the parabola through the logarithms of a peak and of the
values either side of it, and that of an empty bin where the value at the index `n` is not a
peak. -/
noncomputable def peakFrequency (xs : List ℝ) (spacing limit : ℝ) (n : ℕ) : ℝ :=
  if IsPeakAt xs limit n then spacing * ((n : ℝ) + logVertexOffset xs n) else emptyFrequency

/-- The amplitude of the peak at each bin, then the frequency of the peak at each bin, where
the bins are `spacing` apart and `threshold` is the share of the largest coefficient, in
hundredths, that a peak has at least. -/
noncomputable def peakSpectrum (xs : List ℝ) (spacing threshold : ℝ) : List ℝ :=
  (List.range xs.length).map (peakAmplitude xs (peakLimit xs threshold)) ++
    (List.range xs.length).map (peakFrequency xs spacing (peakLimit xs threshold))

/-!
## The parabola

What the source states of the parabola through a peak and the coefficients
either side of it, which holds of their logarithms as of the coefficients.
-/

/-- The parabola through `below` at -1, `middle` at 0 and `above` at 1 has its vertex at the
offset, and its value there is the amplitude that `peakAmplitude` gives. -/
theorem parabola_vertex (below middle above x : ℝ) (h : below - 2 * middle + above ≠ 0) :
    (below - 2 * middle + above) / 2 * x ^ 2 + (above - below) / 2 * x + middle =
      (below - 2 * middle + above) / 2 * (x - vertexOffset below middle above) ^ 2 +
        (middle - 1 / 4 * (below - above) * vertexOffset below middle above) := by
  unfold vertexOffset
  field_simp
  ring

/-- The vertex of the parabola through a value and two that are not above it is within half a
place of it. Three equal values have no vertex, and the division by zero gives zero. -/
theorem abs_vertexOffset_le_of_le (below middle above : ℝ) (hb : below ≤ middle)
    (ha : above ≤ middle) : |vertexOffset below middle above| ≤ 1 / 2 := by
  rcases eq_or_lt_of_le (show below - 2 * middle + above ≤ 0 by linarith) with flat | negative
  · unfold vertexOffset
    rw [flat, div_zero, mul_zero, abs_zero]
    norm_num
  · unfold vertexOffset
    rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2), abs_div, abs_of_neg negative]
    have ratio : |below - above| / -(below - 2 * middle + above) ≤ 1 := by
      rw [div_le_one (by linarith), abs_le]
      constructor <;> linarith
    nlinarith [abs_nonneg (below - above)]

/-- The vertex of the parabola through a peak is within half a bin of it. -/
theorem abs_vertexOffset_le (below middle above : ℝ) (hb : below < middle) (ha : above < middle) :
    |vertexOffset below middle above| ≤ 1 / 2 :=
  abs_vertexOffset_le_of_le below middle above hb.le ha.le

/-! ## Evaluation over ℚ -/

theorem getD_cast (xs : List ℚ) (index : ℕ) :
    (xs.map (↑) : List ℝ).getD index 0 = ((xs.getD index 0 : ℚ) : ℝ) := by
  simpa using List.getD_map (f := ((↑) : ℚ → ℝ)) (l := xs) (n := index) (d := 0)

theorem vertexOffset_cast (below middle above : ℚ) :
    vertexOffset (below : ℝ) (middle : ℝ) (above : ℝ) =
      ((vertexOffset below middle above : ℚ) : ℝ) := by
  simp [vertexOffset]

theorem peakLimit_cast (xs : List ℚ) (threshold : ℚ) :
    peakLimit (xs.map (↑) : List ℝ) (threshold : ℝ) = ((peakLimit xs threshold : ℚ) : ℝ) := by
  unfold peakLimit
  rw [← List.map_drop, highestValue_cast]
  push_cast
  rfl

theorem isPeakAt_cast (xs : List ℚ) (limit : ℚ) (n : ℕ) :
    IsPeakAt (xs.map (↑) : List ℝ) (limit : ℝ) n ↔ IsPeakAt xs limit n := by
  unfold IsPeakAt
  simp only [getD_cast, List.length_map]
  exact_mod_cast Iff.rfl

theorem peakAmplitude_cast (xs : List ℚ) (limit : ℚ) (n : ℕ) :
    peakAmplitude (xs.map (↑) : List ℝ) (limit : ℝ) n = ((peakAmplitude xs limit n : ℚ) : ℝ) := by
  unfold peakAmplitude
  simp only [isPeakAt_cast, getD_cast, vertexOffset_cast]
  split_ifs <;> push_cast <;> rfl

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

/-!
## Evaluation in one pass

A definition here takes each coefficient by its index, which walks the list from its start for
every bin. A check by evaluation takes the coefficients either side of a bin from the front of
what is left of the list, so that it walks the list once, and is given the limit.
-/

/-- A value of each of `count` runs of three values with the index of its middle one, the first
index being `index`, each run taken from the front of what is left of the list. -/
def triplesFrom {α β : Type*} (f : ℕ → List α → β) : ℕ → ℕ → List α → List β
  | _, 0, _ => []
  | index, count + 1, xs => f index (xs.take 3) :: triplesFrom f (index + 1) count xs.tail

theorem map_range_eq_triplesFrom {α β : Type*} (f : ℕ → List α → β) :
    ∀ (count index : ℕ) (xs : List α),
      ((List.range count).map fun m => f (index + m) ((xs.drop m).take 3)) =
        triplesFrom f index count xs := by
  intro count
  induction count with
  | zero => intro index xs; rfl
  | succ count ih =>
    intro index xs
    rw [List.range_succ_eq_map, List.map_cons, List.map_map, triplesFrom, ← ih (index + 1) xs.tail]
    simp [Function.comp_def, Nat.add_assoc, Nat.add_comm 1]

theorem triplesFrom_add {α β : Type*} (f : ℕ → List α → β) :
    ∀ (first rest index : ℕ) (xs : List α),
      triplesFrom f index (first + rest) xs =
        triplesFrom f index first xs ++ triplesFrom f (index + first) rest (xs.drop first) := by
  intro first
  induction first with
  | zero => intro rest index xs; simp [triplesFrom]
  | succ first ih =>
    intro rest index xs
    rw [show first + 1 + rest = first + rest + 1 by omega, triplesFrom, triplesFrom, ih,
      List.cons_append, List.drop_tail, show index + 1 + first = index + (first + 1) by omega]

/-- The values that the walk gives `count` runs of three from the one that `skipped` values of
the list are before, the first of them for the index `index + skipped`. A check of a long list
is made in parts of this form. -/
def triplesPart {α β : Type*} (f : ℕ → List α → β) (index skipped count : ℕ) (xs : List α) :
    List β :=
  triplesFrom f (index + skipped) count (xs.drop skipped)

/-- A part is its first runs, then a part of the runs that follow them. -/
theorem triplesPart_add {α β : Type*} (f : ℕ → List α → β) (index skipped first rest : ℕ)
    (xs : List α) :
    triplesPart f index skipped (first + rest) xs =
      triplesPart f index skipped first xs ++ triplesPart f index (skipped + first) rest xs := by
  simp [triplesPart, triplesFrom_add, List.drop_drop, Nat.add_assoc]

theorem getD_take_drop {α : Type*} [Zero α] (xs : List α) (m k : ℕ) (h : k < 3) :
    ((xs.drop m).take 3).getD k 0 = xs.getD (m + k) 0 := by
  simp [List.getD_eq_getElem?_getD, h]

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The middle of a run of three values is a peak: it is at least the limit and above the
values either side of it. -/
def IsPeakIn (limit : α) (run : List α) : Prop :=
  run.length = 3 ∧ limit ≤ run.getD 1 0 ∧ run.getD 0 0 < run.getD 1 0 ∧ run.getD 2 0 < run.getD 1 0

instance (limit : α) (run : List α) : Decidable (IsPeakIn limit run) := by
  unfold IsPeakIn
  infer_instance

/-- The amplitude that `peakAmplitude` gives the middle of a run of three values. -/
def amplitudeIn (limit : α) (_ : ℕ) (run : List α) : α :=
  if IsPeakIn limit run then
    run.getD 1 0 - 1 / 4 * (run.getD 0 0 - run.getD 2 0) *
      vertexOffset (run.getD 0 0) (run.getD 1 0) (run.getD 2 0)
  else 0

theorem isPeakAt_succ (xs : List α) (limit : α) (m : ℕ) :
    IsPeakAt xs limit (m + 1) ↔ IsPeakIn limit ((xs.drop m).take 3) := by
  unfold IsPeakAt IsPeakIn
  rw [getD_take_drop xs m 0 (by norm_num), getD_take_drop xs m 1 (by norm_num),
    getD_take_drop xs m 2 (by norm_num)]
  simp only [List.length_take, List.length_drop, Nat.add_sub_cancel, Nat.add_zero]
  constructor
  · rintro ⟨_, inside, rest⟩
    exact ⟨by omega, rest⟩
  · rintro ⟨inside, rest⟩
    exact ⟨by omega, by omega, rest⟩

theorem peakAmplitude_succ (xs : List α) (limit : α) (m : ℕ) :
    peakAmplitude xs limit (m + 1) = amplitudeIn limit (m + 1) ((xs.drop m).take 3) := by
  unfold peakAmplitude amplitudeIn
  simp only [isPeakAt_succ, getD_take_drop xs m 0 (by norm_num),
    getD_take_drop xs m 1 (by norm_num), getD_take_drop xs m 2 (by norm_num), Nat.add_sub_cancel,
    Nat.add_zero]

end Ordered

/-- A value for each index below `count + 1` is its value at 0, then the values that the walk
gives the runs of three of the other indices. -/
theorem map_range_succ_eq_cons {α β : Type*} (g : ℕ → β) (f : ℕ → List α → β) (xs : List α)
    (count : ℕ) (succ : ∀ m, g (m + 1) = f (m + 1) ((xs.drop m).take 3)) :
    (List.range (count + 1)).map g = g 0 :: triplesFrom f 1 count xs := by
  rw [List.range_succ_eq_map, List.map_cons, List.map_map, ← map_range_eq_triplesFrom]
  congr 1
  apply List.map_congr_left
  intro m _
  show g (m + 1) = f (1 + m) ((xs.drop m).take 3)
  rw [Nat.add_comm 1 m]
  exact succ m

/-- The larger of zero and the largest of a list of doubles: a value that is among zero and
them and that none of them is above. -/
theorem max_zero_highestValue_of_rat {qs : List ℚ} {highest : ℚ}
    (hmem : highest ∈ (0 : ℚ) :: qs) (hub : ∀ y ∈ (0 : ℚ) :: qs, y ≤ highest) :
    max 0 (highestValue qs) = highest := by
  have largest : max 0 (highestValue (qs.map (↑) : List ℝ)) = (highest : ℝ) := by
    apply le_antisymm
    · apply max_le
      · exact_mod_cast hub 0 List.mem_cons_self
      · by_cases empty : (qs.map (↑) : List ℝ) = []
        · rw [empty]
          show (0 : ℝ) ≤ highest
          exact_mod_cast hub 0 List.mem_cons_self
        · obtain ⟨r, hr, same⟩ := List.mem_map.mp (highestValue_mem empty)
          rw [← same]
          exact_mod_cast hub r (List.mem_cons_of_mem _ hr)
    · rcases List.mem_cons.mp hmem with zero | among
      · rw [zero]
        exact_mod_cast le_max_left _ _
      · exact le_trans (le_highestValue (List.mem_map.mpr ⟨highest, among, rfl⟩)) (le_max_right _ _)
  rw [highestValue_cast] at largest
  exact_mod_cast largest

/-- The limit of a series of doubles, from the largest of zero and its values after the first:
a value that is among them and that none of them is above. -/
theorem peakLimit_eq_of_rat {qs : List ℚ} {highest : ℚ} (threshold : ℚ)
    (hmem : highest ∈ (0 : ℚ) :: qs.drop 1) (hub : ∀ y ∈ (0 : ℚ) :: qs.drop 1, y ≤ highest) :
    peakLimit qs threshold = threshold / 100 * highest := by
  unfold peakLimit
  rw [max_zero_highestValue_of_rat hmem hub]

/-- The counted magnitude of a bin of a series of doubles, from the largest of zero and its
values. -/
theorem countedMagnitude_of_rat {qs : List ℚ} {largest : ℚ} (lmem : largest ∈ (0 : ℚ) :: qs)
    (lub : ∀ y ∈ (0 : ℚ) :: qs, y ≤ largest) (k : ℕ) :
    countedMagnitude (qs.map (↑) : List ℝ) k =
      ((max (qs.getD k 0) (1 / 2 ^ 52 * largest) : ℚ) : ℝ) := by
  rw [countedMagnitude_cast]
  unfold countedMagnitude
  rw [max_zero_highestValue_of_rat lmem lub]

/-!
## The level of the data

What the level of the data moves, and what it leaves.
-/

theorem getD_scale (xs : List ℝ) (level : ℝ) (k : ℕ) :
    (xs.map (level * ·)).getD k 0 = level * xs.getD k 0 := by
  have mapped := List.getD_map (f := (level * ·)) (l := xs) (n := k) (d := 0)
  rw [mul_zero] at mapped
  exact mapped

theorem peakLimit_scale (xs : List ℝ) (threshold : ℝ) {level : ℝ} (h : 0 < level) :
    peakLimit (xs.map (level * ·)) threshold = level * peakLimit xs threshold := by
  unfold peakLimit
  rw [← List.map_drop, highestValue_scale _ h.le]
  rcases le_total (highestValue (xs.drop 1)) 0 with hn | hn
  · rw [max_eq_left (mul_nonpos_of_nonneg_of_nonpos h.le hn), max_eq_left hn]
    ring
  · rw [max_eq_right (mul_nonneg h.le hn), max_eq_right hn]
    ring

theorem isPeakAt_scale (xs : List ℝ) (limit : ℝ) {level : ℝ} (h : 0 < level) (n : ℕ) :
    IsPeakAt (xs.map (level * ·)) (level * limit) n ↔ IsPeakAt xs limit n := by
  unfold IsPeakAt
  simp only [getD_scale, List.length_map, mul_le_mul_iff_of_pos_left h,
    mul_lt_mul_iff_of_pos_left h]

theorem vertexOffset_scale (below middle above : ℝ) {level : ℝ} (h : 0 < level) :
    vertexOffset (level * below) (level * middle) (level * above) = vertexOffset below middle above := by
  unfold vertexOffset
  rw [show level * below - level * above = level * (below - above) by ring,
    show level * below - 2 * (level * middle) + level * above =
      level * (below - 2 * middle + above) by ring, mul_div_mul_left _ _ h.ne']

/-!
## The logarithms of the counted magnitudes

Each counted magnitude follows the level of the data, so that its logarithm moves by the
logarithm of the level where the largest magnitude is above zero, and is zero at every level
where it is not: the parabola through three of the logarithms keeps its vertex.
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

theorem vertexOffset_shift (below middle above shift : ℝ) :
    vertexOffset (shift + below) (shift + middle) (shift + above) =
      vertexOffset below middle above := by
  unfold vertexOffset
  congr 2 <;> ring

theorem logVertexOffset_scale (xs : List ℝ) {level : ℝ} (h : 0 < level) (n : ℕ) :
    logVertexOffset (xs.map (level * ·)) n = logVertexOffset xs n := by
  obtain ⟨shift, logs⟩ := log_countedMagnitude_scale xs h
  unfold logVertexOffset
  simp only [logs, vertexOffset_shift]

/-- The vertex of the parabola through the logarithms at a bin that is below neither of the
bins either side of it is within half a bin of it. -/
theorem abs_logVertexOffset_le (xs : List ℝ) (n : ℕ) (hb : xs.getD (n - 1) 0 ≤ xs.getD n 0)
    (ha : xs.getD (n + 1) 0 ≤ xs.getD n 0) : |logVertexOffset xs n| ≤ 1 / 2 := by
  unfold logVertexOffset
  by_cases positive : 0 < highestValue xs
  · have below : countedMagnitude xs (n - 1) ≤ countedMagnitude xs n := max_le_max hb le_rfl
    have above : countedMagnitude xs (n + 1) ≤ countedMagnitude xs n := max_le_max ha le_rfl
    exact abs_vertexOffset_le_of_le _ _ _
      (Real.log_le_log (countedMagnitude_pos_real positive _) below)
      (Real.log_le_log (countedMagnitude_pos_real positive _) above)
  · have nonpositive := not_lt.mp positive
    rw [countedMagnitude_zero nonpositive, countedMagnitude_zero nonpositive,
      countedMagnitude_zero nonpositive]
    norm_num [vertexOffset]

/-!
## Bounds of the frequencies

The frequency of a peak of a series of doubles is between two rationals that the kernel
computes: the counted magnitudes of the peak and of the bins either side of it are rationals,
the bounds of `LogarithmBounds.lean` have the logarithm of each between two rationals, and the
bounds of `Interval.lean` carry those through the vertex of the parabola. Where the three
counted magnitudes are equal the offset is zero, and where the bounds of the logarithms do not
show that the parabola opens downwards the offset is taken as within half a bin, which
`abs_logVertexOffset_le` gives.
-/

theorem between_of_abs_le_half {x : ℝ} (within : |x| ≤ 1 / 2) : Between x (-(1 / 2), 1 / 2) := by
  obtain ⟨lower, upper⟩ := abs_le.mp within
  constructor
  · show (((-(1 / 2) : ℚ)) : ℝ) ≤ _
    push_cast
    linarith
  · show _ ≤ (((1 / 2 : ℚ)) : ℝ)
    push_cast
    linarith

/-- The two rationals of the second difference of three numbers, each between two rationals. -/
def secondBounds (below middle above : ℚ × ℚ) : ℚ × ℚ :=
  Bounds.add (Bounds.sub below (Bounds.mul (Bounds.exactly 2) middle)) above

/-- Two rationals that the vertex of the parabola through three numbers is between, where each
number is between two rationals and the vertex is within half a place of the middle one. -/
def vertexBounds (below middle above : ℚ × ℚ) : ℚ × ℚ :=
  if (secondBounds below middle above).2 < 0 then
    Bounds.mul (Bounds.exactly (1 / 2))
      (Bounds.div (Bounds.neg (Bounds.sub below above))
        (Bounds.neg (secondBounds below middle above)))
  else (-(1 / 2), 1 / 2)

theorem between_vertexOffset {x y z : ℝ} {a b c : ℚ × ℚ} (hx : Between x a) (hy : Between y b)
    (hz : Between z c) (within : |vertexOffset x y z| ≤ 1 / 2) :
    Between (vertexOffset x y z) (vertexBounds a b c) := by
  unfold vertexBounds
  split_ifs with curved
  · have difference := between_neg (between_sub hx hz)
    have second := between_neg
      (between_add (between_sub hx (between_mul (between_exactly 2) hy)) hz)
    have ratio := between_div difference second
      (by simpa [Bounds.neg, secondBounds] using curved)
    have place := between_mul (between_exactly (1 / 2)) ratio
    have same : (x - z) / (x - 2 * y + z) = -(x - z) / -(x - ((2 : ℚ) : ℝ) * y + z) := by
      rw [neg_div_neg_eq]
      norm_num
    unfold vertexOffset
    rw [same]
    have halfCast : (((1 / 2 : ℚ) : ℚ) : ℝ) = 1 / 2 := by norm_num
    rw [halfCast] at place
    exact place
  · exact between_of_abs_le_half within

/-- Two rationals that the vertex of the parabola through the logarithms of three numbers is
between, where each number is between two rationals and the vertex is within half a place of
the middle one. -/
def logOffsetBounds (below middle above : ℚ × ℚ) : ℚ × ℚ :=
  if 0 < below.1 ∧ 0 < middle.1 ∧ 0 < above.1 then
    vertexBounds (Bounds.logarithm below) (Bounds.logarithm middle) (Bounds.logarithm above)
  else (-(1 / 2), 1 / 2)

theorem between_logOffset {x y z : ℝ} {a b c : ℚ × ℚ} (hx : Between x a) (hy : Between y b)
    (hz : Between z c)
    (within : |vertexOffset (Real.log x) (Real.log y) (Real.log z)| ≤ 1 / 2) :
    Between (vertexOffset (Real.log x) (Real.log y) (Real.log z)) (logOffsetBounds a b c) := by
  unfold logOffsetBounds
  split_ifs with positive
  · obtain ⟨pa, pb, pc⟩ := positive
    exact between_vertexOffset (between_logarithm hx pa) (between_logarithm hy pb)
      (between_logarithm hz pc) within
  · exact between_of_abs_le_half within

/-- Two rationals that the vertex of the parabola through the logarithms of three rationals is
between: zero where the outer two are equal, which leaves the vertex at the middle one. -/
def logOffsetBoundsOf (below middle above : ℚ) : ℚ × ℚ :=
  if below = above then (0, 0)
  else if 0 < below ∧ 0 < middle ∧ 0 < above then
    vertexBounds (logBounds below) (logBounds middle) (logBounds above)
  else (-(1 / 2), 1 / 2)

theorem between_logOffsetOf {below middle above : ℚ}
    (within : |vertexOffset (Real.log (below : ℝ)) (Real.log (middle : ℝ))
      (Real.log (above : ℝ))| ≤ 1 / 2) :
    Between (vertexOffset (Real.log (below : ℝ)) (Real.log (middle : ℝ)) (Real.log (above : ℝ)))
      (logOffsetBoundsOf below middle above) := by
  unfold logOffsetBoundsOf
  split_ifs with equal positive
  · rw [equal]
    simp [vertexOffset, Between]
  · obtain ⟨pb, pm, pa⟩ := positive
    exact between_vertexOffset (between_log_rat pb) (between_log_rat pm) (between_log_rat pa) within
  · exact between_of_abs_le_half within

/-- The vertex of the parabola through the logarithms at a bin of a series of doubles that is
below neither of the bins either side of it is between the two rationals of its counted
magnitudes, which are from the largest of zero and the values of the series. -/
theorem between_logVertexOffset (xs : List ℚ) {largest : ℚ} (lmem : largest ∈ (0 : ℚ) :: xs)
    (lub : ∀ y ∈ (0 : ℚ) :: xs, y ≤ largest) (n : ℕ)
    (hb : xs.getD (n - 1) 0 ≤ xs.getD n 0) (ha : xs.getD (n + 1) 0 ≤ xs.getD n 0) :
    Between (logVertexOffset (xs.map (↑) : List ℝ) n)
      (logOffsetBoundsOf (max (xs.getD (n - 1) 0) (1 / 2 ^ 52 * largest))
        (max (xs.getD n 0) (1 / 2 ^ 52 * largest))
        (max (xs.getD (n + 1) 0) (1 / 2 ^ 52 * largest))) := by
  have within := abs_logVertexOffset_le (xs.map (↑) : List ℝ) n
    (by rw [getD_cast, getD_cast]; exact_mod_cast hb)
    (by rw [getD_cast, getD_cast]; exact_mod_cast ha)
  unfold logVertexOffset at within ⊢
  rw [countedMagnitude_of_rat lmem lub, countedMagnitude_of_rat lmem lub,
    countedMagnitude_of_rat lmem lub] at within ⊢
  exact between_logOffsetOf within

/-- Values that are each between two rationals, by index. -/
theorem between_map {ι : Type*} {f : ι → ℝ} {g : ι → ℚ × ℚ} (ns : List ι)
    (h : ∀ n ∈ ns, Between (f n) (g n)) : List.Forall₂ Between (ns.map f) (ns.map g) := by
  induction ns with
  | nil => simp
  | cons n rest ih =>
    rw [List.map_cons, List.map_cons]
    exact .cons (h n List.mem_cons_self) (ih fun m hm => h m (List.mem_cons_of_mem n hm))

theorem between_append {xs ys : List ℝ} {as bs : List (ℚ × ℚ)}
    (hx : List.Forall₂ Between xs as) (hy : List.Forall₂ Between ys bs) :
    List.Forall₂ Between (xs ++ ys) (as ++ bs) := by
  induction hx with
  | nil => simpa using hy
  | cons head _ ih =>
    rw [List.cons_append, List.cons_append]
    exact .cons head ih

/-- Two rationals that the frequency `peakFrequency` gives the bin `n` is between, where
`lowest` is 2 to the power -52 of the largest of zero and the values. -/
def peakFrequencyBounds (xs : List ℚ) (spacing limit lowest : ℚ) (n : ℕ) : ℚ × ℚ :=
  if IsPeakAt xs limit n then
    Bounds.mul (Bounds.exactly spacing) (Bounds.add (Bounds.exactly (n : ℚ))
      (logOffsetBoundsOf (max (xs.getD (n - 1) 0) lowest) (max (xs.getD n 0) lowest)
        (max (xs.getD (n + 1) 0) lowest)))
  else Bounds.exactly emptyFrequency

/-- The two rationals that `peakFrequencyBounds` gives the middle of a run of three values, the
bin `n`. -/
def frequencyBoundsIn (spacing limit lowest : ℚ) (n : ℕ) (run : List ℚ) : ℚ × ℚ :=
  if IsPeakIn limit run then
    Bounds.mul (Bounds.exactly spacing) (Bounds.add (Bounds.exactly (n : ℚ))
      (logOffsetBoundsOf (max (run.getD 0 0) lowest) (max (run.getD 1 0) lowest)
        (max (run.getD 2 0) lowest)))
  else Bounds.exactly emptyFrequency

theorem peakFrequencyBounds_succ (xs : List ℚ) (spacing limit lowest : ℚ) (m : ℕ) :
    peakFrequencyBounds xs spacing limit lowest (m + 1) =
      frequencyBoundsIn spacing limit lowest (m + 1) ((xs.drop m).take 3) := by
  unfold peakFrequencyBounds frequencyBoundsIn
  simp only [isPeakAt_succ, getD_take_drop xs m 0 (by norm_num),
    getD_take_drop xs m 1 (by norm_num), getD_take_drop xs m 2 (by norm_num), Nat.add_sub_cancel,
    Nat.add_zero]

theorem between_peakFrequency (xs : List ℚ) (spacing limit : ℚ) {largest : ℚ}
    (lmem : largest ∈ (0 : ℚ) :: xs) (lub : ∀ y ∈ (0 : ℚ) :: xs, y ≤ largest) (n : ℕ) :
    Between (peakFrequency (xs.map (↑) : List ℝ) (spacing : ℝ) (limit : ℝ) n)
      (peakFrequencyBounds xs spacing limit (1 / 2 ^ 52 * largest) n) := by
  unfold peakFrequency peakFrequencyBounds
  by_cases peak : IsPeakAt xs limit n
  · have real := (isPeakAt_cast xs limit n).mpr peak
    simp only [real, peak, ↓reduceIte]
    have place : Between (n : ℝ) (Bounds.exactly (n : ℚ)) := by
      have exact := between_exactly (n : ℚ)
      push_cast at exact
      exact exact
    exact between_mul (between_exactly spacing)
      (between_add place
        (between_logVertexOffset xs lmem lub n peak.2.2.2.1.le peak.2.2.2.2.le))
  · have real : ¬IsPeakAt (xs.map (↑) : List ℝ) (limit : ℝ) n := fun real =>
      peak ((isPeakAt_cast xs limit n).mp real)
    simp only [real, peak, ↓reduceIte]
    have exact := between_exactly (emptyFrequency : ℚ)
    unfold emptyFrequency at exact ⊢
    push_cast at exact
    exact exact

/-- Two rationals that each value of the peak spectrum is between, for a limit and a lowest
counted magnitude that are given, by one walk of the list for the amplitudes and one for the
frequencies. The amplitudes are rationals, and the two of each are equal. The first bin has no
coefficient before it, so it has no peak. -/
def peakSpectrumBounds (xs : List ℚ) (spacing limit lowest : ℚ) : List (ℚ × ℚ) :=
  match xs.length with
  | 0 => []
  | count + 1 =>
    (Bounds.exactly 0 ::
        triplesFrom (fun n run => Bounds.exactly (amplitudeIn limit n run)) 1 count xs) ++
      (Bounds.exactly emptyFrequency ::
        triplesFrom (frequencyBoundsIn spacing limit lowest) 1 count xs)

theorem peakSpectrumBounds_eq (xs : List ℚ) (spacing limit lowest : ℚ) :
    peakSpectrumBounds xs spacing limit lowest =
      (List.range xs.length).map (fun n => Bounds.exactly (peakAmplitude xs limit n)) ++
        (List.range xs.length).map (peakFrequencyBounds xs spacing limit lowest) := by
  have first : ¬IsPeakAt xs limit 0 := fun h => absurd h.1 (by norm_num)
  unfold peakSpectrumBounds
  cases xs.length with
  | zero => rfl
  | succ count =>
    rw [map_range_succ_eq_cons (fun n => Bounds.exactly (peakAmplitude xs limit n))
        (fun n run => Bounds.exactly (amplitudeIn limit n run)) xs count
        (fun m => congrArg Bounds.exactly (peakAmplitude_succ xs limit m)),
      map_range_succ_eq_cons (peakFrequencyBounds xs spacing limit lowest)
        (frequencyBoundsIn spacing limit lowest) xs count
        (peakFrequencyBounds_succ xs spacing limit lowest)]
    simp [peakAmplitude, peakFrequencyBounds, first]

/-- Each value of the peak spectrum of a series of doubles is between the two rationals that the
walk gives it, with the limit of the series stated by the largest of zero and its values after
the first, and the lowest counted magnitude by the largest of zero and its values. -/
theorem peakSpectrum_between (xs : List ℚ) (spacing threshold : ℚ) {highest largest : ℚ}
    (hmem : highest ∈ (0 : ℚ) :: xs.drop 1) (hub : ∀ y ∈ (0 : ℚ) :: xs.drop 1, y ≤ highest)
    (lmem : largest ∈ (0 : ℚ) :: xs) (lub : ∀ y ∈ (0 : ℚ) :: xs, y ≤ largest) :
    List.Forall₂ Between (peakSpectrum (xs.map (↑) : List ℝ) (spacing : ℝ) (threshold : ℝ))
      (peakSpectrumBounds xs spacing (threshold / 100 * highest) (1 / 2 ^ 52 * largest)) := by
  rw [peakSpectrumBounds_eq, ← peakLimit_eq_of_rat threshold hmem hub]
  unfold peakSpectrum
  rw [List.length_map, peakLimit_cast]
  refine between_append (between_map _ fun n _ => ?_) (between_map _ fun n _ => ?_)
  · rw [peakAmplitude_cast]
    exact between_exactly _
  · exact between_peakFrequency xs spacing _ lmem lub n

/-- The bounds of two lists, one after the other, are within the expected values of each. -/
theorem boundsWithin_append {first second expectedFirst expectedSecond : List (ℚ × ℚ)}
    (hx : BoundsWithin first expectedFirst) (hy : BoundsWithin second expectedSecond) :
    BoundsWithin (first ++ second) (expectedFirst ++ expectedSecond) := by
  refine ⟨by rw [List.length_append, List.length_append, hx.1, hy.1], ?_⟩
  intro pair hpair
  rw [List.zip_append hx.1, List.mem_append] at hpair
  rcases hpair with h | h
  · exact hx.2 pair h
  · exact hy.2 pair h

/-- The peak spectrum of a series of doubles is within the expected values of the amplitudes
and then of the frequencies that the two rationals of the walk are within. The walk of the
frequencies is a part from bin 1, which a theorem about a long series takes as several. -/
theorem peakSpectrum_within_of_parts (xs : List ℚ) (spacing threshold : ℚ) {highest largest : ℚ}
    (hmem : highest ∈ (0 : ℚ) :: xs.drop 1) (hub : ∀ y ∈ (0 : ℚ) :: xs.drop 1, y ≤ highest)
    (lmem : largest ∈ (0 : ℚ) :: xs) (lub : ∀ y ∈ (0 : ℚ) :: xs, y ≤ largest) {count : ℕ}
    (length : xs.length = count + 1) {amplitudes frequencies : List (ℚ × ℚ)}
    (ha : BoundsWithin
      (Bounds.exactly 0 :: triplesFrom
        (fun n run => Bounds.exactly (amplitudeIn (threshold / 100 * highest) n run)) 1 count xs)
      amplitudes)
    (hf : BoundsWithin
      ([Bounds.exactly emptyFrequency] ++ triplesPart
        (frequencyBoundsIn spacing (threshold / 100 * highest) (1 / 2 ^ 52 * largest)) 1 0 count xs)
      frequencies) :
    EachWithin (peakSpectrum (xs.map (↑) : List ℝ) (spacing : ℝ) (threshold : ℝ))
      (amplitudes ++ frequencies) := by
  refine eachWithin_of_between (peakSpectrum_between xs spacing threshold hmem hub lmem lub) ?_
  unfold peakSpectrumBounds
  rw [length]
  exact boundsWithin_append ha hf

/-!
## The level law

The level of the data moves each coefficient and the amplitude of each peak, and leaves the
frequencies.
-/

/-- `level`: unit. -/
theorem peakSpectrum_level (xs : List ℝ) (spacing threshold : ℝ) {level : ℝ} (h : 0 < level) :
    peakSpectrum (xs.map (level * ·)) spacing threshold =
      amplitudesTimes level (peakSpectrum xs spacing threshold) := by
  unfold peakSpectrum
  rw [amplitudesTimes_append _ (by simp), List.length_map, peakLimit_scale _ _ h, List.map_map]
  congr 1
  · apply List.map_congr_left
    intro n _
    simp only [Function.comp_apply]
    unfold peakAmplitude
    simp only [isPeakAt_scale _ _ h, getD_scale, vertexOffset_scale _ _ _ h]
    split_ifs <;> ring
  · apply List.map_congr_left
    intro n _
    unfold peakFrequency
    simp only [isPeakAt_scale _ _ h, logVertexOffset_scale _ h]

end XtractSpec
