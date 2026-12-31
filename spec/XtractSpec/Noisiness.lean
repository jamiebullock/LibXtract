/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Harmonics

/-!
# The noise in a spectrum against a fundamental

The definition in `src/features.json` of `noisiness`. The data is the powers
of the elements of a spectrum and then their frequencies, which ascend. Each
harmonic of the fundamental that lies among the elements, as `LiesAmong` of
`XtractSpec.Harmonics` has it, takes one element as its peak, and the
elements within a half-width of a peak are its peak region. The spectrum is
then a list of runs: a dip, whose elements are in no peak region, and a run
of peak regions follow one another. The noise in an element of a dip is its
power, and the noise in each element of a run of peak regions is the mean of
the mean powers of the dips on either side of the run, or the mean power of
the one dip that it has beside it. A definition is stated over an ordered
field with a floor: over ℝ it is the specification, and over ℚ it computes,
which gives its value at a spectrum of doubles exactly.

A definition is the feature's only where the feature gives a result. Lean's
division by zero is zero, so `noisiness` is zero here when the powers sum to
zero, and a run of peak regions with no dip on either side counts zero. The
library gives no result in either case, nor at a fundamental of zero, and
refuses a power below zero and frequencies that do not ascend from zero or
above.
-/

namespace XtractSpec

section Floor

variable {α : Type*} [Field α] [LinearOrder α] [FloorRing α]

/-- The peak of the harmonic `h`: the largest in power, and the lowest of those equally large,
of its elements whose frequency over the fundamental is within the threshold of `h`, or with no
such element the element nearest its frequency. -/
def harmonicPeak (powers frequencies : List α) (fundamental threshold : α) (h : ℤ) : Option ℕ :=
  (firstLargest (fun n => powers.getD n 0)
    ((harmonicMembers frequencies fundamental h).filter fun n =>
      decide (|(h : α) - frequencies.getD n 0 / fundamental| ≤ threshold))).or
    (nearestElement frequencies fundamental h)

/-- The harmonics that lie among the elements, from the first to the harmonic number of the
last element. -/
def harmonicsAmong (frequencies : List α) (fundamental : α) : List ℤ :=
  ((List.range (harmonicNumber fundamental (frequencies.getLastD 0)).toNat).map fun (i : ℕ) =>
    (i : ℤ) + 1).filter fun h => decide (LiesAmong frequencies fundamental h)

/-- The peaks of the harmonics that lie among the elements. -/
def harmonicPeaks (powers frequencies : List α) (fundamental threshold : α) : List ℕ :=
  (harmonicsAmong frequencies fundamental).filterMap
    (harmonicPeak powers frequencies fundamental threshold)

end Floor

/-- Whether the element at the index `n` is within `width` elements of one of the peaks. -/
def inPeakRegion (peaks : List ℕ) (width n : ℕ) : Bool :=
  peaks.any fun k => decide (k ≤ n + width ∧ n ≤ k + width)

/-- The runs with one more element before them: it joins the first run when that has its flag,
and is a run of its own when not. -/
def joinRun {α : Type*} (flag : Bool) (power : α) : List (Bool × List α) → List (Bool × List α)
  | [] => [(flag, [power])]
  | (same, powers) :: more =>
    if flag = same then (flag, power :: powers) :: more
    else (flag, [power]) :: (same, powers) :: more

/-- The runs of a list of flagged powers: the powers of each run of elements that have one flag
and no such element beside them, with that flag. -/
def runsOf {α : Type*} (flagged : List (Bool × α)) : List (Bool × List α) :=
  flagged.foldr (fun element runs => joinRun element.1 element.2 runs) []

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The mean of the powers. -/
def meanOf (powers : List α) : α :=
  powers.sum / powers.length

/-- The mean of the dip that the runs start with, when they start with one. -/
def dipAhead : List (Bool × List α) → Option α
  | [] => none
  | (flag, powers) :: _ => if flag then none else some (meanOf powers)

/-- The noise in one element of a run of peak regions between dips of the means given: the mean
of the two, or the one that there is. -/
def noiseBetween : Option α → Option α → α
  | some below, some above => (below + above) / 2
  | some below, none => below
  | none, some above => above
  | none, none => 0

