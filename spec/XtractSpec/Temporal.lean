/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Interval
import XtractSpec.Statistics

/-!
# The shape of a series over time

The definitions in `src/features.json` of `temporal_centroid`, `max_position`,
`min_position`, `peak_asymmetry`, `time_reversal_asymmetry`, `attack_time`,
`decay_time`, `peak` and `decay_rate`. The data is a series in the order of
time, and the position of a value is its index, from 0. A definition without a comparison
is stated over any field: over ℝ it is the specification, and over ℚ it
computes, which gives its value at a series of doubles exactly. The index of
an extreme is found without a search: it is the index of a value that no
value passes and that every value before it falls short of, and comparing is
what the kernel checks on a series of rationals.

A definition is the feature's only where the feature gives a result. Lean's
division by zero is zero, so `temporalCentroid` of values that sum to zero,
or of one value, is zero here. The library gives no result when the values
sum to zero, and refuses fewer than two values. `maxPosition` and
`minPosition` of one value are zero here, and the library refuses fewer than
two values. `peakAsymmetry` is zero here when the largest value and every
value before it are zero, where the library gives no result.
`timeReversalAsymmetry` is zero here at a lag of zero or of the count of the
values or more, and the library refuses such a lag. `attackTime` and
`decayTime` are defined here for any largest value and any sample rate, and
the library gives no result when the largest value is zero. `peak`
is zero here where the last value is not a peak, and the library gives no
result there. The library refuses a value below zero for `temporal_centroid`,
`peak_asymmetry`, `attack_time`, `decay_time` and `decay_rate`.

`decay_rate` is the slope of a line of least squares through logarithms: of
each value from the first of the largest on that is above a fraction of the
largest, against its time. The slope is a sum of those logarithms with
rational weights, which `decayRate_eq_weighted` proves, and the weights
compute over ℚ. A theorem about a record has a theorem for each logarithm,
which the kernel places between two rationals by the bounds of
`LogarithmBounds.lean`, and `decayRate_within` takes those to the bounds of
the sum with the arithmetic of `Interval.lean`. `decayRate` is zero here for
fewer than two such values, and the library gives no result then, or when
the largest value is zero. A theorem about a record is about the
exact fraction of the largest value. The library compares each value with
that product rounded, and the generator of the records asserts that no value
of a stored series is within two roundings of it.
-/

namespace XtractSpec

section Field

variable {α : Type*} [Field α]

/-- The sum of the products of each value and its index, where the first value has the index
`start`. -/
def indexMoment : ℕ → List α → α
  | _, [] => 0
  | start, x :: rest => (start : α) * x + indexMoment (start + 1) rest

/-- The sum of the products of each value and its index, over the sum of the values times the
last index. -/
def temporalCentroid (xs : List α) : α :=
  indexMoment 0 xs / (((xs.length : α) - 1) * xs.sum)

/-- The sum of the squares of the values from index `k` on, over the sum of the squares of the
values up to index `k`. The value at index `k` is in both sums. -/
def sidesRatio (k : ℕ) (xs : List α) : α :=
  ((xs.drop k).map fun x => x ^ 2).sum / ((xs.take (k + 1)).map fun x => x ^ 2).sum

/-- The sum, over each value `b` and the value `a` that is `lag` places before it, of
`b ^ 2 * a - b * a ^ 2`, over the count of those pairs. -/
def timeReversalAsymmetry (xs : List α) (lag : ℕ) : α :=
  ((xs.zip (xs.drop lag)).map fun pair => pair.2 ^ 2 * pair.1 - pair.2 * pair.1 ^ 2).sum /
    ((xs.length : α) - lag)

end Field

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The index of the first value that no value is above. -/
def firstMaxIndex (xs : List α) : ℕ :=
  xs.findIdx fun x => xs.all fun y => decide (y ≤ x)

/-- The index of the first value that no value is below. -/
def firstMinIndex (xs : List α) : ℕ :=
  xs.findIdx fun x => xs.all fun y => decide (x ≤ y)

/-- The index of the first of the largest values over the last index. -/
def maxPosition (xs : List α) : α :=
  (firstMaxIndex xs : α) / ((xs.length : α) - 1)

/-- The index of the first of the smallest values over the last index. -/
def minPosition (xs : List α) : α :=
  (firstMinIndex xs : α) / ((xs.length : α) - 1)

