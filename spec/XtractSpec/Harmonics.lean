/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Harmonicity
import XtractSpec.Peaks

/-!
# The harmonics of a spectrum

The definition in `src/features.json` of `harmonic_spectrum`. The data is
the amplitudes of the elements of a spectrum and then their frequencies,
which ascend. Each harmonic of the fundamental takes one element, and the
result has the amplitude and the frequency that the element stands for at
its place, and at every other an amplitude of zero and `emptyFrequency`. The harmonic number of an element is
`harmonicNumber` of `XtractSpec.Harmonicity`. A definition is stated over an
ordered field with a floor: over ℝ it is the specification, and over ℚ it
computes, which gives its values at a spectrum of doubles exactly.

A definition is the feature's only where the feature gives a result. The
library gives none when the fundamental is zero, when a harmonic below the
harmonic number of the last element has no element or does not lie among
the elements, and when no harmonic takes an element. It refuses frequencies
that do not ascend from zero or above.
-/

namespace XtractSpec

section Floor

variable {α : Type*} [Field α] [LinearOrder α] [FloorRing α]

/-- The coefficient at the index `n` has a coefficient on either side and is above both. -/
def IsLocalMaximum (amplitudes : List α) (n : ℕ) : Prop :=
  1 ≤ n ∧ n + 1 < amplitudes.length ∧ amplitudes.getD (n - 1) 0 < amplitudes.getD n 0 ∧
    amplitudes.getD (n + 1) 0 < amplitudes.getD n 0

instance (amplitudes : List α) (n : ℕ) : Decidable (IsLocalMaximum amplitudes n) := by
  unfold IsLocalMaximum
  infer_instance

/-- The amplitude that the element at the index `n` stands for: that of the vertex of the
parabola through it and its neighbours when it is a local maximum, and its own when it is
not. -/
def elementAmplitude (amplitudes : List α) (n : ℕ) : α :=
  if IsLocalMaximum amplitudes n then
    amplitudes.getD n 0 - 1 / 4 * (amplitudes.getD (n - 1) 0 - amplitudes.getD (n + 1) 0) *
      vertexOffset (amplitudes.getD (n - 1) 0) (amplitudes.getD n 0) (amplitudes.getD (n + 1) 0)
  else amplitudes.getD n 0

/-- The frequency that the element at the index `n` stands for: when it is a local maximum, its
own and the offset of the vertex times the distance to the element on the side of the vertex,
and its own when it is not. -/
def elementFrequency (amplitudes frequencies : List α) (n : ℕ) : α :=
  if IsLocalMaximum amplitudes n then
    frequencies.getD n 0 +
      vertexOffset (amplitudes.getD (n - 1) 0) (amplitudes.getD n 0) (amplitudes.getD (n + 1) 0) *
        (if vertexOffset (amplitudes.getD (n - 1) 0) (amplitudes.getD n 0)
            (amplitudes.getD (n + 1) 0) < 0
          then frequencies.getD n 0 - frequencies.getD (n - 1) 0
          else frequencies.getD (n + 1) 0 - frequencies.getD n 0)
  else frequencies.getD n 0

/-- The first of the indices given at which `key` is largest. -/
def firstLargest (key : ℕ → α) : List ℕ → Option ℕ
  | [] => none
  | n :: rest => some (rest.foldl (fun best m => if key best < key m then m else best) n)

/-- The first of the indices given at which `key` is smallest. -/
def firstSmallest (key : ℕ → α) : List ℕ → Option ℕ
  | [] => none
  | n :: rest => some (rest.foldl (fun best m => if key m < key best then m else best) n)

/-- The indices of the elements whose harmonic number is `h`. -/
def harmonicMembers (frequencies : List α) (fundamental : α) (h : ℤ) : List ℕ :=
  (List.range frequencies.length).filter fun n =>
    decide (harmonicNumber fundamental (frequencies.getD n 0) = h)

/-- The element of the harmonic `h` nearest its frequency, the lower of two equally near. -/
def nearestElement (frequencies : List α) (fundamental : α) (h : ℤ) : Option ℕ :=
  firstSmallest (fun n => |frequencies.getD n 0 - (h : α) * fundamental|)
    (harmonicMembers frequencies fundamental h)

/-- The element that the harmonic `h` takes: the largest in the amplitude it stands for, and
the lowest of those equally large, of the local maxima among its elements whose frequency over
the fundamental is within the threshold of `h`, or with no such local maximum the element
nearest its frequency. -/
def harmonicElement (amplitudes frequencies : List α) (fundamental threshold : α) (h : ℤ) :
    Option ℕ :=
  (firstLargest (elementAmplitude amplitudes)
    ((harmonicMembers frequencies fundamental h).filter fun n =>
      decide (|(h : α) - frequencies.getD n 0 / fundamental| ≤ threshold ∧
        IsLocalMaximum amplitudes n))).or (nearestElement frequencies fundamental h)

