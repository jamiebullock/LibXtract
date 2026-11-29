/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Interval

/-!
# Entropies

The definitions in `src/features.json` of `sample_entropy`, of
`approximate_entropy` and of `spectral_entropy`.

The first two count the templates of a series that match: two runs of values
match when no value of one is further than a tolerance from the value at its
place in the other. The counts compute over ℚ, so the kernel has those of a
record's series. The sample entropy is then the logarithm of a rational,
which a theorem about a record places between two rationals that LeanCert
proves it lies between, by interval arithmetic that the kernel checks, and
compares those with the expected value. Its definition is the feature's only
where the library gives a result, which is where both counts are above 0.

The approximate entropy is a difference of two means of logarithms of
rationals. A theorem about a record has a theorem for the logarithm of each
fraction, which LeanCert places between two rationals, and
`approximateEntropy_within` takes those to the bounds of the difference
with the arithmetic of `Interval.lean`, which the kernel computes.

A theorem about a record of those two is about the exact differences of the
values. The library compares each rounded difference with the tolerance, and
the generator of the records asserts that every such comparison agrees with
the exact one for the stored series.

The spectral entropy is that of the shares of the coefficients of a spectrum
that are above 0, over the logarithm of the count of the coefficients. The
shares compute over ℚ. A theorem about a record has a theorem for the
logarithm of each share and of the count, and `spectralEntropy_within`
takes those to the bounds of the entropy. The definition is the feature's
only where the library gives a result, which is for two coefficients or
more of which one is above 0.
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

/-!
## The approximate entropy
-/

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The count of the first `templates` places whose template of `length` values matches the
one from the place `i`, which is one of them. -/
def matchCount (xs : List α) (tolerance : α) (templates length i : ℕ) : ℕ :=
  ((List.range templates).filter fun j => templatesMatch xs tolerance length i j).length

end Ordered

/-- The mean, over the templates of `length` values, of the logarithm of the fraction of the
templates that match each. -/
noncomputable def meanLogMatchFraction (xs : List ℝ) (tolerance : ℝ) (length : ℕ) : ℝ :=
  ((List.range (xs.length - length + 1)).map fun (i : ℕ) =>
      Real.log ((matchCount xs tolerance (xs.length - length + 1) length i : ℝ) /
        ((xs.length - length + 1 : ℕ) : ℝ))).sum /
    ((xs.length - length + 1 : ℕ) : ℝ)

/-- The mean logarithm of the fraction of matching templates at the template length, less
that at one value more. -/
noncomputable def approximateEntropy (length : ℕ) (tolerance : ℝ) (xs : List ℝ) : ℝ :=
  meanLogMatchFraction xs tolerance length - meanLogMatchFraction xs tolerance (length + 1)

/-! ### Evaluation over ℚ -/

theorem matchCount_cast (xs : List ℚ) (tolerance : ℚ) (templates length i : ℕ) :
    matchCount (xs.map (↑) : List ℝ) (tolerance : ℝ) templates length i =
      matchCount xs tolerance templates length i := by
  simp only [matchCount, templatesMatch_cast]

/-! ### Laws -/

/-- `offset`: unchanged. -/
theorem approximateEntropy_offset (length : ℕ) (tolerance c : ℝ) (xs : List ℝ) :
    approximateEntropy length tolerance (xs.map (· + c)) = approximateEntropy length tolerance xs := by
  simp only [approximateEntropy, meanLogMatchFraction, matchCount, templatesMatch_offset,
    List.length_map]

/-- `sign`: unchanged. -/
theorem approximateEntropy_neg (length : ℕ) (tolerance : ℝ) (xs : List ℝ) :
    approximateEntropy length tolerance (xs.map (-·)) = approximateEntropy length tolerance xs := by
  simp only [approximateEntropy, meanLogMatchFraction, matchCount, templatesMatch_neg,
    List.length_map]

/-- A template of the reversed series is a template of the series, reversed. -/
theorem take_drop_reverse {xs : List ℝ} {length i : ℕ} (h : i + length ≤ xs.length) :
    (xs.reverse.drop i).take length =
      ((xs.drop (xs.length - length - i)).take length).reverse := by
  rw [List.drop_reverse, List.take_reverse, List.length_take, List.drop_take]
  have least : min (xs.length - i) xs.length = xs.length - i := by omega
  have start : xs.length - i - length = xs.length - length - i := by omega
  have count : xs.length - i - (xs.length - length - i) = length := by omega
  rw [least, start, count]

/-- Two templates of the reversed series match when the two of the series that they are the
reverses of match. -/
theorem templatesMatch_reverse {xs : List ℝ} {tolerance : ℝ} {length i j : ℕ}
    (hi : i + length ≤ xs.length) (hj : j + length ≤ xs.length) :
    templatesMatch xs.reverse tolerance length i j =
      templatesMatch xs tolerance length (xs.length - length - i) (xs.length - length - j) := by
  unfold templatesMatch
  rw [take_drop_reverse hi, take_drop_reverse hj, ← List.reverse_zipWith, List.all_reverse]
  simp only [List.length_take, List.length_drop]
  omega

