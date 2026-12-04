/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Hjorth
import XtractSpec.Interval
import XtractSpec.LogarithmBounds

/-!
# Fractal dimensions

The definitions in `src/features.json` of `petrosian_fractal_dimension`, of
`katz_fractal_dimension` and of `higuchi_fractal_dimension`.

The Petrosian dimension is a quotient of logarithms: of the count of the
values, and of a rational that the count of the changes of sign of their
differences gives. The count of the changes computes over ℚ, so the kernel
counts those of a record's series, and a theorem about a record compares the
quotient of the bounds of the two logarithms, which the kernel computes by
`LogarithmBounds.lean`, with the expected value. A series with no change has
a dimension of 1. A theorem about a record is about the exact
differences. The library takes each difference rounded, and the rounded
difference of two doubles is below 0 when the exact one is, and only then:
the generator of the records asserts it for the stored series.

The Katz dimension is the logarithm of the count of the steps of a series
over the logarithm of its diameter over the mean length of a step. The
diameter and the length compute over ℚ, so the kernel has those of a
record's series. The dimension is then the logarithm of a whole number over
the logarithm of a rational, and a theorem about a record compares the
quotient of the bounds of the two logarithms with the expected value. A
series whose diameter is the length
of its path has a dimension of 1. The definition is the feature's only where
the library gives a result, which is where the diameter is above the mean
length of a step, and the generator of the records asserts that the
library's rounded values compare as the exact ones do for the stored series.

The Higuchi dimension is the slope of a line of least squares through
logarithms: of the mean curve length at each scale, against one over the
scale. The mean curve lengths compute over ℚ. A theorem about a record has a
theorem for each logarithm, which the kernel places between two rationals by
the bounds of `LogarithmBounds.lean`, and `higuchiFractalDimension_within`
takes those to the bounds of the slope with the arithmetic of
`Interval.lean`, which the kernel computes. The definition is the feature's
where no mean curve length is 0 and the largest scale is from 2 to half the
count of the values.
-/

namespace XtractSpec

/-!
## The Petrosian fractal dimension
-/

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The count of the differences after the first that are below 0 where the one before is
not, or are not below 0 where the one before is. -/
def fallChanges : List α → ℕ
  | a :: b :: rest => (if (a < 0 ↔ b < 0) then 0 else 1) + fallChanges (b :: rest)
  | _ => 0

end Ordered

/-- The logarithm of the count of the values over the sum of that logarithm and the logarithm
of the count over the count and 0.4 times the count of the changes of sign of the
differences. -/
noncomputable def petrosianFractalDimension (xs : List ℝ) : ℝ :=
  Real.log xs.length /
    (Real.log xs.length +
      Real.log (xs.length / (xs.length + 2 / 5 * fallChanges (differences xs))))

/-! ### Evaluation over ℚ -/

theorem fallChanges_cast : ∀ ds : List ℚ, fallChanges (ds.map (↑) : List ℝ) = fallChanges ds
  | a :: b :: rest => by
    have ih := fallChanges_cast (b :: rest)
    simp only [List.map_cons] at ih ⊢
    rw [fallChanges, fallChanges, ih]
    simp
  | [] => rfl
  | [_] => rfl

/-!
### Laws

The laws that `src/features.json` states under `invariance`. `offset` holds for every series.
`sign` and `reversal` hold for a series in which no value equals the one before it: a
difference of 0 counts as not below 0 whatever the sign of the series, and
`fallChanges_of_level_step` shows the count changing where a value equals the one before it.
-/

/-- `offset`: unchanged. -/
theorem petrosianFractalDimension_offset (xs : List ℝ) (c : ℝ) :
    petrosianFractalDimension (xs.map (· + c)) = petrosianFractalDimension xs := by
  simp only [petrosianFractalDimension, differences_offset, List.length_map]

theorem fallChanges_neg : ∀ ds : List ℝ, (∀ d ∈ ds, d ≠ 0) →
    fallChanges (ds.map (-·)) = fallChanges ds
  | a :: b :: rest, h => by
    have ih := fallChanges_neg (b :: rest) (fun d hd => h d (List.mem_cons_of_mem _ hd))
    have ha : a ≠ 0 := h a (by simp)
    have hb : b ≠ 0 := h b (by simp)
    simp only [List.map_cons] at ih ⊢
    rw [fallChanges, fallChanges, ih]
    have flipped : ∀ x : ℝ, x ≠ 0 → (-x < 0 ↔ ¬x < 0) := by
      intro x hx
      rw [neg_lt_zero, not_lt]
      exact ⟨le_of_lt, fun le => lt_of_le_of_ne le (Ne.symm hx)⟩
    have same : (-a < 0 ↔ -b < 0) ↔ (a < 0 ↔ b < 0) := by
      rw [flipped a ha, flipped b hb, not_iff_not]
    simp only [same]
  | [], _ => rfl
  | [_], _ => rfl

theorem fallChanges_append_pair : ∀ (ds : List ℝ) (a b : ℝ),
    fallChanges (ds ++ [a, b]) = fallChanges (ds ++ [a]) + if (a < 0 ↔ b < 0) then 0 else 1
  | [], a, b => by simp [fallChanges]
  | [x], a, b => by simp [fallChanges]
  | x :: y :: rest, a, b => by
    have ih := fallChanges_append_pair (y :: rest) a b
    simp only [List.cons_append] at ih ⊢
    rw [fallChanges, fallChanges, ih]
    ring

