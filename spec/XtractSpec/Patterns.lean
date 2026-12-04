/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate

/-!
# The local binary patterns of a grid

The definition in `src/features.json` of `local_binary_patterns`. The data is
a grid stored by rows: with a width of `W`, the value at index `n` is in
column `n % W` and row `n / W`. An element with a neighbour on every side is
compared with eight values at a distance of 1 from it, an eighth of a turn
apart: the four elements beside, above and below it, and on each diagonal a
value interpolated linearly in both directions from the four elements around
it. Around the circle of the eight there is a count of the places where a
value at or above the element lies next to one below it. The class of the
element is the count of the values at or above it, from 0 to 8, when there
are at most two such places, and 9 otherwise, and the result is the share of
each class.

The definition is stated over ℝ, with the sine and the cosine that place each
neighbour. A diagonal neighbour lies `√2 / 2` along both axes, so its
difference from the element is a rational plus a rational times `√2`, and
whether that is at least zero is decided by comparing squares of rationals.
`localBinaryPatterns_cast` shows the result at a grid of rationals to be the
rationals that those comparisons give, and `localBinaryPatterns_rows` has
the kernel compute them a row at a time. A grid of doubles is a grid of whole
numbers over one power of two, and `localBinaryPatterns_rows_whole` has the
kernel compare the whole numbers.

A theorem here is about the exact value of the definition at a grid of
doubles. The library rounds each difference and each sum that it compares
with zero, and a sum that is within that rounding of zero can come out on the
other side, which puts the element in another class. The generator of the
reference values repeats the library's rounded sum for every diagonal of the
grids it stores and asserts that it has the sign of the exact one.

A definition is the feature's only where the feature gives a result. Lean's
division by zero is zero, so every share is zero here for a grid of fewer
than three rows or three columns, where the library gives no result. The
library refuses a width of zero and one that does not divide the count of the
values.
-/

namespace XtractSpec

/-- The value of a grid of the width given at a row and a column, or zero where the grid has
none. -/
def gridAt {α : Type*} [Zero α] (xs : List α) (width : ℕ) (row column : ℤ) : α :=
  if 0 ≤ row ∧ 0 ≤ column ∧ column < width then xs.getD (row.toNat * width + column.toNat) 0
  else 0

/-- The value at a real row and column, interpolated linearly in both directions from the four
elements around it. -/
noncomputable def interpolated (xs : List ℝ) (width : ℕ) (row column : ℝ) : ℝ :=
  (1 - (row - ⌊row⌋)) * (1 - (column - ⌊column⌋)) * gridAt xs width ⌊row⌋ ⌊column⌋ +
    (1 - (row - ⌊row⌋)) * (column - ⌊column⌋) * gridAt xs width ⌊row⌋ (⌊column⌋ + 1) +
    (row - ⌊row⌋) * (1 - (column - ⌊column⌋)) * gridAt xs width (⌊row⌋ + 1) ⌊column⌋ +
    (row - ⌊row⌋) * (column - ⌊column⌋) * gridAt xs width (⌊row⌋ + 1) (⌊column⌋ + 1)

/-- Neighbour `p` of the eight at a distance of 1 from the element in the row and the column
given. -/
noncomputable def neighbour (xs : List ℝ) (width : ℕ) (row column : ℤ) (p : ℕ) : ℝ :=
  interpolated xs width ((row : ℝ) - Real.sin (p * Real.pi / 4))
    ((column : ℝ) + Real.cos (p * Real.pi / 4))

/-- For each of the eight neighbours of an element, in their order around it, whether it is at
or above the element. -/
noncomputable def aroundAtOrAbove (xs : List ℝ) (width : ℕ) (row column : ℤ) : List Bool :=
  (List.range 8).map fun (p : ℕ) =>
    decide (0 ≤ neighbour xs width row column p - gridAt xs width row column)

/-- The count of the places around the circle where a neighbour at or above the element lies
next to one below it. -/
def changes (around : List Bool) : ℕ :=
  ((around.zip (around.rotate 1)).filter fun pair => pair.1 != pair.2).length

/-- The count of the neighbours at or above the element when there are at most two changes
around the circle, and 9 otherwise. -/
def patternClass (around : List Bool) : ℕ :=
  if changes around ≤ 2 then around.count true else 9

/-- The row and the column of each element with a neighbour on every side, in a grid of `count`
values. -/
def interior (count width : ℕ) : List (ℤ × ℤ) :=
  (List.range (count / width - 2)).flatMap fun (y : ℕ) =>
    (List.range (width - 2)).map fun (x : ℕ) => ((y : ℤ) + 1, (x : ℤ) + 1)

/-- For each class from 0 to 9, the count of the elements with a neighbour on every side that
are in it, over the count of those elements. `around` gives the comparisons of an element. -/
def patternShares {α : Type*} [Field α] (around : ℤ → ℤ → List Bool) (count width : ℕ) : List α :=
  (List.range 10).map fun (c : ℕ) =>
    ((((interior count width).map fun centre => patternClass (around centre.1 centre.2)).count c : ℕ) : α) /
      (((width - 2) * (count / width - 2) : ℕ) : α)

/-- The share of each class of pattern among the elements of a grid with a neighbour on every
side. -/
noncomputable def localBinaryPatterns (xs : List ℝ) (width : ℕ) : List ℝ :=
  patternShares (aroundAtOrAbove xs width) xs.length width

