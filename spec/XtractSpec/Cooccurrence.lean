/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Correlation

/-!
# A co-occurrence matrix and its statistics

The definitions in `src/features.json` of `cooccurrence_matrix`,
`cooccurrence_contrast`, `cooccurrence_correlation`, `angular_second_moment`
and `inverse_difference_moment`. The data of a statistic is a square matrix
stored by rows: with `C` rows, the value at index `n` is in row `n / C` and
column `n % C`. The data of `cooccurrence_matrix` is a grid of levels stored
by rows: with a width of `W`, the value at index `n` is in column `n % W`
and row `n / W`. A definition is stated over any field: over ℝ it is the
specification, and over ℚ it computes, which gives its value at a matrix of
doubles exactly.

A definition is the feature's only where the feature gives a result. Lean's
division by zero is zero, so each statistic of values that sum to zero is
zero here. The library gives no result when the values sum to zero or less,
and refuses a count of values that is not a square.

`cooccurrenceCorrelation` is a quotient by two square roots, stated over ℝ,
and a certificate takes it as a sign times one square root of a rational.
It is zero here when every value is in one row or in one column, where the
library gives no result.

`cooccurrenceMatrix` counts the values equal to each level, whatever the
others are, and is zero where no value has its partner in the grid. The
library refuses an offset that leaves no pair, and a value that is not a
whole number from zero to below the count of levels.

The level of the data does not reach these features: `cooccurrence_matrix`
takes a grid of levels and each statistic a co-occurrence matrix, neither in
the unit of the data, so none has a theorem for its level law.
-/

namespace XtractSpec

/-- The sum of the products of each value and the weight of its index, where the first value
has the index `start`. -/
def weightedSum {α : Type*} [CommRing α] (weight : ℕ → α) : ℕ → List α → α
  | _, [] => 0
  | start, x :: rest => weight start * x + weightedSum weight (start + 1) rest

section Field

variable {α : Type*} [Field α]

/-- Each value over the sum of the values. -/
def shares (xs : List α) : List α :=
  xs.map fun x => x / xs.sum

/-- The row of the value at index `n` less its column, in a matrix of `rows` rows. -/
def rowLessColumn (rows n : ℕ) : α :=
  ((n / rows : ℕ) : α) - ((n % rows : ℕ) : α)

/-- The sum of each share times the square of its row less its column. -/
def cooccurrenceContrast (xs : List α) : α :=
  weightedSum (fun n => rowLessColumn (Nat.sqrt xs.length) n ^ 2) 0 (shares xs)

/-- The sum of the squares of the shares. -/
def angularSecondMoment (xs : List α) : α :=
  ((shares xs).map fun share => share ^ 2).sum

/-- The sum of each share over 1 and the square of its row less its column. -/
def inverseDifferenceMoment (xs : List α) : α :=
  weightedSum (fun n => 1 / (1 + rowLessColumn (Nat.sqrt xs.length) n ^ 2)) 0 (shares xs)

/-- The mean row of the shares of a matrix: the sum of each share times its row. -/
def meanRow (xs : List α) : α :=
  weightedSum (fun n => ((n / Nat.sqrt xs.length : ℕ) : α)) 0 (shares xs)

/-- The mean column of the shares of a matrix: the sum of each share times its column. -/
def meanColumn (xs : List α) : α :=
  weightedSum (fun n => ((n % Nat.sqrt xs.length : ℕ) : α)) 0 (shares xs)

/-- The sum of each share times the square of its row less the row given. -/
def rowSpread (xs : List α) (row : α) : α :=
  weightedSum (fun n => (((n / Nat.sqrt xs.length : ℕ) : α) - row) ^ 2) 0 (shares xs)

/-- The sum of each share times the square of its column less the column given. -/
def columnSpread (xs : List α) (column : α) : α :=
  weightedSum (fun n => (((n % Nat.sqrt xs.length : ℕ) : α) - column) ^ 2) 0 (shares xs)

/-- The sum of each share times its row less the row given times its column less the column
given. -/
def levelProducts (xs : List α) (row column : α) : α :=
  weightedSum
    (fun n => (((n / Nat.sqrt xs.length : ℕ) : α) - row) *
      (((n % Nat.sqrt xs.length : ℕ) : α) - column)) 0 (shares xs)

