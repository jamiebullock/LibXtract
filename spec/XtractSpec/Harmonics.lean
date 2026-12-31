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
its place, and at every other an amplitude of zero and `emptyFrequency`. The
harmonic number of an element is `harmonicNumber` of `XtractSpec.Harmonicity`.

The elements that the harmonics take and their amplitudes are stated over an
ordered field with a floor, and over ℚ they compute, which gives them at a
spectrum of doubles exactly. The frequency that a local maximum stands for is
that of the vertex of the parabola through the logarithms of it and its
neighbours, as `logVertexOffset` of `XtractSpec.Peaks` has it: a theorem
about a record places each between two rationals that the kernel computes.

A definition is the feature's only where the feature gives a result. The
library gives none when the fundamental is zero, when a harmonic below the
harmonic number of the last element has no element or does not lie among
the elements, and when no harmonic takes an element. It refuses a
coefficient below zero and frequencies that do not ascend from zero or
above.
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

/-- The first of the indices given at which `key` is largest. -/
def firstLargest {ι : Type*} (key : ι → α) : List ι → Option ι
  | [] => none
  | n :: rest => some (rest.foldl (fun best m => if key best < key m then m else best) n)

/-- The first of the indices given at which `key` is smallest. -/
def firstSmallest {ι : Type*} (key : ι → α) : List ι → Option ι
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

/-- The elements that the harmonics take. -/
def harmonicElements (amplitudes frequencies : List α) (fundamental threshold : α) : List ℕ :=
  (harmonicsTaken frequencies fundamental).filterMap
    (harmonicElement amplitudes frequencies fundamental threshold)

/-- For each element that a harmonic takes, the amplitude it stands for, and for every other
element zero. -/
def harmonicAmplitudes (amplitudes frequencies : List α) (fundamental threshold : α) : List α :=
  (List.range amplitudes.length).map fun (n : ℕ) =>
    if n ∈ harmonicElements amplitudes frequencies fundamental threshold then
      elementAmplitude amplitudes n
    else 0

end Floor

/-- The frequency that the element at the index `n` stands for: when it is a local maximum, its
own and the offset of the vertex of the parabola through the logarithms times the distance to
the element on the side of the vertex, and its own when it is not. -/
noncomputable def elementFrequency (amplitudes frequencies : List ℝ) (n : ℕ) : ℝ :=
  if IsLocalMaximum amplitudes n then
    frequencies.getD n 0 + logVertexOffset amplitudes n *
      (if logVertexOffset amplitudes n < 0 then frequencies.getD n 0 - frequencies.getD (n - 1) 0
        else frequencies.getD (n + 1) 0 - frequencies.getD n 0)
  else frequencies.getD n 0

/-- The harmonic spectrum of the amplitudes and frequencies given: for each element that a
harmonic takes, the amplitude it stands for, and for every other element zero; then the
frequencies that those elements stand for, and for the others the frequency of an empty bin. -/
noncomputable def harmonicSpectrumOf (amplitudes frequencies : List ℝ)
    (fundamental threshold : ℝ) : List ℝ :=
  harmonicAmplitudes amplitudes frequencies fundamental threshold ++
    (List.range amplitudes.length).map fun (n : ℕ) =>
      if n ∈ harmonicElements amplitudes frequencies fundamental threshold then
        elementFrequency amplitudes frequencies n
      else emptyFrequency

/-- The harmonic spectrum of a spectrum: the amplitudes of its bins, then their frequencies. -/
noncomputable def harmonicSpectrum (xs : List ℝ) (fundamental threshold : ℝ) : List ℝ :=
  harmonicSpectrumOf (xs.take (xs.length / 2)) (xs.drop (xs.length / 2)) fundamental threshold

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

theorem getLastD_cast (xs : List ℚ) :
    (xs.map (↑) : List ℝ).getLastD 0 = ((xs.getLastD 0 : ℚ) : ℝ) := by
  cases h : xs.getLast? with
  | none => simp [List.getLastD_eq_getLast?, h]
  | some q => simp [List.getLastD_eq_getLast?, h]

