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
`approximate_entropy`, of `spectral_entropy` and of `permutation_entropy`.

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

The permutation entropy is that of the shares of the windows of a series
that each ordinal pattern has, over the logarithm of the count of the
patterns of the order. The pattern of a window is the rank of each of its
values, equal values ranked in the order of their places, and the patterns
and their shares compute over ℚ. A theorem about a record has a theorem for
the logarithm of each share and of the count of the patterns, and
`permutationEntropy_within` takes those to the bounds of the entropy. The
definition is stated for any order and delay. The library refuses an order
that is not from 2 to 8, a delay below 1, and a series too short for one
window.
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

/-!
## The permutation entropy
-/

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The count of the values of the window that come before the one at the index `i` when the
window is put in ascending order, equal values in the order of their places. -/
def stableRank (w : List α) (i : ℕ) : ℕ :=
  (w.countP fun y => decide (y < w.getD i 0)) + (w.take i).count (w.getD i 0)

/-- The ordinal pattern of the window: for each value, twice its rank less the count of the
other values, which is a whole number from that count below zero to that count above it. -/
def ordinalPattern (w : List α) : List ℤ :=
  (List.range w.length).map fun i => 2 * (stableRank w i : ℤ) - ((w.length : ℤ) - 1)

/-- The window of `order` values that starts at the index `t`, each `delay` places after the
one before. -/
def windowAt (xs : List α) (order delay t : ℕ) : List α :=
  (List.range order).map fun k => xs.getD (t + k * delay) 0

/-- The ordinal pattern of each window of the series, in the order of the windows. -/
def ordinalPatterns (order delay : ℕ) (xs : List α) : List (List ℤ) :=
  (List.range (xs.length - (order - 1) * delay)).map fun t =>
    ordinalPattern (windowAt xs order delay t)

end Ordered

/-- The share of the windows that each pattern has, the patterns in the order in which they
first occur. -/
def ordinalShares (patterns : List (List ℤ)) : List ℚ :=
  patterns.dedup.map fun pattern => (patterns.count pattern : ℚ) / patterns.length

/-- The entropy of the shares of the ordinal patterns of the windows, over the logarithm of
the count of the patterns that an order has, limited to the range from 0 to 1. -/
noncomputable def permutationEntropy (order delay : ℕ) (xs : List ℝ) : ℝ :=
  max 0 (min 1 (-((ordinalShares (ordinalPatterns order delay xs)).map fun (p : ℚ) =>
    (p : ℝ) * Real.log (p : ℝ)).sum / Real.log (order.factorial : ℝ)))

/-- The range that `src/features.json` states for the result. -/
theorem permutationEntropy_nonneg (order delay : ℕ) (xs : List ℝ) :
    0 ≤ permutationEntropy order delay xs :=
  le_max_left _ _

theorem permutationEntropy_le_one (order delay : ℕ) (xs : List ℝ) :
    permutationEntropy order delay xs ≤ 1 :=
  max_le zero_le_one (min_le_left _ _)

/-! ### Evaluation over ℚ -/

theorem stableRank_cast (w : List ℚ) (i : ℕ) :
    stableRank (w.map (↑) : List ℝ) i = stableRank w i := by
  have at_i : (w.map (↑) : List ℝ).getD i 0 = ((w.getD i 0 : ℚ) : ℝ) := by
    simpa using List.getD_map (f := ((↑) : ℚ → ℝ)) (l := w) (n := i) (d := 0)
  unfold stableRank
  rw [at_i, ← List.map_take, List.countP_map, List.count_map_of_injective _ _ Rat.cast_injective]
  congr 1
  apply List.countP_congr
  intro y _
  simp

theorem ordinalPattern_cast (w : List ℚ) :
    ordinalPattern (w.map (↑) : List ℝ) = ordinalPattern w := by
  unfold ordinalPattern
  simp only [List.length_map, stableRank_cast]