end Field

/-- The correlation of the rows and the columns of a co-occurrence matrix: the sum of the
products about the mean row and the mean column, over the square roots of the two spreads
about them. -/
noncomputable def cooccurrenceCorrelation (xs : List ℝ) : ℝ :=
  levelProducts xs (meanRow xs) (meanColumn xs) /
    (Real.sqrt (rowSpread xs (meanRow xs)) * Real.sqrt (columnSpread xs (meanColumn xs)))

/-- Each value of a grid of the width given with its partner, the value `rowOffset` rows below
it and `columnOffset` columns to its right, for the values whose partner is in the grid. -/
def partners {α : Type*} [Zero α] (xs : List α) (width : ℕ) (columnOffset rowOffset : ℤ) :
    List (α × α) :=
  (List.range xs.length).filterMap fun (n : ℕ) =>
    let column : ℤ := ((n % width : ℕ) : ℤ) + columnOffset
    let row : ℤ := ((n / width : ℕ) : ℤ) + rowOffset
    if 0 ≤ column ∧ column < (width : ℤ) ∧ 0 ≤ row ∧ row < ((xs.length / width : ℕ) : ℤ) then
      some (xs.getD n 0, xs.getD (row.toNat * width + column.toNat) 0)
    else none

/-- The count of the pairs whose first value is the level `i` and whose second is the level
`j`. -/
def pairCount {α : Type*} [NatCast α] [DecidableEq α] (pairs : List (α × α)) (i j : ℕ) : ℕ :=
  (pairs.filter fun pair => decide (pair.1 = (i : α) ∧ pair.2 = (j : α))).length

section Levels

variable {α : Type*} [Field α] [DecidableEq α]

/-- The share of the pairs of a value and its partner that have the level `i` and then the
level `j`. A symmetric count takes each pair in both orders. -/
def cooccurrence (xs : List α) (width : ℕ) (columnOffset rowOffset : ℤ) (symmetric : Bool)
    (i j : ℕ) : α :=
  ((pairCount (partners xs width columnOffset rowOffset) i j +
      (if symmetric then pairCount (partners xs width columnOffset rowOffset) j i else 0) : ℕ) : α) /
    (((if symmetric then 2 else 1) * (width - columnOffset.natAbs) *
      (xs.length / width - rowOffset.natAbs) : ℕ) : α)

/-- The co-occurrence matrix of a grid of levels, stored by rows: the row is the level of a
value and the column the level of its partner. -/
def cooccurrenceMatrix (xs : List α) (width levels : ℕ) (columnOffset rowOffset : ℤ)
    (symmetric : Bool) : List α :=
  (List.range (levels * levels)).map fun (cell : ℕ) =>
    cooccurrence xs width columnOffset rowOffset symmetric (cell / levels) (cell % levels)

/-- A symmetric co-occurrence matrix is its own transpose. -/
theorem cooccurrence_symmetric (xs : List α) (width : ℕ) (columnOffset rowOffset : ℤ) (i j : ℕ) :
    cooccurrence xs width columnOffset rowOffset true i j =
      cooccurrence xs width columnOffset rowOffset true j i := by
  simp only [cooccurrence, ite_true]
  rw [Nat.add_comm]

end Levels

/-! ## Evaluation over ℚ -/

theorem weightedSum_cast (weight : ℕ → ℚ) (xs : List ℚ) :
    ∀ start : ℕ, weightedSum (fun n => ((weight n : ℚ) : ℝ)) start (xs.map (↑) : List ℝ) =
      ((weightedSum weight start xs : ℚ) : ℝ) := by
  induction xs with
  | nil => intro start; simp [weightedSum]
  | cons x rest ih =>
    intro start
    simp only [List.map_cons, weightedSum, ih (start + 1)]
    push_cast
    rfl

theorem shares_cast (xs : List ℚ) : shares (xs.map (↑) : List ℝ) = (shares xs).map (↑) := by
  simp [shares, List.map_map, Function.comp_def]

theorem cooccurrenceContrast_cast (xs : List ℚ) :
    cooccurrenceContrast (xs.map (↑) : List ℝ) = ((cooccurrenceContrast xs : ℚ) : ℝ) := by
  unfold cooccurrenceContrast
  rw [shares_cast, List.length_map, ← weightedSum_cast]
  congr 1
  funext n
  simp [rowLessColumn]