theorem harmonicsTaken_cast (frequencies : List ℚ) (fundamental : ℚ) :
    harmonicsTaken (frequencies.map (↑) : List ℝ) (fundamental : ℝ) =
      harmonicsTaken frequencies fundamental := by
  unfold harmonicsTaken
  simp only [getLastD_cast, harmonicNumber_cast, liesAmong_cast]

theorem harmonicElements_cast (amplitudes frequencies : List ℚ) (fundamental threshold : ℚ) :
    harmonicElements (amplitudes.map (↑) : List ℝ) (frequencies.map (↑)) (fundamental : ℝ)
      (threshold : ℝ) = harmonicElements amplitudes frequencies fundamental threshold := by
  have element : harmonicElement (amplitudes.map (↑) : List ℝ) (frequencies.map (↑))
      (fundamental : ℝ) (threshold : ℝ) =
        harmonicElement amplitudes frequencies fundamental threshold := by
    funext h
    exact harmonicElement_cast amplitudes frequencies fundamental threshold h
  unfold harmonicElements
  rw [harmonicsTaken_cast, element]

/-!
## Evaluation in one pass

A definition here takes each amplitude and each frequency by its index, which walks a list from
its start at every use. A check by evaluation reads what a harmonic needs of an element from a
list of the elements, which one walk of the spectrum writes.
-/

/-- What a harmonic reads of an element of a spectrum. -/
structure Element (α : Type*) where
  /-- The index of the element. -/
  index : ℕ
  /-- The harmonic number of the element. -/
  number : ℤ
  /-- The frequency of the element. -/
  frequency : α
  /-- The distance from the element below it. -/
  below : α
  /-- The distance to the element above it. -/
  above : α
  /-- Whether it is the last element. -/
  last : Bool
  /-- Whether it is a local maximum. -/
  maximum : Bool
  /-- Its coefficient. -/
  coefficient : α
  /-- The coefficient of the element below it, or its own when it is the first. -/
  lower : α
  /-- The coefficient of the element above it. -/
  upper : α
  /-- The amplitude that it stands for. -/
  amplitude : α

section Elements

variable {α : Type*} [Field α] [LinearOrder α] [FloorRing α]

/-- The element at the index `n`, by the definitions that take an index. -/
def elementAt (amplitudes frequencies : List α) (fundamental : α) (n : ℕ) : Element α where
  index := n
  number := harmonicNumber fundamental (frequencies.getD n 0)
  frequency := frequencies.getD n 0
  below := frequencies.getD n 0 - frequencies.getD (n - 1) 0
  above := frequencies.getD (n + 1) 0 - frequencies.getD n 0
  last := decide (n + 1 = frequencies.length)
  maximum := decide (IsLocalMaximum amplitudes n)
  coefficient := amplitudes.getD n 0
  lower := amplitudes.getD (n - 1) 0
  upper := amplitudes.getD (n + 1) 0
  amplitude := elementAmplitude amplitudes n

/-- `spacingTowards` of an element. -/
def Element.spacingTowards (e : Element α) (towards : α) : α :=
  if (towards < e.frequency ∧ 0 < e.index) ∨ e.last = true then e.below else e.above

/-- `harmonicMembers` as elements. -/
def membersIn (es : List (Element α)) (h : ℤ) : List (Element α) :=
  es.filter fun e => decide (e.number = h)

/-- `nearestElement` as an element. -/
def nearestIn (es : List (Element α)) (fundamental : α) (h : ℤ) : Option (Element α) :=
  firstSmallest (fun e => |e.frequency - (h : α) * fundamental|) (membersIn es h)