/-- The noise in the runs, where `below` is the mean of the last dip before them: the powers of
a dip, and for each element of a run of peak regions the noise between the dips on either side
of it. -/
def noiseIn : Option α → List (Bool × List α) → α
  | _, [] => 0
  | below, (flag, powers) :: rest =>
    if flag then powers.length * noiseBetween below (dipAhead rest) + noiseIn below rest
    else powers.sum + noiseIn (some (meanOf powers)) rest

/-- The noise in a spectrum of the powers given whose harmonics have the peaks given. -/
def noiseEnergy (powers : List α) (peaks : List ℕ) (width : ℕ) : α :=
  noiseIn none (runsOf (((List.range powers.length).map (inPeakRegion peaks width)).zip powers))

end Ordered

section Floor

variable {α : Type*} [Field α] [LinearOrder α] [FloorRing α]

/-- The noisiness of the powers and frequencies given: the noise over the sum of the powers. -/
def noisinessOf (powers frequencies : List α) (fundamental threshold : α) (width : ℕ) : α :=
  noiseEnergy powers (harmonicPeaks powers frequencies fundamental threshold) width / powers.sum

/-- The noisiness of a spectrum: the powers of its elements, then their frequencies. -/
def noisiness (xs : List α) (fundamental threshold : α) (width : ℕ) : α :=
  noisinessOf (xs.take (xs.length / 2)) (xs.drop (xs.length / 2)) fundamental threshold width

end Floor

/-! ## Evaluation over ℚ -/

theorem harmonicPeak_cast (powers frequencies : List ℚ) (fundamental threshold : ℚ) (h : ℤ) :
    harmonicPeak (powers.map (↑) : List ℝ) (frequencies.map (↑)) (fundamental : ℝ)
      (threshold : ℝ) h = harmonicPeak powers frequencies fundamental threshold h := by
  have within : ∀ n : ℕ,
      (|(h : ℝ) - ((frequencies.getD n 0 : ℚ) : ℝ) / (fundamental : ℝ)| ≤ (threshold : ℝ)) ↔
        (|(h : ℚ) - frequencies.getD n 0 / fundamental| ≤ threshold) := by
    intro n
    exact_mod_cast Iff.rfl
  have power : (fun n => (powers.map (↑) : List ℝ).getD n 0) =
      fun n => ((powers.getD n 0 : ℚ) : ℝ) := by
    funext n
    exact getD_cast powers n
  unfold harmonicPeak
  rw [harmonicMembers_cast, nearestElement_cast, power, firstLargest_cast]
  simp only [getD_cast, within]

theorem harmonicsAmong_cast (frequencies : List ℚ) (fundamental : ℚ) :
    harmonicsAmong (frequencies.map (↑) : List ℝ) (fundamental : ℝ) =
      harmonicsAmong frequencies fundamental := by
  unfold harmonicsAmong
  simp only [getLastD_cast, harmonicNumber_cast, liesAmong_cast]

theorem harmonicPeaks_cast (powers frequencies : List ℚ) (fundamental threshold : ℚ) :
    harmonicPeaks (powers.map (↑) : List ℝ) (frequencies.map (↑)) (fundamental : ℝ)
      (threshold : ℝ) = harmonicPeaks powers frequencies fundamental threshold := by
  have peak : harmonicPeak (powers.map (↑) : List ℝ) (frequencies.map (↑)) (fundamental : ℝ)
      (threshold : ℝ) = harmonicPeak powers frequencies fundamental threshold := by
    funext h
    exact harmonicPeak_cast powers frequencies fundamental threshold h
  unfold harmonicPeaks
  rw [harmonicsAmong_cast, peak]

theorem joinRun_map {α β : Type*} (g : α → β) (flag : Bool) (power : α)
    (runs : List (Bool × List α)) :
    joinRun flag (g power) (runs.map (Prod.map id (List.map g))) =
      (joinRun flag power runs).map (Prod.map id (List.map g)) := by
  cases runs with
  | nil => rfl
  | cons run more =>
    obtain ⟨same, powers⟩ := run
    simp only [List.map_cons, Prod.map_apply, id_eq, joinRun]
    split_ifs <;> rfl