theorem angularSecondMoment_cast (xs : List ℚ) :
    angularSecondMoment (xs.map (↑) : List ℝ) = ((angularSecondMoment xs : ℚ) : ℝ) := by
  simp [angularSecondMoment, shares_cast, List.map_map, Function.comp_def]

theorem inverseDifferenceMoment_cast (xs : List ℚ) :
    inverseDifferenceMoment (xs.map (↑) : List ℝ) = ((inverseDifferenceMoment xs : ℚ) : ℝ) := by
  unfold inverseDifferenceMoment
  rw [shares_cast, List.length_map, ← weightedSum_cast]
  congr 1
  funext n
  simp [rowLessColumn]

theorem partners_cast (xs : List ℚ) (width : ℕ) (columnOffset rowOffset : ℤ) :
    partners (xs.map (↑) : List ℝ) width columnOffset rowOffset =
      (partners xs width columnOffset rowOffset).map (Prod.map (↑) (↑)) := by
  have element : ∀ index : ℕ,
      (xs.map (↑) : List ℝ).getD index 0 = ((xs.getD index 0 : ℚ) : ℝ) := by
    intro index
    simpa using List.getD_map (f := ((↑) : ℚ → ℝ)) (l := xs) (n := index) (d := 0)
  unfold partners
  rw [List.length_map, List.map_filterMap]
  apply List.filterMap_congr
  intro n _
  simp only [element]
  split <;> rfl

theorem pairCount_cast (pairs : List (ℚ × ℚ)) (i j : ℕ) :
    pairCount (pairs.map (Prod.map (↑) (↑)) : List (ℝ × ℝ)) i j = pairCount pairs i j := by
  have same : (fun pair : ℚ × ℚ => decide (((pair.1 : ℚ) : ℝ) = (i : ℝ) ∧ ((pair.2 : ℚ) : ℝ) = (j : ℝ))) =
      fun pair => decide (pair.1 = (i : ℚ) ∧ pair.2 = (j : ℚ)) := by
    funext pair
    congr 1
    exact propext (by exact_mod_cast Iff.rfl)
  simp only [pairCount, List.filter_map, List.length_map, Function.comp_def, Prod.map_fst,
    Prod.map_snd, same]

theorem cooccurrenceMatrix_cast (xs : List ℚ) (width levels : ℕ) (columnOffset rowOffset : ℤ)
    (symmetric : Bool) :
    cooccurrenceMatrix (xs.map (↑) : List ℝ) width levels columnOffset rowOffset symmetric =
      (cooccurrenceMatrix xs width levels columnOffset rowOffset symmetric).map (↑) := by
  unfold cooccurrenceMatrix
  rw [List.map_map]
  apply List.map_congr_left
  intro cell _
  simp only [Function.comp_apply, cooccurrence, partners_cast, pairCount_cast, List.length_map]
  cases symmetric <;> push_cast <;> simp

/-!
### The pairs in one pass

`partners` finds each value and its partner by their indices in the grid, which takes the kernel
as many steps as an index. The partner of a value is a fixed count of values on from it, so
`partnersByShift` takes the pairs from the grid beside itself moved on by that count, and the
kernel's work grows with the count of the values.
-/

/-- The values of a function at the whole numbers below `count`, where it has one, are those
at the `kept` numbers from `before` on when it has none at any other. -/
private theorem filterMap_range_window {β : Type*} (f : ℕ → Option β) {count before kept : ℕ}
    (fits : kept ≤ count - before)
    (outside : ∀ n < count, n < before ∨ kept + before ≤ n → f n = none) :
    (List.range count).filterMap f = (List.range kept).filterMap fun k => f (k + before) := by
  rcases Nat.eq_zero_or_pos kept with rfl | positive
  · rw [List.range_zero, List.filterMap_nil, List.filterMap_eq_nil_iff]
    intro n hn
    exact outside n (List.mem_range.mp hn) (by omega)
  · obtain ⟨rest, rfl⟩ : ∃ rest, count = before + (kept + rest) := ⟨count - before - kept, by omega⟩
    rw [List.range_add, List.range_add, List.filterMap_append, List.map_append,
      List.filterMap_append, List.filterMap_map, List.map_map, List.filterMap_map]
    have first : (List.range before).filterMap f = [] := by
      rw [List.filterMap_eq_nil_iff]
      intro n hn
      exact outside n (by have := List.mem_range.mp hn; omega) (Or.inl (List.mem_range.mp hn))
    have last : (List.range rest).filterMap (f ∘ ((fun x => before + x) ∘ fun x => kept + x)) = [] := by
      rw [List.filterMap_eq_nil_iff]
      intro n hn
      have inside := List.mem_range.mp hn
      simp only [Function.comp_apply]
      exact outside _ (by omega) (Or.inr (by omega))
    rw [first, last, List.nil_append, List.append_nil]
    apply List.filterMap_congr
    intro k _
    simp only [Function.comp_apply, Nat.add_comm]

