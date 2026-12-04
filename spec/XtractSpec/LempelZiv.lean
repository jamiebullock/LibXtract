/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.LogarithmBounds

/-!
# The Lempel-Ziv complexity

The definition in `src/features.json` of `lempel_ziv_complexity`: the count of
the components of the exhaustive history of a series, each value taken as
above a threshold or not, times the logarithm to base 2 of the count of the
values, over that count.

The exhaustive history is that of Lempel and Ziv (1976, sections II and III).
A word is reproducible from a sequence when it can be copied from the
sequence and from its own earlier letters. Each component of the history is
the shortest word that follows the components before it and is not
reproducible from them, and the last component is what is left.
`exhaustiveHistory` builds it, `exhaustiveHistory_flatten` proves that its
components are the sequence, and `exhaustiveHistory_isExhaustive` that no
component but the last is reproducible while every shorter start of a
component is.

The history computes, and the kernel counts the components of a record's
series from the series as one whole number, by
`length_exhaustiveHistory_of_packed`. Where the count of the values is a power of 2 the logarithm is a
whole number and the complexity is rational. For another count a theorem
about a record compares the bounds that the kernel computes for the
complexity, by those of `LogarithmBounds.lean` for the two logarithms, with
the expected value.
-/

namespace XtractSpec

/-! ## The exhaustive history -/

/-- A word is reproducible from a sequence when it occurs in the sequence followed by the word
less its last letter, so that each of its letters is a copy of one before it. -/
def Reproducible (s word : List Bool) : Prop :=
  word <:+: s ++ word.dropLast

instance (s word : List Bool) : Decidable (Reproducible s word) := by
  unfold Reproducible
  infer_instance

/-- The least length from `l` to below `l + more` whose start of `rest` is not reproducible
from `s`, or `l + more` when there is none. -/
def firstNotReproducible (s rest : List Bool) : ℕ → ℕ → ℕ
  | 0, l => l
  | more + 1, l =>
    if Reproducible s (rest.take l) then firstNotReproducible s rest more (l + 1) else l

/-- The length of the component that follows the sequence `s` in `s ++ rest`: that of the
shortest start of `rest` that is not reproducible from `s`, or of `rest` when every shorter
start is. -/
def componentLength (s rest : List Bool) : ℕ :=
  firstNotReproducible s rest (rest.length - 1) 1

/-- The components that follow the sequence `s` in `s ++ rest`, of which there are at most
`count`. -/
def componentsFrom : ℕ → List Bool → List Bool → List (List Bool)
  | 0, _, _ => []
  | count + 1, s, rest =>
    if rest = [] then []
    else
      rest.take (componentLength s rest) ::
        componentsFrom count (s ++ rest.take (componentLength s rest))
          (rest.drop (componentLength s rest))

/-- The exhaustive history of a sequence. -/
def exhaustiveHistory (s : List Bool) : List (List Bool) :=
  componentsFrom s.length [] s

/-! ### What the history is proved to be -/

theorem firstNotReproducible_bounds (s rest : List Bool) (more l : ℕ) :
    l ≤ firstNotReproducible s rest more l ∧ firstNotReproducible s rest more l ≤ l + more := by
  induction more generalizing l with
  | zero => simp [firstNotReproducible]
  | succ more ih =>
    unfold firstNotReproducible
    split_ifs
    · have := ih (l + 1)
      omega
    · omega

theorem reproducible_of_lt_first (s rest : List Bool) (more l k : ℕ) (hl : l ≤ k)
    (hk : k < firstNotReproducible s rest more l) : Reproducible s (rest.take k) := by
  induction more generalizing l with
  | zero => simp [firstNotReproducible] at hk; omega
  | succ more ih =>
    unfold firstNotReproducible at hk
    split_ifs at hk with h
    · rcases Nat.eq_or_lt_of_le hl with rfl | lt
      · exact h
      · exact ih (l + 1) lt hk
    · omega