/-- The sum of the squares of the values from the first of the largest on, over the sum of the
squares of the values up to it. That value is in both sums. -/
def peakAsymmetry (xs : List α) : α :=
  sidesRatio (firstMaxIndex xs) xs

/-- The largest value: the first value that no value is above. -/
def largest (xs : List α) : α :=
  xs.getD (firstMaxIndex xs) 0

/-- The count of the values from the first that is at least the fraction `start` of the largest,
up to the first of them that is at least the fraction `stop` of the largest, over the sample
rate given, `rate`. -/
def attackTime (xs : List α) (rate start stop : α) : α :=
  (((xs.drop (xs.findIdx fun x => decide (start * largest xs ≤ x))).findIdx fun x =>
    decide (stop * largest xs ≤ x) : ℕ) : α) / rate

/-- The count of the values from the first of the largest up to the first of them that is at
most the fraction `threshold` of the largest, or up to the last value when none is, over the
sample rate given, `rate`. -/
def decayTime (xs : List α) (rate threshold : α) : α :=
  ((min ((xs.drop (firstMaxIndex xs)).findIdx fun x => decide (x ≤ threshold * largest xs))
    ((xs.drop (firstMaxIndex xs)).length - 1) : ℕ) : α) / rate

/-- The last value when no value is above it and it is at least the mean of the values and the
threshold, and zero when it is not. -/
def peak (xs : List α) (threshold : α) : α :=
  if xs.getLastD 0 = highestValue xs ∧ mean xs + threshold ≤ xs.getLastD 0 then xs.getLastD 0
  else 0

end Ordered

/-- The first value that stands in the relation `r` to every value is at index `k` when the
value there does and no value before it does. -/
theorem findIdx_all_eq {β : Type*} (r : β → β → Prop) [DecidableRel r] {xs : List β} {k : ℕ}
    {q : β} (hk : xs[k]? = some q) (hall : ∀ y ∈ xs, r q y) (hbefore : ∀ x ∈ xs.take k, ¬r x q) :
    (xs.findIdx fun x => xs.all fun y => decide (r x y)) = k := by
  obtain ⟨hlt, hget⟩ := List.getElem?_eq_some_iff.mp hk
  rw [List.findIdx_eq hlt]
  constructor
  · rw [hget, List.all_eq_true]
    intro y hy
    exact decide_eq_true (hall y hy)
  · intro j hj
    have hmem : xs[j] ∈ xs.take k := List.mem_take_iff_getElem.mpr ⟨j, by omega, rfl⟩
    rw [Bool.eq_false_iff]
    intro h
    have hq : q ∈ xs := List.mem_of_getElem? hk
    exact hbefore _ hmem (of_decide_eq_true (List.all_eq_true.mp h q hq))

/-! ## Evaluation over ℚ -/

theorem indexMoment_cast (xs : List ℚ) :
    ∀ start : ℕ, indexMoment start (xs.map (↑) : List ℝ) = ((indexMoment start xs : ℚ) : ℝ) := by
  induction xs with
  | nil => intro start; simp [indexMoment]
  | cons x rest ih =>
    intro start
    simp only [List.map_cons, indexMoment, ih (start + 1)]
    push_cast
    rfl

theorem temporalCentroid_cast (xs : List ℚ) :
    temporalCentroid (xs.map (↑) : List ℝ) = ((temporalCentroid xs : ℚ) : ℝ) := by
  simp [temporalCentroid, indexMoment_cast]

theorem firstMaxIndex_eq_of_rat {qs : List ℚ} {k : ℕ} {q : ℚ} (hk : qs[k]? = some q)
    (hub : ∀ y ∈ qs, y ≤ q) (hfirst : ∀ y ∈ qs.take k, y < q) :
    firstMaxIndex (qs.map (↑) : List ℝ) = k := by
  apply findIdx_all_eq (fun x y : ℝ => y ≤ x) (q := (q : ℝ)) (by simp [hk])
  · intro y hy
    obtain ⟨r, hr, rfl⟩ := List.mem_map.mp hy
    exact_mod_cast hub r hr
  · intro x hx
    rw [← List.map_take] at hx
    obtain ⟨r, hr, rfl⟩ := List.mem_map.mp hx
    exact not_le.mpr (by exact_mod_cast hfirst r hr)