/-- The distance from the element at the index `n` to the element on the side of the frequency
`towards`, or to the one below it when it is the last. -/
def spacingTowards (frequencies : List α) (n : ℕ) (towards : α) : α :=
  if (towards < frequencies.getD n 0 ∧ 0 < n) ∨ n + 1 = frequencies.length then
    frequencies.getD n 0 - frequencies.getD (n - 1) 0
  else frequencies.getD (n + 1) 0 - frequencies.getD n 0

/-- The harmonic `h` lies among the elements: the element nearest its frequency is within half
the distance to the next element on that side. -/
def LiesAmong (frequencies : List α) (fundamental : α) (h : ℤ) : Prop :=
  ∃ n ∈ nearestElement frequencies fundamental h,
    |frequencies.getD n 0 - (h : α) * fundamental| ≤
      spacingTowards frequencies n ((h : α) * fundamental) / 2

instance (frequencies : List α) (fundamental : α) (h : ℤ) :
    Decidable (LiesAmong frequencies fundamental h) := by
  unfold LiesAmong
  infer_instance

/-- The harmonics that take an element: every one from the first to the harmonic number of the
last element, and that one only when it lies among the elements. -/
def harmonicsTaken (frequencies : List α) (fundamental : α) : List ℤ :=
  ((List.range (harmonicNumber fundamental (frequencies.getLastD 0)).toNat).map fun (i : ℕ) =>
    (i : ℤ) + 1).filter fun h =>
      decide (h < harmonicNumber fundamental (frequencies.getLastD 0) ∨
        LiesAmong frequencies fundamental h)

/-- The harmonic spectrum of the amplitudes and frequencies given: for each element that a
harmonic takes, the amplitude it stands for, and for every other element zero; then the
frequencies that those elements stand for, and for the others the frequency of an empty bin. -/
def harmonicSpectrumOf (amplitudes frequencies : List α) (fundamental threshold : α) :
    List α :=
  ((List.range amplitudes.length).map fun (n : ℕ) =>
    if n ∈ (harmonicsTaken frequencies fundamental).filterMap
        (harmonicElement amplitudes frequencies fundamental threshold) then
      elementAmplitude amplitudes n
    else 0) ++
  ((List.range amplitudes.length).map fun (n : ℕ) =>
    if n ∈ (harmonicsTaken frequencies fundamental).filterMap
        (harmonicElement amplitudes frequencies fundamental threshold) then
      elementFrequency amplitudes frequencies n
    else emptyFrequency)

/-- The harmonic spectrum of a spectrum: the amplitudes of its bins, then their frequencies. -/
def harmonicSpectrum (xs : List α) (fundamental threshold : α) : List α :=
  harmonicSpectrumOf (xs.take (xs.length / 2)) (xs.drop (xs.length / 2)) fundamental threshold

end Floor

/-! ## Evaluation over ℚ -/

theorem isLocalMaximum_cast (amplitudes : List ℚ) (n : ℕ) :
    IsLocalMaximum (amplitudes.map (↑) : List ℝ) n ↔ IsLocalMaximum amplitudes n := by
  unfold IsLocalMaximum
  simp only [getD_cast, List.length_map]
  exact_mod_cast Iff.rfl

theorem elementAmplitude_cast (amplitudes : List ℚ) (n : ℕ) :
    elementAmplitude (amplitudes.map (↑) : List ℝ) n = ((elementAmplitude amplitudes n : ℚ) : ℝ) := by
  unfold elementAmplitude
  simp only [isLocalMaximum_cast, getD_cast, vertexOffset_cast]
  split_ifs <;> push_cast <;> rfl

theorem elementFrequency_cast (amplitudes frequencies : List ℚ) (n : ℕ) :
    elementFrequency (amplitudes.map (↑) : List ℝ) (frequencies.map (↑)) n =
      ((elementFrequency amplitudes frequencies n : ℚ) : ℝ) := by
  have negative : ∀ p : ℚ, ((p : ℝ) < 0) ↔ (p < 0) := by
    intro p
    exact_mod_cast Iff.rfl
  unfold elementFrequency
  simp only [isLocalMaximum_cast, getD_cast, vertexOffset_cast, negative]
  split_ifs <;> push_cast <;> rfl

theorem firstLargest_cast (key : ℕ → ℚ) (indices : List ℕ) :
    firstLargest (fun n => ((key n : ℚ) : ℝ)) indices = firstLargest key indices := by
  cases indices with
  | nil => rfl
  | cons n rest => simp only [firstLargest, Rat.cast_lt]

theorem firstSmallest_cast (key : ℕ → ℚ) (indices : List ℕ) :
    firstSmallest (fun n => ((key n : ℚ) : ℝ)) indices = firstSmallest key indices := by
  cases indices with
  | nil => rfl
  | cons n rest => simp only [firstSmallest, Rat.cast_lt]