theorem not_reproducible_first (s rest : List Bool) (more l : ℕ)
    (h : firstNotReproducible s rest more l < l + more) :
    ¬Reproducible s (rest.take (firstNotReproducible s rest more l)) := by
  induction more generalizing l with
  | zero => simp [firstNotReproducible] at h
  | succ more ih =>
    unfold firstNotReproducible at h ⊢
    split_ifs at h ⊢ with found
    · exact ih (l + 1) (by omega)
    · exact found

theorem componentLength_pos (s rest : List Bool) : 0 < componentLength s rest :=
  (firstNotReproducible_bounds s rest _ 1).1

theorem componentLength_le {s rest : List Bool} (h : rest ≠ []) :
    componentLength s rest ≤ rest.length := by
  have := (firstNotReproducible_bounds s rest (rest.length - 1) 1).2
  have := List.length_pos_iff.mpr h
  unfold componentLength
  omega

theorem componentsFrom_flatten (count : ℕ) (s rest : List Bool) (h : rest.length ≤ count) :
    (componentsFrom count s rest).flatten = rest := by
  induction count generalizing s rest with
  | zero => simp_all [componentsFrom]
  | succ count ih =>
    unfold componentsFrom
    split_ifs with empty
    · simp [empty]
    · have positive := componentLength_pos s rest
      rw [List.flatten_cons, ih, List.take_append_drop]
      rw [List.length_drop]
      omega

/-- The components of the exhaustive history, one after the other, are the sequence. -/
theorem exhaustiveHistory_flatten (s : List Bool) : (exhaustiveHistory s).flatten = s :=
  componentsFrom_flatten _ _ _ le_rfl

/-- A history that follows the sequence `s` is exhaustive when no component but the last is
reproducible from what is before it, and every shorter start of a component is. -/
def IsExhaustiveAfter (s : List Bool) (history : List (List Bool)) : Prop :=
  ∀ before c after, history = before ++ c :: after →
    (after ≠ [] → ¬Reproducible (s ++ before.flatten) c) ∧
      ∀ l < c.length, Reproducible (s ++ before.flatten) (c.take l)

theorem componentsFrom_isExhaustiveAfter (count : ℕ) (s rest : List Bool)
    (h : rest.length ≤ count) : IsExhaustiveAfter s (componentsFrom count s rest) := by
  induction count generalizing s rest with
  | zero => intro before c after eq; simp [componentsFrom] at eq
  | succ count ih =>
    intro before c after eq
    unfold componentsFrom at eq
    split_ifs at eq with empty
    · simp at eq
    · have positive := componentLength_pos s rest
      have within := componentLength_le (s := s) empty
      cases before with
      | nil =>
        simp only [List.nil_append, List.cons.injEq] at eq
        obtain ⟨rfl, rfl⟩ := eq
        simp only [List.flatten_nil, List.append_nil]
        constructor
        · intro more
          have shorter : componentLength s rest < rest.length := by
            by_contra full
            have : rest.drop (componentLength s rest) = [] := List.drop_eq_nil_of_le (by omega)
            rw [this] at more
            cases count <;> simp [componentsFrom] at more
          exact not_reproducible_first s rest _ 1 (by unfold componentLength at shorter; omega)
        · intro l hl
          rw [List.length_take, min_eq_left within] at hl
          rw [List.take_take, min_eq_left hl.le]
          rcases Nat.eq_zero_or_pos l with rfl | pos
          · simp [Reproducible]
          · exact reproducible_of_lt_first s rest _ 1 l pos hl
      | cons first before =>
        simp only [List.cons_append, List.cons.injEq] at eq
        obtain ⟨rfl, eq⟩ := eq
        have := ih (s ++ rest.take (componentLength s rest)) (rest.drop (componentLength s rest))
          (by rw [List.length_drop]; omega) before c after eq
        simpa [List.append_assoc] using this

/-- The exhaustive history is exhaustive. -/
theorem exhaustiveHistory_isExhaustive (s : List Bool) :
    IsExhaustiveAfter [] (exhaustiveHistory s) :=
  componentsFrom_isExhaustiveAfter _ _ _ le_rfl

/-! ### The count of the components from one whole number