theorem firstMinIndex_eq_of_rat {qs : List ℚ} {k : ℕ} {q : ℚ} (hk : qs[k]? = some q)
    (hlb : ∀ y ∈ qs, q ≤ y) (hfirst : ∀ y ∈ qs.take k, q < y) :
    firstMinIndex (qs.map (↑) : List ℝ) = k := by
  apply findIdx_all_eq (fun x y : ℝ => x ≤ y) (q := (q : ℝ)) (by simp [hk])
  · intro y hy
    obtain ⟨r, hr, rfl⟩ := List.mem_map.mp hy
    exact_mod_cast hlb r hr
  · intro x hx
    rw [← List.map_take] at hx
    obtain ⟨r, hr, rfl⟩ := List.mem_map.mp hx
    exact not_le.mpr (by exact_mod_cast hfirst r hr)

/-- The position of the maximum is that of the value at index `k` when no value is above it and
every value before it is below it. -/
theorem maxPosition_eq_of_rat {qs : List ℚ} {k : ℕ} {q : ℚ} (hk : qs[k]? = some q)
    (hub : ∀ y ∈ qs, y ≤ q) (hfirst : ∀ y ∈ qs.take k, y < q) :
    maxPosition (qs.map (↑) : List ℝ) = (((k : ℚ) / ((qs.length : ℚ) - 1) : ℚ) : ℝ) := by
  unfold maxPosition
  rw [firstMaxIndex_eq_of_rat hk hub hfirst]
  simp

/-- The position of the minimum is that of the value at index `k` when no value is below it and
every value before it is above it. -/
theorem minPosition_eq_of_rat {qs : List ℚ} {k : ℕ} {q : ℚ} (hk : qs[k]? = some q)
    (hlb : ∀ y ∈ qs, q ≤ y) (hfirst : ∀ y ∈ qs.take k, q < y) :
    minPosition (qs.map (↑) : List ℝ) = (((k : ℚ) / ((qs.length : ℚ) - 1) : ℚ) : ℝ) := by
  unfold minPosition
  rw [firstMinIndex_eq_of_rat hk hlb hfirst]
  simp

theorem sidesRatio_cast (k : ℕ) (xs : List ℚ) :
    sidesRatio k (xs.map (↑) : List ℝ) = ((sidesRatio k xs : ℚ) : ℝ) := by
  unfold sidesRatio
  rw [← List.map_drop, ← List.map_take]
  simp [List.map_map, Function.comp_def]

/-- The peak is the value at index `k` when no value is above it and every value before it is
below it. -/
theorem peakAsymmetry_eq_of_rat {qs : List ℚ} {k : ℕ} {q : ℚ} (hk : qs[k]? = some q)
    (hub : ∀ y ∈ qs, y ≤ q) (hfirst : ∀ y ∈ qs.take k, y < q) :
    peakAsymmetry (qs.map (↑) : List ℝ) = ((sidesRatio k qs : ℚ) : ℝ) := by
  unfold peakAsymmetry
  rw [firstMaxIndex_eq_of_rat hk hub hfirst]
  exact sidesRatio_cast k qs

theorem timeReversalAsymmetry_cast (xs : List ℚ) (lag : ℕ) :
    timeReversalAsymmetry (xs.map (↑) : List ℝ) lag = ((timeReversalAsymmetry xs lag : ℚ) : ℝ) := by
  unfold timeReversalAsymmetry
  rw [← List.map_drop, List.zip_map]
  simp [List.map_map, Function.comp_def]

theorem firstMaxIndex_cast (qs : List ℚ) : firstMaxIndex (qs.map (↑) : List ℝ) = firstMaxIndex qs := by
  simp [firstMaxIndex, List.findIdx_map, List.all_map, Function.comp_def]

theorem largest_cast (qs : List ℚ) : largest (qs.map (↑) : List ℝ) = ((largest qs : ℚ) : ℝ) := by
  unfold largest
  rw [firstMaxIndex_cast]
  by_cases h : firstMaxIndex qs < qs.length
  · simp [List.getD_eq_getElem?_getD, h]
  · simp [List.getD_eq_getElem?_getD, Nat.le_of_not_lt h]

theorem attackTime_cast (qs : List ℚ) (rate start stop : ℚ) :
    attackTime (qs.map (↑) : List ℝ) (rate : ℝ) (start : ℝ) (stop : ℝ) =
      ((attackTime qs rate start stop : ℚ) : ℝ) := by
  have reaches : ∀ fraction x : ℚ,
      decide ((fraction : ℝ) * ((largest qs : ℚ) : ℝ) ≤ (x : ℝ)) = decide (fraction * largest qs ≤ x) := by
    intro fraction x
    congr 1
    exact propext (by exact_mod_cast Iff.rfl)
  unfold attackTime
  rw [largest_cast, List.findIdx_map, ← List.map_drop, List.findIdx_map]
  simp only [Function.comp_def, reaches]
  push_cast
  rfl