theorem fallChanges_reverse : ∀ ds : List ℝ, fallChanges ds.reverse = fallChanges ds
  | [] => rfl
  | [_] => rfl
  | a :: b :: rest => by
    have ih := fallChanges_reverse (b :: rest)
    have split : (a :: b :: rest).reverse = rest.reverse ++ [b, a] := by simp
    have shorter : (b :: rest).reverse = rest.reverse ++ [b] := by simp
    rw [split, fallChanges_append_pair, ← shorter, ih, fallChanges, add_comm]
    congr 1
    simp only [iff_comm]

/-- `sign`: unchanged when `no_equal_neighbours`. -/
theorem petrosianFractalDimension_neg {xs : List ℝ} (h : ∀ d ∈ differences xs, d ≠ 0) :
    petrosianFractalDimension (xs.map (-·)) = petrosianFractalDimension xs := by
  simp only [petrosianFractalDimension, differences_neg, fallChanges_neg _ h, List.length_map]

/-- `reversal`: unchanged when `no_equal_neighbours`. -/
theorem petrosianFractalDimension_reverse {xs : List ℝ} (h : ∀ d ∈ differences xs, d ≠ 0) :
    petrosianFractalDimension xs.reverse = petrosianFractalDimension xs := by
  simp only [petrosianFractalDimension, differences_reverse, fallChanges_reverse,
    fallChanges_neg _ h, List.length_reverse]

/-- Where a value equals the one before it, a change of sign can change the count: a level
step between two rises is no change, and between two falls it is two. -/
theorem fallChanges_of_level_step :
    fallChanges [(1 : ℚ), 0, 1] = 0 ∧ fallChanges [(-1 : ℚ), 0, -1] = 2 := by
  decide +kernel

/-! ### A value between two rationals -/

/-- The bounds of the logarithm of a whole number above 0 over that of a rational whose
logarithm has a lower bound above 0. -/
def logQuotientBounds (n : ℕ) (q : ℚ) : ℚ × ℚ :=
  Bounds.div (logBounds n) (logBounds q)