/-- `harmonicElement` as an element. -/
def elementIn (es : List (Element α)) (fundamental threshold : α) (h : ℤ) : Option (Element α) :=
  (firstLargest Element.amplitude
    ((membersIn es h).filter fun e =>
      decide (|(h : α) - e.frequency / fundamental| ≤ threshold ∧ e.maximum = true))).or
    (nearestIn es fundamental h)

/-- `LiesAmong` of the elements. -/
def LiesAmongIn (es : List (Element α)) (fundamental : α) (h : ℤ) : Prop :=
  ∃ e ∈ nearestIn es fundamental h,
    |e.frequency - (h : α) * fundamental| ≤ e.spacingTowards ((h : α) * fundamental) / 2

instance (es : List (Element α)) (fundamental : α) (h : ℤ) :
    Decidable (LiesAmongIn es fundamental h) := by
  unfold LiesAmongIn
  infer_instance

/-- `harmonicsTaken` of the elements, where `top` is the harmonic number of the last. -/
def takenIn (es : List (Element α)) (fundamental : α) (top : ℤ) : List ℤ :=
  ((List.range top.toNat).map fun (i : ℕ) => (i : ℤ) + 1).filter fun h =>
    decide (h < top ∨ LiesAmongIn es fundamental h)

/-- `harmonicElements` of the elements, where `top` is the harmonic number of the last. -/
def indicesIn (es : List (Element α)) (fundamental threshold : α) (top : ℤ) : List ℕ :=
  ((takenIn es fundamental top).filterMap (elementIn es fundamental threshold)).map Element.index

omit [Field α] [FloorRing α] in
theorem firstLargest_map {ι κ : Type*} (key : κ → α) (g : ι → κ) (ns : List ι) :
    firstLargest key (ns.map g) = (firstLargest (fun n => key (g n)) ns).map g := by
  cases ns with
  | nil => rfl
  | cons n rest =>
    simp only [List.map_cons, firstLargest, Option.map_some, Option.some.injEq]
    induction rest generalizing n with
    | nil => rfl
    | cons m rest ih =>
      simp only [List.map_cons, List.foldl_cons]
      rw [← ih]
      split_ifs <;> rfl

omit [Field α] [FloorRing α] in
theorem firstSmallest_map {ι κ : Type*} (key : κ → α) (g : ι → κ) (ns : List ι) :
    firstSmallest key (ns.map g) = (firstSmallest (fun n => key (g n)) ns).map g := by
  cases ns with
  | nil => rfl
  | cons n rest =>
    simp only [List.map_cons, firstSmallest, Option.map_some, Option.some.injEq]
    induction rest generalizing n with
    | nil => rfl
    | cons m rest ih =>
      simp only [List.map_cons, List.foldl_cons]
      rw [← ih]
      split_ifs <;> rfl

theorem membersIn_map (amplitudes frequencies : List α) (fundamental : α) (h : ℤ) :
    membersIn ((List.range frequencies.length).map (elementAt amplitudes frequencies fundamental))
      h = (harmonicMembers frequencies fundamental h).map
        (elementAt amplitudes frequencies fundamental) := by
  unfold membersIn harmonicMembers
  rw [List.filter_map]
  rfl

theorem nearestIn_map (amplitudes frequencies : List α) (fundamental : α) (h : ℤ) :
    nearestIn ((List.range frequencies.length).map (elementAt amplitudes frequencies fundamental))
      fundamental h = (nearestElement frequencies fundamental h).map
        (elementAt amplitudes frequencies fundamental) := by
  unfold nearestIn nearestElement
  rw [membersIn_map, firstSmallest_map]
  rfl

theorem elementIn_map (amplitudes frequencies : List α) (fundamental threshold : α) (h : ℤ) :
    elementIn ((List.range frequencies.length).map (elementAt amplitudes frequencies fundamental))
      fundamental threshold h =
        (harmonicElement amplitudes frequencies fundamental threshold h).map
          (elementAt amplitudes frequencies fundamental) := by
  unfold elementIn harmonicElement
  rw [nearestIn_map, membersIn_map, List.filter_map, firstLargest_map, Option.map_or]
  congr 2