/-! ## Evaluation over ℚ -/

section Compared

variable {α : Type*} [CommRing α] [LinearOrder α]

/-- Whether `(√2 / 2 - 1 / 2) * sides + 1 / 2 * corner` is at least zero, by comparing
squares. -/
def diagonalAtOrAbove (sides corner : α) : Bool :=
  if 0 ≤ sides then decide (sides - corner ≤ 0 ∨ (sides - corner) ^ 2 ≤ 2 * sides ^ 2)
  else decide (sides - corner ≤ 0 ∧ 2 * sides ^ 2 ≤ (sides - corner) ^ 2)

/-- The comparisons of an element of a grid of rationals, or of whole numbers, with its eight
neighbours. -/
def aroundAtOrAboveRat (xs : List α) (width : ℕ) (row column : ℤ) : List Bool :=
  let from_centre := fun (down right : ℤ) =>
    gridAt xs width (row + down) (column + right) - gridAt xs width row column
  [decide (0 ≤ from_centre 0 1),
    diagonalAtOrAbove (from_centre (-1) 0 + from_centre 0 1) (from_centre (-1) 1),
    decide (0 ≤ from_centre (-1) 0),
    diagonalAtOrAbove (from_centre (-1) 0 + from_centre 0 (-1)) (from_centre (-1) (-1)),
    decide (0 ≤ from_centre 0 (-1)),
    diagonalAtOrAbove (from_centre 1 0 + from_centre 0 (-1)) (from_centre 1 (-1)),
    decide (0 ≤ from_centre 1 0),
    diagonalAtOrAbove (from_centre 1 0 + from_centre 0 1) (from_centre 1 1)]

end Compared

theorem gridAt_cast (xs : List ℚ) (width : ℕ) (row column : ℤ) :
    gridAt (xs.map (↑) : List ℝ) width row column = ((gridAt xs width row column : ℚ) : ℝ) := by
  unfold gridAt
  split_ifs
  · rw [← Rat.cast_zero, List.getD_map]
  · simp

theorem interpolated_of_floor (xs : List ℝ) (width : ℕ) (i j : ℤ) {a b : ℝ} (ha : 0 ≤ a)
    (ha' : a < 1) (hb : 0 ≤ b) (hb' : b < 1) :
    interpolated xs width ((i : ℝ) + a) ((j : ℝ) + b) =
      (1 - a) * (1 - b) * gridAt xs width i j + (1 - a) * b * gridAt xs width i (j + 1) +
        a * (1 - b) * gridAt xs width (i + 1) j + a * b * gridAt xs width (i + 1) (j + 1) := by
  have hi : ⌊(i : ℝ) + a⌋ = i := by
    rw [Int.floor_eq_iff]
    constructor <;> linarith
  have hj : ⌊(j : ℝ) + b⌋ = j := by
    rw [Int.floor_eq_iff]
    constructor <;> linarith
  unfold interpolated
  rw [hi, hj]
  ring

theorem sqrt_two_half_bounds : 0 < Real.sqrt 2 / 2 ∧ Real.sqrt 2 / 2 < 1 := by
  have h : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have pos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  constructor
  · positivity
  · nlinarith

theorem interpolated_of_int (xs : List ℝ) (width : ℕ) (i j : ℤ) :
    interpolated xs width (i : ℝ) (j : ℝ) = gridAt xs width i j := by
  have h := interpolated_of_floor xs width i j (le_refl (0 : ℝ)) one_pos (le_refl (0 : ℝ)) one_pos
  simp only [add_zero] at h
  rw [h]
  ring

