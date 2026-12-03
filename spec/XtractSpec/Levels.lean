/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib

/-!
# Levels of a series

The definitions in `src/features.json` of `quantise` and `histogram`.
`quantise` gives each value of the series the number of one of the equal
parts of the range between two bounds, counted from zero, and `histogram`
gives the share of a series of such numbers that each level has. A
definition is stated over an ordered field with a floor, or over any field:
over ℝ it is the specification, and over ℚ it computes, which gives its
values at a series of doubles exactly.

`quantise` is stated for any bounds and any count of levels. The library
refuses an upper bound below the lower one and a count of levels below one.
`histogram` counts the values equal to each level, whatever the others are,
and is zero for no values. The library refuses a value that is not a whole
number from zero to below the count of levels, and a series of no values.
-/

namespace XtractSpec

section Floor

variable {α : Type*} [Field α] [LinearOrder α] [FloorRing α]

/-- The level of a value: zero at or below the lower bound, the last level at or above the upper
bound, and between them the whole part of the count of levels times the share of the range that
is below the value, or the last level when that is above it. -/
def levelOf (lower upper : α) (levels : ℕ) (x : α) : α :=
  if x ≤ lower then 0
  else if upper ≤ x then (levels : α) - 1
  else ((min ⌊(levels : α) * ((x - lower) / (upper - lower))⌋ ((levels : ℤ) - 1) : ℤ) : α)

/-- The level of each value. -/
def quantise (xs : List α) (lower upper : α) (levels : ℕ) : List α :=
  xs.map (levelOf lower upper levels)

end Floor

section Field

variable {α : Type*} [Field α] [DecidableEq α]

/-- For each level from zero, the count of the values equal to it over the count of all the
values. -/
def histogram (xs : List α) (levels : ℕ) : List α :=
  (List.range levels).map fun (level : ℕ) =>
    ((xs.filter fun x => decide (x = (level : α))).length : α) / (xs.length : α)

end Field

/-! ## Evaluation over ℚ -/

theorem histogram_cast (xs : List ℚ) (levels : ℕ) :
    histogram (xs.map (↑) : List ℝ) levels = (histogram xs levels).map (↑) := by
  unfold histogram
  rw [List.map_map]
  apply List.map_congr_left
  intro level _
  have same : (fun x : ℚ => decide ((x : ℝ) = (level : ℝ))) = fun x => decide (x = (level : ℚ)) := by
    funext x
    congr 1
    exact propext (by exact_mod_cast Iff.rfl)
  simp only [Function.comp_apply, List.filter_map, List.length_map, Function.comp_def, same]
  push_cast
  rfl

/-- The sum of the power of the base at each whole number of the list. Where the base is above the
count of the whole numbers, the digit of the sum at each place in that base is the count of those
equal to the place, so one pass over the list counts every level. -/
def packed (base : ℕ) (ns : List ℕ) : ℕ :=
  (ns.map (base ^ ·)).sum

theorem packed_step (base : ℕ) (ns : List ℕ) :
    packed base ns = ns.count 0 + base * packed base ((ns.filter (0 < ·)).map (· - 1)) := by
  induction ns with
  | nil => simp [packed]
  | cons n ns ih =>
    unfold packed at ih ⊢
    cases n with
    | zero =>
      simp only [List.map_cons, List.sum_cons, pow_zero, List.count_cons_self, lt_self_iff_false,
        decide_false, Bool.false_eq_true, not_false_eq_true, List.filter_cons_of_neg, ih]
      omega
    | succ k =>
      have other : List.count 0 ((k + 1) :: ns) = List.count 0 ns := by simp
      simp only [List.map_cons, List.sum_cons, Nat.zero_lt_succ, decide_true, List.filter_cons_of_pos,
        Nat.add_sub_cancel, ih, other, pow_succ]
      ring

theorem count_succ_eq (ns : List ℕ) (level : ℕ) :
    ns.count (level + 1) = ((ns.filter (0 < ·)).map (· - 1)).count level := by
  induction ns with
  | nil => rfl
  | cons n ns ih =>
    cases n with
    | zero => simp [ih]
    | succ k => simp [List.count_cons, ih]

theorem packed_digit (base : ℕ) (ns : List ℕ) (level : ℕ) (fits : ns.length < base) :
    packed base ns / base ^ level % base = ns.count level := by
  induction level generalizing ns with
  | zero =>
    rw [packed_step, pow_zero, Nat.div_one, Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt]
    exact lt_of_le_of_lt List.count_le_length fits
  | succ level ih =>
    have small : ns.count 0 < base := lt_of_le_of_lt List.count_le_length fits
    have shorter : ((ns.filter (0 < ·)).map (· - 1)).length < base := by
      rw [List.length_map]
      exact lt_of_le_of_lt (List.length_filter_le _ _) fits
    rw [count_succ_eq, ← ih _ shorter, packed_step base ns, pow_succ', ← Nat.div_div_eq_div_mul,
      Nat.add_mul_div_left _ _ (by omega), Nat.div_eq_of_lt small, zero_add]

/-- For each level from zero, the digit of the packed sum at its place over the count of the whole
numbers. -/
def sharesOfDigits (base : ℕ) (ns : List ℕ) (levels : ℕ) : List ℚ :=
  (List.range levels).map fun level =>
    ((packed base ns / base ^ level % base : ℕ) : ℚ) / (ns.length : ℚ)