/-- The count for a template of the reversed series is the count for the template of the
series that it is the reverse of. -/
theorem matchCount_reverse {xs : List ℝ} {tolerance : ℝ} {length i : ℕ} (hl : length ≤ xs.length)
    (hi : i < xs.length - length + 1) :
    matchCount xs.reverse tolerance (xs.length - length + 1) length i =
      matchCount xs tolerance (xs.length - length + 1) length (xs.length - length + 1 - 1 - i) := by
  unfold matchCount
  rw [← List.countP_eq_length_filter, ← List.countP_eq_length_filter,
    ← countP_range_reflect (fun j => templatesMatch xs tolerance length _ j)]
  apply List.countP_congr
  intro j hj
  have hj : j < xs.length - length + 1 := List.mem_range.mp hj
  rw [templatesMatch_reverse (by omega) (by omega)]
  have first : xs.length - length - i = xs.length - length + 1 - 1 - i := by omega
  have second : xs.length - length - j = xs.length - length + 1 - 1 - j := by omega
  rw [first, second]

theorem meanLogMatchFraction_reverse {xs : List ℝ} {tolerance : ℝ} {length : ℕ}
    (hl : length ≤ xs.length) :
    meanLogMatchFraction xs.reverse tolerance length = meanLogMatchFraction xs tolerance length := by
  unfold meanLogMatchFraction
  simp only [List.length_reverse]
  congr 1
  rw [← sum_range_reflect (fun i => Real.log
    ((matchCount xs tolerance (xs.length - length + 1) length i : ℝ) /
      ((xs.length - length + 1 : ℕ) : ℝ)))]
  congr 1
  apply List.map_congr_left
  intro i hi
  rw [matchCount_reverse hl (List.mem_range.mp hi)]

/-- `reversal`: unchanged, for a series of more values than the template length. -/
theorem approximateEntropy_reverse {length : ℕ} {tolerance : ℝ} {xs : List ℝ}
    (h : length < xs.length) :
    approximateEntropy length tolerance xs.reverse = approximateEntropy length tolerance xs := by
  unfold approximateEntropy
  rw [meanLogMatchFraction_reverse (by omega), meanLogMatchFraction_reverse (by omega)]

/-! ### The bounds of the entropy -/

/-- The bounds of the mean of numbers from the bounds of each. -/
def meanBounds (bounds : List (ℚ × ℚ)) : ℚ × ℚ :=
  Bounds.mul (Bounds.exactly (1 / (bounds.length : ℚ))) (Bounds.sum bounds)

/-- The mean logarithm of the fractions of matching templates is between the bounds of the mean
of the logarithms of those fractions, each between two rationals. -/
theorem meanLogMatchFraction_between {xs : List ℚ} {tolerance : ℚ} {length : ℕ}
    {fractions : List ℚ} {bounds : List (ℚ × ℚ)}
    (hf : (List.range (xs.length - length + 1)).map (fun (i : ℕ) =>
      (matchCount xs tolerance (xs.length - length + 1) length i : ℚ) /
        ((xs.length - length + 1 : ℕ) : ℚ)) = fractions)
    (h : List.Forall₂ (fun (q : ℚ) (b : ℚ × ℚ) => Between (Real.log (q : ℝ)) b) fractions bounds) :
    Between (meanLogMatchFraction (xs.map (↑)) (tolerance : ℝ) length) (meanBounds bounds) := by
  have count : bounds.length = xs.length - length + 1 := by
    rw [← h.length_eq, ← hf]
    simp
  have logarithms : ((List.range (xs.length - length + 1)).map fun (i : ℕ) =>
      Real.log ((matchCount (xs.map (↑) : List ℝ) (tolerance : ℝ) (xs.length - length + 1) length i : ℝ) /
        ((xs.length - length + 1 : ℕ) : ℝ))) = fractions.map fun (q : ℚ) => Real.log (q : ℝ) := by
    rw [← hf, List.map_map]
    apply List.map_congr_left
    intro i _
    simp only [Function.comp_apply, matchCount_cast]
    push_cast
    rfl
  unfold meanLogMatchFraction meanBounds
  rw [List.length_map, logarithms, div_eq_inv_mul, count]
  have inverse : (((xs.length - length + 1 : ℕ) : ℝ))⁻¹ =
      ((1 / ((xs.length - length + 1 : ℕ) : ℚ) : ℚ) : ℝ) := by
    push_cast
    ring
  rw [inverse]
  apply between_mul (between_exactly _)
  apply between_sum
  rw [List.forall₂_map_left_iff]
  exact h