/-- The dimension is within a bound of an expected value when the bounds are of the logarithm
of the count over that of `q`, the square of the count over the count and 0.4 times the
changes of sign. -/
theorem petrosianFractalDimension_within {xs : List ℚ} {q d ε : ℚ} {n c : ℕ}
    (hn : xs.length = n) (hc : fallChanges (differences xs) = c) (positive : 0 < n)
    (hq : (n : ℚ) ^ 2 / (n + 2 / 5 * c) = q) (above : 0 < q)
    (hd : 0 < (logBounds q).1 ∧
      d - ε ≤ (logQuotientBounds n q).1 ∧ (logQuotientBounds n q).2 ≤ d + ε) :
    |petrosianFractalDimension (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  have count : (0 : ℝ) < n := by exact_mod_cast positive
  have sum : (0 : ℝ) < (n : ℝ) + 2 / 5 * (c : ℝ) := by positivity
  have denominator : Real.log (n : ℝ) + Real.log ((n : ℝ) / ((n : ℝ) + 2 / 5 * (c : ℝ))) =
      Real.log (q : ℝ) := by
    rw [← Real.log_mul count.ne' (div_pos count sum).ne', ← hq]
    push_cast
    congr 1
    ring
  unfold petrosianFractalDimension
  rw [differences_cast, fallChanges_cast, List.length_map, hn, hc, denominator]
  exact within_of_bounds
    (between_div (between_log_nat positive) (between_log_rat above) hd.1) hd.2

/-- A series of two values or more whose differences have no change of sign has a dimension
of 1. -/
theorem petrosianFractalDimension_eq_one {xs : List ℚ} (hc : fallChanges (differences xs) = 0)
    (hn : 2 ≤ xs.length) : petrosianFractalDimension (xs.map (↑)) = ((1 : ℚ) : ℝ) := by
  have count : (1 : ℝ) < xs.length := by exact_mod_cast hn
  have positive : 0 < Real.log (xs.length : ℝ) := Real.log_pos count
  unfold petrosianFractalDimension
  rw [differences_cast, fallChanges_cast, List.length_map, hc]
  have one : (xs.length : ℝ) / ((xs.length : ℝ) + 2 / 5 * ((0 : ℕ) : ℝ)) = 1 := by
    rw [Nat.cast_zero, mul_zero, add_zero, div_self (by linarith)]
  rw [one, Real.log_one, add_zero, div_self positive.ne']
  simp

/-!
## The Katz fractal dimension
-/

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The length of the path through the values: the sum of the magnitudes of the
differences. -/
def pathLength (xs : List α) : α :=
  ((differences xs).map fun d => |d|).sum

/-- The greatest distance of a value from the first. -/
def pathDiameter : List α → α
  | [] => 0
  | first :: rest => (rest.map fun x => |x - first|).foldr max 0

end Ordered

/-- The logarithm of the count of the steps over the logarithm of the diameter over the mean
length of a step. -/
noncomputable def katzFractalDimension (xs : List ℝ) : ℝ :=
  Real.log ((xs.length : ℝ) - 1) /
    Real.log (pathDiameter xs / (pathLength xs / ((xs.length : ℝ) - 1)))

/-! ### Evaluation over ℚ -/

theorem pathLength_cast (xs : List ℚ) :
    pathLength (xs.map (↑) : List ℝ) = ((pathLength xs : ℚ) : ℝ) := by
  rw [pathLength, differences_cast, pathLength, Rat.cast_list_sum, List.map_map, List.map_map]
  apply congrArg
  apply List.map_congr_left
  intro d _
  simp only [Function.comp_apply, Rat.cast_abs]

theorem foldr_max_cast (ds : List ℚ) :
    (ds.map (↑) : List ℝ).foldr max 0 = ((ds.foldr max 0 : ℚ) : ℝ) := by
  induction ds with
  | nil => simp
  | cons d rest ih => simp [ih]

theorem pathDiameter_cast : ∀ xs : List ℚ,
    pathDiameter (xs.map (↑) : List ℝ) = ((pathDiameter xs : ℚ) : ℝ)
  | [] => by simp [pathDiameter]
  | first :: rest => by
    simp only [List.map_cons, pathDiameter]
    rw [← foldr_max_cast, List.map_map, List.map_map]
    congr 1
    apply List.map_congr_left
    intro x _
    simp

/-! ### Range -/

theorem pathLength_cons_cons (a b : ℝ) (rest : List ℝ) :
    pathLength (a :: b :: rest) = |b - a| + pathLength (b :: rest) := by
  simp [pathLength, differences]

theorem pathLength_nonneg (xs : List ℝ) : 0 ≤ pathLength xs :=
  List.sum_nonneg fun d hd => by
    obtain ⟨_, _, rfl⟩ := List.mem_map.mp hd
    exact abs_nonneg _

/-- No value is further from the first than the path is long. -/
theorem distance_le_pathLength : ∀ (first : ℝ) (rest : List ℝ), ∀ x ∈ rest,
    |x - first| ≤ pathLength (first :: rest)
  | _, [], _, h => by simp at h
  | a, b :: rest, x, h => by
    rw [pathLength_cons_cons]
    rcases List.mem_cons.mp h with rfl | later
    · linarith [pathLength_nonneg (x :: rest)]
    · have ih := distance_le_pathLength b rest x later
      have triangle : |x - a| ≤ |x - b| + |b - a| := by
        have := abs_add_le (x - b) (b - a)
        simpa using this
      linarith

theorem foldr_max_le {ds : List ℝ} {bound : ℝ} (h : ∀ d ∈ ds, d ≤ bound) (h₀ : 0 ≤ bound) :
    ds.foldr max 0 ≤ bound := by
  induction ds with
  | nil => simpa using h₀
  | cons d rest ih =>
    rw [List.foldr_cons]
    exact max_le (h d (by simp)) (ih fun y hy => h y (List.mem_cons_of_mem _ hy))

theorem pathDiameter_le_pathLength : ∀ xs : List ℝ, pathDiameter xs ≤ pathLength xs
  | [] => by simp [pathDiameter, pathLength, differences]
  | first :: rest => by
    apply foldr_max_le _ (pathLength_nonneg _)
    intro d hd
    obtain ⟨x, hx, rfl⟩ := List.mem_map.mp hd
    exact distance_le_pathLength first rest x hx

/-- The range that `src/features.json` states for the result: where the diameter is above the
mean length of a step, which is where the library gives a result, the dimension is 1 or
more. -/
theorem one_le_katzFractalDimension {xs : List ℝ}
    (h : pathLength xs / ((xs.length : ℝ) - 1) < pathDiameter xs) (steps : 1 < xs.length) :
    1 ≤ katzFractalDimension xs := by
  have count : (0 : ℝ) < (xs.length : ℝ) - 1 := by
    have : (1 : ℝ) < xs.length := by exact_mod_cast steps
    linarith
  have mean : 0 < pathLength xs / ((xs.length : ℝ) - 1) := by
    rcases (pathLength_nonneg xs).eq_or_lt with zero | positive
    · have := pathDiameter_le_pathLength xs
      rw [← zero, zero_div] at h
      linarith
    · exact div_pos positive count
  have ratio : 1 < pathDiameter xs / (pathLength xs / ((xs.length : ℝ) - 1)) :=
    (one_lt_div mean).mpr h
  have most : pathDiameter xs / (pathLength xs / ((xs.length : ℝ) - 1)) ≤ (xs.length : ℝ) - 1 := by
    rw [div_le_iff₀ mean, mul_div_cancel₀ _ count.ne']
    exact pathDiameter_le_pathLength xs
  unfold katzFractalDimension
  rw [one_le_div (Real.log_pos ratio)]
  exact Real.log_le_log (by linarith) most

/-! ### Laws -/

theorem pathDiameter_offset : ∀ (xs : List ℝ) (c : ℝ),
    pathDiameter (xs.map (· + c)) = pathDiameter xs
  | [], _ => rfl
  | first :: rest, c => by
    simp only [List.map_cons, pathDiameter, List.map_map]
    congr 1
    apply List.map_congr_left
    intro x _
    simp

theorem pathDiameter_neg : ∀ xs : List ℝ, pathDiameter (xs.map (-·)) = pathDiameter xs
  | [] => rfl
  | first :: rest => by
    simp only [List.map_cons, pathDiameter, List.map_map]
    congr 1
    apply List.map_congr_left
    intro x _
    simp only [Function.comp_apply]
    rw [← abs_neg]
    congr 1
    ring

theorem pathLength_neg (xs : List ℝ) : pathLength (xs.map (-·)) = pathLength xs := by
  rw [pathLength, differences_neg, pathLength, List.map_map]
  congr 1
  apply List.map_congr_left
  intro d _
  simp

/-- `offset`: unchanged. -/
theorem katzFractalDimension_offset (xs : List ℝ) (c : ℝ) :
    katzFractalDimension (xs.map (· + c)) = katzFractalDimension xs := by
  simp only [katzFractalDimension, pathLength, differences_offset, pathDiameter_offset,
    List.length_map]

/-- `sign`: unchanged. -/
theorem katzFractalDimension_neg (xs : List ℝ) :
    katzFractalDimension (xs.map (-·)) = katzFractalDimension xs := by
  simp only [katzFractalDimension, pathLength_neg, pathDiameter_neg, List.length_map]

/-! ### A value between two rationals -/

/-- The dimension is within a bound of an expected value when the bounds are of the logarithm
of the count of the steps over that of `r`, the diameter over the mean length of a step. -/
theorem katzFractalDimension_within {xs : List ℚ} {r d ε : ℚ} {m : ℕ}
    (hm : xs.length = m + 1) (positive : 0 < m)
    (hr : pathDiameter xs / (pathLength xs / m) = r) (above : 0 < r)
    (hd : 0 < (logBounds r).1 ∧
      d - ε ≤ (logQuotientBounds m r).1 ∧ (logQuotientBounds m r).2 ≤ d + ε) :
    |katzFractalDimension (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  have steps : ((m + 1 : ℕ) : ℝ) - 1 = (m : ℝ) := by push_cast; ring
  have ratio : ((pathDiameter xs : ℚ) : ℝ) / (((pathLength xs : ℚ) : ℝ) / (m : ℝ)) = (r : ℝ) := by
    rw [← hr]
    push_cast
    rfl
  unfold katzFractalDimension
  rw [pathLength_cast, pathDiameter_cast, List.length_map, hm, steps, ratio]
  exact within_of_bounds
    (between_div (between_log_nat positive) (between_log_rat above) hd.1) hd.2

/-- A series whose diameter is the length of its path, as one that only rises has, with two
steps or more, has a dimension of 1. -/
theorem katzFractalDimension_eq_one {xs : List ℚ} {m : ℕ} (hm : xs.length = m + 1)
    (steps : 2 ≤ m) (hr : pathDiameter xs / (pathLength xs / m) = m) :
    katzFractalDimension (xs.map (↑)) = ((1 : ℚ) : ℝ) := by
  have count : ((m + 1 : ℕ) : ℝ) - 1 = (m : ℝ) := by push_cast; ring
  have ratio : ((pathDiameter xs : ℚ) : ℝ) / (((pathLength xs : ℚ) : ℝ) / (m : ℝ)) = (m : ℝ) := by
    have := congrArg (fun q : ℚ => (q : ℝ)) hr
    simpa using this
  have positive : 0 < Real.log (m : ℝ) := Real.log_pos (by exact_mod_cast steps)
  unfold katzFractalDimension
  rw [pathLength_cast, pathDiameter_cast, List.length_map, hm, count, ratio, div_self positive.ne']
  simp

/-!
## The Higuchi fractal dimension
-/

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The length of the curve through every `k`-th value from the value at place `m`, counted
from 0: the sum of the magnitudes of its steps, times one less than the count of the values,
over the count of the steps and the square of `k`. -/
def curveLength (xs : List α) (k m : ℕ) : α :=
  ((List.range ((xs.length - m - 1) / k)).map fun j =>
      |xs.getD (m + (j + 1) * k) 0 - xs.getD (m + j * k) 0|).sum *
    ((xs.length : α) - 1) / ((((xs.length - m - 1) / k : ℕ) : α) * (k : α) ^ 2)

/-- The mean of the lengths of the `k` curves through every `k`-th value. -/
def meanCurveLength (xs : List α) (k : ℕ) : α :=
  ((List.range k).map fun m => curveLength xs k m).sum / (k : α)

/-- The sum of the magnitudes of `count` steps through every `k`-th value of a list from its
first. -/
def strideSum (k : ℕ) : ℕ → List α → α
  | 0, _ => 0
  | count + 1, ys => |ys.getD k 0 - ys.getD 0 0| + strideSum k count (ys.drop k)

/-- `meanCurveLength` by one walk of the list a curve, which the kernel evaluates in a step a
value where a read by place takes as many steps as the place. -/
def meanCurveLengthWalked (xs : List α) (k : ℕ) : α :=
  ((List.range k).map fun m =>
      strideSum k ((xs.length - m - 1) / k) (xs.drop m) * ((xs.length : α) - 1) /
        ((((xs.length - m - 1) / k : ℕ) : α) * (k : α) ^ 2)).sum / (k : α)

theorem sum_steps_eq_strideSum (k : ℕ) : ∀ (count : ℕ) (ys : List α),
    ((List.range count).map fun j => |ys.getD ((j + 1) * k) 0 - ys.getD (j * k) 0|).sum =
      strideSum k count ys := by
  intro count
  induction count with
  | zero => intro ys; rfl
  | succ count ih =>
    intro ys
    rw [List.range_succ_eq_map, List.map_cons, List.sum_cons, List.map_map, strideSum,
      ← ih (ys.drop k)]
    congr 1
    · simp
    · congr 1
      apply List.map_congr_left
      intro j _
      simp only [Function.comp_apply, List.getD_eq_getElem?_getD, List.getElem?_drop]
      rw [Nat.succ_mul (j + 1) k, Nat.succ_mul j k, Nat.add_comm k, Nat.add_comm k]

theorem meanCurveLength_eq_walked (xs : List α) (k : ℕ) :
    meanCurveLength xs k = meanCurveLengthWalked xs k := by
  unfold meanCurveLength meanCurveLengthWalked curveLength
  congr 2
  apply List.map_congr_left
  intro m _
  rw [← sum_steps_eq_strideSum]
  simp only [List.getD_eq_getElem?_getD, List.getElem?_drop]

end Ordered

/-- The slope of the line of least squares through the points. -/
noncomputable def leastSquaresSlope (points : List (ℝ × ℝ)) : ℝ :=
  ((points.length : ℝ) * (points.map fun p => p.1 * p.2).sum -
      (points.map Prod.fst).sum * (points.map Prod.snd).sum) /
    ((points.length : ℝ) * (points.map fun p => p.1 * p.1).sum -
      (points.map Prod.fst).sum * (points.map Prod.fst).sum)

/-- The slope of the line of least squares through the logarithm of the mean curve length at
each scale from 1 to `kMax`, against the logarithm of one over the scale. -/
noncomputable def higuchiFractalDimension (kMax : ℕ) (xs : List ℝ) : ℝ :=
  leastSquaresSlope ((List.range kMax).map fun (i : ℕ) =>
    (Real.log (1 / ((i : ℝ) + 1)), Real.log (meanCurveLength xs (i + 1))))

/-! ### Evaluation over ℚ -/

theorem curveLength_cast (xs : List ℚ) (k m : ℕ) :
    curveLength (xs.map (↑) : List ℝ) k m = ((curveLength xs k m : ℚ) : ℝ) := by
  simp only [curveLength, List.length_map]
  push_cast
  congr 3
  rw [List.map_map]
  apply List.map_congr_left
  intro j _
  simp only [Function.comp_apply]
  rw [← Rat.cast_zero, List.getD_map, List.getD_map]
  push_cast
  rfl

theorem meanCurveLength_cast (xs : List ℚ) (k : ℕ) :
    meanCurveLength (xs.map (↑) : List ℝ) k = ((meanCurveLength xs k : ℚ) : ℝ) := by
  simp only [meanCurveLength, curveLength_cast]
  push_cast
  congr 2
  rw [List.map_map]
  rfl

/-! ### The bounds of a slope -/

/-- The bounds of the slope of least squares from the bounds of the two coordinates of each
point. -/
def slopeBounds (bounds : List ((ℚ × ℚ) × (ℚ × ℚ))) : ℚ × ℚ :=
  Bounds.div
    (Bounds.sub
      (Bounds.mul (Bounds.exactly bounds.length) (Bounds.sum (bounds.map fun b => Bounds.mul b.1 b.2)))
      (Bounds.mul (Bounds.sum (bounds.map Prod.fst)) (Bounds.sum (bounds.map Prod.snd))))
    (Bounds.sub
      (Bounds.mul (Bounds.exactly bounds.length) (Bounds.sum (bounds.map fun b => Bounds.mul b.1 b.1)))
      (Bounds.mul (Bounds.sum (bounds.map Prod.fst)) (Bounds.sum (bounds.map Prod.fst))))

theorem leastSquaresSlope_between {points : List (ℝ × ℝ)} {bounds : List ((ℚ × ℚ) × (ℚ × ℚ))}
    (h : List.Forall₂ (fun (p : ℝ × ℝ) (b : (ℚ × ℚ) × (ℚ × ℚ)) =>
      Between p.1 b.1 ∧ Between p.2 b.2) points bounds)
    (positive : 0 <
      (Bounds.sub
        (Bounds.mul (Bounds.exactly bounds.length)
          (Bounds.sum (bounds.map fun b => Bounds.mul b.1 b.1)))
        (Bounds.mul (Bounds.sum (bounds.map Prod.fst)) (Bounds.sum (bounds.map Prod.fst)))).1) :
    Between (leastSquaresSlope points) (slopeBounds bounds) := by
  have count : Between (points.length : ℝ) (Bounds.exactly bounds.length) := by
    rw [h.length_eq]
    exact_mod_cast between_exactly (bounds.length : ℚ)
  have firsts : Between (points.map Prod.fst).sum (Bounds.sum (bounds.map Prod.fst)) := by
    apply between_sum
    rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff]
    exact h.imp fun _ _ both => both.1
  have seconds : Between (points.map Prod.snd).sum (Bounds.sum (bounds.map Prod.snd)) := by
    apply between_sum
    rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff]
    exact h.imp fun _ _ both => both.2
  have products : Between (points.map fun p => p.1 * p.2).sum
      (Bounds.sum (bounds.map fun b => Bounds.mul b.1 b.2)) := by
    apply between_sum
    rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff]
    exact h.imp fun _ _ both => between_mul both.1 both.2
  have squares : Between (points.map fun p => p.1 * p.1).sum
      (Bounds.sum (bounds.map fun b => Bounds.mul b.1 b.1)) := by
    apply between_sum
    rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff]
    exact h.imp fun _ _ both => between_mul both.1 both.1
  exact between_div (between_sub (between_mul count products) (between_mul firsts seconds))
    (between_sub (between_mul count squares) (between_mul firsts firsts)) positive

/-- The dimension is within a bound of an expected value when the bounds of the slope are,
with the logarithm of one over each scale and of each mean curve length between two
rationals. -/
theorem higuchiFractalDimension_within {xs : List ℚ} {kMax : ℕ} {scales lengths : List ℚ}
    {bounds : List ((ℚ × ℚ) × (ℚ × ℚ))} {d ε : ℚ}
    (hs : (List.range kMax).map (fun (i : ℕ) => 1 / ((i : ℚ) + 1)) = scales)
    (hl : List.Forall₂ (fun (i : ℕ) (length : ℚ) => meanCurveLengthWalked xs (i + 1) = length)
      (List.range kMax) lengths)
    (h : List.Forall₂ (fun (p : ℚ × ℚ) (b : (ℚ × ℚ) × (ℚ × ℚ)) =>
      Between (Real.log (p.1 : ℝ)) b.1 ∧ Between (Real.log (p.2 : ℝ)) b.2)
      (scales.zip lengths) bounds)
    (positive : 0 <
      (Bounds.sub
        (Bounds.mul (Bounds.exactly bounds.length)
          (Bounds.sum (bounds.map fun b => Bounds.mul b.1 b.1)))
        (Bounds.mul (Bounds.sum (bounds.map Prod.fst)) (Bounds.sum (bounds.map Prod.fst)))).1)
    (hd : d - ε ≤ (slopeBounds bounds).1 ∧ (slopeBounds bounds).2 ≤ d + ε) :
    |higuchiFractalDimension kMax (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  simp only [← meanCurveLength_eq_walked] at hl
  replace hl : (List.range kMax).map (fun (i : ℕ) => meanCurveLength xs (i + 1)) = lengths := by
    rw [← List.forall₂_eq_eq_eq]
    exact List.forall₂_map_left_iff.mpr hl
  have points : ((List.range kMax).map fun (i : ℕ) =>
      (Real.log (1 / ((i : ℝ) + 1)), Real.log (meanCurveLength (xs.map (↑) : List ℝ) (i + 1)))) =
      (scales.zip lengths).map fun (p : ℚ × ℚ) => (Real.log (p.1 : ℝ), Real.log (p.2 : ℝ)) := by
    rw [← hs, ← hl, List.zip_map, List.map_map]
    apply List.ext_getElem
    · simp
    · intro n h₁ h₂
      simp [meanCurveLength_cast]
  unfold higuchiFractalDimension
  rw [points]
  apply within_of_bounds (leastSquaresSlope_between _ positive) hd
  rw [List.forall₂_map_left_iff]
  exact h


/-! ### Laws -/

/-- The places that a curve reads are places of the series. -/
theorem curve_place_lt {n k m j : ℕ} (h : j < (n - m - 1) / k) : m + (j + 1) * k < n := by
  have steps : (j + 1) * k ≤ (n - m - 1) / k * k := Nat.mul_le_mul_right k h
  have most : (n - m - 1) / k * k ≤ n - m - 1 := Nat.div_mul_le_self _ _
  have positive : 0 < (n - m - 1) / k := Nat.zero_lt_of_lt h
  have some : 0 < n - m - 1 := by
    by_contra none
    have : n - m - 1 = 0 := by omega
    rw [this, Nat.zero_div] at positive
    exact absurd positive (lt_irrefl 0)
  omega

theorem curveLength_congr {xs ys : List ℝ} {k m : ℕ} (count : xs.length = ys.length)
    (h : ∀ j < (xs.length - m - 1) / k,
      |ys.getD (m + (j + 1) * k) 0 - ys.getD (m + j * k) 0| =
        |xs.getD (m + (j + 1) * k) 0 - xs.getD (m + j * k) 0|) :
    curveLength ys k m = curveLength xs k m := by
  simp only [curveLength, ← count]
  congr 3
  apply List.map_congr_left
  intro j hj
  exact h j (List.mem_range.mp hj)

/-- `offset`: unchanged. -/
theorem higuchiFractalDimension_offset (kMax : ℕ) (xs : List ℝ) (c : ℝ) :
    higuchiFractalDimension kMax (xs.map (· + c)) = higuchiFractalDimension kMax xs := by
  have curves : ∀ k m, curveLength (xs.map (· + c)) k m = curveLength xs k m := by
    intro k m
    apply curveLength_congr (by simp)
    intro j hj
    have later : m + (j + 1) * k < xs.length := curve_place_lt hj
    have earlier : m + j * k < xs.length := by
      have : j * k ≤ (j + 1) * k := Nat.mul_le_mul_right k (Nat.le_succ j)
      omega
    rw [List.getD_eq_getElem _ _ (by simpa using later),
      List.getD_eq_getElem _ _ (by simpa using earlier), List.getD_eq_getElem _ _ later,
      List.getD_eq_getElem _ _ earlier, List.getElem_map, List.getElem_map]
    congr 1
    ring
  simp only [higuchiFractalDimension, meanCurveLength, curves]

/-- `sign`: unchanged. -/
theorem higuchiFractalDimension_neg (kMax : ℕ) (xs : List ℝ) :
    higuchiFractalDimension kMax (xs.map (-·)) = higuchiFractalDimension kMax xs := by
  have curves : ∀ k m, curveLength (xs.map (-·)) k m = curveLength xs k m := by
    intro k m
    apply curveLength_congr (by simp)
    intro j _
    have opposite : ∀ i, (xs.map (-·)).getD i 0 = -xs.getD i 0 := by
      intro i
      have := List.getD_map (f := fun x : ℝ => -x) (l := xs) (d := 0) (n := i)
      simpa using this
    rw [opposite, opposite, ← abs_neg]
    congr 1
    ring
  simp only [higuchiFractalDimension, meanCurveLength, curves]

theorem sum_range_eq (f : ℕ → ℝ) (k : ℕ) :
    ((List.range k).map f).sum = ∑ i ∈ Finset.range k, f i := by
  induction k with
  | zero => simp
  | succ k ih => rw [List.range_succ, List.map_append, List.sum_append, ih, Finset.sum_range_succ]; simp

/-- The curve of the reversed series from one place is the curve of the series from the place
where that one ends. -/
theorem curveLength_reverse {xs : List ℝ} {k m : ℕ} (hm : m < k) (hk : k ≤ xs.length) :
    curveLength xs.reverse k ((xs.length - 1 - m) % k) = curveLength xs k m := by
  have division := Nat.div_add_mod (xs.length - 1 - m) k
  have positive : 0 < k := Nat.zero_lt_of_lt hm
  have under : (xs.length - 1 - m) % k < k := Nat.mod_lt _ positive
  have other : xs.length - (xs.length - 1 - m) % k - 1 = k * ((xs.length - 1 - m) / k) + m := by
    omega
  have segments : (xs.length - (xs.length - 1 - m) % k - 1) / k = (xs.length - m - 1) / k := by
    rw [other, Nat.mul_add_div positive, Nat.div_eq_of_lt hm, add_zero]
    congr 1
    omega
  simp only [curveLength, List.length_reverse, segments]
  congr 2
  rw [← sum_range_reflect (fun j => |xs.getD (m + (j + 1) * k) 0 - xs.getD (m + j * k) 0|)]
  congr 1
  apply List.map_congr_left
  intro j hj
  have hj : j < (xs.length - m - 1) / k := List.mem_range.mp hj
  have same : (xs.length - m - 1) / k = (xs.length - 1 - m) / k := by congr 1; omega
  have steps : (j + 1) * k ≤ (xs.length - 1 - m) / k * k :=
    Nat.mul_le_mul_right k (by omega)
  have expand : (j + 1) * k = j * k + k := by ring
  have reflected : ((xs.length - m - 1) / k - 1 - j + 1) * k + (j * k) =
      (xs.length - 1 - m) / k * k := by
    rw [same, ← Nat.add_mul]
    congr 1
    omega
  have shorter : ((xs.length - m - 1) / k - 1 - j) * k + (j * k + k) =
      (xs.length - 1 - m) / k * k := by
    rw [same, ← expand, ← Nat.add_mul]
    congr 1
    omega
  have commute : k * ((xs.length - 1 - m) / k) = (xs.length - 1 - m) / k * k := Nat.mul_comm _ _
  have first : (xs.length - 1 - m) % k + (j + 1) * k < xs.length := by omega
  have second : (xs.length - 1 - m) % k + j * k < xs.length := by omega
  have reverseAt : ∀ i, i < xs.length → xs.reverse.getD i 0 = xs.getD (xs.length - 1 - i) 0 := by
    intro i hi
    rw [List.getD_eq_getElem _ _ (by simpa using hi), List.getElem_reverse,
      List.getD_eq_getElem _ _ (by omega)]
  rw [reverseAt _ first, reverseAt _ second, abs_sub_comm]
  congr 3 <;> omega

/-- `reversal`: unchanged, for a largest scale of at most the count of the values. -/
theorem higuchiFractalDimension_reverse {kMax : ℕ} {xs : List ℝ} (h : kMax ≤ xs.length) :
    higuchiFractalDimension kMax xs.reverse = higuchiFractalDimension kMax xs := by
  have means : ∀ k, 0 < k → k ≤ xs.length →
      meanCurveLength xs.reverse k = meanCurveLength xs k := by
    intro k positive within
    simp only [meanCurveLength]
    congr 1
    rw [sum_range_eq, sum_range_eq]
    apply Finset.sum_nbij' (fun m => (xs.length - 1 - m) % k) (fun m => (xs.length - 1 - m) % k)
    · intro m _
      exact Finset.mem_range.mpr (Nat.mod_lt _ positive)
    · intro m _
      exact Finset.mem_range.mpr (Nat.mod_lt _ positive)
    · intro m hm
      have hm : m < k := Finset.mem_range.mp hm
      have division := Nat.div_add_mod (xs.length - 1 - m) k
      have : xs.length - 1 - (xs.length - 1 - m) % k = k * ((xs.length - 1 - m) / k) + m := by
        omega
      rw [this, Nat.mul_add_mod, Nat.mod_eq_of_lt hm]
    · intro m hm
      have hm : m < k := Finset.mem_range.mp hm
      have division := Nat.div_add_mod (xs.length - 1 - m) k
      have : xs.length - 1 - (xs.length - 1 - m) % k = k * ((xs.length - 1 - m) / k) + m := by
        omega
      rw [this, Nat.mul_add_mod, Nat.mod_eq_of_lt hm]
    · intro m hm
      have hm : m < k := Finset.mem_range.mp hm
      have division := Nat.div_add_mod (xs.length - 1 - m) k
      have back : (xs.length - 1 - (xs.length - 1 - m) % k) % k = m := by
        have : xs.length - 1 - (xs.length - 1 - m) % k = k * ((xs.length - 1 - m) / k) + m := by
          omega
        rw [this, Nat.mul_add_mod, Nat.mod_eq_of_lt hm]
      have := curveLength_reverse (xs := xs) (k := k) (m := (xs.length - 1 - m) % k)
        (Nat.mod_lt _ positive) within
      rw [back] at this
      exact this
  unfold higuchiFractalDimension
  congr 1
  apply List.map_congr_left
  intro i hi
  have hi : i < kMax := List.mem_range.mp hi
  rw [means (i + 1) (Nat.succ_pos i) (by omega)]

/-!
## The level law

The level of the data moves each difference, which leaves the changes of sign of the
differences, the ratio of the diameter to the mean step, and the slope of the logarithms of the
mean curve lengths, each of which moves by the logarithm of the level.
-/

theorem fallChanges_scale {level : ℝ} (h : 0 < level) :
    ∀ ds : List ℝ, fallChanges (ds.map (level * ·)) = fallChanges ds
  | a :: b :: rest => by
    have below : ∀ x : ℝ, level * x < 0 ↔ x < 0 := fun x =>
      ⟨fun hx => neg_of_mul_neg_right hx h.le, fun hx => mul_neg_of_pos_of_neg h hx⟩
    have ih := fallChanges_scale h (b :: rest)
    simp only [List.map_cons, fallChanges, below] at ih ⊢
    rw [ih]
  | [] => rfl
  | [_] => rfl

/-- `level`: unit. -/
theorem petrosianFractalDimension_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    petrosianFractalDimension (xs.map (level * ·)) = petrosianFractalDimension xs := by
  unfold petrosianFractalDimension
  rw [List.length_map, differences_scale, fallChanges_scale h]

theorem pathLength_scale (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    pathLength (xs.map (level * ·)) = level * pathLength xs := by
  unfold pathLength
  rw [differences_scale, List.map_map, ← List.sum_map_mul_left]
  congr 1
  apply List.map_congr_left
  intro d _
  simp only [Function.comp_apply]
  rw [abs_mul, abs_of_pos h]

theorem foldr_max_scale (ys : List ℝ) {level : ℝ} (h : 0 ≤ level) :
    (ys.map (level * ·)).foldr max 0 = level * ys.foldr max 0 := by
  induction ys with
  | nil => simp
  | cons y rest ih =>
    simp only [List.map_cons, List.foldr_cons, ih]
    rw [mul_max_of_nonneg _ _ h]

theorem pathDiameter_scale (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    pathDiameter (xs.map (level * ·)) = level * pathDiameter xs := by
  cases xs with
  | nil => simp [pathDiameter]
  | cons first rest =>
    have distances : (rest.map (level * ·)).map (fun x => |x - level * first|) =
        (rest.map fun x => |x - first|).map (level * ·) := by
      rw [List.map_map, List.map_map]
      apply List.map_congr_left
      intro x _
      simp only [Function.comp_apply]
      rw [← mul_sub, abs_mul, abs_of_pos h]
    simp only [List.map_cons, pathDiameter]
    rw [distances, foldr_max_scale _ h.le]

/-- `level`: unit. -/
theorem katzFractalDimension_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    katzFractalDimension (xs.map (level * ·)) = katzFractalDimension xs := by
  unfold katzFractalDimension
  rw [List.length_map, pathDiameter_scale xs h, pathLength_scale xs h,
    mul_div_assoc level (pathLength xs), mul_div_mul_left _ _ h.ne']

theorem curveLength_scale (xs : List ℝ) {level : ℝ} (h : 0 < level) (k m : ℕ) :
    curveLength (xs.map (level * ·)) k m = level * curveLength xs k m := by
  have values : ∀ i, (xs.map (level * ·)).getD i 0 = level * xs.getD i 0 := fun i => by
    have mapped := List.getD_map (f := (level * ·)) (l := xs) (n := i) (d := 0)
    rw [mul_zero] at mapped
    exact mapped
  have steps : ((List.range ((xs.length - m - 1) / k)).map fun j =>
      |(xs.map (level * ·)).getD (m + (j + 1) * k) 0 - (xs.map (level * ·)).getD (m + j * k) 0|).sum =
      level * ((List.range ((xs.length - m - 1) / k)).map fun j =>
        |xs.getD (m + (j + 1) * k) 0 - xs.getD (m + j * k) 0|).sum := by
    rw [← List.sum_map_mul_left]
    congr 1
    apply List.map_congr_left
    intro j _
    rw [values, values, ← mul_sub, abs_mul, abs_of_pos h]
  unfold curveLength
  rw [List.length_map, steps]
  ring

theorem meanCurveLength_scale (xs : List ℝ) {level : ℝ} (h : 0 < level) (k : ℕ) :
    meanCurveLength (xs.map (level * ·)) k = level * meanCurveLength xs k := by
  unfold meanCurveLength
  simp only [curveLength_scale xs h]
  rw [List.sum_map_mul_left, mul_div_assoc]

theorem leastSquaresSlope_shift (points : List (ℝ × ℝ)) (shift : ℝ) :
    leastSquaresSlope (points.map fun p => (p.1, shift + p.2)) = leastSquaresSlope points := by
  unfold leastSquaresSlope
  simp only [List.map_map, List.length_map, Function.comp_def, mul_add, List.sum_map_add,
    List.sum_map_mul_right, List.map_const', List.sum_replicate, nsmul_eq_mul]
  congr 1
  ring

/-- `level`: unit. The mean curve length at each scale up to `kMax` is not 0, where the library
gives a result. -/
theorem higuchiFractalDimension_level (kMax : ℕ) (xs : List ℝ) {level : ℝ} (h : 0 < level)
    (lengths : ∀ k < kMax, meanCurveLength xs (k + 1) ≠ 0) :
    higuchiFractalDimension kMax (xs.map (level * ·)) = higuchiFractalDimension kMax xs := by
  unfold higuchiFractalDimension
  have points : ((List.range kMax).map fun (i : ℕ) =>
      (Real.log (1 / ((i : ℝ) + 1)), Real.log (meanCurveLength (xs.map (level * ·)) (i + 1)))) =
      ((List.range kMax).map fun (i : ℕ) =>
        (Real.log (1 / ((i : ℝ) + 1)), Real.log (meanCurveLength xs (i + 1)))).map
        fun p => (p.1, Real.log level + p.2) := by
    rw [List.map_map]
    apply List.map_congr_left
    intro i hi
    simp only [Function.comp_apply, meanCurveLength_scale xs h,
      Real.log_mul h.ne' (lengths i (List.mem_range.mp hi))]
  rw [points, leastSquaresSlope_shift]

end XtractSpec