private theorem partner_index {n width rows : ℕ} {columnOffset rowOffset : ℤ}
    (hc0 : 0 ≤ ((n % width : ℕ) : ℤ) + columnOffset)
    (hc1 : ((n % width : ℕ) : ℤ) + columnOffset < (width : ℤ))
    (hr0 : 0 ≤ ((n / width : ℕ) : ℤ) + rowOffset)
    (hr1 : ((n / width : ℕ) : ℤ) + rowOffset < (rows : ℤ)) :
    ((((((n / width : ℕ) : ℤ) + rowOffset).toNat * width +
        (((n % width : ℕ) : ℤ) + columnOffset).toNat : ℕ) : ℤ) =
      (n : ℤ) + (rowOffset * width + columnOffset)) ∧
    0 ≤ (n : ℤ) + (rowOffset * width + columnOffset) ∧
    (n : ℤ) + (rowOffset * width + columnOffset) < (rows : ℤ) * width := by
  have split : (n : ℤ) = (width : ℤ) * ((n / width : ℕ) : ℤ) + ((n % width : ℕ) : ℤ) := by
    exact_mod_cast (Nat.div_add_mod n width).symm
  have width_nonneg : (0 : ℤ) ≤ (width : ℤ) := Int.natCast_nonneg _
  refine ⟨?_, ?_, ?_⟩
  · rw [Nat.cast_add, Nat.cast_mul, Int.toNat_of_nonneg hr0, Int.toNat_of_nonneg hc0]
    linear_combination -split
  · nlinarith [mul_nonneg hr0 width_nonneg]
  · nlinarith [mul_le_mul_of_nonneg_right (show ((n / width : ℕ) : ℤ) + rowOffset + 1 ≤ (rows : ℤ) by omega) width_nonneg]

/-- The pairs of `partners`, from the grid beside itself moved on by the count of the values
from one to its partner. -/
def partnersByShift {α : Type*} (xs : List α) (width : ℕ) (columnOffset rowOffset : ℤ) :
    List (α × α) :=
  (((List.range xs.length).drop (-(rowOffset * width + columnOffset)).toNat).zip
      ((xs.drop (-(rowOffset * width + columnOffset)).toNat).zip
        (xs.drop (rowOffset * width + columnOffset).toNat))).filterMap fun entry =>
    let column : ℤ := ((entry.1 % width : ℕ) : ℤ) + columnOffset
    let row : ℤ := ((entry.1 / width : ℕ) : ℤ) + rowOffset
    if 0 ≤ column ∧ column < (width : ℤ) ∧ 0 ≤ row ∧ row < ((xs.length / width : ℕ) : ℤ) then
      some entry.2
    else none

