/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.SpectralMoments
import XtractSpec.Statistics

/-!
# The peaks of a spectrum

The definition in `src/features.json` of `peak_spectrum`. Its data is the
coefficients of a spectrum in the order of their bins, and its result has an
amplitude for each bin and then a frequency for each bin. The definition is
stated over an ordered field: over ℝ it is the specification, and over ℚ it
computes, which gives its values at a spectrum of doubles exactly.

`peakSpectrum` is stated for any bin spacing and any threshold. The library
refuses a bin spacing that is not above zero and a threshold that is not
from 0 to 100. An empty bin has an amplitude of zero and the
frequency `emptyFrequency`.
-/

namespace XtractSpec

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- Where the parabola through three values at neighbouring places has its vertex, in places
from the middle one. -/
def vertexOffset (below middle above : α) : α :=
  1 / 2 * ((below - above) / (below - 2 * middle + above))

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

/-- The frequency of the vertex of the parabola through a peak and the values either side of
it, and that of an empty bin where the value at the index `n` is not a peak. -/
def peakFrequency (xs : List α) (spacing limit : α) (n : ℕ) : α :=
  if IsPeakAt xs limit n then
    spacing * ((n : α) + vertexOffset (xs.getD (n - 1) 0) (xs.getD n 0) (xs.getD (n + 1) 0))
  else emptyFrequency

/-- The amplitude of the peak at each bin, then the frequency of the peak at each bin, where
the bins are `spacing` apart and `threshold` is the share of the largest coefficient, in
hundredths, that a peak has at least. -/
def peakSpectrum (xs : List α) (spacing threshold : α) : List α :=
  (List.range xs.length).map (peakAmplitude xs (peakLimit xs threshold)) ++
    (List.range xs.length).map (peakFrequency xs spacing (peakLimit xs threshold))

end Ordered

/-!
## The parabola

What the source states of the parabola through a peak and the coefficients
either side of it.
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

/-- The vertex of the parabola through a peak is within half a bin of it. -/
theorem abs_vertexOffset_le (below middle above : ℝ) (hb : below < middle) (ha : above < middle) :
    |vertexOffset below middle above| ≤ 1 / 2 := by
  have negative : below - 2 * middle + above < 0 := by linarith
  unfold vertexOffset
  rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2), abs_div, abs_of_neg negative]
  have ratio : |below - above| / -(below - 2 * middle + above) ≤ 1 := by
    rw [div_le_one (by linarith), abs_le]
    constructor <;> linarith
  nlinarith [abs_nonneg (below - above)]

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

theorem peakFrequency_cast (xs : List ℚ) (spacing limit : ℚ) (n : ℕ) :
    peakFrequency (xs.map (↑) : List ℝ) (spacing : ℝ) (limit : ℝ) n =
      ((peakFrequency xs spacing limit n : ℚ) : ℝ) := by
  unfold peakFrequency emptyFrequency
  simp only [isPeakAt_cast, getD_cast, vertexOffset_cast]
  split_ifs <;> push_cast <;> rfl

theorem peakSpectrum_cast (xs : List ℚ) (spacing threshold : ℚ) :
    peakSpectrum (xs.map (↑) : List ℝ) (spacing : ℝ) (threshold : ℝ) =
      (peakSpectrum xs spacing threshold).map (↑) := by
  unfold peakSpectrum
  rw [List.map_append, List.map_map, List.map_map, List.length_map, peakLimit_cast]
  congr 1
  · apply List.map_congr_left
    intro n _
    exact peakAmplitude_cast xs _ n
  · apply List.map_congr_left
    intro n _
    exact peakFrequency_cast xs spacing _ n

/-!
## Evaluation in one pass

`peakSpectrum` takes each coefficient by its index, which walks the list from its start for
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

/-- The frequency that `peakFrequency` gives the middle of a run of three values, the bin `n`. -/
def frequencyIn (spacing limit : α) (n : ℕ) (run : List α) : α :=
  if IsPeakIn limit run then
    spacing * ((n : α) + vertexOffset (run.getD 0 0) (run.getD 1 0) (run.getD 2 0))
  else emptyFrequency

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