theorem liesAmongIn_map (amplitudes frequencies : List α) (fundamental : α) (h : ℤ) :
    LiesAmongIn ((List.range frequencies.length).map (elementAt amplitudes frequencies fundamental))
      fundamental h ↔ LiesAmong frequencies fundamental h := by
  unfold LiesAmongIn LiesAmong
  rw [nearestIn_map]
  cases nearestElement frequencies fundamental h with
  | none => simp
  | some n => simp [elementAt, Element.spacingTowards, spacingTowards]

theorem takenIn_map (amplitudes frequencies : List α) (fundamental : α) :
    takenIn ((List.range frequencies.length).map (elementAt amplitudes frequencies fundamental))
      fundamental (harmonicNumber fundamental (frequencies.getLastD 0)) =
        harmonicsTaken frequencies fundamental := by
  unfold takenIn harmonicsTaken
  simp only [liesAmongIn_map]

/-- The elements that the harmonics take are the ones that the list of the elements gives. -/
theorem indicesIn_map (amplitudes frequencies : List α) (fundamental threshold : α) :
    indicesIn ((List.range frequencies.length).map (elementAt amplitudes frequencies fundamental))
      fundamental threshold (harmonicNumber fundamental (frequencies.getLastD 0)) =
        harmonicElements amplitudes frequencies fundamental threshold := by
  unfold indicesIn harmonicElements
  rw [takenIn_map, List.map_filterMap]
  congr 1
  funext h
  rw [elementIn_map, Option.map_map]
  cases harmonicElement amplitudes frequencies fundamental threshold h <;> rfl

/-- The element at the index `n` from a run of the amplitudes and frequencies of the elements at
`n - 1`, `n` and `n + 1`, where the run of the first element opens with a pair that is not of the
spectrum and the run of the last has no third pair. -/
def elementOfRun (fundamental : α) (n : ℕ) (run : List (α × α)) : Element α where
  index := n
  number := harmonicNumber fundamental (run.getD 1 0).2
  frequency := (run.getD 1 0).2
  below := if n = 0 then 0 else (run.getD 1 0).2 - (run.getD 0 0).2
  above := (run.getD 2 0).2 - (run.getD 1 0).2
  last := decide (run.length = 2)
  maximum := decide (1 ≤ n ∧ run.length = 3 ∧ (run.getD 0 0).1 < (run.getD 1 0).1 ∧
    (run.getD 2 0).1 < (run.getD 1 0).1)
  coefficient := (run.getD 1 0).1
  lower := if n = 0 then (run.getD 1 0).1 else (run.getD 0 0).1
  upper := (run.getD 2 0).1
  amplitude :=
    if 1 ≤ n ∧ run.length = 3 ∧ (run.getD 0 0).1 < (run.getD 1 0).1 ∧
        (run.getD 2 0).1 < (run.getD 1 0).1 then
      (run.getD 1 0).1 - 1 / 4 * ((run.getD 0 0).1 - (run.getD 2 0).1) *
        vertexOffset (run.getD 0 0).1 (run.getD 1 0).1 (run.getD 2 0).1
    else (run.getD 1 0).1

theorem getD_zip {β : Type*} [Zero β] : ∀ (as bs : List β) (n : ℕ), as.length = bs.length →
    (as.zip bs).getD n 0 = (as.getD n 0, bs.getD n 0)
  | [], [], _, _ => rfl
  | _ :: _, _ :: _, 0, _ => rfl
  | _ :: as, _ :: bs, n + 1, h => by simpa using getD_zip as bs n (by simpa using h)
  | [], _ :: _, _, h => by simp at h
  | _ :: _, [], _, h => by simp at h