theorem harmonicMembers_cast (frequencies : List ℚ) (fundamental : ℚ) (h : ℤ) :
    harmonicMembers (frequencies.map (↑) : List ℝ) (fundamental : ℝ) h =
      harmonicMembers frequencies fundamental h := by
  unfold harmonicMembers
  simp only [getD_cast, harmonicNumber_cast, List.length_map]

theorem nearestElement_cast (frequencies : List ℚ) (fundamental : ℚ) (h : ℤ) :
    nearestElement (frequencies.map (↑) : List ℝ) (fundamental : ℝ) h =
      nearestElement frequencies fundamental h := by
  unfold nearestElement
  rw [harmonicMembers_cast, ← firstSmallest_cast]
  congr 1
  funext n
  rw [getD_cast]
  push_cast
  rfl

theorem harmonicElement_cast (amplitudes frequencies : List ℚ) (fundamental threshold : ℚ)
    (h : ℤ) :
    harmonicElement (amplitudes.map (↑) : List ℝ) (frequencies.map (↑)) (fundamental : ℝ)
      (threshold : ℝ) h = harmonicElement amplitudes frequencies fundamental threshold h := by
  have within : ∀ n : ℕ,
      (|(h : ℝ) - ((frequencies.getD n 0 : ℚ) : ℝ) / (fundamental : ℝ)| ≤ (threshold : ℝ)) ↔
        (|(h : ℚ) - frequencies.getD n 0 / fundamental| ≤ threshold) := by
    intro n
    exact_mod_cast Iff.rfl
  have amplitude : elementAmplitude (amplitudes.map (↑) : List ℝ) =
      fun n => ((elementAmplitude amplitudes n : ℚ) : ℝ) := by
    funext n
    exact elementAmplitude_cast amplitudes n
  unfold harmonicElement
  rw [harmonicMembers_cast, nearestElement_cast, amplitude, firstLargest_cast]
  simp only [getD_cast, within, isLocalMaximum_cast]

theorem spacingTowards_cast (frequencies : List ℚ) (n : ℕ) (towards : ℚ) :
    spacingTowards (frequencies.map (↑) : List ℝ) n (towards : ℝ) =
      ((spacingTowards frequencies n towards : ℚ) : ℝ) := by
  have below : ((towards : ℝ) < ((frequencies.getD n 0 : ℚ) : ℝ)) ↔
      (towards < frequencies.getD n 0) := by
    exact_mod_cast Iff.rfl
  unfold spacingTowards
  simp only [getD_cast, List.length_map, below]
  split_ifs <;> push_cast <;> rfl

theorem liesAmong_cast (frequencies : List ℚ) (fundamental : ℚ) (h : ℤ) :
    LiesAmong (frequencies.map (↑) : List ℝ) (fundamental : ℝ) h ↔
      LiesAmong frequencies fundamental h := by
  have towards : ((h : ℝ) * (fundamental : ℝ)) = (((h : ℚ) * fundamental : ℚ) : ℝ) := by
    push_cast
    rfl
  unfold LiesAmong
  simp only [nearestElement_cast, getD_cast, towards, spacingTowards_cast]
  exact_mod_cast Iff.rfl

theorem harmonicsTaken_cast (frequencies : List ℚ) (fundamental : ℚ) :
    harmonicsTaken (frequencies.map (↑) : List ℝ) (fundamental : ℝ) =
      harmonicsTaken frequencies fundamental := by
  have last : (frequencies.map (↑) : List ℝ).getLastD 0 = ((frequencies.getLastD 0 : ℚ) : ℝ) := by
    cases h : frequencies.getLast? with
    | none => simp [List.getLastD_eq_getLast?, h]
    | some q => simp [List.getLastD_eq_getLast?, h]
  unfold harmonicsTaken
  simp only [last, harmonicNumber_cast, liesAmong_cast]

theorem harmonicSpectrumOf_cast (amplitudes frequencies : List ℚ)
    (fundamental threshold : ℚ) :
    harmonicSpectrumOf (amplitudes.map (↑) : List ℝ) (frequencies.map (↑)) (fundamental : ℝ)
      (threshold : ℝ) =
        (harmonicSpectrumOf amplitudes frequencies fundamental threshold).map (↑) := by
  have element : harmonicElement (amplitudes.map (↑) : List ℝ) (frequencies.map (↑))
      (fundamental : ℝ) (threshold : ℝ) =
        harmonicElement amplitudes frequencies fundamental threshold := by
    funext h
    exact harmonicElement_cast amplitudes frequencies fundamental threshold h
  unfold harmonicSpectrumOf
  rw [List.map_append, List.map_map, List.map_map, List.length_map, harmonicsTaken_cast, element]
  congr 1
  · apply List.map_congr_left
    intro n _
    simp only [Function.comp_apply, elementAmplitude_cast]
    split_ifs <;> simp
  · apply List.map_congr_left
    intro n _
    simp only [Function.comp_apply, elementFrequency_cast]
    split_ifs <;> simp [emptyFrequency]