/-- The histogram of a series whose every value is a whole number is the shares of the digits of
its packed sum in a base above its count, which take a number of steps that grows as the count
of the values and not as that count times the number of levels. -/
theorem histogram_cast_of_whole {xs : List ℚ} (base levels : ℕ)
    (whole : xs = (xs.map fun x => x.num.toNat).map (↑)) (fits : xs.length < base) :
    histogram (xs.map (↑) : List ℝ) levels =
      (sharesOfDigits base (xs.map fun x => x.num.toNat) levels).map (↑) := by
  rw [histogram_cast]
  congr 1
  have shorter : (xs.map fun x => x.num.toNat).length < base := by rwa [List.length_map]
  generalize xs.map (fun x => x.num.toNat) = ns at whole shorter
  subst whole
  unfold histogram sharesOfDigits
  apply List.map_congr_left
  intro level _
  have same : ((ns.map (Nat.cast : ℕ → ℚ)).filter fun x => decide (x = (level : ℚ))).length =
      ns.count level := by
    clear shorter fits
    induction ns with
    | nil => rfl
    | cons n ns ih =>
      by_cases h : n = level
      · simp [h, ← ih]
      · have differs : ¬((n : ℚ) = (level : ℚ)) := by exact_mod_cast h
        simp [h, differs, ← ih]
  rw [packed_digit base ns level shorter, same, List.length_map]

theorem levelOf_cast (lower upper : ℚ) (levels : ℕ) (x : ℚ) :
    levelOf (lower : ℝ) (upper : ℝ) levels (x : ℝ) = ((levelOf lower upper levels x : ℚ) : ℝ) := by
  have below : ((x : ℝ) ≤ (lower : ℝ)) ↔ (x ≤ lower) := by exact_mod_cast Iff.rfl
  have above : ((upper : ℝ) ≤ (x : ℝ)) ↔ (upper ≤ x) := by exact_mod_cast Iff.rfl
  have whole : ⌊((levels : ℝ)) * (((x : ℝ) - (lower : ℝ)) / ((upper : ℝ) - (lower : ℝ)))⌋ =
      ⌊(levels : ℚ) * ((x - lower) / (upper - lower))⌋ := by
    rw [← Rat.floor_cast (α := ℝ)]
    push_cast
    rfl
  unfold levelOf
  simp only [below, above, whole]
  split_ifs <;> push_cast <;> rfl

theorem quantise_cast (xs : List ℚ) (lower upper : ℚ) (levels : ℕ) :
    quantise (xs.map (↑) : List ℝ) (lower : ℝ) (upper : ℝ) levels =
      (quantise xs lower upper levels).map (↑) := by
  unfold quantise
  rw [List.map_map, List.map_map]
  apply List.map_congr_left
  intro x _
  exact levelOf_cast lower upper levels x

/-!
## Invariance

The laws that `invariance` states for each feature in `src/features.json`. The
bounds of `quantise` are the lowest and the highest value of the series, which
follow an offset of it.
-/

theorem levelOf_offset (lower upper c : ℝ) (levels : ℕ) (x : ℝ) :
    levelOf (lower + c) (upper + c) levels (x + c) = levelOf lower upper levels x := by
  have difference : x + c - (lower + c) = x - lower := by ring
  have range : upper + c - (lower + c) = upper - lower := by ring
  simp only [levelOf, add_le_add_iff_right, difference, range]

/-- `offset`: unchanged. -/
theorem quantise_offset (xs : List ℝ) (lower upper c : ℝ) (levels : ℕ) :
    quantise (xs.map (· + c)) (lower + c) (upper + c) levels = quantise xs lower upper levels := by
  unfold quantise
  rw [List.map_map]
  apply List.map_congr_left
  intro x _
  exact levelOf_offset lower upper c levels x

/-- `order`: reordered. -/
theorem quantise_perm {xs ys : List ℝ} (lower upper : ℝ) (levels : ℕ) (h : xs.Perm ys) :
    (quantise xs lower upper levels).Perm (quantise ys lower upper levels) :=
  h.map _

/-- `reversal`: reversed. -/
theorem quantise_reverse (xs : List ℝ) (lower upper : ℝ) (levels : ℕ) :
    quantise xs.reverse lower upper levels = (quantise xs lower upper levels).reverse :=
  List.map_reverse

/-- `order`: unchanged. -/
theorem histogram_perm {xs ys : List ℝ} (levels : ℕ) (h : xs.Perm ys) :
    histogram xs levels = histogram ys levels := by
  unfold histogram
  apply List.map_congr_left
  intro level _
  rw [(h.filter _).length_eq, h.length_eq]

/-- `reversal`: unchanged. -/
theorem histogram_reverse (xs : List ℝ) (levels : ℕ) :
    histogram xs.reverse levels = histogram xs levels :=
  histogram_perm levels (List.reverse_perm xs)

/-!
## The level law

The level moves the values and the two bounds together, which leaves the level of each value.
`histogram` takes quantised levels, which the level of the data leaves as they are.
-/

theorem levelOf_scale (lower upper : ℝ) (levels : ℕ) {level : ℝ} (h : 0 < level) (x : ℝ) :
    levelOf (level * lower) (level * upper) levels (level * x) = levelOf lower upper levels x := by
  have share : (level * x - level * lower) / (level * upper - level * lower) =
      (x - lower) / (upper - lower) := by
    rw [← mul_sub, ← mul_sub, mul_div_mul_left _ _ h.ne']
  unfold levelOf
  simp only [mul_le_mul_iff_of_pos_left h, share]

/-- `level`: unit, for the values and the two bounds together. -/
theorem quantise_level (xs : List ℝ) (lower upper : ℝ) (levels : ℕ) {level : ℝ} (h : 0 < level) :
    quantise (xs.map (level * ·)) (level * lower) (level * upper) levels =
      quantise xs lower upper levels := by
  unfold quantise
  rw [List.map_map]
  apply List.map_congr_left
  intro x _
  exact levelOf_scale lower upper levels h x

end XtractSpec