theorem partnersByShift_eq {α : Type*} [Zero α] (xs : List α) (width : ℕ)
    (columnOffset rowOffset : ℤ) (whole : xs.length / width * width = xs.length) :
    partnersByShift xs width columnOffset rowOffset =
      partners xs width columnOffset rowOffset := by
  generalize hshift : rowOffset * (width : ℤ) + columnOffset = shift
  have zipped : ((List.range xs.length).drop (-shift).toNat).zip
      ((xs.drop (-shift).toNat).zip (xs.drop shift.toNat)) =
      (List.range (min (xs.length - (-shift).toNat) (xs.length - shift.toNat))).map fun k =>
        (k + (-shift).toNat, xs.getD (k + (-shift).toNat) 0, xs.getD (k + shift.toNat) 0) := by
    apply List.ext_getElem
    · simp only [List.length_zip, List.length_drop, List.length_range, List.length_map]
      omega
    · intro i h1 h2
      simp only [List.length_zip, List.length_drop, List.length_range] at h1
      simp only [List.getElem_zip, List.getElem_drop, List.getElem_range, List.getElem_map]
      rw [List.getD_eq_getElem _ _ (by omega), List.getD_eq_getElem _ _ (by omega)]
      simp only [Nat.add_comm]
  have whole' : ((xs.length / width : ℕ) : ℤ) * (width : ℤ) = (xs.length : ℤ) := by
    exact_mod_cast whole
  unfold partnersByShift partners
  rw [hshift, zipped, List.filterMap_map]
  symm
  refine (filterMap_range_window _ (before := (-shift).toNat)
    (kept := min (xs.length - (-shift).toNat) (xs.length - shift.toNat)) (by omega) ?_).trans ?_
  · intro n hn outside
    refine ite_eq_right_iff.mpr fun inside => ?_
    obtain ⟨_, least, most⟩ := partner_index inside.1 inside.2.1 inside.2.2.1 inside.2.2.2
    rw [hshift] at least most
    rw [whole'] at most
    omega
  · apply List.filterMap_congr
    intro k hk
    simp only [Function.comp_apply]
    refine ite_congr rfl (fun inside => ?_) (fun _ => rfl)
    obtain ⟨index, least, _⟩ := partner_index inside.1 inside.2.1 inside.2.2.1 inside.2.2.2
    rw [hshift] at index least
    congr 3
    omega

/-- The co-occurrence matrix of a grid whose width divides the count of its values, from the
pairs of `partnersByShift`. -/
def cooccurrenceMatrixByShift {α : Type*} [NatCast α] [DecidableEq α] (xs : List α)
    (width levels : ℕ) (columnOffset rowOffset : ℤ) (symmetric : Bool) : List ℚ :=
  (List.range (levels * levels)).map fun (cell : ℕ) =>
    ((pairCount (partnersByShift xs width columnOffset rowOffset) (cell / levels) (cell % levels) +
        (if symmetric then
          pairCount (partnersByShift xs width columnOffset rowOffset) (cell % levels) (cell / levels)
        else 0) : ℕ) : ℚ) /
      (((if symmetric then 2 else 1) * (width - columnOffset.natAbs) *
        (xs.length / width - rowOffset.natAbs) : ℕ) : ℚ)

theorem cooccurrenceMatrix_shift (xs : List ℚ) (width levels : ℕ) (columnOffset rowOffset : ℤ)
    (symmetric : Bool) (whole : xs.length / width * width = xs.length) :
    cooccurrenceMatrix (xs.map (↑) : List ℝ) width levels columnOffset rowOffset symmetric =
      (cooccurrenceMatrixByShift xs width levels columnOffset rowOffset symmetric).map (↑) := by
  rw [cooccurrenceMatrix_cast]
  unfold cooccurrenceMatrixByShift
  simp only [partnersByShift_eq xs width columnOffset rowOffset whole]
  rfl

/-!
### The pairs of whole numbers

A level is a whole number, and the pairs of a grid of whole numbers are those of the grid of
rationals. A pair of levels below the count of levels has a cell of the matrix of its own, the
first level times the count of levels and the second. The kernel passes over the pairs once,
adding a power of a base for the cell of each, and reads the count of each cell as a digit of
the sum.
-/

theorem partnersByShift_map {α β : Type*} (f : α → β) (xs : List α) (width : ℕ)
    (columnOffset rowOffset : ℤ) :
    partnersByShift (xs.map f) width columnOffset rowOffset =
      (partnersByShift xs width columnOffset rowOffset).map (Prod.map f f) := by
  unfold partnersByShift
  rw [List.length_map, ← List.map_drop, ← List.map_drop, List.zip_map, List.zip_map_right,
    List.filterMap_map, List.map_filterMap]
  apply List.filterMap_congr
  intro entry _
  simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd, id_eq]
  split <;> rfl