theorem elementAt_eq_ofRun (amplitudes frequencies : List α) (fundamental : α)
    (lengths : amplitudes.length = frequencies.length) (n : ℕ) :
    elementAt amplitudes frequencies fundamental n =
      elementOfRun fundamental n
        ((((0 : α × α) :: amplitudes.zip frequencies).drop n).take 3) := by
  have middle : ((((0 : α × α) :: amplitudes.zip frequencies).drop n).take 3).getD 1 0 =
      (amplitudes.getD n 0, frequencies.getD n 0) := by
    rw [getD_take_drop _ n 1 (by norm_num), List.getD_cons_succ, getD_zip _ _ _ lengths]
  have above : ((((0 : α × α) :: amplitudes.zip frequencies).drop n).take 3).getD 2 0 =
      (amplitudes.getD (n + 1) 0, frequencies.getD (n + 1) 0) := by
    rw [getD_take_drop _ n 2 (by norm_num), List.getD_cons_succ, getD_zip _ _ _ lengths]
  have below : 1 ≤ n →
      ((((0 : α × α) :: amplitudes.zip frequencies).drop n).take 3).getD 0 0 =
        (amplitudes.getD (n - 1) 0, frequencies.getD (n - 1) 0) := by
    intro positive
    obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le' positive
    rw [getD_take_drop _ (m + 1) 0 (by norm_num), Nat.add_zero, List.getD_cons_succ,
      getD_zip _ _ _ lengths, Nat.add_sub_cancel]
  have length : ((((0 : α × α) :: amplitudes.zip frequencies).drop n).take 3).length =
      min 3 (frequencies.length + 1 - n) := by
    simp [lengths]
  have maximum : IsLocalMaximum amplitudes n ↔
      1 ≤ n ∧ ((((0 : α × α) :: amplitudes.zip frequencies).drop n).take 3).length = 3 ∧
        (((((0 : α × α) :: amplitudes.zip frequencies).drop n).take 3).getD 0 0).1 <
          (((((0 : α × α) :: amplitudes.zip frequencies).drop n).take 3).getD 1 0).1 ∧
        (((((0 : α × α) :: amplitudes.zip frequencies).drop n).take 3).getD 2 0).1 <
          (((((0 : α × α) :: amplitudes.zip frequencies).drop n).take 3).getD 1 0).1 := by
    unfold IsLocalMaximum
    rw [length, middle, above, lengths]
    constructor
    · rintro ⟨positive, inside, rest⟩
      rw [below positive]
      exact ⟨positive, by omega, rest⟩
    · rintro ⟨positive, inside, rest⟩
      rw [below positive] at rest
      exact ⟨positive, by omega, rest⟩
  unfold elementAt elementOfRun elementAmplitude
  simp only [maximum]
  rcases Nat.eq_zero_or_pos n with rfl | positive
  · simp only [middle, above, length, Element.mk.injEq, decide_eq_decide]
    simp
    omega
  · have nonzero : n ≠ 0 := by omega
    simp only [middle, above, below positive, length, nonzero, ite_false, Element.mk.injEq,
      true_and, decide_eq_decide, and_true, Nat.min_def]
    split_ifs <;> omega

/-- The elements of a spectrum by one walk of it. -/
def elementsWalked (xs : List α) (fundamental : α) : List (Element α) :=
  triplesFrom (elementOfRun fundamental) 0 (xs.drop (xs.length / 2)).length
    ((0 : α × α) :: (xs.take (xs.length / 2)).zip (xs.drop (xs.length / 2)))

/-- The walk gives the elements that the definitions that take an index give. -/
theorem elementAt_eq_walked (xs : List α) (fundamental : α) (even : xs.length % 2 = 0) :
    (List.range (xs.drop (xs.length / 2)).length).map
        (elementAt (xs.take (xs.length / 2)) (xs.drop (xs.length / 2)) fundamental) =
      elementsWalked xs fundamental := by
  have lengths : (xs.take (xs.length / 2)).length = (xs.drop (xs.length / 2)).length := by
    simp only [List.length_take, List.length_drop]
    omega
  unfold elementsWalked
  rw [← map_range_eq_triplesFrom]
  apply List.map_congr_left
  intro n _
  rw [Nat.zero_add, elementAt_eq_ofRun _ _ _ lengths]