/-- The runs of powers that a function has changed are the runs of the powers, each changed. -/
theorem runsOf_map {α β : Type*} (g : α → β) (flagged : List (Bool × α)) :
    runsOf (flagged.map (Prod.map id g)) = (runsOf flagged).map (Prod.map id (List.map g)) := by
  induction flagged with
  | nil => rfl
  | cons element rest ih =>
    simp only [runsOf, List.map_cons, List.foldr_cons, Prod.map_fst, Prod.map_snd, id_eq] at ih ⊢
    rw [ih, joinRun_map]

theorem meanOf_cast (powers : List ℚ) :
    meanOf (powers.map (↑) : List ℝ) = ((meanOf powers : ℚ) : ℝ) := by
  simp [meanOf, Rat.cast_list_sum]

theorem dipAhead_cast (runs : List (Bool × List ℚ)) :
    dipAhead (runs.map (Prod.map id (List.map ((↑) : ℚ → ℝ)))) =
      (dipAhead runs).map ((↑) : ℚ → ℝ) := by
  cases runs with
  | nil => rfl
  | cons run more =>
    obtain ⟨flag, powers⟩ := run
    cases flag <;> simp [dipAhead, meanOf_cast]

theorem noiseBetween_cast (below above : Option ℚ) :
    noiseBetween (below.map ((↑) : ℚ → ℝ)) (above.map ((↑) : ℚ → ℝ)) =
      ((noiseBetween below above : ℚ) : ℝ) := by
  cases below <;> cases above <;> simp [noiseBetween]

theorem noiseIn_cast (below : Option ℚ) (runs : List (Bool × List ℚ)) :
    noiseIn (below.map ((↑) : ℚ → ℝ)) (runs.map (Prod.map id (List.map ((↑) : ℚ → ℝ)))) =
      ((noiseIn below runs : ℚ) : ℝ) := by
  induction runs generalizing below with
  | nil => simp [noiseIn]
  | cons run rest ih =>
    obtain ⟨flag, powers⟩ := run
    cases flag
    · have after := ih (some (meanOf powers))
      rw [Option.map_some] at after
      simp [noiseIn, after, meanOf_cast, Rat.cast_list_sum]
    · simp [noiseIn, ih below, dipAhead_cast, noiseBetween_cast]

theorem noiseEnergy_cast (powers : List ℚ) (peaks : List ℕ) (width : ℕ) :
    noiseEnergy (powers.map (↑) : List ℝ) peaks width =
      ((noiseEnergy powers peaks width : ℚ) : ℝ) := by
  unfold noiseEnergy
  rw [List.length_map, List.zip_map_right, runsOf_map]
  exact noiseIn_cast none _

theorem noisinessOf_cast (powers frequencies : List ℚ) (fundamental threshold : ℚ) (width : ℕ) :
    noisinessOf (powers.map (↑) : List ℝ) (frequencies.map (↑)) (fundamental : ℝ)
      (threshold : ℝ) width =
        ((noisinessOf powers frequencies fundamental threshold width : ℚ) : ℝ) := by
  unfold noisinessOf
  rw [harmonicPeaks_cast, noiseEnergy_cast]
  simp [Rat.cast_list_sum]

theorem noisiness_cast (xs : List ℚ) (fundamental threshold : ℚ) (width : ℕ) :
    noisiness (xs.map (↑) : List ℝ) (fundamental : ℝ) (threshold : ℝ) width =
      ((noisiness xs fundamental threshold width : ℚ) : ℝ) := by
  unfold noisiness
  rw [List.length_map, ← List.map_take, ← List.map_drop, noisinessOf_cast]

/-!
## Evaluation in one pass

`harmonicPeaks` takes each power and each frequency by its index, which walks a list from its
start at every use. A check by evaluation reads what a harmonic needs of an element from the
list of the elements that one walk of the spectrum writes, as the harmonic spectrum does.
-/

section Elements

variable {α : Type*} [Field α] [LinearOrder α] [FloorRing α]