theorem decayTime_cast (qs : List ℚ) (rate threshold : ℚ) :
    decayTime (qs.map (↑) : List ℝ) (rate : ℝ) (threshold : ℝ) =
      ((decayTime qs rate threshold : ℚ) : ℝ) := by
  have falls : ∀ x : ℚ,
      decide ((x : ℝ) ≤ (threshold : ℝ) * ((largest qs : ℚ) : ℝ)) = decide (x ≤ threshold * largest qs) := by
    intro x
    congr 1
    exact propext (by exact_mod_cast Iff.rfl)
  unfold decayTime
  rw [largest_cast, firstMaxIndex_cast, ← List.map_drop, List.findIdx_map, List.length_map]
  simp only [Function.comp_def, falls]
  push_cast
  rfl

/-- The last value is the peak when no value is above it and it is at least the mean and the
threshold, which are comparisons of rationals. -/
theorem peak_eq_of_rat {qs : List ℚ} {threshold q : ℚ} (hlast : qs.getLast? = some q)
    (hub : ∀ y ∈ qs, y ≤ q) (hmean : mean qs + threshold ≤ q) :
    peak (qs.map (↑) : List ℝ) (threshold : ℝ) = (q : ℝ) := by
  have last : (qs.map (↑) : List ℝ).getLastD 0 = (q : ℝ) := by
    rw [List.getLastD_eq_getLast?, List.getLast?_map, hlast]
    rfl
  have above : ((mean qs : ℚ) : ℝ) + (threshold : ℝ) ≤ (q : ℝ) := by exact_mod_cast hmean
  unfold peak
  rw [last, highestValue_eq_of_rat (List.mem_of_getLast? hlast) hub, mean_cast]
  simp only [above, and_self, ↓reduceIte]

/-!
## Invariance

The laws that `invariance` states for `time_reversal_asymmetry` in
`src/features.json`.
-/

/-- The pairs of a reversed list are those of the list, each the other way round, in the
reverse order. -/
theorem zip_drop_reverse {β : Type*} (xs : List β) (lag : ℕ) :
    xs.reverse.zip (xs.reverse.drop lag) = ((xs.zip (xs.drop lag)).map Prod.swap).reverse := by
  apply List.ext_getElem
  · simp
  · intro i h₁ h₂
    simp only [List.length_zip, List.length_reverse, List.length_drop, List.length_map] at h₁ h₂
    simp only [List.getElem_zip, List.getElem_reverse, List.getElem_drop, List.getElem_map,
      Prod.swap_prod_mk, List.length_zip, List.length_drop, List.length_map]
    congr 2 <;> omega

/-- `sign`: negated. -/
theorem timeReversalAsymmetry_neg (xs : List ℝ) (lag : ℕ) :
    timeReversalAsymmetry (xs.map (-·)) lag = -timeReversalAsymmetry xs lag := by
  unfold timeReversalAsymmetry
  rw [← List.map_drop, List.zip_map, List.map_map, List.length_map, ← neg_div, ← sum_map_neg,
    List.map_map]
  congr 2
  apply List.map_congr_left
  intro pair _
  simp only [Function.comp_apply, Prod.map_snd, Prod.map_fst]
  ring

/-- `reversal`: negated. -/
theorem timeReversalAsymmetry_reverse (xs : List ℝ) (lag : ℕ) :
    timeReversalAsymmetry xs.reverse lag = -timeReversalAsymmetry xs lag := by
  unfold timeReversalAsymmetry
  rw [zip_drop_reverse, List.map_reverse, List.sum_reverse, List.map_map, List.length_reverse,
    ← neg_div, ← sum_map_neg, List.map_map]
  congr 2
  apply List.map_congr_left
  intro pair _
  simp only [Function.comp_apply, Prod.fst_swap, Prod.snd_swap]
  ring

/-!
## The decay rate
-/

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The values from the first of the largest on that are above the fraction `threshold` of the
largest, each with its time: its place over the sample rate. -/
def decayPoints (xs : List α) (rate threshold : α) : List (α × α) :=
  ((xs.zipIdx.drop (firstMaxIndex xs)).filter fun p => decide (threshold * largest xs < p.1)).map
    fun p => ((p.2 : α) / rate, p.1)