end Elements

/-!
## Bounds of the frequencies

The frequency that an element of a spectrum of doubles stands for is between two rationals that
the kernel computes from what the walk reads of the element. The side of the vertex decides
which distance its offset is times, and where the two rationals of the offset do not decide the
side, the frequency is between the least and the largest of what either side gives.
-/

/-- Two rationals that an offset times the distance on its side is between, where the offset is
between the two given. -/
def towardsBounds (offset : ℚ × ℚ) (below above : ℚ) : ℚ × ℚ :=
  if offset.2 < 0 then Bounds.mul offset (Bounds.exactly below)
  else if 0 ≤ offset.1 then Bounds.mul offset (Bounds.exactly above)
  else
    (min (Bounds.mul (offset.1, 0) (Bounds.exactly below)).1
        (Bounds.mul (0, offset.2) (Bounds.exactly above)).1,
      max (Bounds.mul (offset.1, 0) (Bounds.exactly below)).2
        (Bounds.mul (0, offset.2) (Bounds.exactly above)).2)

theorem between_towards {p : ℝ} {offset : ℚ × ℚ} (hp : Between p offset) (below above : ℚ) :
    Between (p * (if p < 0 then (below : ℝ) else (above : ℝ)))
      (towardsBounds offset below above) := by
  unfold towardsBounds
  by_cases negative : offset.2 < 0
  · have side : p < 0 :=
      lt_of_le_of_lt hp.2 (show ((offset.2 : ℚ) : ℝ) < 0 by exact_mod_cast negative)
    simp only [negative, side, ↓reduceIte]
    exact between_mul hp (between_exactly below)
  · by_cases positive : 0 ≤ offset.1
    · have side : ¬p < 0 :=
        not_lt.mpr (le_trans (show (0 : ℝ) ≤ ((offset.1 : ℚ) : ℝ) by exact_mod_cast positive) hp.1)
      simp only [negative, positive, side, ↓reduceIte]
      exact between_mul hp (between_exactly above)
    · simp only [negative, positive, ↓reduceIte]
      by_cases side : p < 0
      · simp only [side, ↓reduceIte]
        have part : Between p (offset.1, 0) :=
          ⟨hp.1, show p ≤ ((0 : ℚ) : ℝ) by push_cast; exact side.le⟩
        have value := between_mul part (between_exactly below)
        exact ⟨le_trans (Rat.cast_le.mpr (min_le_left _ _)) value.1,
          le_trans value.2 (Rat.cast_le.mpr (le_max_left _ _))⟩
      · simp only [side, ↓reduceIte]
        have part : Between p (0, offset.2) :=
          ⟨show ((0 : ℚ) : ℝ) ≤ p by push_cast; exact not_lt.mp side, hp.2⟩
        have value := between_mul part (between_exactly above)
        exact ⟨le_trans (Rat.cast_le.mpr (min_le_right _ _)) value.1,
          le_trans value.2 (Rat.cast_le.mpr (le_max_right _ _))⟩

/-- Two rationals that the frequency an element stands for is between, where `lowest` is 2 to
the power -52 of the largest of zero and the amplitudes. -/
def Element.standsBounds (lowest : ℚ) (e : Element ℚ) : ℚ × ℚ :=
  if e.maximum = true then
    Bounds.add (Bounds.exactly e.frequency)
      (towardsBounds (logOffsetBoundsOf (max e.lower lowest) (max e.coefficient lowest)
        (max e.upper lowest)) e.below e.above)
  else Bounds.exactly e.frequency