theorem pairCount_natCast (pairs : List (ℕ × ℕ)) (i j : ℕ) :
    pairCount (pairs.map (Prod.map (↑) (↑)) : List (ℚ × ℚ)) i j = pairCount pairs i j := by
  have same : (fun pair : ℕ × ℕ => decide (((pair.1 : ℕ) : ℚ) = (i : ℚ) ∧ ((pair.2 : ℕ) : ℚ) = (j : ℚ))) =
      fun pair => decide (pair.1 = i ∧ pair.2 = j) := by
    funext pair
    congr 1
    exact propext (by exact_mod_cast Iff.rfl)
  simp only [pairCount, List.filter_map, List.length_map, Function.comp_def, Prod.map_fst,
    Prod.map_snd, same, Nat.cast_id]

/-- The cell of the matrix of each pair of levels: its first level times the count of levels,
and its second. -/
def pairCells (levels : ℕ) (pairs : List (ℕ × ℕ)) : List ℕ :=
  pairs.map fun pair => pair.1 * levels + pair.2

/-- The pairs of the levels `i` and `j` are those in their cell, when the second level of every
pair and `j` are below the count of levels. -/
theorem count_pairCells {levels : ℕ} {pairs : List (ℕ × ℕ)}
    (below : ∀ pair ∈ pairs, pair.2 < levels) (i : ℕ) {j : ℕ} (hj : j < levels) :
    (pairCells levels pairs).count (i * levels + j) = pairCount pairs i j := by
  unfold pairCells pairCount
  rw [List.count_eq_countP, List.countP_map, List.countP_eq_length_filter]
  congr 1
  apply List.filter_congr
  intro pair member
  have second := below pair member
  have positive : 0 < levels := Nat.zero_lt_of_lt hj
  rw [Bool.eq_iff_iff]
  simp only [Function.comp_apply, Nat.cast_id, beq_iff_eq, decide_eq_true_iff]
  constructor
  · intro same
    have ofPair : (pair.1 * levels + pair.2) % levels = pair.2 := by
      rw [Nat.add_comm, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt second]
    have ofCell : (i * levels + j) % levels = j := by
      rw [Nat.add_comm, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hj]
    have seconds : pair.2 = j := by rw [← ofPair, same, ofCell]
    rw [seconds] at same
    exact ⟨Nat.eq_of_mul_eq_mul_right positive (Nat.add_right_cancel same), seconds⟩
  · rintro ⟨first, seconds⟩
    rw [first, seconds]