/-- Each of those values with its weight in the slope: its time less the mean time, over the
sum of the squares of those differences. -/
def decayWeights (xs : List α) (rate threshold : α) : List (α × α) :=
  (decayPoints xs rate threshold).map fun p =>
    ((p.1 - ((decayPoints xs rate threshold).map Prod.fst).sum /
          ((decayPoints xs rate threshold).length : α)) /
        ((decayPoints xs rate threshold).map fun q =>
          (q.1 - ((decayPoints xs rate threshold).map Prod.fst).sum /
            ((decayPoints xs rate threshold).length : α)) ^ 2).sum,
      p.2)

end Ordered

/-- The slope of the line of least squares through the logarithm of each of those values
against its time: the sum of the products of the differences of the times and of the
logarithms from their means, over the sum of the squares of the differences of the times. -/
noncomputable def decayRate (xs : List ℝ) (rate threshold : ℝ) : ℝ :=
  ((decayPoints xs rate threshold).map fun p =>
      (p.1 - ((decayPoints xs rate threshold).map Prod.fst).sum /
          ((decayPoints xs rate threshold).length : ℝ)) *
        (Real.log p.2 - ((decayPoints xs rate threshold).map fun q => Real.log q.2).sum /
          ((decayPoints xs rate threshold).length : ℝ))).sum /
    ((decayPoints xs rate threshold).map fun q =>
      (q.1 - ((decayPoints xs rate threshold).map Prod.fst).sum /
        ((decayPoints xs rate threshold).length : ℝ)) ^ 2).sum

/-! ### As a sum of logarithms with weights -/

theorem sum_sub_mean (ts : List ℝ) : (ts.map fun t => t - ts.sum / (ts.length : ℝ)).sum = 0 := by
  have each : ∀ (l : List ℝ) (c : ℝ), (l.map fun t => t - c).sum = l.sum - l.length * c := by
    intro l c
    induction l with
    | nil => simp
    | cons t rest ih =>
      simp only [List.map_cons, List.sum_cons, List.length_cons, ih]
      push_cast
      ring
  rw [each]
  rcases eq_or_ne ts [] with rfl | nonempty
  · simp
  · have count : (ts.length : ℝ) ≠ 0 := by
      exact_mod_cast (List.length_pos_iff.mpr nonempty).ne'
    field_simp
    ring

/-- The products of the differences from the two means sum to the products of the differences
of the first by the second themselves. -/
theorem sum_centred_products (points : List (ℝ × ℝ)) (tbar lbar : ℝ)
    (centred : (points.map fun p => p.1 - tbar).sum = 0) :
    (points.map fun p => (p.1 - tbar) * (p.2 - lbar)).sum =
      (points.map fun p => (p.1 - tbar) * p.2).sum := by
  have split : ∀ l : List (ℝ × ℝ), (l.map fun p => (p.1 - tbar) * (p.2 - lbar)).sum =
      (l.map fun p => (p.1 - tbar) * p.2).sum - lbar * (l.map fun p => p.1 - tbar).sum := by
    intro l
    induction l with
    | nil => simp
    | cons p rest ih =>
      simp only [List.map_cons, List.sum_cons, ih]
      ring
  rw [split, centred, mul_zero, sub_zero]

/-- The decay rate is the sum of the logarithm of each value times its weight. -/
theorem decayRate_eq_weighted (xs : List ℝ) (rate threshold : ℝ) :
    decayRate xs rate threshold =
      ((decayWeights xs rate threshold).map fun t => t.1 * Real.log t.2).sum := by
  unfold decayRate decayWeights
  have centred := sum_sub_mean ((decayPoints xs rate threshold).map Prod.fst)
  rw [List.map_map, List.length_map] at centred
  have products := sum_centred_products
    ((decayPoints xs rate threshold).map fun p => (p.1, Real.log p.2))
    (((decayPoints xs rate threshold).map Prod.fst).sum / ((decayPoints xs rate threshold).length : ℝ))
    (((decayPoints xs rate threshold).map fun q => Real.log q.2).sum /
      ((decayPoints xs rate threshold).length : ℝ))
    (by simpa [List.map_map, Function.comp_def] using centred)
  have scaled : ∀ (l : List (ℝ × ℝ)) (f : ℝ × ℝ → ℝ) (c : ℝ),
      (l.map f).sum / c = (l.map fun x => f x / c).sum := by
    intro l f c
    induction l with
    | nil => simp
    | cons x rest ih => simp only [List.map_cons, List.sum_cons, add_div, ih]
  simp only [List.map_map, Function.comp_def] at products ⊢
  rw [products, scaled]
  congr 1
  apply List.map_congr_left
  intro p _
  ring

