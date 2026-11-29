/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate

/-!
# Entropies of a series

The definition in `src/features.json` of `sample_entropy`: the opposite of
the logarithm of a quotient of two counts of pairs of templates that match.

The counts compute over ℚ, so the kernel has those of a record's series. The
entropy is then the logarithm of a rational, which a theorem about a record
places between two rationals that LeanCert proves it lies between, by
interval arithmetic that the kernel checks, and compares those with the
expected value. The definition is the feature's only where the library gives
a result, which is where both counts are above 0.

A theorem about a record is about the exact differences of the values. The
library compares each rounded difference with the tolerance, and the
generator of the records asserts that every such comparison agrees with the
exact one for the stored series.
-/

namespace XtractSpec

/-!
## The sample entropy
-/

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- Whether the templates of `length` values from the places `i` and `j`, counted from 0,
match: no value of one is further than the tolerance from the value at its place in the
other. -/
def templatesMatch (xs : List α) (tolerance : α) (length i j : ℕ) : Bool :=
  (List.zipWith (fun a b => decide (|a - b| ≤ tolerance)) ((xs.drop i).take length)
    ((xs.drop j).take length)).all id

/-- The count of the pairs of two of the first `templates` places whose templates of `length`
values match. -/
def matchingPairs (xs : List α) (tolerance : α) (templates length : ℕ) : ℕ :=
  ((List.range templates).map fun j =>
    ((List.range j).filter fun i => templatesMatch xs tolerance length i j).length).sum

end Ordered

/-- The opposite of the logarithm of the count of the pairs of templates that match at one
value more than the template length, over the count of those that match at the template
length. A template starts at each place that leaves a value after it. -/
noncomputable def sampleEntropy (length : ℕ) (tolerance : ℝ) (xs : List ℝ) : ℝ :=
  -Real.log ((matchingPairs xs tolerance (xs.length - length) (length + 1) : ℝ) /
    (matchingPairs xs tolerance (xs.length - length) length : ℝ))

/-! ### Evaluation over ℚ -/

theorem templatesMatch_cast (xs : List ℚ) (tolerance : ℚ) (length i j : ℕ) :
    templatesMatch (xs.map (↑) : List ℝ) (tolerance : ℝ) length i j =
      templatesMatch xs tolerance length i j := by
  simp only [templatesMatch, ← List.map_drop, ← List.map_take, List.zipWith_map]
  congr 2
  funext a b
  have : |(a : ℝ) - (b : ℝ)| ≤ (tolerance : ℝ) ↔ |a - b| ≤ tolerance := by
    rw [← Rat.cast_sub, ← Rat.cast_abs, Rat.cast_le]
  simp only [this]

theorem matchingPairs_cast (xs : List ℚ) (tolerance : ℚ) (templates length : ℕ) :
    matchingPairs (xs.map (↑) : List ℝ) (tolerance : ℝ) templates length =
      matchingPairs xs tolerance templates length := by
  simp only [matchingPairs, templatesMatch_cast]

/-! ### Laws -/

theorem templatesMatch_offset (xs : List ℝ) (tolerance c : ℝ) (length i j : ℕ) :
    templatesMatch (xs.map (· + c)) tolerance length i j = templatesMatch xs tolerance length i j := by
  simp only [templatesMatch, ← List.map_drop, ← List.map_take, List.zipWith_map]
  congr 2
  funext a b
  simp

theorem templatesMatch_neg (xs : List ℝ) (tolerance : ℝ) (length i j : ℕ) :
    templatesMatch (xs.map (-·)) tolerance length i j = templatesMatch xs tolerance length i j := by
  simp only [templatesMatch, ← List.map_drop, ← List.map_take, List.zipWith_map]
  congr 2
  funext a b
  have : |-a - -b| = |a - b| := by rw [← abs_neg]; congr 1; ring
  simp only [this]

/-- `offset`: unchanged. -/
theorem sampleEntropy_offset (length : ℕ) (tolerance c : ℝ) (xs : List ℝ) :
    sampleEntropy length tolerance (xs.map (· + c)) = sampleEntropy length tolerance xs := by
  simp only [sampleEntropy, matchingPairs, templatesMatch_offset, List.length_map]

/-- `sign`: unchanged. -/
theorem sampleEntropy_neg (length : ℕ) (tolerance : ℝ) (xs : List ℝ) :
    sampleEntropy length tolerance (xs.map (-·)) = sampleEntropy length tolerance xs := by
  simp only [sampleEntropy, matchingPairs, templatesMatch_neg, List.length_map]

/-! ### Range -/

/-- Templates that match at one value more match at the template length. -/
theorem templatesMatch_of_longer {xs : List ℝ} {tolerance : ℝ} {length i j : ℕ}
    (h : templatesMatch xs tolerance (length + 1) i j = true) :
    templatesMatch xs tolerance length i j = true := by
  simp only [templatesMatch, ← List.take_zipWith, List.all_eq_true] at h ⊢
  intro matched member
  apply h
  rw [← Nat.min_eq_left (Nat.le_succ length), ← List.take_take] at member
  exact List.mem_of_mem_take member

/-- No more pairs match at one value more than at the template length. -/
theorem matchingPairs_longer_le (xs : List ℝ) (tolerance : ℝ) (templates length : ℕ) :
    matchingPairs xs tolerance templates (length + 1) ≤ matchingPairs xs tolerance templates length := by
  unfold matchingPairs
  apply List.sum_le_sum
  intro j _
  exact (List.monotone_filter_right _ fun i h => templatesMatch_of_longer h).length_le

/-- The range that `src/features.json` states for the result. -/
theorem sampleEntropy_nonneg (length : ℕ) (tolerance : ℝ) (xs : List ℝ) :
    0 ≤ sampleEntropy length tolerance xs := by
  unfold sampleEntropy
  rw [neg_nonneg]
  apply Real.log_nonpos (by positivity)
  apply div_le_one_of_le₀ _ (Nat.cast_nonneg _)
  exact_mod_cast matchingPairs_longer_le xs tolerance _ length

/-! ### A value between two rationals -/

/-- The entropy is within a bound of an expected value when two rationals that have the
opposite of the logarithm of the quotient of the two counts between them are. -/
theorem sampleEntropy_within {xs : List ℚ} {tolerance q d ε lo hi : ℚ} {length longer shorter : ℕ}
    (hl : matchingPairs xs tolerance (xs.length - length) (length + 1) = longer)
    (hs : matchingPairs xs tolerance (xs.length - length) length = shorter)
    (hq : (longer : ℚ) / shorter = q)
    (lower : (lo : ℝ) ≤ -Real.log (q : ℝ)) (upper : -Real.log (q : ℝ) ≤ (hi : ℝ))
    (hd : d - ε ≤ lo ∧ hi ≤ d + ε) :
    |sampleEntropy length (tolerance : ℝ) (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  have quotient : ((longer : ℝ) / (shorter : ℝ)) = (q : ℝ) := by
    rw [← hq]
    push_cast
    rfl
  unfold sampleEntropy
  rw [matchingPairs_cast, matchingPairs_cast, List.length_map, hl, hs, quotient]
  exact within_of_between lower upper hd

end XtractSpec
