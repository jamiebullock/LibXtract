/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Pitch
import XtractSpec.SpectralMoments

/-!
# The chroma of a spectrum

The definition in `src/features.json` of `chroma`. The data is a spectrum of
coefficients followed by as many frequencies. A bin is counted when its
frequency is above zero and in the range given, its pitch class is that of
the semitone nearest its frequency, and the result is the sum of the
coefficients of each of the twelve classes over the largest of those sums.

The logarithm in the definition only places each bin at a semitone, and the
result is a rational of the coefficients. A certificate gives the semitone of
every bin: the frequency is at that semitone when the power 24 of its ratio
to the tuning frequency is between two powers of 2, which is a comparison of
rationals. `chroma_eq_of_semitones` then shows the result at a spectrum of
rationals to be the rationals that those classes give.

A theorem here is about the exact value of the definition. The library
places a bin by a rounded logarithm, and a frequency within that rounding of
the boundary between two semitones is counted in the neighbouring class: the
generator of the reference values asserts that every bin of the spectra it
stores is further than a thousandth of a semitone from a boundary.

A definition is the feature's only where the feature gives a result. Lean's
division by zero is zero, so every share is zero here when the largest sum
is zero, where the library gives no result, as it does when that sum is
below zero. The library refuses a tuning frequency of zero or less, a limit
below zero, and a highest frequency above zero that is not above the lowest.
-/

namespace XtractSpec

/-- The count of semitones from the tuning frequency to the pitch nearest a frequency, with a
half taken up. -/
noncomputable def semitone (tuning frequency : ℝ) : ℤ :=
  ⌊12 * Real.logb 2 (frequency / tuning) + 1 / 2⌋

/-- The pitch class of the semitone `n` from A: 0 for C and 11 for B. -/
def pitchClass (n : ℤ) : ℕ :=
  ((n - 3) % 12).toNat

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- Whether a bin of the frequency given is counted: its frequency is above zero, at or above
`lowest`, and at or below `highest` when that is not zero. -/
def Included (lowest highest frequency : α) : Prop :=
  0 < frequency ∧ lowest ≤ frequency ∧ (highest = 0 ∨ frequency ≤ highest)

instance (lowest highest frequency : α) : Decidable (Included lowest highest frequency) := by
  unfold Included
  infer_instance

/-- For each pitch class, the sum of the coefficients of the bins in it, over the largest of
the twelve sums. A bin is a coefficient with its class, or with none for a bin that is not
counted. -/
def classShares (classed : List (α × Option ℕ)) : List α :=
  ((List.range 12).map fun (p : ℕ) =>
      ((classed.filter fun bin => bin.2 = some p).map Prod.fst).sum).map fun sum =>
    sum / highestValue ((List.range 12).map fun (p : ℕ) =>
      ((classed.filter fun bin => bin.2 = some p).map Prod.fst).sum)

end Ordered

/-- The pitch class of a bin of the frequency given, or none for a bin that is not counted. -/
noncomputable def binClass (tuning lowest highest frequency : ℝ) : Option ℕ :=
  if Included lowest highest frequency then some (pitchClass (semitone tuning frequency)) else none

/-- The chroma of a spectrum of coefficients followed by their frequencies. -/
noncomputable def chroma (xs : List ℝ) (tuning lowest highest : ℝ) : List ℝ :=
  classShares ((bins xs).map fun bin => (bin.1, binClass tuning lowest highest bin.2))

/-! ## Evaluation over ℚ -/

/-- The power 24 of a ratio of frequencies is between the powers of 2 that half a semitone
either side of the semitone `n` gives. Each power of 2 is on the side of the comparison that
makes its exponent a count. -/
def SemitonePlaced (ratio : ℚ) (n : ℤ) (q : ℕ) : Prop :=
  2 ^ (2 * n - 1).toNat ≤ ratio ^ q * 2 ^ (1 - 2 * n).toNat ∧
    ratio ^ q * 2 ^ (-(2 * n + 1)).toNat < 2 ^ (2 * n + 1).toNat

instance (ratio : ℚ) (n : ℤ) (q : ℕ) : Decidable (SemitonePlaced ratio n q) := by
  unfold SemitonePlaced
  infer_instance