/-- `harmonicPeak` as an element. -/
def peakIn (es : List (Element α)) (fundamental threshold : α) (h : ℤ) : Option (Element α) :=
  (firstLargest Element.coefficient
    ((membersIn es h).filter fun e =>
      decide (|(h : α) - e.frequency / fundamental| ≤ threshold))).or
    (nearestIn es fundamental h)

/-- `harmonicsAmong` of the elements, where `top` is the harmonic number of the last. -/
def amongIn (es : List (Element α)) (fundamental : α) (top : ℤ) : List ℤ :=
  ((List.range top.toNat).map fun (i : ℕ) => (i : ℤ) + 1).filter fun h =>
    decide (LiesAmongIn es fundamental h)

/-- `harmonicPeaks` of the elements, where `top` is the harmonic number of the last. -/
def peaksIn (es : List (Element α)) (fundamental threshold : α) (top : ℤ) : List ℕ :=
  ((amongIn es fundamental top).filterMap (peakIn es fundamental threshold)).map Element.index

theorem peakIn_map (powers frequencies : List α) (fundamental threshold : α) (h : ℤ) :
    peakIn ((List.range frequencies.length).map (elementAt powers frequencies fundamental))
      fundamental threshold h =
        (harmonicPeak powers frequencies fundamental threshold h).map
          (elementAt powers frequencies fundamental) := by
  unfold peakIn harmonicPeak
  rw [nearestIn_map, membersIn_map, List.filter_map, firstLargest_map, Option.map_or]
  congr 2

theorem amongIn_map (powers frequencies : List α) (fundamental : α) :
    amongIn ((List.range frequencies.length).map (elementAt powers frequencies fundamental))
      fundamental (harmonicNumber fundamental (frequencies.getLastD 0)) =
        harmonicsAmong frequencies fundamental := by
  unfold amongIn harmonicsAmong
  simp only [liesAmongIn_map]

/-- The peaks are those that the elements give. -/
theorem peaksIn_map (powers frequencies : List α) (fundamental threshold : α) :
    peaksIn ((List.range frequencies.length).map (elementAt powers frequencies fundamental))
      fundamental threshold (harmonicNumber fundamental (frequencies.getLastD 0)) =
        harmonicPeaks powers frequencies fundamental threshold := by
  unfold peaksIn harmonicPeaks
  rw [amongIn_map, List.map_filterMap]
  congr 1
  funext h
  rw [peakIn_map, Option.map_map]
  cases harmonicPeak powers frequencies fundamental threshold h <;> rfl

/-- The noisiness by one walk of the spectrum for its elements. -/
def noisinessWalked (xs : List α) (fundamental threshold : α) (width : ℕ) : α :=
  noiseEnergy (xs.take (xs.length / 2))
      (peaksIn (elementsWalked xs fundamental) fundamental threshold
        (harmonicNumber fundamental ((xs.drop (xs.length / 2)).getLastD 0)))
      width /
    (xs.take (xs.length / 2)).sum

theorem noisiness_eq_walked (xs : List α) (fundamental threshold : α) (width : ℕ)
    (even : xs.length % 2 = 0) :
    noisiness xs fundamental threshold width = noisinessWalked xs fundamental threshold width := by
  unfold noisiness noisinessOf noisinessWalked
  rw [← elementAt_eq_walked _ _ even, peaksIn_map]

end Elements

/-- The noisiness of a spectrum of doubles is the one that the walk gives. -/
theorem noisiness_cast_walked (xs : List ℚ) (fundamental threshold : ℚ) (width : ℕ)
    (even : xs.length % 2 = 0) :
    noisiness (xs.map (↑) : List ℝ) (fundamental : ℝ) (threshold : ℝ) width =
      ((noisinessWalked xs fundamental threshold width : ℚ) : ℝ) := by
  rw [noisiness_cast, noisiness_eq_walked _ _ _ _ even]

/-!
## The level law

The level of the data moves the powers of the elements and leaves their frequencies, so the
peaks stay where they are and the noise moves with the powers.
-/