/-- The entropy is within a bound of an expected value when the bounds of the difference of
the two means are. -/
theorem approximateEntropy_within {xs : List ℚ} {tolerance d ε : ℚ} {length : ℕ}
    {shorter longer : List ℚ} {shorterBounds longerBounds : List (ℚ × ℚ)}
    (hs : (List.range (xs.length - length + 1)).map (fun (i : ℕ) =>
      (matchCount xs tolerance (xs.length - length + 1) length i : ℚ) /
        ((xs.length - length + 1 : ℕ) : ℚ)) = shorter)
    (hl : (List.range (xs.length - (length + 1) + 1)).map (fun (i : ℕ) =>
      (matchCount xs tolerance (xs.length - (length + 1) + 1) (length + 1) i : ℚ) /
        ((xs.length - (length + 1) + 1 : ℕ) : ℚ)) = longer)
    (bs : List.Forall₂ (fun (q : ℚ) (b : ℚ × ℚ) => Between (Real.log (q : ℝ)) b) shorter
      shorterBounds)
    (bl : List.Forall₂ (fun (q : ℚ) (b : ℚ × ℚ) => Between (Real.log (q : ℝ)) b) longer
      longerBounds)
    (hd : d - ε ≤ (Bounds.sub (meanBounds shorterBounds) (meanBounds longerBounds)).1 ∧
      (Bounds.sub (meanBounds shorterBounds) (meanBounds longerBounds)).2 ≤ d + ε) :
    |approximateEntropy length (tolerance : ℝ) (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) :=
  within_of_bounds
    (between_sub (meanLogMatchFraction_between hs bs) (meanLogMatchFraction_between hl bl)) hd

/-!
## The spectral entropy
-/

/-- The share of the whole that each coefficient above 0 has. -/
def positiveShares {α : Type*} [Field α] [LinearOrder α] (xs : List α) : List α :=
  (xs.filter fun x => 0 < x).map fun x => x / (xs.filter fun x => 0 < x).sum

/-- The entropy of the shares of the coefficients above 0, over the logarithm of the count of
the coefficients, limited to the range from 0 to 1. -/
noncomputable def spectralEntropy (xs : List ℝ) : ℝ :=
  max 0 (min 1 (-((positiveShares xs).map fun p => p * Real.log p).sum / Real.log xs.length))

/-- The range that `src/features.json` states for the result. -/
theorem spectralEntropy_nonneg (xs : List ℝ) : 0 ≤ spectralEntropy xs :=
  le_max_left _ _

theorem spectralEntropy_le_one (xs : List ℝ) : spectralEntropy xs ≤ 1 :=
  max_le zero_le_one (min_le_left _ _)

/-! ### Evaluation over ℚ -/

theorem positiveShares_cast (xs : List ℚ) :
    positiveShares (xs.map (↑) : List ℝ) = (positiveShares xs).map (↑) := by
  have filtered : (xs.map (↑) : List ℝ).filter (fun x => 0 < x) =
      (xs.filter fun x => 0 < x).map (↑) := by
    rw [List.filter_map]
    congr 1
    apply List.filter_congr
    intro x _
    simp
  simp only [positiveShares, filtered, List.map_map, ← Rat.cast_list_sum]
  apply List.map_congr_left
  intro x _
  simp

/-! ### The bounds of the entropy -/

/-- The bounds of the entropy from each share with the bounds of its logarithm, and the bounds
of the logarithm of the count. -/
def entropyBounds (terms : List (ℚ × (ℚ × ℚ))) (count : ℚ × ℚ) : ℚ × ℚ :=
  Bounds.unit (Bounds.div
    (Bounds.neg (Bounds.sum (terms.map fun t => Bounds.mul (Bounds.exactly t.1) t.2))) count)

/-- The sum of each share times its logarithm is between the sum of the bounds of those
products. -/
theorem between_weighted_logarithms {fractions : List ℚ} {bounds : List (ℚ × ℚ)}
    (h : List.Forall₂ (fun (p : ℚ) (b : ℚ × ℚ) => Between (Real.log (p : ℝ)) b) fractions bounds) :
    Between ((fractions.map fun (p : ℚ) => (p : ℝ) * Real.log (p : ℝ)).sum)
      (Bounds.sum ((fractions.zip bounds).map fun t => Bounds.mul (Bounds.exactly t.1) t.2)) := by
  induction h with
  | nil => simp [Between, Bounds.sum]
  | cons head _ ih => exact between_add (between_mul (between_exactly _) head) ih

/-- The entropy is within a bound of an expected value when its bounds are, with the logarithm
of each share and of the count between two rationals. -/
theorem spectralEntropy_within {xs fractions : List ℚ} {bounds : List (ℚ × ℚ)} {count : ℚ × ℚ}
    {n d ε : ℚ} (hs : positiveShares xs = fractions) (hn : (xs.length : ℚ) = n)
    (h : List.Forall₂ (fun (p : ℚ) (b : ℚ × ℚ) => Between (Real.log (p : ℝ)) b) fractions bounds)
    (hc : Between (Real.log (n : ℝ)) count) (positive : 0 < count.1)
    (hd : d - ε ≤ (entropyBounds (fractions.zip bounds) count).1 ∧
      (entropyBounds (fractions.zip bounds) count).2 ≤ d + ε) :
    |spectralEntropy (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  have total := between_weighted_logarithms h
  have length : ((xs.map (↑) : List ℝ).length : ℝ) = (n : ℝ) := by
    rw [List.length_map, ← hn]
    simp
  unfold spectralEntropy entropyBounds at *
  rw [positiveShares_cast, hs, List.map_map, length]
  exact within_of_bounds (between_unit (between_div (between_neg total) hc positive)) hd

end XtractSpec