/-! ### Evaluation over ℚ -/

theorem decayPoints_cast (xs : List ℚ) (rate threshold : ℚ) :
    decayPoints (xs.map (↑) : List ℝ) (rate : ℝ) (threshold : ℝ) =
      (decayPoints xs rate threshold).map fun p => ((p.1 : ℝ), (p.2 : ℝ)) := by
  have above : ∀ x : ℚ,
      decide ((threshold : ℝ) * ((largest xs : ℚ) : ℝ) < (x : ℝ)) = decide (threshold * largest xs < x) := by
    intro x
    congr 1
    exact propext (by exact_mod_cast Iff.rfl)
  have indexed : (xs.map (↑) : List ℝ).zipIdx = xs.zipIdx.map fun p => ((p.1 : ℝ), p.2) := by
    rw [List.zipIdx_map]
    rfl
  unfold decayPoints
  rw [largest_cast, firstMaxIndex_cast, indexed, ← List.map_drop, List.filter_map, List.map_map,
    List.map_map]
  simp only [Function.comp_def, above]
  apply List.map_congr_left
  intro p _
  simp

theorem decayWeights_cast (xs : List ℚ) (rate threshold : ℚ) :
    decayWeights (xs.map (↑) : List ℝ) (rate : ℝ) (threshold : ℝ) =
      (decayWeights xs rate threshold).map fun t => ((t.1 : ℝ), (t.2 : ℝ)) := by
  have times : ((decayPoints xs rate threshold).map fun p => ((p.1 : ℝ), (p.2 : ℝ))).map Prod.fst =
      ((decayPoints xs rate threshold).map Prod.fst).map (↑) := by
    simp [List.map_map, Function.comp_def]
  simp only [decayWeights, decayPoints_cast, times, List.map_map, List.length_map,
    Function.comp_def]
  apply List.map_congr_left
  intro p _
  simp [List.map_map, Function.comp_def]

/-- The decay rate is within a bound of an expected value when the sum of the bounds of the
logarithm of each value times its weight is. -/
theorem decayRate_within {xs : List ℚ} {rate threshold d ε : ℚ} {terms : List (ℚ × ℚ)}
    {bounds : List (ℚ × ℚ)} (ht : decayWeights xs rate threshold = terms)
    (h : List.Forall₂ (fun (t : ℚ × ℚ) (b : ℚ × ℚ) => Between (Real.log (t.2 : ℝ)) b) terms
      bounds)
    (hd : d - ε ≤
        (Bounds.sum ((terms.zip bounds).map fun t => Bounds.mul (Bounds.exactly t.1.1) t.2)).1 ∧
      (Bounds.sum ((terms.zip bounds).map fun t => Bounds.mul (Bounds.exactly t.1.1) t.2)).2 ≤
        d + ε) :
    |decayRate (xs.map (↑)) (rate : ℝ) (threshold : ℝ) - (d : ℝ)| ≤ (ε : ℝ) := by
  rw [decayRate_eq_weighted, decayWeights_cast, ht, List.map_map]
  exact within_of_bounds (between_weighted_logs h) hd

/-- The decay rate is zero where the values it keeps are one value: the weights sum to zero. -/
theorem decayRate_eq_zero_of_rat {xs : List ℚ} {rate threshold c : ℚ}
    (h : ∀ t ∈ decayWeights xs rate threshold, t.2 = c)
    (hs : ((decayWeights xs rate threshold).map Prod.fst).sum = 0) :
    decayRate (xs.map (↑) : List ℝ) (rate : ℝ) (threshold : ℝ) = ((0 : ℚ) : ℝ) := by
  rw [decayRate_eq_weighted, decayWeights_cast, List.map_map]
  have each : ∀ t ∈ decayWeights xs rate threshold,
      ((fun t : ℝ × ℝ => t.1 * Real.log t.2) ∘ fun t : ℚ × ℚ => ((t.1 : ℝ), (t.2 : ℝ))) t =
        (t.1 : ℝ) * Real.log (c : ℝ) := by
    intro t ht
    simp [h t ht]
  rw [List.map_congr_left each, List.sum_map_mul_right]
  have weights : ((decayWeights xs rate threshold).map fun t => (t.1 : ℝ)).sum = 0 := by
    have cast := congrArg (Rat.cast : ℚ → ℝ) hs
    simpa [Rat.cast_list_sum, List.map_map, Function.comp_def] using cast
  rw [weights, zero_mul, Rat.cast_zero]