The kernel shifts and combines whole numbers of any size in one step each, and takes a step a
value to search a list. `packedBits` is the sequence as one whole number, `matchesAt` the places
where a word occurs as the bits of another, and `length_exhaustiveHistory_of_packed` gives the
count of the components from the two. -/

/-- The sequence as a whole number: the bit at each place is the value there. -/
def packedBits : List Bool → ℕ
  | [] => 0
  | b :: rest => Nat.bit b (packedBits rest)

theorem testBit_packedBits : ∀ (s : List Bool) (k : ℕ), (packedBits s).testBit k = s[k]?.getD false
  | [], k => by simp [packedBits]
  | b :: rest, 0 => by simp [packedBits]
  | b :: rest, k + 1 => by simp [packedBits, Nat.testBit_bit_succ, testBit_packedBits rest k]

/-- For `x` a packed sequence of `n` values and `mask` the number `2 ^ n - 1`: the whole number
whose bit at a place `p` below `n` is whether the `l` values from `p` are the `l` values from
`i`. -/
def matchesAt (x mask i : ℕ) : ℕ → ℕ
  | 0 => mask
  | l + 1 => matchesAt x mask i l &&& (bif x.testBit (i + l) then x >>> l else mask ^^^ (x >>> l))

theorem testBit_matchesAt (x n i : ℕ) : ∀ l p : ℕ,
    (matchesAt x (2 ^ n - 1) i l).testBit p = true ↔
      p < n ∧ ∀ k < l, x.testBit (p + k) = x.testBit (i + k) := by
  intro l
  induction l with
  | zero => intro p; simp [matchesAt, Nat.testBit_two_pow_sub_one]
  | succ l ih =>
    intro p
    rw [matchesAt, Nat.testBit_and, Bool.and_eq_true, ih, Nat.forall_lt_succ_right, and_assoc]
    refine and_congr_right fun hp => and_congr_right fun _ => ?_
    cases h : x.testBit (i + l) <;>
      simp [Nat.testBit_shiftRight, Nat.testBit_xor, Nat.testBit_two_pow_sub_one, hp, Nat.add_comm l p]

/-- A start of what follows place `i` is reproducible from the values before `i` when its values
are those from an earlier place. -/
theorem reproducible_iff_places (whole : List Bool) {i l : ℕ} (hl : 0 < l)
    (h : i + l ≤ whole.length) :
    Reproducible (whole.take i) ((whole.drop i).take l) ↔
      ∃ p < i, ∀ k < l, whole[p + k]? = whole[i + k]? := by
  have word : ((whole.drop i).take l).length = l := by
    rw [List.length_take, List.length_drop]; omega
  have before : whole.take i ++ ((whole.drop i).take l).dropLast = whole.take (i + (l - 1)) := by
    rw [List.dropLast_eq_take, word, List.take_take, Nat.min_eq_left (Nat.sub_le l 1), ← List.take_add]
  unfold Reproducible
  rw [before, List.infix_iff_getElem?]
  constructor
  · rintro ⟨p, bound, same⟩
    rw [word, List.length_take] at bound
    refine ⟨p, by omega, fun k hk => ?_⟩
    have at_k := same k (by rw [word]; exact hk)
    rw [← List.getElem?_eq_getElem, List.getElem?_take, List.getElem?_take, List.getElem?_drop,
      ite_eq_left (by omega), ite_eq_left hk] at at_k
    rw [Nat.add_comm p k]
    exact at_k
  · rintro ⟨p, hp, same⟩
    refine ⟨p, by rw [word, List.length_take]; omega, fun k hk => ?_⟩
    rw [word] at hk
    rw [← List.getElem?_eq_getElem, List.getElem?_take, List.getElem?_take, List.getElem?_drop,
      ite_eq_left (by omega), ite_eq_left hk, Nat.add_comm k p]
    exact same k hk