theorem le_logb_two_of_pow {x : ℝ} (hx : 0 < x) {p : ℤ} {q a b : ℕ} (hq : 0 < q)
    (hp : (b : ℤ) - a = p) (h : 2 ^ b ≤ x ^ q * 2 ^ a) : (p : ℝ) / q ≤ Real.logb 2 x := by
  have hq' : (0 : ℝ) < q := by exact_mod_cast hq
  have logs : Real.logb 2 (2 ^ b) ≤ Real.logb 2 (x ^ q * 2 ^ a) :=
    Real.logb_le_logb_of_le (by norm_num) (by positivity) h
  rw [Real.logb_mul (by positivity) (by positivity), Real.logb_pow, Real.logb_pow, Real.logb_pow,
    Real.logb_self_eq_one (by norm_num)] at logs
  rw [div_le_iff₀ hq']
  have : (p : ℝ) = (b : ℝ) - a := by
    rw [← hp]
    push_cast
    ring
  rw [this]
  linarith

/-- The semitone of a rational frequency from a rational tuning frequency is `n` when the
power 24 of their ratio is placed between the two powers of 2. -/
theorem semitone_eq_of_placed {tuning frequency : ℚ} {n : ℤ} {q : ℕ} (hq : q = 24)
    (ht : 0 < tuning) (hf : 0 < frequency) (h : SemitonePlaced (frequency / tuning) n q) :
    semitone (tuning : ℝ) (frequency : ℝ) = n := by
  have hx : (0 : ℝ) < (frequency : ℝ) / tuning := by
    have h1 : (0 : ℝ) < frequency := by exact_mod_cast hf
    have h2 : (0 : ℝ) < tuning := by exact_mod_cast ht
    positivity
  obtain ⟨hlow, hhigh⟩ := h
  have hlow' : (2 : ℝ) ^ (2 * n - 1).toNat ≤
      ((frequency : ℝ) / tuning) ^ q * 2 ^ (1 - 2 * n).toNat := by exact_mod_cast hlow
  have hhigh' : ((frequency : ℝ) / tuning) ^ q * 2 ^ (-(2 * n + 1)).toNat <
      2 ^ (2 * n + 1).toNat := by exact_mod_cast hhigh
  have positive : 0 < q := by omega
  have lower := le_logb_two_of_pow hx (p := 2 * n - 1) positive (by omega) hlow'
  have upper := logb_two_lt_of_pow hx (p := 2 * n + 1) positive (by omega) hhigh'
  have count : (q : ℝ) = 24 := by
    rw [hq]
    norm_num
  rw [count] at lower upper
  push_cast at lower upper
  unfold semitone
  rw [Int.floor_eq_iff]
  constructor <;> linarith

/-- The class of a bin of rationals whose semitone is given. -/
def binClassOf (lowest highest frequency : ℚ) (n : ℤ) : Option ℕ :=
  if Included lowest highest frequency then some (pitchClass n) else none

/-- There is a semitone for each bin, and the frequency of each bin that is counted is placed
at its semitone. -/
def SemitonesPlaced (tuning lowest highest : ℚ) (q : ℕ) (frequencies : List ℚ) (ns : List ℤ) :
    Prop :=
  frequencies.length = ns.length ∧
    ∀ pair ∈ frequencies.zip ns,
      Included lowest highest pair.1 → SemitonePlaced (pair.1 / tuning) pair.2 q

instance (tuning lowest highest : ℚ) (q : ℕ) (frequencies : List ℚ) (ns : List ℤ) :
    Decidable (SemitonesPlaced tuning lowest highest q frequencies ns) := by
  unfold SemitonesPlaced
  infer_instance

theorem included_cast (lowest highest frequency : ℚ) :
    Included (lowest : ℝ) (highest : ℝ) (frequency : ℝ) ↔ Included lowest highest frequency := by
  unfold Included
  exact_mod_cast Iff.rfl

theorem binClass_eq_of_placed {tuning lowest highest frequency : ℚ} {n : ℤ} {q : ℕ} (hq : q = 24)
    (ht : 0 < tuning)
    (h : Included lowest highest frequency → SemitonePlaced (frequency / tuning) n q) :
    binClass (tuning : ℝ) (lowest : ℝ) (highest : ℝ) (frequency : ℝ) =
      binClassOf lowest highest frequency n := by
  unfold binClass binClassOf
  by_cases counted : Included lowest highest frequency
  · have real := (included_cast lowest highest frequency).mpr counted
    simp only [real, counted, ↓reduceIte]
    rw [semitone_eq_of_placed hq ht counted.1 (h counted)]
  · have real : ¬Included (lowest : ℝ) (highest : ℝ) (frequency : ℝ) := fun hr =>
      counted ((included_cast _ _ _).mp hr)
    simp only [real, counted, ↓reduceIte]

theorem classShares_cast (classed : List (ℚ × Option ℕ)) :
    classShares (classed.map fun bin => ((bin.1 : ℝ), bin.2)) = (classShares classed).map (↑) := by
  have sums : ((List.range 12).map fun (p : ℕ) =>
      (((classed.map fun bin => ((bin.1 : ℝ), bin.2)).filter fun bin => bin.2 = some p).map
        Prod.fst).sum) =
      ((List.range 12).map fun (p : ℕ) =>
        ((classed.filter fun bin => bin.2 = some p).map Prod.fst).sum).map (↑) := by
    rw [List.map_map]
    apply List.map_congr_left
    intro p _
    rw [List.filter_map, List.map_map]
    simp [Function.comp_def, Rat.cast_list_sum, List.map_map]
  unfold classShares
  rw [sums, highestValue_cast]
  simp only [List.map_map]
  apply List.map_congr_left
  intro p _
  simp

/-- The chroma at a spectrum of rationals whose bins are placed at the semitones given: the
rationals that those classes give. -/
theorem chroma_eq_of_semitones {xs : List ℚ} {tuning lowest highest : ℚ} {ns : List ℤ} {q : ℕ}
    (hq : q = 24) (ht : 0 < tuning)
    (h : SemitonesPlaced tuning lowest highest q (xs.drop (xs.length / 2)) ns) :
    chroma (xs.map (↑) : List ℝ) (tuning : ℝ) (lowest : ℝ) (highest : ℝ) =
      (classShares (((bins xs).zip ns).map fun bin =>
        (bin.1.1, binClassOf lowest highest bin.1.2 bin.2))).map (↑) := by
  have classes : ∀ (amplitudes frequencies : List ℚ) (semitones : List ℤ),
      frequencies.length = semitones.length →
      (∀ pair ∈ frequencies.zip semitones,
        Included lowest highest pair.1 → SemitonePlaced (pair.1 / tuning) pair.2 q) →
      ((amplitudes.zip frequencies).map (Prod.map (↑) (↑)) : List (ℝ × ℝ)).map
          (fun bin => (bin.1, binClass (tuning : ℝ) (lowest : ℝ) (highest : ℝ) bin.2)) =
        (((amplitudes.zip frequencies).zip semitones).map fun bin =>
          (bin.1.1, binClassOf lowest highest bin.1.2 bin.2)).map
            fun bin => ((bin.1 : ℝ), bin.2) := by
    intro amplitudes
    induction amplitudes with
    | nil => intros; simp
    | cons a rest ih =>
      intro frequencies semitones hlen hplaced
      cases frequencies with
      | nil => simp
      | cons f fs =>
        cases semitones with
        | nil => simp at hlen
        | cons n more =>
          simp only [List.zip_cons_cons, List.map_cons, Prod.map_apply]
          rw [binClass_eq_of_placed hq ht (hplaced (f, n) (by simp))]
          congr 1
          exact ih fs more (by simpa using hlen) fun pair hpair =>
            hplaced pair (by simp only [List.zip_cons_cons, List.mem_cons]; exact Or.inr hpair)
  unfold chroma
  rw [bins_map, bins, classes _ _ ns h.1 h.2, classShares_cast]

/-!
## Invariance

The law that `invariance` states in `src/features.json`.
-/

theorem classShares_perm {classed others : List (ℝ × Option ℕ)} (h : classed.Perm others) :
    classShares classed = classShares others := by
  have sums : (fun (p : ℕ) => ((classed.filter fun bin => bin.2 = some p).map Prod.fst).sum) =
      fun (p : ℕ) => ((others.filter fun bin => bin.2 = some p).map Prod.fst).sum :=
    funext fun p => ((h.filter _).map _).sum_eq
  unfold classShares
  rw [sums]

/-- `order`: unchanged. The bins of the spectrum, each a coefficient with its frequency, are
reordered. -/
theorem chroma_perm {xs ys : List ℝ} (tuning lowest highest : ℝ) (h : (bins xs).Perm (bins ys)) :
    chroma xs tuning lowest highest = chroma ys tuning lowest highest :=
  classShares_perm (h.map _)

/-! ## The level law -/

theorem classShares_scale (classed : List (ℝ × Option ℕ)) {level : ℝ} (h : 0 < level) :
    classShares (classed.map (Prod.map (level * ·) id)) = classShares classed := by
  have sums : ∀ p : ℕ, (((classed.map (Prod.map (level * ·) id)).filter fun bin => bin.2 = some p).map
      Prod.fst).sum = level * ((classed.filter fun bin => bin.2 = some p).map Prod.fst).sum := by
    intro p
    rw [List.filter_map, List.map_map, ← List.sum_map_mul_left]
    rfl
  unfold classShares
  simp only [sums]
  rw [List.map_map, List.map_map]
  have highest : highestValue ((List.range 12).map fun (p : ℕ) =>
      level * ((classed.filter fun bin => bin.2 = some p).map Prod.fst).sum) =
      level * highestValue ((List.range 12).map fun (p : ℕ) =>
        ((classed.filter fun bin => bin.2 = some p).map Prod.fst).sum) := by
    rw [← highestValue_scale _ h.le, List.map_map]
    rfl
  rw [highest]
  apply List.map_congr_left
  intro p _
  simp only [Function.comp_apply]
  exact mul_div_mul_left _ _ h.ne'

/-- `level`: unit. -/
theorem chroma_level (xs : List ℝ) (tuning lowest highest : ℝ) {level : ℝ} (h : 0 < level) :
    chroma (amplitudesTimes level xs) tuning lowest highest = chroma xs tuning lowest highest := by
  unfold chroma
  rw [bins_amplitudesTimes, List.map_map]
  rw [show ((fun bin : ℝ × ℝ => (bin.1, binClass tuning lowest highest bin.2)) ∘
      Prod.map (level * ·) id) =
      Prod.map (level * ·) id ∘ (fun bin : ℝ × ℝ => (bin.1, binClass tuning lowest highest bin.2))
      from rfl, ← List.map_map, classShares_scale _ h]

end XtractSpec