theorem harmonicPeak_scale (powers frequencies : List ℝ) (fundamental threshold : ℝ)
    {level : ℝ} (h : 0 < level) (number : ℤ) :
    harmonicPeak (powers.map (level * ·)) frequencies fundamental threshold number =
      harmonicPeak powers frequencies fundamental threshold number := by
  have power : (fun n => (powers.map (level * ·)).getD n 0) =
      fun n => level * powers.getD n 0 := by
    funext n
    exact getD_scale powers level n
  unfold harmonicPeak
  rw [power, firstLargest_scale _ h]

theorem harmonicPeaks_scale (powers frequencies : List ℝ) (fundamental threshold : ℝ)
    {level : ℝ} (h : 0 < level) :
    harmonicPeaks (powers.map (level * ·)) frequencies fundamental threshold =
      harmonicPeaks powers frequencies fundamental threshold := by
  have peak : harmonicPeak (powers.map (level * ·)) frequencies fundamental threshold =
      harmonicPeak powers frequencies fundamental threshold := by
    funext number
    exact harmonicPeak_scale powers frequencies fundamental threshold h number
  unfold harmonicPeaks
  rw [peak]

theorem meanOf_scale (powers : List ℝ) (level : ℝ) :
    meanOf (powers.map (level * ·)) = level * meanOf powers := by
  unfold meanOf
  rw [List.sum_map_mul_left, List.map_id', List.length_map, mul_div_assoc]

theorem dipAhead_scale (runs : List (Bool × List ℝ)) (level : ℝ) :
    dipAhead (runs.map (Prod.map id (List.map (level * ·)))) =
      (dipAhead runs).map (level * ·) := by
  cases runs with
  | nil => rfl
  | cons run more =>
    obtain ⟨flag, powers⟩ := run
    cases flag <;> simp [dipAhead, meanOf_scale]

theorem noiseBetween_scale (below above : Option ℝ) (level : ℝ) :
    noiseBetween (below.map (level * ·)) (above.map (level * ·)) =
      level * noiseBetween below above := by
  cases below with
  | none => cases above <;> simp [noiseBetween]
  | some lower =>
    cases above with
    | none => simp [noiseBetween]
    | some upper =>
      simp only [Option.map_some, noiseBetween]
      ring

theorem noiseIn_scale (level : ℝ) (below : Option ℝ) (runs : List (Bool × List ℝ)) :
    noiseIn (below.map (level * ·)) (runs.map (Prod.map id (List.map (level * ·)))) =
      level * noiseIn below runs := by
  induction runs generalizing below with
  | nil => simp [noiseIn]
  | cons run rest ih =>
    obtain ⟨flag, powers⟩ := run
    cases flag
    · have after := ih (some (meanOf powers))
      rw [Option.map_some] at after
      simp only [List.map_cons, Prod.map_apply, id_eq, noiseIn, Bool.false_eq_true, ite_false,
        meanOf_scale, after]
      rw [List.sum_map_mul_left, List.map_id']
      ring
    · simp only [List.map_cons, Prod.map_apply, id_eq, noiseIn, ite_true, List.length_map,
        ih below, dipAhead_scale, noiseBetween_scale]
      ring

theorem noiseEnergy_scale (powers : List ℝ) (peaks : List ℕ) (width : ℕ) (level : ℝ) :
    noiseEnergy (powers.map (level * ·)) peaks width = level * noiseEnergy powers peaks width := by
  unfold noiseEnergy
  rw [List.length_map, List.zip_map_right, runsOf_map]
  exact noiseIn_scale level none _

/-- `level`: unit. -/
theorem noisiness_level (xs : List ℝ) (fundamental threshold : ℝ) (width : ℕ) {level : ℝ}
    (h : 0 < level) :
    noisiness (amplitudesTimes level xs) fundamental threshold width =
      noisiness xs fundamental threshold width := by
  unfold noisiness noisinessOf
  rw [amplitudesTimes_half, amplitudesTimes_take, amplitudesTimes_drop,
    harmonicPeaks_scale _ _ _ _ h, noiseEnergy_scale, List.sum_map_mul_left, List.map_id',
    mul_div_mul_left _ _ h.ne']

end XtractSpec