theorem reproducible_iff_packed (whole : List Bool) {i l : ℕ} (hl : 0 < l)
    (h : i + l ≤ whole.length) :
    Reproducible (whole.take i) ((whole.drop i).take l) ↔
      matchesAt (packedBits whole) (2 ^ whole.length - 1) i l % 2 ^ i ≠ 0 := by
  rw [reproducible_iff_places whole hl h]
  constructor
  · rintro ⟨p, hp, same⟩ zero
    have bit : (matchesAt (packedBits whole) (2 ^ whole.length - 1) i l % 2 ^ i).testBit p = true := by
      rw [Nat.testBit_mod_two_pow, Bool.and_eq_true, decide_eq_true_eq, testBit_matchesAt]
      exact ⟨hp, by omega, fun k hk => by rw [testBit_packedBits, testBit_packedBits, same k hk]⟩
    rw [zero, Nat.zero_testBit] at bit
    exact Bool.false_ne_true bit
  · intro nonzero
    obtain ⟨p, bit⟩ := Nat.exists_testBit_of_ne_zero nonzero
    rw [Nat.testBit_mod_two_pow, Bool.and_eq_true, decide_eq_true_eq, testBit_matchesAt] at bit
    obtain ⟨hp, -, same⟩ := bit
    refine ⟨p, hp, fun k hk => ?_⟩
    have at_k := same k hk
    rw [testBit_packedBits, testBit_packedBits, List.getElem?_eq_getElem (by omega),
      List.getElem?_eq_getElem (by omega)] at at_k
    rw [List.getElem?_eq_getElem (by omega), List.getElem?_eq_getElem (by omega)]
    simpa using at_k

/-- `firstNotReproducible` at place `i`, from the packed sequence. -/
def firstNotPacked (x mask i : ℕ) : ℕ → ℕ → ℕ
  | 0, l => l
  | more + 1, l =>
    if matchesAt x mask i l % 2 ^ i = 0 then l else firstNotPacked x mask i more (l + 1)

theorem firstNotPacked_eq (whole : List Bool) (i : ℕ) : ∀ more l : ℕ, 0 < l →
    i + l + more ≤ whole.length →
    firstNotPacked (packedBits whole) (2 ^ whole.length - 1) i more l =
      firstNotReproducible (whole.take i) (whole.drop i) more l := by
  intro more
  induction more with
  | zero => intro l _ _; rfl
  | succ more ih =>
    intro l hl bound
    have iff := reproducible_iff_packed whole hl (by omega : i + l ≤ whole.length)
    rw [firstNotPacked, firstNotReproducible]
    by_cases zero : matchesAt (packedBits whole) (2 ^ whole.length - 1) i l % 2 ^ i = 0
    · rw [ite_eq_left zero, ite_eq_right fun r => iff.mp r zero]
    · rw [ite_eq_right zero, ite_eq_left (iff.mpr zero)]
      exact ih (l + 1) (by omega) (by omega)

/-- The count of the components from place `i` of a packed sequence of `n` values, of which
there are at most `count`. -/
def countPacked (x mask n : ℕ) : ℕ → ℕ → ℕ
  | 0, _ => 0
  | count + 1, i =>
    if n ≤ i then 0
    else countPacked x mask n count (i + firstNotPacked x mask i (n - i - 1) 1) + 1

theorem countPacked_eq (whole : List Bool) : ∀ count i : ℕ,
    countPacked (packedBits whole) (2 ^ whole.length - 1) whole.length count i =
      (componentsFrom count (whole.take i) (whole.drop i)).length := by
  intro count
  induction count with
  | zero => intro i; rfl
  | succ count ih =>
    intro i
    rw [countPacked, componentsFrom]
    by_cases hi : whole.length ≤ i
    · rw [ite_eq_left hi, ite_eq_left (List.drop_eq_nil_of_le hi)]; rfl
    · have rest : whole.drop i ≠ [] := by
        intro empty
        have := congrArg List.length empty
        rw [List.length_drop, List.length_nil] at this
        omega
      rw [ite_eq_right hi, ite_eq_right rest, List.length_cons, ← List.take_add, List.drop_drop, componentLength,
        List.length_drop, ← firstNotPacked_eq whole i _ 1 (by omega) (by omega), ih]