theorem harmonicSpectrum_cast (xs : List ℚ) (fundamental threshold : ℚ) :
    harmonicSpectrum (xs.map (↑) : List ℝ) (fundamental : ℝ) (threshold : ℝ) =
      (harmonicSpectrum xs fundamental threshold).map (↑) := by
  unfold harmonicSpectrum
  rw [List.length_map, ← List.map_take, ← List.map_drop, harmonicSpectrumOf_cast]

/-!
## The level law

The level of the data moves the amplitudes of the elements and leaves their frequencies.
-/

theorem isLocalMaximum_scale (amplitudes : List ℝ) {level : ℝ} (h : 0 < level) (n : ℕ) :
    IsLocalMaximum (amplitudes.map (level * ·)) n ↔ IsLocalMaximum amplitudes n := by
  unfold IsLocalMaximum
  simp only [getD_scale, List.length_map, mul_lt_mul_iff_of_pos_left h]

theorem elementAmplitude_scale (amplitudes : List ℝ) {level : ℝ} (h : 0 < level) (n : ℕ) :
    elementAmplitude (amplitudes.map (level * ·)) n = level * elementAmplitude amplitudes n := by
  unfold elementAmplitude
  simp only [isLocalMaximum_scale _ h, getD_scale, vertexOffset_scale _ _ _ h]
  split_ifs <;> ring

theorem elementFrequency_scale (amplitudes frequencies : List ℝ) {level : ℝ} (h : 0 < level)
    (n : ℕ) :
    elementFrequency (amplitudes.map (level * ·)) frequencies n =
      elementFrequency amplitudes frequencies n := by
  unfold elementFrequency
  simp only [isLocalMaximum_scale _ h, getD_scale, vertexOffset_scale _ _ _ h]

theorem firstLargest_scale (key : ℕ → ℝ) {level : ℝ} (h : 0 < level) (indices : List ℕ) :
    firstLargest (fun n => level * key n) indices = firstLargest key indices := by
  cases indices with
  | nil => rfl
  | cons n rest => simp only [firstLargest, mul_lt_mul_iff_of_pos_left h]

theorem harmonicElement_scale (amplitudes frequencies : List ℝ) (fundamental threshold : ℝ)
    {level : ℝ} (h : 0 < level) (number : ℤ) :
    harmonicElement (amplitudes.map (level * ·)) frequencies fundamental threshold number =
      harmonicElement amplitudes frequencies fundamental threshold number := by
  have amplitude : elementAmplitude (amplitudes.map (level * ·)) =
      fun n => level * elementAmplitude amplitudes n := by
    funext n
    exact elementAmplitude_scale amplitudes h n
  unfold harmonicElement
  rw [amplitude, firstLargest_scale _ h]
  simp only [isLocalMaximum_scale _ h]

theorem harmonicSpectrumOf_scale (amplitudes frequencies : List ℝ) (fundamental threshold : ℝ)
    {level : ℝ} (h : 0 < level) :
    harmonicSpectrumOf (amplitudes.map (level * ·)) frequencies fundamental threshold =
      amplitudesTimes level (harmonicSpectrumOf amplitudes frequencies fundamental threshold) := by
  have elements : (harmonicsTaken frequencies fundamental).filterMap
      (harmonicElement (amplitudes.map (level * ·)) frequencies fundamental threshold) =
      (harmonicsTaken frequencies fundamental).filterMap
        (harmonicElement amplitudes frequencies fundamental threshold) := by
    congr 1
    funext number
    exact harmonicElement_scale amplitudes frequencies fundamental threshold h number
  unfold harmonicSpectrumOf
  rw [amplitudesTimes_append _ (by simp), List.length_map, elements, List.map_map]
  congr 1
  · apply List.map_congr_left
    intro n _
    simp only [Function.comp_apply]
    split_ifs
    · exact elementAmplitude_scale amplitudes h n
    · ring
  · apply List.map_congr_left
    intro n _
    simp only [elementFrequency_scale _ _ h]

/-- `level`: unit. -/
theorem harmonicSpectrum_level (xs : List ℝ) (fundamental threshold : ℝ) {level : ℝ}
    (h : 0 < level) :
    harmonicSpectrum (amplitudesTimes level xs) fundamental threshold =
      amplitudesTimes level (harmonicSpectrum xs fundamental threshold) := by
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
  unfold harmonicSpectrum
  rw [half, taken, dropped, harmonicSpectrumOf_scale _ _ _ _ h]

end XtractSpec
