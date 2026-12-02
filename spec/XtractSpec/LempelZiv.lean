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

The history computes, so the kernel counts the components of a record's
series. Where the count of the values is a power of 2 the logarithm is a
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
theorem lempelZivComplexity_of_pow {threshold : ℚ} {xs : List ℚ} {k : ℕ} (h : xs.length = 2 ^ k) :
    lempelZivComplexity (threshold : ℝ) (xs.map (↑)) =
      ((((exhaustiveHistory (aboveThreshold threshold xs)).length : ℚ) * k / 2 ^ k : ℚ) : ℝ) := by
  unfold lempelZivComplexity
  rw [aboveThreshold_cast, List.length_map, h]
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