theorem peakFrequency_succ (xs : List α) (spacing limit : α) (m : ℕ) :
    peakFrequency xs spacing limit (m + 1) =
      frequencyIn spacing limit (m + 1) ((xs.drop m).take 3) := by
  unfold peakFrequency frequencyIn
  simp only [isPeakAt_succ, getD_take_drop xs m 0 (by norm_num),
    getD_take_drop xs m 1 (by norm_num), getD_take_drop xs m 2 (by norm_num), Nat.add_sub_cancel,
    Nat.add_zero]

/-- The peak spectrum for a limit that is given, by one walk of the list for the amplitudes and
one for the frequencies. The first bin has no coefficient before it, so it has no peak. -/
def peakSpectrumWalked (xs : List α) (spacing limit : α) : List α :=
  match xs.length with
  | 0 => []
  | count + 1 =>
    (0 :: triplesFrom (amplitudeIn limit) 1 count xs) ++
      (emptyFrequency :: triplesFrom (frequencyIn spacing limit) 1 count xs)

theorem peakSpectrum_eq_walked (xs : List α) (spacing threshold : α) :
    peakSpectrum xs spacing threshold = peakSpectrumWalked xs spacing (peakLimit xs threshold) := by
  have first (limit : α) : ¬IsPeakAt xs limit 0 := fun h => absurd h.1 (by norm_num)
  unfold peakSpectrum peakSpectrumWalked
  cases xs.length with
  | zero => rfl
  | succ count =>
    simp only [List.range_succ_eq_map, List.map_cons, List.map_map, Function.comp_def,
      peakAmplitude_succ, peakFrequency_succ]
    rw [← map_range_eq_triplesFrom, ← map_range_eq_triplesFrom]
    simp [peakAmplitude, peakFrequency, first, Nat.add_comm 1]

end Ordered

/-- The limit of a series of doubles, from the largest of zero and its values after the first:
a value that is among them and that none of them is above. -/
theorem peakLimit_eq_of_rat {qs : List ℚ} {highest : ℚ} (threshold : ℚ)
    (hmem : highest ∈ (0 : ℚ) :: qs.drop 1) (hub : ∀ y ∈ (0 : ℚ) :: qs.drop 1, y ≤ highest) :
    peakLimit qs threshold = threshold / 100 * highest := by
  have largest : max 0 (highestValue ((qs.drop 1).map (↑) : List ℝ)) = (highest : ℝ) := by
    apply le_antisymm
    · apply max_le
      · exact_mod_cast hub 0 List.mem_cons_self
      · by_cases empty : ((qs.drop 1).map (↑) : List ℝ) = []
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
  have cast : ((peakLimit qs threshold : ℚ) : ℝ) = ((threshold / 100 * highest : ℚ) : ℝ) := by
    rw [← peakLimit_cast]
    unfold peakLimit
    rw [← List.map_drop, largest]
    push_cast
    rfl
  exact_mod_cast cast

/-- The peak spectrum of a series of doubles is the one that the walk gives with the limit of
the series, stated by the largest of zero and its values after the first. -/
theorem peakSpectrum_cast_walked (xs : List ℚ) (spacing threshold : ℚ) {highest : ℚ}
    (hmem : highest ∈ (0 : ℚ) :: xs.drop 1) (hub : ∀ y ∈ (0 : ℚ) :: xs.drop 1, y ≤ highest) :
    peakSpectrum (xs.map (↑) : List ℝ) (spacing : ℝ) (threshold : ℝ) =
      (peakSpectrumWalked xs spacing (threshold / 100 * highest)).map (↑) := by
  rw [peakSpectrum_cast, peakSpectrum_eq_walked, peakLimit_eq_of_rat threshold hmem hub]

/-!
## The level law

The level of the data moves each coefficient and the amplitude of each peak, and leaves the
frequencies.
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
    simp only [isPeakAt_scale _ _ h, getD_scale, vertexOffset_scale _ _ _ h]

end XtractSpec