theorem windowAt_cast (xs : List ℚ) (order delay t : ℕ) :
    windowAt (xs.map (↑) : List ℝ) order delay t = (windowAt xs order delay t).map (↑) := by
  unfold windowAt
  rw [List.map_map]
  apply List.map_congr_left
  intro k _
  simpa using List.getD_map (f := ((↑) : ℚ → ℝ)) (l := xs) (n := t + k * delay) (d := 0)

theorem ordinalPatterns_cast (order delay : ℕ) (xs : List ℚ) :
    ordinalPatterns order delay (xs.map (↑) : List ℝ) = ordinalPatterns order delay xs := by
  unfold ordinalPatterns
  simp only [List.length_map, windowAt_cast, ordinalPattern_cast]

/-- The entropy is within a bound of an expected value when its bounds are, with the logarithm
of each share and of the count of the patterns between two rationals. -/
theorem permutationEntropy_within {xs fractions : List ℚ} {bounds : List (ℚ × ℚ)}
    {count : ℚ × ℚ} {order delay : ℕ} {n d ε : ℚ}
    (hs : ordinalShares (ordinalPatterns order delay xs) = fractions)
    (hn : (order.factorial : ℚ) = n)
    (h : List.Forall₂ (fun (p : ℚ) (b : ℚ × ℚ) => Between (Real.log (p : ℝ)) b) fractions bounds)
    (hc : Between (Real.log (n : ℝ)) count) (positive : 0 < count.1)
    (hd : d - ε ≤ (entropyBounds (fractions.zip bounds) count).1 ∧
      (entropyBounds (fractions.zip bounds) count).2 ≤ d + ε) :
    |permutationEntropy order delay (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  have total := between_weighted_logarithms h
  have patterns : ((order.factorial : ℕ) : ℝ) = (n : ℝ) := by
    rw [← hn]
    simp
  unfold permutationEntropy entropyBounds at *
  rw [ordinalPatterns_cast, hs, patterns]
  exact within_of_bounds (between_unit (between_div (between_neg total) hc positive)) hd

/-!
### Laws

The laws that `src/features.json` states under `invariance`. `offset` holds for every series.
`sign` and `reversal` hold for a series in which no two values are equal, at a delay of 1 or
more, which the library requires: equal values are ordered by their places, which a change of
sign and a reversal do not turn round.
-/

/-- Each value of a list is below a given one, above it or equal to it. -/
theorem countP_lt_add_countP_gt_add_count (x : ℝ) (w : List ℝ) :
    (w.countP fun y => decide (y < x)) + (w.countP fun y => decide (x < y)) + w.count x =
      w.length := by
  induction w with
  | nil => simp
  | cons y rest ih =>
    rcases lt_trichotomy y x with h | h | h
    · simp [h, not_lt.mpr h.le, h.ne]
      omega
    · subst h
      simp
      omega
    · simp [h, not_lt.mpr h.le, h.ne']
      omega

/-- With no two values equal, the rank of a value is the count of the values below it. -/
theorem stableRank_of_nodup {w : List ℝ} (h : w.Nodup) {i : ℕ} (hi : i < w.length) :
    stableRank w i = w.countP fun y => decide (y < w[i]) := by
  have at_i : w.getD i 0 = w[i] := by simp [hi]
  have absent : w[i] ∉ w.take i := by
    have whole : (w.take i ++ w.drop i).Nodup := by rwa [List.take_append_drop]
    have later : w[i] ∈ w.drop i := by
      rw [List.mem_iff_getElem]
      exact ⟨0, by simp; omega, by simp⟩
    intro earlier
    exact (List.nodup_append.mp whole).2.2 _ earlier _ later rfl
  unfold stableRank
  rw [at_i, List.count_eq_zero_of_not_mem absent, add_zero]

theorem stableRank_offset (w : List ℝ) (c : ℝ) {i : ℕ} (hi : i < w.length) :
    stableRank (w.map (· + c)) i = stableRank w i := by
  have at_i : (w.map (· + c)).getD i 0 = w.getD i 0 + c := by
    simp [hi]
  unfold stableRank
  rw [at_i, ← List.map_take, List.countP_map,
    List.count_map_of_injective _ _ (add_left_injective c)]
  congr 1
  apply List.countP_congr
  intro y _
  simp

theorem ordinalPattern_offset (w : List ℝ) (c : ℝ) :
    ordinalPattern (w.map (· + c)) = ordinalPattern w := by
  unfold ordinalPattern
  rw [List.length_map]
  apply List.map_congr_left
  intro i hi
  rw [stableRank_offset w c (List.mem_range.mp hi)]

theorem stableRank_neg {w : List ℝ} (h : w.Nodup) {i : ℕ} (hi : i < w.length) :
    stableRank (w.map (-·)) i + stableRank w i + 1 = w.length := by
  have hi' : i < (w.map (-·)).length := by simpa using hi
  have above : ((w.map (-·)).countP fun y => decide (y < (w.map (-·))[i])) =
      w.countP fun y => decide (w[i] < y) := by
    rw [List.countP_map]
    apply List.countP_congr
    intro y _
    simp
  have once : w.count w[i] = 1 := List.count_eq_one_of_mem h (List.getElem_mem hi)
  have all := countP_lt_add_countP_gt_add_count w[i] w
  rw [stableRank_of_nodup (h.map neg_injective) hi', above, stableRank_of_nodup h hi]
  omega

theorem ordinalPattern_neg {w : List ℝ} (h : w.Nodup) :
    ordinalPattern (w.map (-·)) = (ordinalPattern w).map (-·) := by
  unfold ordinalPattern
  rw [List.length_map, List.map_map]
  apply List.map_congr_left
  intro i hi
  have ranks : (stableRank (w.map (-·)) i : ℤ) + stableRank w i + 1 = w.length := by
    exact_mod_cast stableRank_neg h (List.mem_range.mp hi)
  simp only [Function.comp_apply]
  linarith

theorem stableRank_reverse {w : List ℝ} (h : w.Nodup) {i : ℕ} (hi : i < w.length) :
    stableRank w.reverse i = stableRank w (w.length - 1 - i) := by
  have hi' : i < w.reverse.length := by simpa using hi
  rw [stableRank_of_nodup (List.nodup_reverse.mpr h) hi', stableRank_of_nodup h (by omega),
    List.countP_reverse]
  simp [List.getElem_reverse]

theorem ordinalPattern_reverse {w : List ℝ} (h : w.Nodup) :
    ordinalPattern w.reverse = (ordinalPattern w).reverse := by
  apply List.ext_getElem
  · simp [ordinalPattern]
  · intro i h₁ h₂
    have hi : i < w.length := by simpa [ordinalPattern] using h₁
    simp [ordinalPattern, List.getElem_reverse, stableRank_reverse h hi]

/-- A window that lies within the series is the window of the values that a function gives. -/
theorem windowAt_map {xs : List ℝ} (f : ℝ → ℝ) {order delay t : ℕ}
    (ht : t + (order - 1) * delay < xs.length) :
    windowAt (xs.map f) order delay t = (windowAt xs order delay t).map f := by
  unfold windowAt
  rw [List.map_map]
  apply List.map_congr_left
  intro k hk
  have within : k * delay ≤ (order - 1) * delay :=
    Nat.mul_le_mul_right _ (by have := List.mem_range.mp hk; omega)
  have bound : t + k * delay < xs.length := by omega
  simp [bound]

theorem windowAt_nodup {xs : List ℝ} (h : xs.Nodup) {order delay t : ℕ} (positive : 0 < delay)
    (ht : t + (order - 1) * delay < xs.length) : (windowAt xs order delay t).Nodup := by
  unfold windowAt
  apply List.Nodup.map_on _ List.nodup_range
  intro k hk k' hk' same
  have within : k * delay ≤ (order - 1) * delay :=
    Nat.mul_le_mul_right _ (by have := List.mem_range.mp hk; omega)
  have within' : k' * delay ≤ (order - 1) * delay :=
    Nat.mul_le_mul_right _ (by have := List.mem_range.mp hk'; omega)
  have bound : t + k * delay < xs.length := by omega
  have bound' : t + k' * delay < xs.length := by omega
  rw [List.getD_eq_getElem _ _ bound, List.getD_eq_getElem _ _ bound'] at same
  have places := (List.Nodup.getElem_inj_iff h).mp same
  exact Nat.eq_of_mul_eq_mul_right positive (by omega)

/-- `offset`: unchanged. -/
theorem permutationEntropy_offset (order delay : ℕ) (xs : List ℝ) (c : ℝ) :
    permutationEntropy order delay (xs.map (· + c)) = permutationEntropy order delay xs := by
  have same : ordinalPatterns order delay (xs.map (· + c)) = ordinalPatterns order delay xs := by
    unfold ordinalPatterns
    rw [List.length_map]
    apply List.map_congr_left
    intro t ht
    rw [windowAt_map _ (Nat.add_lt_of_lt_sub (List.mem_range.mp ht)), ordinalPattern_offset]
  rw [permutationEntropy, same, permutationEntropy]

theorem ordinalShares_map {g : List ℤ → List ℤ} (hg : Function.Injective g)
    (patterns : List (List ℤ)) : ordinalShares (patterns.map g) = ordinalShares patterns := by
  unfold ordinalShares
  rw [List.dedup_map_of_injective hg, List.map_map, List.length_map]
  apply List.map_congr_left
  intro pattern _
  simp [List.count_map_of_injective _ _ hg]

theorem ordinalShares_reverse (patterns : List (List ℤ)) :
    (ordinalShares patterns.reverse).Perm (ordinalShares patterns) := by
  have same : (fun pattern => ((patterns.reverse.count pattern : ℚ) / patterns.reverse.length)) =
      fun pattern => ((patterns.count pattern : ℚ) / patterns.length) := by
    funext pattern
    simp
  unfold ordinalShares
  rw [same]
  exact ((List.reverse_perm patterns).dedup).map _

/-- `sign`: unchanged when `no_equal_values`, for a delay of 1 or more. -/
theorem permutationEntropy_neg {order delay : ℕ} {xs : List ℝ} (positive : 0 < delay)
    (h : xs.Nodup) :
    permutationEntropy order delay (xs.map (-·)) = permutationEntropy order delay xs := by
  have patterns : ordinalPatterns order delay (xs.map (-·)) =
      (ordinalPatterns order delay xs).map (List.map (-·)) := by
    unfold ordinalPatterns
    rw [List.length_map, List.map_map]
    apply List.map_congr_left
    intro t ht
    have bound := Nat.add_lt_of_lt_sub (List.mem_range.mp ht)
    simp only [Function.comp_apply]
    rw [windowAt_map _ bound, ordinalPattern_neg (windowAt_nodup h positive bound)]
  rw [permutationEntropy, patterns,
    ordinalShares_map (List.map_injective_iff.mpr neg_injective), permutationEntropy]

/-- A window of the reversed series is a window of the series, reversed. -/
theorem windowAt_reverse {xs : List ℝ} {order delay t : ℕ}
    (ht : t + (order - 1) * delay < xs.length) :
    windowAt xs.reverse order delay t =
      (windowAt xs order delay (xs.length - (order - 1) * delay - 1 - t)).reverse := by
  apply List.ext_getElem
  · simp [windowAt]
  · intro k h₁ h₂
    have hk : k < order := by simpa [windowAt] using h₁
    have within : k * delay ≤ (order - 1) * delay := Nat.mul_le_mul_right _ (by omega)
    have rest : (order - 1 - k) * delay = (order - 1) * delay - k * delay := Nat.sub_mul _ _ _
    have place : xs.length - (order - 1) * delay - 1 - t + (order - 1 - k) * delay =
        xs.length - 1 - (t + k * delay) := by omega
    have bound : t + k * delay < xs.length := by omega
    have bound' : xs.length - 1 - (t + k * delay) < xs.length := by omega
    simp [windowAt, List.getElem_reverse, place, bound, bound']

theorem ordinalPatterns_reverse {order delay : ℕ} {xs : List ℝ} (positive : 0 < delay)
    (h : xs.Nodup) :
    ordinalPatterns order delay xs.reverse =
      ((ordinalPatterns order delay xs).map List.reverse).reverse := by
  apply List.ext_getElem
  · simp [ordinalPatterns]
  · intro t h₁ h₂
    have ht : t < xs.length - (order - 1) * delay := by simpa [ordinalPatterns] using h₁
    have bound : t + (order - 1) * delay < xs.length := Nat.add_lt_of_lt_sub ht
    have bound' : xs.length - (order - 1) * delay - 1 - t + (order - 1) * delay < xs.length := by
      omega
    simp only [ordinalPatterns, List.getElem_map, List.getElem_range, List.getElem_reverse,
      List.length_map, List.length_range, List.length_reverse]
    rw [windowAt_reverse bound, ordinalPattern_reverse (windowAt_nodup h positive bound')]

/-- `reversal`: unchanged when `no_equal_values`, for a delay of 1 or more. -/
theorem permutationEntropy_reverse {order delay : ℕ} {xs : List ℝ} (positive : 0 < delay)
    (h : xs.Nodup) :
    permutationEntropy order delay xs.reverse = permutationEntropy order delay xs := by
  have shares : (ordinalShares (ordinalPatterns order delay xs.reverse)).Perm
      (ordinalShares (ordinalPatterns order delay xs)) := by
    rw [ordinalPatterns_reverse positive h, ← ordinalShares_map List.reverse_injective
      (ordinalPatterns order delay xs)]
    exact ordinalShares_reverse _
  rw [permutationEntropy, (shares.map _).sum_eq, permutationEntropy]

/-- With two equal values, a change of sign can change the patterns: the two windows of three
of `[1, 1, 2, 3]` have one pattern, and those of its opposite have two. -/
theorem ordinalPatterns_of_equal_values :
    (ordinalPatterns 3 1 [(1 : ℚ), 1, 2, 3]).dedup.length = 1 ∧
      (ordinalPatterns 3 1 [(-1 : ℚ), -1, -2, -3]).dedup.length = 2 := by
  decide +kernel

/-!
## The level law

The level of the data and of the tolerance moves both sides of each comparison of a template,
and a share of a positive value or of an ordinal pattern stays as it was.
-/

theorem templatesMatch_scale (xs : List ℝ) (tolerance : ℝ) {level : ℝ} (h : 0 < level)
    (length i j : ℕ) :
    templatesMatch (xs.map (level * ·)) (level * tolerance) length i j =
      templatesMatch xs tolerance length i j := by
  have compared : (fun a b : ℝ => decide (|level * a - level * b| ≤ level * tolerance)) =
      fun a b => decide (|a - b| ≤ tolerance) := by
    funext a b
    simp only [← mul_sub, abs_mul, abs_of_pos h, mul_le_mul_iff_of_pos_left h]
  unfold templatesMatch
  rw [← List.map_drop, ← List.map_take, ← List.map_drop, ← List.map_take, List.zipWith_map,
    compared]

theorem matchingPairs_scale (xs : List ℝ) (tolerance : ℝ) {level : ℝ} (h : 0 < level)
    (templates length : ℕ) :
    matchingPairs (xs.map (level * ·)) (level * tolerance) templates length =
      matchingPairs xs tolerance templates length := by
  unfold matchingPairs
  simp only [templatesMatch_scale xs tolerance h]

/-- `level`: unit, for the values and the tolerance together. -/
theorem sampleEntropy_level (length : ℕ) (tolerance : ℝ) (xs : List ℝ) {level : ℝ}
    (h : 0 < level) :
    sampleEntropy length (level * tolerance) (xs.map (level * ·)) =
      sampleEntropy length tolerance xs := by
  unfold sampleEntropy
  rw [List.length_map, matchingPairs_scale xs tolerance h, matchingPairs_scale xs tolerance h]

theorem matchCount_scale (xs : List ℝ) (tolerance : ℝ) {level : ℝ} (h : 0 < level)
    (templates length i : ℕ) :
    matchCount (xs.map (level * ·)) (level * tolerance) templates length i =
      matchCount xs tolerance templates length i := by
  unfold matchCount
  simp only [templatesMatch_scale xs tolerance h]

theorem meanLogMatchFraction_scale (xs : List ℝ) (tolerance : ℝ) {level : ℝ} (h : 0 < level)
    (length : ℕ) :
    meanLogMatchFraction (xs.map (level * ·)) (level * tolerance) length =
      meanLogMatchFraction xs tolerance length := by
  unfold meanLogMatchFraction
  simp only [List.length_map, matchCount_scale xs tolerance h]

/-- `level`: unit, for the values and the tolerance together. -/
theorem approximateEntropy_level (length : ℕ) (tolerance : ℝ) (xs : List ℝ) {level : ℝ}
    (h : 0 < level) :
    approximateEntropy length (level * tolerance) (xs.map (level * ·)) =
      approximateEntropy length tolerance xs := by
  unfold approximateEntropy
  rw [meanLogMatchFraction_scale xs tolerance h, meanLogMatchFraction_scale xs tolerance h]

theorem positiveShares_scale (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    positiveShares (xs.map (level * ·)) = positiveShares xs := by
  have kept : ((fun x : ℝ => decide (0 < x)) ∘ (level * ·)) = fun x => decide (0 < x) := by
    funext x
    simp only [Function.comp_apply, mul_pos_iff_of_pos_left h]
  unfold positiveShares
  rw [List.filter_map, kept, List.map_map, List.sum_map_mul_left, List.map_id']
  apply List.map_congr_left
  intro x _
  simp only [Function.comp_apply]
  exact mul_div_mul_left _ _ h.ne'

/-- `level`: unit. -/
theorem spectralEntropy_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    spectralEntropy (xs.map (level * ·)) = spectralEntropy xs := by
  unfold spectralEntropy
  rw [positiveShares_scale xs h, List.length_map]

theorem stableRank_scale (w : List ℝ) {level : ℝ} (h : 0 < level) (i : ℕ) :
    stableRank (w.map (level * ·)) i = stableRank w i := by
  have value : (w.map (level * ·)).getD i 0 = level * w.getD i 0 := by
    have mapped := List.getD_map (f := (level * ·)) (l := w) (n := i) (d := 0)
    rw [mul_zero] at mapped
    exact mapped
  unfold stableRank
  rw [value, List.countP_map, ← List.map_take,
    List.count_map_of_injective _ _ (mul_right_injective₀ h.ne')]
  congr 1
  apply List.countP_congr
  intro y _
  simp only [Function.comp_apply, decide_eq_true_eq, mul_lt_mul_iff_of_pos_left h]

theorem ordinalPattern_scale (w : List ℝ) {level : ℝ} (h : 0 < level) :
    ordinalPattern (w.map (level * ·)) = ordinalPattern w := by
  unfold ordinalPattern
  simp only [List.length_map, stableRank_scale w h]

theorem windowAt_scale (xs : List ℝ) (level : ℝ) (order delay t : ℕ) :
    windowAt (xs.map (level * ·)) order delay t = (windowAt xs order delay t).map (level * ·) := by
  unfold windowAt
  rw [List.map_map]
  apply List.map_congr_left
  intro k _
  have mapped := List.getD_map (f := (level * ·)) (l := xs) (n := t + k * delay) (d := 0)
  rw [mul_zero] at mapped
  exact mapped

/-- `level`: unit. -/
theorem permutationEntropy_level (order delay : ℕ) (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    permutationEntropy order delay (xs.map (level * ·)) = permutationEntropy order delay xs := by
  have patterns : ordinalPatterns order delay (xs.map (level * ·)) = ordinalPatterns order delay xs := by
    unfold ordinalPatterns
    simp only [List.length_map, windowAt_scale, ordinalPattern_scale _ h]
  unfold permutationEntropy
  rw [patterns]

end XtractSpec