/-- The count of the components of the exhaustive history is the count from the packed
sequence. -/
theorem length_exhaustiveHistory_of_packed {s : List Bool} {count : ℕ}
    (h : countPacked (packedBits s) (2 ^ s.length - 1) s.length s.length 0 = count) :
    (exhaustiveHistory s).length = count := by
  rw [← h, countPacked_eq]
  rfl

/-! ## The complexity -/

section Ordered

variable {α : Type*} [LinearOrder α]

/-- Each value as whether it is above the threshold. -/
def aboveThreshold (threshold : α) (xs : List α) : List Bool :=
  xs.map fun x => decide (threshold < x)

end Ordered

/-- The count of the components of the exhaustive history of the values as above the threshold
or not, times the logarithm to base 2 of the count of the values, over that count. -/
noncomputable def lempelZivComplexity (threshold : ℝ) (xs : List ℝ) : ℝ :=
  (exhaustiveHistory (aboveThreshold threshold xs)).length * Real.logb 2 xs.length / xs.length

/-- `offset`: unchanged, for the values and the threshold together. -/
theorem lempelZivComplexity_offset (threshold c : ℝ) (xs : List ℝ) :
    lempelZivComplexity (threshold + c) (xs.map (· + c)) = lempelZivComplexity threshold xs := by
  simp [lempelZivComplexity, aboveThreshold, Function.comp_def]

/-! ### Evaluation over ℚ, and between two rationals -/

theorem aboveThreshold_cast (threshold : ℚ) (xs : List ℚ) :
    aboveThreshold (threshold : ℝ) (xs.map (↑)) = aboveThreshold threshold xs := by
  simp [aboveThreshold]

/-- A count of values that is a power of 2 has a whole logarithm, and the complexity is
rational. -/
theorem lempelZivComplexity_of_pow {threshold : ℚ} {xs : List ℚ} {k count : ℕ}
    (h : xs.length = 2 ^ k)
    (components : (exhaustiveHistory (aboveThreshold threshold xs)).length = count) :
    lempelZivComplexity (threshold : ℝ) (xs.map (↑)) = (((count : ℚ) * k / 2 ^ k : ℚ) : ℝ) := by
  unfold lempelZivComplexity
  rw [aboveThreshold_cast, List.length_map, h, components]
  push_cast
  rw [Real.logb_pow, Real.logb_self_eq_one (by norm_num)]
  ring

/-- The bounds of a rational times the logarithm to base 2 of a whole number above 0. -/
def complexityBounds (q : ℚ) (n : ℕ) : ℚ × ℚ :=
  Bounds.div (Bounds.mul (Bounds.exactly q) (logBounds n)) (logBounds 2)

/-- For a count of values that is not a power of 2, the complexity is within a bound of an
expected value when its bounds are. -/
theorem lempelZivComplexity_within {threshold q d ε : ℚ} {xs : List ℚ} {n : ℕ}
    (hn : xs.length = n) (positive : 0 < n)
    (hq : ((exhaustiveHistory (aboveThreshold threshold xs)).length : ℚ) / n = q)
    (hd : d - ε ≤ (complexityBounds q n).1 ∧ (complexityBounds q n).2 ≤ d + ε) :
    |lempelZivComplexity (threshold : ℝ) (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  have form : lempelZivComplexity (threshold : ℝ) (xs.map (↑)) =
      (q : ℝ) * Real.log n / Real.log 2 := by
    unfold lempelZivComplexity
    rw [aboveThreshold_cast, List.length_map, hn, ← hq, Real.logb]
    push_cast
    ring
  rw [form]
  exact within_of_bounds
    (between_div (between_mul (between_exactly q) (between_log_nat positive)) between_log_two
      (by decide +kernel)) hd

/-! ## The level law -/

/-- `level`: unit, for the values and the threshold together. -/
theorem lempelZivComplexity_level (threshold : ℝ) (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    lempelZivComplexity (level * threshold) (xs.map (level * ·)) = lempelZivComplexity threshold xs := by
  simp [lempelZivComplexity, aboveThreshold, Function.comp_def, mul_lt_mul_iff_of_pos_left h]

end XtractSpec