/-- The value at a distance of `√2 / 2` along both axes from an element, towards the corner
that `down` and `right` give, each 1 or -1: the element, the two elements beside it on the way
and the corner, weighted. -/
theorem interpolated_diagonal (xs : List ℝ) (width : ℕ) (row column : ℤ) {down right : ℤ}
    (hdown : down = 1 ∨ down = -1) (hright : right = 1 ∨ right = -1) :
    interpolated xs width ((row : ℝ) + down * (Real.sqrt 2 / 2))
        ((column : ℝ) + right * (Real.sqrt 2 / 2)) - gridAt xs width row column =
      (Real.sqrt 2 / 2 - 1 / 2) *
          ((gridAt xs width (row + down) column - gridAt xs width row column) +
            (gridAt xs width row (column + right) - gridAt xs width row column)) +
        1 / 2 * (gridAt xs width (row + down) (column + right) - gridAt xs width row column) := by
  obtain ⟨pos, below⟩ := sqrt_two_half_bounds
  have square : Real.sqrt 2 / 2 * (Real.sqrt 2 / 2) = 1 / 2 := by
    have h : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt (by norm_num)
    linear_combination h / 4
  have near : (0 : ℝ) ≤ 1 - Real.sqrt 2 / 2 := by linarith
  have near' : 1 - Real.sqrt 2 / 2 < (1 : ℝ) := by linarith
  rcases hdown with rfl | rfl <;> rcases hright with rfl | rfl
  · have h := interpolated_of_floor xs width row column pos.le below pos.le below
    push_cast
    rw [one_mul, h]
    linear_combination (gridAt xs width (row + 1) (column + 1) + gridAt xs width row column -
      gridAt xs width (row + 1) column - gridAt xs width row (column + 1)) * square
  · have h := interpolated_of_floor xs width row (column - 1) pos.le below near near'
    have moved : ((column : ℝ) + ((-1 : ℤ) : ℝ) * (Real.sqrt 2 / 2)) =
        (((column - 1 : ℤ) : ℝ) + (1 - Real.sqrt 2 / 2)) := by
      push_cast
      ring
    rw [moved]
    push_cast
    rw [one_mul]
    push_cast at h
    rw [h, sub_add_cancel]
    rw [show column + -1 = column - 1 from rfl]
    linear_combination (gridAt xs width (row + 1) (column - 1) + gridAt xs width row column -
      gridAt xs width (row + 1) column - gridAt xs width row (column - 1)) * square
  · have h := interpolated_of_floor xs width (row - 1) column near near' pos.le below
    have moved : ((row : ℝ) + ((-1 : ℤ) : ℝ) * (Real.sqrt 2 / 2)) =
        (((row - 1 : ℤ) : ℝ) + (1 - Real.sqrt 2 / 2)) := by
      push_cast
      ring
    rw [moved]
    push_cast
    rw [one_mul]
    push_cast at h
    rw [h, sub_add_cancel]
    rw [show row + -1 = row - 1 from rfl]
    linear_combination (gridAt xs width (row - 1) (column + 1) + gridAt xs width row column -
      gridAt xs width (row - 1) column - gridAt xs width row (column + 1)) * square
  · have h := interpolated_of_floor xs width (row - 1) (column - 1) near near' near near'
    have moved : ((row : ℝ) + ((-1 : ℤ) : ℝ) * (Real.sqrt 2 / 2)) =
        (((row - 1 : ℤ) : ℝ) + (1 - Real.sqrt 2 / 2)) := by
      push_cast
      ring
    have moved' : ((column : ℝ) + ((-1 : ℤ) : ℝ) * (Real.sqrt 2 / 2)) =
        (((column - 1 : ℤ) : ℝ) + (1 - Real.sqrt 2 / 2)) := by
      push_cast
      ring
    rw [moved, moved', h, sub_add_cancel, sub_add_cancel]
    rw [show row + -1 = row - 1 from rfl, show column + -1 = column - 1 from rfl]
    linear_combination (gridAt xs width (row - 1) (column - 1) + gridAt xs width row column -
      gridAt xs width (row - 1) column - gridAt xs width row (column - 1)) * square

/-- Where neighbour `p` lies from its element: the sine and the cosine of `p` eighths of a
turn. -/
theorem neighbour_angles :
    (Real.sin ((0 : ℕ) * Real.pi / 4) = 0 ∧ Real.cos ((0 : ℕ) * Real.pi / 4) = 1) ∧
    (Real.sin ((1 : ℕ) * Real.pi / 4) = Real.sqrt 2 / 2 ∧
      Real.cos ((1 : ℕ) * Real.pi / 4) = Real.sqrt 2 / 2) ∧
    (Real.sin ((2 : ℕ) * Real.pi / 4) = 1 ∧ Real.cos ((2 : ℕ) * Real.pi / 4) = 0) ∧
    (Real.sin ((3 : ℕ) * Real.pi / 4) = Real.sqrt 2 / 2 ∧
      Real.cos ((3 : ℕ) * Real.pi / 4) = -(Real.sqrt 2 / 2)) ∧
    (Real.sin ((4 : ℕ) * Real.pi / 4) = 0 ∧ Real.cos ((4 : ℕ) * Real.pi / 4) = -1) ∧
    (Real.sin ((5 : ℕ) * Real.pi / 4) = -(Real.sqrt 2 / 2) ∧
      Real.cos ((5 : ℕ) * Real.pi / 4) = -(Real.sqrt 2 / 2)) ∧
    (Real.sin ((6 : ℕ) * Real.pi / 4) = -1 ∧ Real.cos ((6 : ℕ) * Real.pi / 4) = 0) ∧
    (Real.sin ((7 : ℕ) * Real.pi / 4) = -(Real.sqrt 2 / 2) ∧
      Real.cos ((7 : ℕ) * Real.pi / 4) = Real.sqrt 2 / 2) := by
  have one : ((1 : ℕ) : ℝ) * Real.pi / 4 = Real.pi / 4 := by push_cast; ring
  have two : ((2 : ℕ) : ℝ) * Real.pi / 4 = Real.pi / 2 := by push_cast; ring
  have three : ((3 : ℕ) : ℝ) * Real.pi / 4 = Real.pi - Real.pi / 4 := by push_cast; ring
  have four : ((4 : ℕ) : ℝ) * Real.pi / 4 = Real.pi := by push_cast; ring
  have five : ((5 : ℕ) : ℝ) * Real.pi / 4 = Real.pi / 4 + Real.pi := by push_cast; ring
  have six : ((6 : ℕ) : ℝ) * Real.pi / 4 = Real.pi / 2 + Real.pi := by push_cast; ring
  have seven : ((7 : ℕ) : ℝ) * Real.pi / 4 = 2 * Real.pi - Real.pi / 4 := by push_cast; ring
  refine ⟨⟨by simp, by simp⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
  · rw [one, Real.sin_pi_div_four]
  · rw [one, Real.cos_pi_div_four]
  · rw [two, Real.sin_pi_div_two]
  · rw [two, Real.cos_pi_div_two]
  · rw [three, Real.sin_pi_sub, Real.sin_pi_div_four]
  · rw [three, Real.cos_pi_sub, Real.cos_pi_div_four]
  · rw [four, Real.sin_pi]
  · rw [four, Real.cos_pi]
  · rw [five, Real.sin_add_pi, Real.sin_pi_div_four]
  · rw [five, Real.cos_add_pi, Real.cos_pi_div_four]
  · rw [six, Real.sin_add_pi, Real.sin_pi_div_two]
  · rw [six, Real.cos_add_pi, Real.cos_pi_div_two, neg_zero]
  · rw [seven, Real.sin_two_pi_sub, Real.sin_pi_div_four]
  · rw [seven, Real.cos_two_pi_sub, Real.cos_pi_div_four]

/-- The weighted sum that places a diagonal neighbour against its element is at least zero
when the comparison of squares says so. -/
theorem diagonal_nonneg_iff (sides corner : ℚ) :
    0 ≤ (Real.sqrt 2 / 2 - 1 / 2) * (sides : ℝ) + 1 / 2 * (corner : ℝ) ↔
      diagonalAtOrAbove sides corner = true := by
  have root : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have pos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have form : 0 ≤ (Real.sqrt 2 / 2 - 1 / 2) * (sides : ℝ) + 1 / 2 * (corner : ℝ) ↔
      (sides : ℝ) - corner ≤ Real.sqrt 2 * sides := by
    constructor <;> intro h <;> linarith
  rw [form]
  unfold diagonalAtOrAbove
  split_ifs with hs
  · have hs' : (0 : ℝ) ≤ sides := by exact_mod_cast hs
    rw [decide_eq_true_iff]
    constructor
    · intro h
      by_cases hd : sides - corner ≤ 0
      · exact Or.inl hd
      · right
        have hd' : (0 : ℝ) ≤ (sides : ℝ) - corner := by
          have : (0 : ℚ) ≤ sides - corner := le_of_lt (not_le.mp hd)
          exact_mod_cast this
        have squares : ((sides : ℝ) - corner) ^ 2 ≤ (Real.sqrt 2 * sides) ^ 2 :=
          pow_le_pow_left₀ hd' h 2
        rw [mul_pow, root] at squares
        exact_mod_cast squares
    · rintro (hd | hq)
      · have hd' : (sides : ℝ) - corner ≤ 0 := by exact_mod_cast hd
        nlinarith [mul_nonneg pos.le hs']
      · have hq' : ((sides : ℝ) - corner) ^ 2 ≤ 2 * (sides : ℝ) ^ 2 := by exact_mod_cast hq
        by_contra hlt
        rw [not_le] at hlt
        have squares : (Real.sqrt 2 * sides) ^ 2 < ((sides : ℝ) - corner) ^ 2 :=
          pow_lt_pow_left₀ hlt (mul_nonneg pos.le hs') (by norm_num)
        rw [mul_pow, root] at squares
        linarith
  · have hs' : (sides : ℝ) < 0 := by
      have : sides < 0 := not_le.mp hs
      exact_mod_cast this
    rw [decide_eq_true_iff]
    constructor
    · intro h
      have negative : Real.sqrt 2 * (sides : ℝ) < 0 := mul_neg_of_pos_of_neg pos hs'
      have hd' : (sides : ℝ) - corner ≤ 0 := by linarith
      refine ⟨by exact_mod_cast hd', ?_⟩
      have squares : (-(Real.sqrt 2 * sides)) ^ 2 ≤ (-((sides : ℝ) - corner)) ^ 2 :=
        pow_le_pow_left₀ (by linarith) (by linarith) 2
      rw [neg_sq, neg_sq, mul_pow, root] at squares
      exact_mod_cast squares
    · rintro ⟨hd, hq⟩
      have hd' : (sides : ℝ) - corner ≤ 0 := by exact_mod_cast hd
      have hq' : 2 * (sides : ℝ) ^ 2 ≤ ((sides : ℝ) - corner) ^ 2 := by exact_mod_cast hq
      by_contra hlt
      rw [not_le] at hlt
      have squares : (-((sides : ℝ) - corner)) ^ 2 < (-(Real.sqrt 2 * sides)) ^ 2 :=
        pow_lt_pow_left₀ (by linarith) (by linarith) (by norm_num)
      rw [neg_sq, neg_sq, mul_pow, root] at squares
      linarith

/-- A neighbour beside, above or below an element is that element of the grid. -/
theorem neighbour_axis (xs : List ℝ) (width : ℕ) (row column : ℤ) :
    neighbour xs width row column 0 = gridAt xs width row (column + 1) ∧
    neighbour xs width row column 2 = gridAt xs width (row + -1) column ∧
    neighbour xs width row column 4 = gridAt xs width row (column + -1) ∧
    neighbour xs width row column 6 = gridAt xs width (row + 1) column := by
  obtain ⟨⟨s0, c0⟩, -, ⟨s2, c2⟩, -, ⟨s4, c4⟩, -, ⟨s6, c6⟩, -⟩ := neighbour_angles
  unfold neighbour
  rw [s0, c0, s2, c2, s4, c4, s6, c6]
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [← interpolated_of_int]
    push_cast
    rw [sub_zero]
  · rw [← interpolated_of_int]
    push_cast
    congr 1
    ring
  · rw [← interpolated_of_int]
    push_cast
    congr 1
    ring
  · rw [← interpolated_of_int]
    push_cast
    congr 1
    ring

/-- A neighbour on a diagonal, less its element, is the weighted sum of the differences of the
two elements beside it and of the corner from the element. -/
theorem neighbour_diagonal (xs : List ℝ) (width : ℕ) (row column : ℤ) (p : ℕ) (down right : ℤ)
    (h : (p, down, right) ∈ [((1 : ℕ), (-1 : ℤ), (1 : ℤ)), (3, -1, -1), (5, 1, -1), (7, 1, 1)]) :
    neighbour xs width row column p - gridAt xs width row column =
      (Real.sqrt 2 / 2 - 1 / 2) *
          ((gridAt xs width (row + down) column - gridAt xs width row column) +
            (gridAt xs width row (column + right) - gridAt xs width row column)) +
        1 / 2 * (gridAt xs width (row + down) (column + right) - gridAt xs width row column) := by
  obtain ⟨-, ⟨s1, c1⟩, -, ⟨s3, c3⟩, -, ⟨s5, c5⟩, -, ⟨s7, c7⟩⟩ := neighbour_angles
  simp only [List.mem_cons, Prod.mk.injEq, List.not_mem_nil, or_false] at h
  rcases h with ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩
  · rw [← interpolated_diagonal xs width row column (Or.inr rfl) (Or.inl rfl)]
    unfold neighbour
    rw [s1, c1]
    push_cast
    congr 2 <;> ring
  · rw [← interpolated_diagonal xs width row column (Or.inr rfl) (Or.inr rfl)]
    unfold neighbour
    rw [s3, c3]
    push_cast
    congr 2 <;> ring
  · rw [← interpolated_diagonal xs width row column (Or.inl rfl) (Or.inr rfl)]
    unfold neighbour
    rw [s5, c5]
    push_cast
    congr 2 <;> ring
  · rw [← interpolated_diagonal xs width row column (Or.inl rfl) (Or.inl rfl)]
    unfold neighbour
    rw [s7, c7]
    push_cast
    congr 2 <;> ring

/-- The comparisons of an element of a grid of rationals with its eight neighbours are those
that comparing rationals gives. -/
theorem aroundAtOrAbove_cast (xs : List ℚ) (width : ℕ) (row column : ℤ) :
    aroundAtOrAbove (xs.map (↑) : List ℝ) width row column =
      aroundAtOrAboveRat xs width row column := by
  obtain ⟨n0, n2, n4, n6⟩ := neighbour_axis (xs.map (↑) : List ℝ) width row column
  have axis : ∀ down right : ℤ,
      decide (0 ≤ gridAt (xs.map (↑) : List ℝ) width (row + down) (column + right) -
        gridAt (xs.map (↑) : List ℝ) width row column) =
      decide (0 ≤ gridAt xs width (row + down) (column + right) - gridAt xs width row column) := by
    intro down right
    rw [gridAt_cast, gridAt_cast, decide_eq_decide]
    exact_mod_cast Iff.rfl
  have diagonal : ∀ (p : ℕ) (down right : ℤ),
      (p, down, right) ∈ [((1 : ℕ), (-1 : ℤ), (1 : ℤ)), (3, -1, -1), (5, 1, -1), (7, 1, 1)] →
      decide (0 ≤ neighbour (xs.map (↑) : List ℝ) width row column p -
        gridAt (xs.map (↑) : List ℝ) width row column) =
      diagonalAtOrAbove
        ((gridAt xs width (row + down) column - gridAt xs width row column) +
          (gridAt xs width row (column + right) - gridAt xs width row column))
        (gridAt xs width (row + down) (column + right) - gridAt xs width row column) := by
    intro p down right h
    rw [neighbour_diagonal _ _ _ _ p down right h, gridAt_cast, gridAt_cast, gridAt_cast, gridAt_cast]
    have same := diagonal_nonneg_iff
      ((gridAt xs width (row + down) column - gridAt xs width row column) +
        (gridAt xs width row (column + right) - gridAt xs width row column))
      (gridAt xs width (row + down) (column + right) - gridAt xs width row column)
    push_cast at same
    rw [Bool.eq_iff_iff, decide_eq_true_iff]
    exact same
  have row_zero : row + 0 = row := add_zero row
  have column_zero : column + 0 = column := add_zero column
  have a0 := axis 0 1
  have a2 := axis (-1) 0
  have a4 := axis 0 (-1)
  have a6 := axis 1 0
  rw [row_zero] at a0 a4
  rw [column_zero] at a2 a6
  unfold aroundAtOrAbove aroundAtOrAboveRat
  simp only [List.range_succ, List.range_zero, List.nil_append, List.cons_append, List.map_cons,
    List.map_nil, row_zero, column_zero]
  rw [n0, n2, n4, n6, a0, a2, a4, a6, diagonal 1 (-1) 1 (by simp), diagonal 3 (-1) (-1) (by simp),
    diagonal 5 1 (-1) (by simp), diagonal 7 1 1 (by simp)]

theorem patternShares_cast (around : ℤ → ℤ → List Bool) (count width : ℕ) :
    (patternShares around count width : List ℝ) =
      (patternShares around count width : List ℚ).map (↑) := by
  unfold patternShares
  rw [List.map_map]
  apply List.map_congr_left
  intro c _
  simp

/-- The shares at a grid of rationals are the rationals that comparing rationals gives. -/
theorem localBinaryPatterns_cast (xs : List ℚ) (width : ℕ) :
    localBinaryPatterns (xs.map (↑) : List ℝ) width =
      (patternShares (aroundAtOrAboveRat xs width) xs.length width : List ℚ).map (↑) := by
  unfold localBinaryPatterns
  rw [List.length_map, ← patternShares_cast]
  congr 1
  funext row column
  exact aroundAtOrAbove_cast xs width row column

/-!
### Evaluation by rows

`aroundAtOrAboveRat` finds each value by its index in the grid, which takes the kernel as many
steps as the index. `classesByRows` takes the rows of the grid three at a time and the values of
each row three at a time, so the kernel's work grows with the count of the values.
-/

/-- Each element of a list with the two that follow it. -/
def triples {α : Type*} (xs : List α) : List (α × α × α) :=
  xs.zip ((xs.drop 1).zip (xs.drop 2))

theorem triples_eq_map {α : Type*} (xs : List α) (d : α) :
    triples xs = (List.range (xs.length - 2)).map fun i =>
      (xs.getD i d, xs.getD (i + 1) d, xs.getD (i + 2) d) := by
  apply List.ext_getElem
  · simp only [triples, List.length_zip, List.length_drop, List.length_map, List.length_range]
    omega
  · intro i h1 h2
    simp only [triples, List.length_zip, List.length_drop] at h1
    simp only [triples, List.getElem_zip, List.getElem_drop, List.getElem_map, List.getElem_range]
    rw [List.getD_eq_getElem _ _ (by omega), List.getD_eq_getElem _ _ (by omega),
      List.getD_eq_getElem _ _ (by omega)]
    simp only [Nat.add_comm]

/-- The first rows of a grid of the width given, to the count given. -/
def gridRows {α : Type*} (width : ℕ) : ℕ → List α → List (List α)
  | 0, _ => []
  | count + 1, xs => xs.take width :: gridRows width count (xs.drop width)

theorem length_gridRows {α : Type*} (width count : ℕ) (xs : List α) :
    (gridRows width count xs).length = count := by
  induction count generalizing xs with
  | zero => rfl
  | succ count ih => simp [gridRows, ih]

theorem gridRows_getD {α : Type*} (width : ℕ) {count row : ℕ} (xs : List α) (h : row < count) :
    (gridRows width count xs).getD row [] = (xs.drop (row * width)).take width := by
  induction count generalizing xs row with
  | zero => omega
  | succ count ih =>
    cases row with
    | zero => simp [gridRows]
    | succ row =>
      simp only [gridRows, List.getD_cons_succ]
      rw [ih _ (by omega), List.drop_drop]
      congr 2
      ring

private theorem zip_map_three {α β γ δ : Type*} (xs : List α) (f : α → β) (g : α → γ) (h : α → δ) :
    (xs.map f).zip ((xs.map g).zip (xs.map h)) = xs.map fun a => (f a, g a, h a) := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [ih]

/-- The value in a row and a column of a grid is the value at the column in the row of
`gridRows`. -/
theorem gridAt_rows {α : Type*} [Zero α] (xs : List α) (width : ℕ) {row column : ℕ}
    (hr : row < xs.length / width) (hc : column < width) :
    gridAt xs width (row : ℤ) (column : ℤ) =
      ((gridRows width (xs.length / width) xs).getD row []).getD column 0 := by
  have inside : (0 : ℤ) ≤ (row : ℤ) ∧ (0 : ℤ) ≤ (column : ℤ) ∧ (column : ℤ) < (width : ℤ) :=
    ⟨Int.natCast_nonneg _, Int.natCast_nonneg _, by exact_mod_cast hc⟩
  rw [gridRows_getD _ _ hr]
  simp only [gridAt, inside, and_self, ↓reduceIte, Int.toNat_natCast, List.getD_eq_getElem?_getD,
    List.getElem?_take, hc, List.getElem?_drop]

private theorem length_gridRow {α : Type*} (xs : List α) (width : ℕ) {row : ℕ}
    (hr : row < xs.length / width) :
    ((gridRows width (xs.length / width) xs).getD row []).length = width := by
  have whole : xs.length / width * width ≤ xs.length := Nat.div_mul_le_self _ _
  have next : (row + 1) * width ≤ xs.length / width * width := Nat.mul_le_mul_right _ hr
  rw [gridRows_getD _ _ hr, List.length_take, List.length_drop]
  have : (row + 1) * width = row * width + width := by ring
  omega

section Compared

variable {α : Type*} [CommRing α] [LinearOrder α]

/-- The comparisons of an element with its eight neighbours, from the element with the one
before it and the one after it in its row, and the three above and the three below those. -/
def aroundOfRows (above centre below : α × α × α) : List Bool :=
  let from_centre := fun (value : α) => value - centre.2.1
  [decide (0 ≤ from_centre centre.2.2),
    diagonalAtOrAbove (from_centre above.2.1 + from_centre centre.2.2) (from_centre above.2.2),
    decide (0 ≤ from_centre above.2.1),
    diagonalAtOrAbove (from_centre above.2.1 + from_centre centre.1) (from_centre above.1),
    decide (0 ≤ from_centre centre.1),
    diagonalAtOrAbove (from_centre below.2.1 + from_centre centre.1) (from_centre below.1),
    decide (0 ≤ from_centre below.2.1),
    diagonalAtOrAbove (from_centre below.2.1 + from_centre centre.2.2) (from_centre below.2.2)]

/-- The class of each element of a grid with a neighbour on every side, by rows. -/
def classesByRows (xs : List α) (width : ℕ) : List ℕ :=
  (triples (gridRows width (xs.length / width) xs)).flatMap fun rows =>
    ((triples rows.1).zip ((triples rows.2.1).zip (triples rows.2.2))).map fun window =>
      patternClass (aroundOfRows window.1 window.2.1 window.2.2)

theorem classesByRows_eq (xs : List α) (width : ℕ) :
    classesByRows xs width = (interior xs.length width).map fun centre =>
      patternClass (aroundAtOrAboveRat xs width centre.1 centre.2) := by
  unfold classesByRows interior
  rw [triples_eq_map _ [], length_gridRows, List.flatMap_map, List.map_flatMap]
  apply List.flatMap_congr
  intro y hy
  have hy' : y + 2 < xs.length / width := by
    have := List.mem_range.mp hy
    omega
  rw [triples_eq_map _ (0 : α), triples_eq_map _ (0 : α), triples_eq_map _ (0 : α),
    length_gridRow xs width (show y < _ by omega), length_gridRow xs width (show y + 1 < _ by omega),
    length_gridRow xs width hy', zip_map_three, List.map_map, List.map_map]
  apply List.map_congr_left
  intro x hx
  have hx' : x + 2 < width := by
    have := List.mem_range.mp hx
    omega
  have at_ : ∀ i j : ℕ, i < 3 → j < 3 →
      gridAt xs width ((y + i : ℕ) : ℤ) ((x + j : ℕ) : ℤ) =
        ((gridRows width (xs.length / width) xs).getD (y + i) []).getD (x + j) 0 :=
    fun i j hi hj => gridAt_rows xs width (by omega) (by omega)
  have r0 : ((y : ℤ) + 1 + -1) = ((y + 0 : ℕ) : ℤ) := by push_cast; ring
  have r1 : ((y : ℤ) + 1 + 0) = ((y + 1 : ℕ) : ℤ) := by push_cast; ring
  have r2 : ((y : ℤ) + 1 + 1) = ((y + 2 : ℕ) : ℤ) := by push_cast; ring
  have r : ((y : ℤ) + 1) = ((y + 1 : ℕ) : ℤ) := by push_cast; ring
  have c0 : ((x : ℤ) + 1 + -1) = ((x + 0 : ℕ) : ℤ) := by push_cast; ring
  have c1 : ((x : ℤ) + 1 + 0) = ((x + 1 : ℕ) : ℤ) := by push_cast; ring
  have c2 : ((x : ℤ) + 1 + 1) = ((x + 2 : ℕ) : ℤ) := by push_cast; ring
  have c : ((x : ℤ) + 1) = ((x + 1 : ℕ) : ℤ) := by push_cast; ring
  simp only [Function.comp_apply, aroundOfRows, aroundAtOrAboveRat]
  simp only [r0, r1, r2, c0, c1, c2]
  simp only [r, c]
  simp only [at_ 0 0 (by omega) (by omega), at_ 0 1 (by omega) (by omega),
    at_ 0 2 (by omega) (by omega), at_ 1 0 (by omega) (by omega), at_ 1 1 (by omega) (by omega),
    at_ 1 2 (by omega) (by omega), at_ 2 0 (by omega) (by omega), at_ 2 1 (by omega) (by omega),
    at_ 2 2 (by omega) (by omega)]
  rfl

/-- The share of each class from 0 to 9 among the classes that `classesByRows` gives. -/
def sharesByRows (xs : List α) (width : ℕ) : List ℚ :=
  (List.range 10).map fun (c : ℕ) =>
    (((classesByRows xs width).count c : ℕ) : ℚ) /
      (((width - 2) * (xs.length / width - 2) : ℕ) : ℚ)

end Compared

/-- The shares at a grid of rationals are those that the classes by rows give. -/
theorem localBinaryPatterns_rows (xs : List ℚ) (width : ℕ) :
    localBinaryPatterns (xs.map (↑) : List ℝ) width = (sharesByRows xs width).map (↑) := by
  rw [localBinaryPatterns_cast, sharesByRows, classesByRows_eq]
  rfl

/-!
### Evaluation in whole numbers

The values of a grid of doubles are each a whole number over one power of two, `K`. A level
above zero leaves every comparison, so the classes are those of the numerators, which the
kernel compares without the lowest terms of a fraction. `localBinaryPatterns_rows_whole` is
stated after the level law, which it takes.
-/

theorem gridAt_intCast (Xs : List ℤ) (width : ℕ) (row column : ℤ) :
    gridAt (Xs.map (↑) : List ℚ) width row column = ((gridAt Xs width row column : ℤ) : ℚ) := by
  unfold gridAt
  split_ifs
  · rw [← Int.cast_zero, List.getD_map]
  · simp

theorem diagonalAtOrAbove_intCast (sides corner : ℤ) :
    diagonalAtOrAbove (sides : ℚ) (corner : ℚ) = diagonalAtOrAbove sides corner := by
  unfold diagonalAtOrAbove
  by_cases h : 0 ≤ sides
  · have cast : (0 : ℚ) ≤ sides := by exact_mod_cast h
    simp only [h, cast, ↓reduceIte, decide_eq_decide]
    norm_cast
  · have cast : ¬(0 : ℚ) ≤ sides := by exact_mod_cast h
    simp only [h, cast, ↓reduceIte, decide_eq_decide]
    norm_cast

theorem aroundAtOrAboveRat_intCast (Xs : List ℤ) (width : ℕ) (row column : ℤ) :
    aroundAtOrAboveRat (Xs.map (↑) : List ℚ) width row column =
      aroundAtOrAboveRat Xs width row column := by
  have axis : ∀ difference : ℤ, decide (0 ≤ (difference : ℚ)) = decide (0 ≤ difference) :=
    fun difference => decide_eq_decide.mpr (by norm_cast)
  unfold aroundAtOrAboveRat
  simp only [gridAt_intCast, ← Int.cast_sub, ← Int.cast_add, diagonalAtOrAbove_intCast, axis]

theorem classesByRows_intCast (Xs : List ℤ) (width : ℕ) :
    classesByRows (Xs.map (↑) : List ℚ) width = classesByRows Xs width := by
  rw [classesByRows_eq, classesByRows_eq, List.length_map]
  refine List.map_congr_left fun centre _ => ?_
  rw [aroundAtOrAboveRat_intCast]

/-!
## The order of the neighbours

A quarter turn of a grid moves each neighbour of an element two places around its circle, and
a mirror image reverses their order. The class of eight comparisons is the same taken from two
places on or in the reverse order.
-/

theorem patternClass_turned (a b c d e f g h : Bool) :
    patternClass [c, d, e, f, g, h, a, b] = patternClass [a, b, c, d, e, f, g, h] := by
  revert a b c d e f g h
  decide

theorem patternClass_mirrored (a b c d e f g h : Bool) :
    patternClass [a, h, g, f, e, d, c, b] = patternClass [a, b, c, d, e, f, g, h] := by
  revert a b c d e f g h
  decide

/-!
## The level law

The level moves every value of the grid and every interpolated neighbour, which leaves each
comparison of a neighbour with its centre.
-/

theorem gridAt_scale (xs : List ℝ) (width : ℕ) (level : ℝ) (row column : ℤ) :
    gridAt (xs.map (level * ·)) width row column = level * gridAt xs width row column := by
  unfold gridAt
  split_ifs
  · have mapped := List.getD_map (f := (level * ·)) (l := xs)
      (n := row.toNat * width + column.toNat) (d := 0)
    rw [mul_zero] at mapped
    exact mapped
  · ring

theorem interpolated_scale (xs : List ℝ) (width : ℕ) (level row column : ℝ) :
    interpolated (xs.map (level * ·)) width row column = level * interpolated xs width row column := by
  unfold interpolated
  simp only [gridAt_scale]
  ring

theorem aroundAtOrAbove_scale (xs : List ℝ) (width : ℕ) {level : ℝ} (h : 0 < level)
    (row column : ℤ) :
    aroundAtOrAbove (xs.map (level * ·)) width row column = aroundAtOrAbove xs width row column := by
  unfold aroundAtOrAbove neighbour
  apply List.map_congr_left
  intro p _
  rw [interpolated_scale, gridAt_scale, ← mul_sub]
  simp only [mul_nonneg_iff_of_pos_left h]

/-- `level`: unit. -/
theorem localBinaryPatterns_level (xs : List ℝ) (width : ℕ) {level : ℝ} (h : 0 < level) :
    localBinaryPatterns (xs.map (level * ·)) width = localBinaryPatterns xs width := by
  unfold localBinaryPatterns
  rw [List.length_map]
  have around : aroundAtOrAbove (xs.map (level * ·)) width = aroundAtOrAbove xs width := by
    funext row column
    exact aroundAtOrAbove_scale xs width h row column
  rw [around]

/-- The shares at a grid of doubles that are each a whole number over `K`, from the classes of
the numerators of the doubles times `K`. -/
theorem localBinaryPatterns_rows_whole (xs : List ℚ) (width K : ℕ) (positive : 0 < K)
    (whole : xs = (xs.map fun x : ℚ => (x * K).num).map fun X : ℤ => (X : ℚ) / K) :
    localBinaryPatterns (xs.map (↑) : List ℝ) width =
      (sharesByRows (xs.map fun x : ℚ => (x * K).num) width).map (↑) := by
  generalize xs.map (fun x : ℚ => (x * K).num) = Xs at whole ⊢
  subst whole
  have level : (0 : ℝ) < 1 / K := one_div_pos.mpr (by exact_mod_cast positive)
  have cast : (Xs.map (↑) : List ℝ) = ((Xs.map (↑) : List ℚ).map (↑) : List ℝ) := by
    rw [List.map_map]
    refine List.map_congr_left fun X _ => ?_
    simp
  rw [map_cast_over_whole, localBinaryPatterns_level _ _ level, cast, localBinaryPatterns_rows]
  unfold sharesByRows
  rw [classesByRows_intCast, List.length_map]

end XtractSpec