theorem between_elementFrequency (amplitudes frequencies : List ℚ) (fundamental : ℚ)
    {largest : ℚ} (lmem : largest ∈ (0 : ℚ) :: amplitudes)
    (lub : ∀ y ∈ (0 : ℚ) :: amplitudes, y ≤ largest) (n : ℕ) :
    Between (elementFrequency (amplitudes.map (↑) : List ℝ) (frequencies.map (↑)) n)
      ((elementAt amplitudes frequencies fundamental n).standsBounds (1 / 2 ^ 52 * largest)) := by
  unfold elementFrequency Element.standsBounds elementAt
  by_cases maximum : IsLocalMaximum amplitudes n
  · have real := (isLocalMaximum_cast amplitudes n).mpr maximum
    simp only [real, maximum, ↓reduceIte, decide_true, getD_cast]
    have offset := between_logVertexOffset amplitudes lmem lub n maximum.2.2.1.le maximum.2.2.2.le
    have towards := between_towards offset
      (frequencies.getD n 0 - frequencies.getD (n - 1) 0)
      (frequencies.getD (n + 1) 0 - frequencies.getD n 0)
    push_cast at towards
    exact between_add (between_exactly _) towards
  · have real : ¬IsLocalMaximum (amplitudes.map (↑) : List ℝ) n := fun real =>
      maximum ((isLocalMaximum_cast amplitudes n).mp real)
    simp only [real, maximum, ↓reduceIte, decide_false, getD_cast, Bool.false_eq_true]
    exact between_exactly _

/-- Two rationals that each value of the harmonic spectrum is between, from the elements, where
`top` is the harmonic number of the last and `lowest` is 2 to the power -52 of the largest of
zero and the amplitudes. The amplitudes are rationals, and the two of each are equal. -/
def harmonicBoundsIn (es : List (Element ℚ)) (fundamental threshold : ℚ) (top : ℤ)
    (lowest : ℚ) : List (ℚ × ℚ) :=
  (es.map fun e =>
    Bounds.exactly (if e.index ∈ indicesIn es fundamental threshold top then e.amplitude else 0)) ++
  (es.map fun e =>
    if e.index ∈ indicesIn es fundamental threshold top then e.standsBounds lowest
    else Bounds.exactly emptyFrequency)

/-- Two rationals that each value of the harmonic spectrum of a spectrum is between, by one
walk of the spectrum for its elements. -/
def harmonicSpectrumBounds (xs : List ℚ) (fundamental threshold lowest : ℚ) : List (ℚ × ℚ) :=
  harmonicBoundsIn (elementsWalked xs fundamental) fundamental threshold
    (harmonicNumber fundamental ((xs.drop (xs.length / 2)).getLastD 0)) lowest

theorem harmonicSpectrumOf_between (amplitudes frequencies : List ℚ) (fundamental threshold : ℚ)
    (lengths : amplitudes.length = frequencies.length) {largest : ℚ}
    (lmem : largest ∈ (0 : ℚ) :: amplitudes) (lub : ∀ y ∈ (0 : ℚ) :: amplitudes, y ≤ largest) :
    List.Forall₂ Between
      (harmonicSpectrumOf (amplitudes.map (↑) : List ℝ) (frequencies.map (↑)) (fundamental : ℝ)
        (threshold : ℝ))
      (harmonicBoundsIn
        ((List.range frequencies.length).map (elementAt amplitudes frequencies fundamental))
        fundamental threshold (harmonicNumber fundamental (frequencies.getLastD 0))
        (1 / 2 ^ 52 * largest)) := by
  unfold harmonicSpectrumOf harmonicAmplitudes harmonicBoundsIn
  rw [indicesIn_map, harmonicElements_cast, List.length_map, List.map_map, List.map_map, lengths]
  refine between_append (between_map _ fun n _ => ?_) (between_map _ fun n _ => ?_)
  · simp only [Function.comp_apply, elementAt, elementAmplitude_cast]
    by_cases taken : n ∈ harmonicElements amplitudes frequencies fundamental threshold
    · simp only [taken, ↓reduceIte]
      exact between_exactly _
    · simp only [taken, ↓reduceIte]
      exact ⟨by simp [Bounds.exactly], by simp [Bounds.exactly]⟩
  · have index : (elementAt amplitudes frequencies fundamental n).index = n := rfl
    simp only [Function.comp_apply, index]
    by_cases taken : n ∈ harmonicElements amplitudes frequencies fundamental threshold
    · simp only [taken, ↓reduceIte]
      exact between_elementFrequency _ _ fundamental lmem lub n
    · simp only [taken, ↓reduceIte]
      have empty := between_exactly (emptyFrequency : ℚ)
      unfold emptyFrequency at empty ⊢
      push_cast at empty
      exact empty