private theorem sum_pow_split (base c : ℕ) (cells : List ℕ) :
    (cells.map (base ^ ·)).sum =
      ((cells.filter (· < c)).map (base ^ ·)).sum +
        base ^ c * (cells.count c +
          base * ((cells.filter (c < ·)).map fun x => base ^ (x - c - 1)).sum) := by
  induction cells with
  | nil => simp
  | cons x rest ih =>
    rw [List.map_cons, List.sum_cons, ih]
    rcases Nat.lt_trichotomy x c with below | same | above
    · have notAbove : ¬c < x := Nat.lt_asymm below
      have differs : x ≠ c := Nat.ne_of_lt below
      simp only [List.filter_cons, below, notAbove, decide_true, decide_false, ↓reduceIte,
        List.map_cons, List.sum_cons, List.count_cons, beq_iff_eq, differs, Bool.false_eq_true]
      ring
    · subst same
      simp only [List.filter_cons, Nat.lt_irrefl, decide_false, ↓reduceIte, List.count_cons,
        beq_self_eq_true, Bool.false_eq_true]
      ring
    · have notBelow : ¬x < c := Nat.lt_asymm above
      have differs : x ≠ c := Nat.ne_of_gt above
      have power : base ^ x = base ^ c * (base * base ^ (x - c - 1)) := by
        rw [← pow_succ', ← pow_add]
        congr 1
        omega
      simp only [List.filter_cons, above, notBelow, decide_true, decide_false, ↓reduceIte,
        List.map_cons, List.sum_cons, List.count_cons, beq_iff_eq, differs, Bool.false_eq_true]
      rw [power]
      ring

/-- The sum of a power of a base for each cell has the count of a cell as its digit at that
cell, when the base is above the count of the cells. -/
theorem digit_sum_pow {base : ℕ} (cells : List ℕ) (short : cells.length < base) (c : ℕ) :
    (cells.map (base ^ ·)).sum / base ^ c % base = cells.count c := by
  have positive : 0 < base := Nat.zero_lt_of_lt short
  have power : 0 < base ^ c := Nat.pow_pos positive
  have low : ((cells.filter (· < c)).map (base ^ ·)).sum < base ^ c := by
    rcases Nat.eq_zero_or_pos c with rfl | hc
    · simp
    · calc ((cells.filter (· < c)).map (base ^ ·)).sum
          ≤ ((cells.filter (· < c)).map (base ^ ·)).length • base ^ (c - 1) := by
            apply List.sum_le_length_nsmul
            intro value member
            obtain ⟨x, hx, rfl⟩ := List.mem_map.mp member
            have less : x < c := by simpa using (List.mem_filter.mp hx).2
            exact Nat.pow_le_pow_right positive (by omega)
        _ ≤ cells.length * base ^ (c - 1) := by
            rw [List.length_map, smul_eq_mul]
            exact Nat.mul_le_mul_right _ (List.length_filter_le _ _)
        _ < base * base ^ (c - 1) := Nat.mul_lt_mul_of_pos_right short (Nat.pow_pos positive)
        _ = base ^ c := by
            rw [← pow_succ']
            congr 1
            omega
  rw [sum_pow_split base c cells, Nat.add_mul_div_left _ _ power, Nat.div_eq_of_lt low,
    Nat.zero_add, Nat.add_mul_mod_self_left]
  exact Nat.mod_eq_of_lt (lt_of_le_of_lt List.count_le_length short)

/-- A co-occurrence matrix from the sum of a power of a base for the cell of each pair, whose
digit at a cell is the count of the pairs in it. `count` is the count of the values of the
grid. -/
def cooccurrenceMatrixOfDigits (packed base count width levels : ℕ) (columnOffset rowOffset : ℤ)
    (symmetric : Bool) : List ℚ :=
  (List.range (levels * levels)).map fun (cell : ℕ) =>
    ((packed / base ^ cell % base +
        (if symmetric then packed / base ^ (cell % levels * levels + cell / levels) % base
        else 0) : ℕ) : ℚ) /
      (((if symmetric then 2 else 1) * (width - columnOffset.natAbs) *
        (count / width - rowOffset.natAbs) : ℕ) : ℚ)

/-- The co-occurrence matrix of a grid of levels, each a whole number below the count of
levels, whose width divides the count of its values: `packed` is the sum of a power of a base
above the count of the pairs for the cell of each pair. -/
theorem cooccurrenceMatrix_digits (xs : List ℚ) (width levels : ℕ)
    (columnOffset rowOffset : ℤ) (symmetric : Bool) {base packed : ℕ}
    (wholeLevels : xs = (xs.map fun x : ℚ => x.num.toNat).map (↑))
    (whole : xs.length / width * width = xs.length)
    (below : ∀ pair ∈ partnersByShift (xs.map fun x : ℚ => x.num.toNat) width columnOffset
      rowOffset, pair.2 < levels)
    (short : (partnersByShift (xs.map fun x : ℚ => x.num.toNat) width columnOffset
      rowOffset).length < base)
    (sum : ((pairCells levels (partnersByShift (xs.map fun x : ℚ => x.num.toNat) width
      columnOffset rowOffset)).map (base ^ ·)).sum = packed) :
    cooccurrenceMatrix (xs.map (↑) : List ℝ) width levels columnOffset rowOffset symmetric =
      (cooccurrenceMatrixOfDigits packed base xs.length width levels columnOffset rowOffset
        symmetric).map (↑) := by
  rw [cooccurrenceMatrix_shift _ _ _ _ _ _ whole]
  congr 1
  generalize xs.map (fun x : ℚ => x.num.toNat) = Xs at wholeLevels below short sum ⊢
  subst wholeLevels sum
  unfold cooccurrenceMatrixByShift cooccurrenceMatrixOfDigits
  simp only [partnersByShift_map, pairCount_natCast, List.length_map]
  refine List.map_congr_left fun cell member => ?_
  have inside : cell < levels * levels := List.mem_range.mp member
  have positive : 0 < levels := Nat.pos_of_ne_zero fun zero => by simp [zero] at inside
  have row : cell / levels < levels := Nat.div_lt_of_lt_mul inside
  have column : cell % levels < levels := Nat.mod_lt _ positive
  have here : cell = cell / levels * levels + cell % levels := (Nat.div_add_mod' cell levels).symm
  have cells : (pairCells levels (partnersByShift Xs width columnOffset rowOffset)).length < base := by
    rw [pairCells, List.length_map]
    exact short
  rw [digit_sum_pow _ cells, digit_sum_pow _ cells, ← count_pairCells below (cell / levels) column,
    ← count_pairCells below (cell % levels) row, ← here]

theorem meanRow_cast (xs : List ℚ) : meanRow (xs.map (↑) : List ℝ) = ((meanRow xs : ℚ) : ℝ) := by
  unfold meanRow
  rw [shares_cast, List.length_map, ← weightedSum_cast]
  congr 1

theorem meanColumn_cast (xs : List ℚ) :
    meanColumn (xs.map (↑) : List ℝ) = ((meanColumn xs : ℚ) : ℝ) := by
  unfold meanColumn
  rw [shares_cast, List.length_map, ← weightedSum_cast]
  congr 1

theorem rowSpread_cast (xs : List ℚ) (row : ℚ) :
    rowSpread (xs.map (↑) : List ℝ) (row : ℝ) = ((rowSpread xs row : ℚ) : ℝ) := by
  unfold rowSpread
  rw [shares_cast, List.length_map, ← weightedSum_cast]
  congr 1
  funext n
  simp

theorem columnSpread_cast (xs : List ℚ) (column : ℚ) :
    columnSpread (xs.map (↑) : List ℝ) (column : ℝ) = ((columnSpread xs column : ℚ) : ℝ) := by
  unfold columnSpread
  rw [shares_cast, List.length_map, ← weightedSum_cast]
  congr 1
  funext n
  simp

theorem levelProducts_cast (xs : List ℚ) (row column : ℚ) :
    levelProducts (xs.map (↑) : List ℝ) (row : ℝ) (column : ℝ) =
      ((levelProducts xs row column : ℚ) : ℝ) := by
  unfold levelProducts
  rw [shares_cast, List.length_map, ← weightedSum_cast]
  congr 1
  funext n
  simp

/-- The sign of the sum of the products about a row and a column, and its square over the
product of the two spreads about them. -/
def levelCorrelationSquare (xs : List ℚ) (row column : ℚ) : ℚ × ℚ :=
  (if 0 ≤ levelProducts xs row column then 1 else -1,
    levelProducts xs row column ^ 2 / (rowSpread xs row * columnSpread xs column))

/-- The correlation is within a bound of a rational when the row and the column given are the
means, the spread of the rows about its mean is above zero, and the square of the correlation is
between the squares that the bound gives for the rational times its sign. -/
theorem cooccurrenceCorrelation_within_of_rat {qs : List ℚ} {row column d ε : ℚ}
    (hrow : meanRow qs = row) (hcolumn : meanColumn qs = column) (hu : 0 < rowSpread qs row)
    (hε : 0 ≤ ε) (hd : 0 ≤ (levelCorrelationSquare qs row column).1 * d - ε)
    (hlo : ((levelCorrelationSquare qs row column).1 * d - ε) ^ 2 ≤
      (levelCorrelationSquare qs row column).2)
    (hhi : (levelCorrelationSquare qs row column).2 ≤
      ((levelCorrelationSquare qs row column).1 * d + ε) ^ 2) :
    |cooccurrenceCorrelation (qs.map (↑) : List ℝ) - (d : ℝ)| ≤ (ε : ℝ) := by
  have sign : (levelCorrelationSquare qs row column).1 = 1 ∨
      (levelCorrelationSquare qs row column).1 = -1 := by
    unfold levelCorrelationSquare
    split_ifs
    · exact Or.inl rfl
    · exact Or.inr rfl
  unfold cooccurrenceCorrelation
  rw [meanRow_cast, meanColumn_cast, hrow, hcolumn, levelProducts_cast, rowSpread_cast,
    columnSpread_cast, quotient_by_roots_eq_of_rat _ _ _ hu]
  exact signed_sqrt_within_of_rat sign hε hd hlo hhi

end XtractSpec