/-!
## The level law

The level of the data moves each value. A position, a ratio and a time stay as they were, and
`decay_rate` moves each logarithm by one amount, which leaves its slope.
-/

theorem getD_level (xs : List ℝ) (level : ℝ) (k : ℕ) :
    (xs.map (level * ·)).getD k 0 = level * xs.getD k 0 := by
  have mapped := List.getD_map (f := (level * ·)) (l := xs) (n := k) (d := 0)
  rw [mul_zero] at mapped
  exact mapped

theorem firstMaxIndex_scale (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    firstMaxIndex (xs.map (level * ·)) = firstMaxIndex xs := by
  unfold firstMaxIndex
  rw [List.findIdx_map]
  simp only [Function.comp_def, List.all_map, mul_le_mul_iff_of_pos_left h]

theorem firstMinIndex_scale (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    firstMinIndex (xs.map (level * ·)) = firstMinIndex xs := by
  unfold firstMinIndex
  rw [List.findIdx_map]
  simp only [Function.comp_def, List.all_map, mul_le_mul_iff_of_pos_left h]

theorem largest_scale (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    largest (xs.map (level * ·)) = level * largest xs := by
  unfold largest
  rw [firstMaxIndex_scale xs h, getD_level]

theorem indexMoment_scale (level : ℝ) (xs : List ℝ) :
    ∀ start : ℕ, indexMoment start (xs.map (level * ·)) = level * indexMoment start xs := by
  induction xs with
  | nil => intro start; simp [indexMoment]
  | cons x rest ih =>
    intro start
    simp only [List.map_cons, indexMoment, ih]
    ring

/-- `level`: unit. -/
theorem temporalCentroid_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    temporalCentroid (xs.map (level * ·)) = temporalCentroid xs := by
  unfold temporalCentroid
  rw [indexMoment_scale, List.length_map, List.sum_map_mul_left, List.map_id', mul_left_comm,
    mul_div_mul_left _ _ h.ne']

/-- `level`: unit. -/
theorem maxPosition_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    maxPosition (xs.map (level * ·)) = maxPosition xs := by
  unfold maxPosition
  rw [firstMaxIndex_scale xs h, List.length_map]

/-- `level`: unit. -/
theorem minPosition_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    minPosition (xs.map (level * ·)) = minPosition xs := by
  unfold minPosition
  rw [firstMinIndex_scale xs h, List.length_map]

theorem squareSum_scale (xs : List ℝ) (level : ℝ) :
    ((xs.map (level * ·)).map fun x => x ^ 2).sum = level ^ 2 * (xs.map fun x => x ^ 2).sum := by
  rw [List.map_map, ← List.sum_map_mul_left]
  congr 1
  apply List.map_congr_left
  intro x _
  simp only [Function.comp_apply]
  ring

/-- `level`: unit. -/
theorem peakAsymmetry_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    peakAsymmetry (xs.map (level * ·)) = peakAsymmetry xs := by
  unfold peakAsymmetry sidesRatio
  rw [firstMaxIndex_scale xs h, ← List.map_drop, ← List.map_take, squareSum_scale, squareSum_scale,
    mul_div_mul_left _ _ (pow_ne_zero 2 h.ne')]

/-- `level`: unit. -/
theorem timeReversalAsymmetry_level (xs : List ℝ) (lag : ℕ) (level : ℝ) :
    timeReversalAsymmetry (xs.map (level * ·)) lag = level ^ 3 * timeReversalAsymmetry xs lag := by
  unfold timeReversalAsymmetry
  rw [List.length_map, ← List.map_drop, List.zip_map, List.map_map, ← mul_div_assoc,
    ← List.sum_map_mul_left]
  congr 2
  apply List.map_congr_left
  intro pair _
  simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd]
  ring

/-- `level`: unit. -/
theorem attackTime_level (xs : List ℝ) (rate start stop : ℝ) {level : ℝ} (h : 0 < level) :
    attackTime (xs.map (level * ·)) rate start stop = attackTime xs rate start stop := by
  unfold attackTime
  rw [largest_scale xs h, List.findIdx_map, ← List.map_drop, List.findIdx_map]
  simp only [Function.comp_def, mul_left_comm start level, mul_left_comm stop level,
    mul_le_mul_iff_of_pos_left h]

/-- `level`: unit. -/
theorem decayTime_level (xs : List ℝ) (rate threshold : ℝ) {level : ℝ} (h : 0 < level) :
    decayTime (xs.map (level * ·)) rate threshold = decayTime xs rate threshold := by
  unfold decayTime
  rw [largest_scale xs h, firstMaxIndex_scale xs h, ← List.map_drop, List.findIdx_map,
    List.length_map]
  simp only [Function.comp_def, mul_left_comm threshold level, mul_le_mul_iff_of_pos_left h]

/-- `level`: unit. -/
theorem peak_level (xs : List ℝ) (threshold : ℝ) {level : ℝ} (h : 0 < level) :
    peak (xs.map (level * ·)) (level * threshold) = level * peak xs threshold := by
  have last : (xs.map (level * ·)).getLastD 0 = level * xs.getLastD 0 := by
    cases xs.eq_nil_or_concat with
    | inl hx => subst hx; simp
    | inr hx =>
      obtain ⟨init, x, rfl⟩ := hx
      simp
  unfold peak
  simp only [last, highestValue_level xs h, mean_level, ← mul_add, mul_le_mul_iff_of_pos_left h,
    mul_right_inj' h.ne']
  split_ifs <;> simp

theorem decayPoints_scale (xs : List ℝ) (rate threshold : ℝ) {level : ℝ} (h : 0 < level) :
    decayPoints (xs.map (level * ·)) rate threshold =
      (decayPoints xs rate threshold).map (Prod.map id (level * ·)) := by
  have kept : ((fun p : ℝ × ℕ => decide (threshold * (level * largest xs) < p.1)) ∘
      Prod.map (level * ·) id) = fun p => decide (threshold * largest xs < p.1) := by
    funext p
    simp only [Function.comp_apply, Prod.map_fst, mul_left_comm threshold level,
      mul_lt_mul_iff_of_pos_left h]
  unfold decayPoints
  rw [largest_scale xs h, firstMaxIndex_scale xs h, List.zipIdx_map, ← List.map_drop,
    List.filter_map, kept, List.map_map, List.map_map]
  apply List.map_congr_left
  intro p _
  simp

/-- `level`: unit. The threshold is at least 0, as the library requires, and the largest value
is above 0, where the library gives a result. -/
theorem decayRate_level (xs : List ℝ) (rate threshold : ℝ) {level : ℝ} (h : 0 < level)
    (accepted : 0 ≤ threshold) (positive : 0 < largest xs) :
    decayRate (xs.map (level * ·)) rate threshold = decayRate xs rate threshold := by
  have nonzero : ∀ p ∈ decayPoints xs rate threshold, p.2 ≠ 0 := by
    intro p hp
    unfold decayPoints at hp
    obtain ⟨q, hq, rfl⟩ := List.mem_map.mp hp
    have above := of_decide_eq_true (List.mem_filter.mp hq).2
    exact (lt_of_le_of_lt (mul_nonneg accepted positive.le) above).ne'
  have logs : ∀ p ∈ decayPoints xs rate threshold, Real.log (level * p.2) = Real.log level + Real.log p.2 :=
    fun p hp => Real.log_mul h.ne' (nonzero p hp)
  have logSum : ((decayPoints xs rate threshold).map fun q => Real.log (level * q.2)).sum =
      (decayPoints xs rate threshold).length * Real.log level +
        ((decayPoints xs rate threshold).map fun q => Real.log q.2).sum := by
    rw [List.map_congr_left logs, List.sum_map_add]
    simp
  unfold decayRate
  rw [decayPoints_scale xs rate threshold h]
  simp only [List.map_map, List.length_map, Function.comp_def, Prod.map_fst, Prod.map_snd, id]
  rw [logSum]
  congr 1
  apply congrArg List.sum
  apply List.map_congr_left
  intro p hp
  rw [logs p hp]
  by_cases empty : (decayPoints xs rate threshold).length = 0
  · rw [List.length_eq_zero_iff.mp empty] at hp
    simp at hp
  · have count : ((decayPoints xs rate threshold).length : ℝ) ≠ 0 := by exact_mod_cast empty
    field_simp
    ring

end XtractSpec