/-- Each value of the harmonic spectrum of a spectrum of doubles is between the two rationals
that the walk gives it, with the lowest counted magnitude stated by the largest of zero and the
amplitudes. -/
theorem harmonicSpectrum_between (xs : List ℚ) (fundamental threshold : ℚ)
    (even : xs.length % 2 = 0) {largest : ℚ}
    (lmem : largest ∈ (0 : ℚ) :: xs.take (xs.length / 2))
    (lub : ∀ y ∈ (0 : ℚ) :: xs.take (xs.length / 2), y ≤ largest) :
    List.Forall₂ Between (harmonicSpectrum (xs.map (↑) : List ℝ) (fundamental : ℝ) (threshold : ℝ))
      (harmonicSpectrumBounds xs fundamental threshold (1 / 2 ^ 52 * largest)) := by
  have lengths : (xs.take (xs.length / 2)).length = (xs.drop (xs.length / 2)).length := by
    simp only [List.length_take, List.length_drop]
    omega
  unfold harmonicSpectrum harmonicSpectrumBounds
  rw [← elementAt_eq_walked _ _ even, List.length_map, ← List.map_take, ← List.map_drop]
  exact harmonicSpectrumOf_between _ _ fundamental threshold lengths lmem lub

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
  simp only [isLocalMaximum_scale _ h, logVertexOffset_scale _ h]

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
  have elements : harmonicElements (amplitudes.map (level * ·)) frequencies fundamental threshold =
      harmonicElements amplitudes frequencies fundamental threshold := by
    unfold harmonicElements
    congr 1
    funext number
    exact harmonicElement_scale amplitudes frequencies fundamental threshold h number
  unfold harmonicSpectrumOf harmonicAmplitudes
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

theorem amplitudesTimes_half (level : ℝ) (xs : List ℝ) :
    (amplitudesTimes level xs).length / 2 = xs.length / 2 := by
  simp only [amplitudesTimes, List.length_append, List.length_map, List.length_take,
    List.length_drop]
  omega

theorem amplitudesTimes_take (level : ℝ) (xs : List ℝ) :
    (amplitudesTimes level xs).take (xs.length / 2) =
      (xs.take (xs.length / 2)).map (level * ·) := by
  unfold amplitudesTimes
  exact List.take_left' (by simp; omega)

theorem amplitudesTimes_drop (level : ℝ) (xs : List ℝ) :
    (amplitudesTimes level xs).drop (xs.length / 2) = xs.drop (xs.length / 2) := by
  unfold amplitudesTimes
  exact List.drop_left' (by simp; omega)

/-- `level`: unit. -/
theorem harmonicSpectrum_level (xs : List ℝ) (fundamental threshold : ℝ) {level : ℝ}
    (h : 0 < level) :
    harmonicSpectrum (amplitudesTimes level xs) fundamental threshold =
      amplitudesTimes level (harmonicSpectrum xs fundamental threshold) := by
  unfold harmonicSpectrum
  rw [amplitudesTimes_half, amplitudesTimes_take, amplitudesTimes_drop,
    harmonicSpectrumOf_scale _ _ _ _ h]

end XtractSpec
