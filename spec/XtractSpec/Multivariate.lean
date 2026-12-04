/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Correlation
import XtractSpec.Statistics

/-!
# Statistics of several series

The definitions in `src/features.json` of `covariance_matrix`,
`correlation_matrix` and `average_correlation`. The data of the first is a
number of series of one length, one after the other, and that of the others
is a square matrix stored by rows. A definition without a root is stated
over any field: over ℝ it is the specification, and over ℚ it computes,
which gives its values at doubles exactly. A correlation is a quotient by
two square roots, stated over ℝ, and a certificate takes it as a sign times
one square root of a rational.

A definition is the feature's only where the feature gives a result. Lean's
division by zero is zero, so the covariance of two series of one value is
zero here. The library refuses series of fewer than two values, and a count
of series that does not divide the count of the values. `averageCorrelation`
of a matrix of one row is zero here, and the library refuses fewer than two
rows and a count of values that is not a square. `correlationMatrix` reads
the upper triangle of its data. The library gives no result when a variance
on the diagonal is zero or less.
-/

namespace XtractSpec

section Field

variable {α : Type*} [Field α]

/-- The series numbered `i`, from zero, of `count` series stored one after the other. -/
def seriesAt (xs : List α) (count i : ℕ) : List α :=
  (xs.drop (i * (xs.length / count))).take (xs.length / count)

/-- The sum of the products of the deviations of two series from their means, over the count of
the values less one. -/
def covariance (as bs : List α) : α :=
  (List.zipWith (fun a b => (a - mean as) * (b - mean bs)) as bs).sum / ((as.length : α) - 1)

/-- The covariance of every pair of the series, by rows: the row of a series has its covariance
with each series in turn. -/
def covarianceMatrix (xs : List α) (count : ℕ) : List α :=
  (List.range count).flatMap fun i =>
    (List.range count).map fun j => covariance (seriesAt xs count i) (seriesAt xs count j)

/-- The values of a square matrix stored by rows that are off its diagonal: those whose index
over the count of the rows is not what it leaves over that count. -/
def offDiagonal (xs : List α) : List α :=
  (((List.range xs.length).zip xs).filter fun pair =>
    decide (pair.1 / Nat.sqrt xs.length ≠ pair.1 % Nat.sqrt xs.length)).map Prod.snd

/-- The sum of the values off the diagonal over their count, which is the count of the rows
times one less. -/
def averageCorrelation (xs : List α) : α :=
  (offDiagonal xs).sum / ((Nat.sqrt xs.length : α) * ((Nat.sqrt xs.length : α) - 1))

end Field

/-- The value that a square matrix of `rows` rows stored by rows has for the pair of `i` and
`j` in its upper triangle. -/
def upperAt {α : Type*} [Zero α] (xs : List α) (rows i j : ℕ) : α :=
  xs.getD (min i j * rows + max i j) 0

/-- The correlation of the series `i` and `j` from a matrix of their covariances: 1 for a series
with itself, and for two series their covariance over the square roots of their variances,
limited to the range from -1 to 1. -/
noncomputable def correlationAt (xs : List ℝ) (rows i j : ℕ) : ℝ :=
  if i = j then 1
  else max (-1) (min 1 (upperAt xs rows i j /
    (Real.sqrt (upperAt xs rows i i) * Real.sqrt (upperAt xs rows j j))))

/-- The correlation of every pair of series, by rows, from the upper triangle of a matrix of
their covariances stored by rows. -/
noncomputable def correlationMatrix (xs : List ℝ) : List ℝ :=
  (List.range (Nat.sqrt xs.length * Nat.sqrt xs.length)).map fun (n : ℕ) =>
    correlationAt xs (Nat.sqrt xs.length) (n / Nat.sqrt xs.length) (n % Nat.sqrt xs.length)

/-- The rows of a square matrix of `rows` rows stored by rows. -/
def rowsOf {α : Type*} (xs : List α) (rows : ℕ) : List (List α) :=
  (List.range rows).map fun (i : ℕ) => (xs.drop (i * rows)).take rows

/-- The value that a square matrix given as its rows has for the pair of `i` and `j` in its
upper triangle. -/
def upperOf {α : Type*} [Zero α] (matrix : List (List α)) (i j : ℕ) : α :=
  (matrix.getD (min i j) []).getD (max i j) 0

/-- The sign of a correlation and its square, which are 1 and 1 for a series with itself, from
a matrix of covariances given as its rows. -/
def correlationSquareAt (matrix : List (List ℚ)) (i j : ℕ) : ℚ × ℚ :=
  if i = j then (1, 1)
  else (if 0 ≤ upperOf matrix i j then 1 else -1,
    upperOf matrix i j ^ 2 / (upperOf matrix i i * upperOf matrix j j))

/-- The two variances are above zero and the square of the covariance is at most their
product, for two series of a matrix of covariances given as its rows. -/
def CorrelationDefined (matrix : List (List ℚ)) (i j : ℕ) : Prop :=
  i = j ∨ (0 < upperOf matrix i i ∧ 0 < upperOf matrix j j ∧
    upperOf matrix i j ^ 2 ≤ upperOf matrix i i * upperOf matrix j j)

instance (matrix : List (List ℚ)) (i j : ℕ) : Decidable (CorrelationDefined matrix i j) := by
  unfold CorrelationDefined
  infer_instance

/-! ## Evaluation over ℚ -/

theorem seriesAt_map {α β : Type*} [Field α] [Field β] (f : α → β) (xs : List α) (count i : ℕ) :
    seriesAt (xs.map f) count i = (seriesAt xs count i).map f := by
  unfold seriesAt
  rw [List.length_map, ← List.map_drop, ← List.map_take]

theorem covariance_cast (as bs : List ℚ) :
    covariance (as.map (↑) : List ℝ) (bs.map (↑)) = ((covariance as bs : ℚ) : ℝ) := by
  unfold covariance
  rw [mean_cast, mean_cast, List.zipWith_map]
  have terms : List.zipWith (fun a b : ℚ => ((a : ℝ) - ((mean as : ℚ) : ℝ)) * ((b : ℝ) - ((mean bs : ℚ) : ℝ))) as bs =
      (List.zipWith (fun a b => (a - mean as) * (b - mean bs)) as bs).map (↑) := by
    rw [List.map_zipWith]
    congr 1
    funext a b
    push_cast
    rfl
  rw [terms]
  simp

theorem covarianceMatrix_cast (xs : List ℚ) (count : ℕ) :
    covarianceMatrix (xs.map (↑) : List ℝ) count = (covarianceMatrix xs count).map (↑) := by
  unfold covarianceMatrix
  rw [List.map_flatMap]
  congr 1
  funext i
  rw [List.map_map]
  apply List.map_congr_left
  intro j _
  simp only [Function.comp_apply, seriesAt_map, covariance_cast]

theorem offDiagonal_map {α β : Type*} [Field α] [Field β] (f : α → β) (xs : List α) :
    offDiagonal (xs.map f) = (offDiagonal xs).map f := by
  unfold offDiagonal
  rw [List.length_map, List.zip_map_right, List.filter_map, List.map_map, List.map_map]
  rfl

theorem averageCorrelation_cast (xs : List ℚ) :
    averageCorrelation (xs.map (↑) : List ℝ) = ((averageCorrelation xs : ℚ) : ℝ) := by
  unfold averageCorrelation
  rw [offDiagonal_map, List.length_map]
  simp

theorem upperAt_cast (qs : List ℚ) (rows i j : ℕ) :
    upperAt (qs.map (↑) : List ℝ) rows i j = ((upperAt qs rows i j : ℚ) : ℝ) := by
  unfold upperAt
  simpa using List.getD_map (f := ((↑) : ℚ → ℝ)) (l := qs) (n := min i j * rows + max i j) (d := 0)

theorem upperAt_eq_upperOf {α : Type*} [Zero α] (xs : List α) {rows i j : ℕ} (hi : i < rows)
    (hj : j < rows) : upperAt xs rows i j = upperOf (rowsOf xs rows) i j := by
  have hmin : min i j < rows := lt_of_le_of_lt (min_le_left i j) hi
  have hmax : max i j < rows := max_lt hi hj
  unfold upperAt upperOf rowsOf
  simp only [List.getD_eq_getElem?_getD, List.getElem?_map, List.getElem?_range hmin,
    Option.map_some, Option.getD_some, List.getElem?_take_of_lt hmax, List.getElem?_drop]

theorem correlationSquareAt_rows (qs : List ℚ) {rows i j : ℕ} (hi : i < rows) (hj : j < rows) :
    correlationSquareAt (rowsOf qs rows) i j =
      if i = j then (1, 1)
      else (if 0 ≤ upperAt qs rows i j then 1 else -1,
        upperAt qs rows i j ^ 2 / (upperAt qs rows i i * upperAt qs rows j j)) := by
  rw [upperAt_eq_upperOf qs hi hj, upperAt_eq_upperOf qs hi hi, upperAt_eq_upperOf qs hj hj]
  rfl

theorem correlationDefined_rows (qs : List ℚ) {rows i j : ℕ} (hi : i < rows) (hj : j < rows)
    (h : CorrelationDefined (rowsOf qs rows) i j) :
    i = j ∨ (0 < upperAt qs rows i i ∧ 0 < upperAt qs rows j j ∧
      upperAt qs rows i j ^ 2 ≤ upperAt qs rows i i * upperAt qs rows j j) := by
  rw [upperAt_eq_upperOf qs hi hj, upperAt_eq_upperOf qs hi hi, upperAt_eq_upperOf qs hj hj]
  exact h

theorem correlationAt_eq_of_rat {qs : List ℚ} {rows i j : ℕ} (hi : i < rows) (hj : j < rows)
    (h : CorrelationDefined (rowsOf qs rows) i j) :
    correlationAt (qs.map (↑) : List ℝ) rows i j =
      ((correlationSquareAt (rowsOf qs rows) i j).1 : ℝ) *
        Real.sqrt ((correlationSquareAt (rowsOf qs rows) i j).2 : ℝ) := by
  rw [correlationSquareAt_rows qs hi hj]
  unfold correlationAt
  by_cases same : i = j
  · simp [same]
  · rcases correlationDefined_rows qs hi hj h with h | ⟨hu, hv, hone⟩
    · exact absurd h same
    · simp only [same, ↓reduceIte, upperAt_cast]
      exact limited_quotient_eq_of_rat _ _ _ hu hv hone

/-- The correlations are within the bounds of the expected values when every correlation is
defined and its square is between the squares that its bound gives. The matrix is taken as
its rows, so that a value is found in its row. -/
theorem correlationMatrix_within {qs : List ℚ} {expected : List (ℚ × ℚ)}
    (hdefined : ∀ n ∈ List.range (Nat.sqrt qs.length * Nat.sqrt qs.length),
      CorrelationDefined (rowsOf qs (Nat.sqrt qs.length)) (n / Nat.sqrt qs.length)
        (n % Nat.sqrt qs.length))
    (hsquares : EachSignedSquareWithin
      ((List.range (Nat.sqrt qs.length * Nat.sqrt qs.length)).map fun (n : ℕ) =>
        correlationSquareAt (rowsOf qs (Nat.sqrt qs.length)) (n / Nat.sqrt qs.length)
          (n % Nat.sqrt qs.length)) expected) :
    EachWithin (correlationMatrix (qs.map (↑) : List ℝ)) expected := by
  refine eachWithin_signed_sqrt_of_rat ?_ hsquares
  unfold correlationMatrix
  rw [List.length_map, List.map_map]
  apply List.map_congr_left
  intro n hn
  have hrows : 0 < Nat.sqrt qs.length := by
    rcases Nat.eq_zero_or_pos (Nat.sqrt qs.length) with none | some
    · rw [none] at hn
      simp at hn
    · exact some
  exact correlationAt_eq_of_rat (Nat.div_lt_of_lt_mul (List.mem_range.mp hn))
    (Nat.mod_lt _ hrows) (hdefined n hn)

/-!
## The level law

The level moves every series, which moves each covariance by its square, and moves every
entry of a covariance matrix, which leaves each correlation. `average_correlation` takes
correlations, which the level of the data leaves as they are.
-/

theorem seriesAt_scale (xs : List ℝ) (level : ℝ) (count i : ℕ) :
    seriesAt (xs.map (level * ·)) count i = (seriesAt xs count i).map (level * ·) := by
  unfold seriesAt
  rw [List.length_map, ← List.map_drop, ← List.map_take]

theorem zipWith_sum_scale (f : ℝ → ℝ → ℝ) (c : ℝ) :
    ∀ as bs : List ℝ, (List.zipWith (fun a b => c * f a b) as bs).sum =
      c * (List.zipWith f as bs).sum
  | [], _ => by simp
  | _ :: _, [] => by simp
  | a :: as, b :: bs => by
    simp only [List.zipWith_cons_cons, List.sum_cons, zipWith_sum_scale f c as bs]
    ring

theorem covariance_scale (as bs : List ℝ) (level : ℝ) :
    covariance (as.map (level * ·)) (bs.map (level * ·)) = level ^ 2 * covariance as bs := by
  have products : (fun a b => (level * a - level * mean as) * (level * b - level * mean bs)) =
      fun a b => level ^ 2 * ((a - mean as) * (b - mean bs)) := by
    funext a b
    ring
  unfold covariance
  rw [mean_level, mean_level, List.length_map, List.zipWith_map, products, zipWith_sum_scale,
    mul_div_assoc]

/-- `level`: unit. -/
theorem covarianceMatrix_level (xs : List ℝ) (count : ℕ) (level : ℝ) :
    covarianceMatrix (xs.map (level * ·)) count =
      (covarianceMatrix xs count).map (level ^ 2 * ·) := by
  unfold covarianceMatrix
  rw [List.map_flatMap]
  apply List.flatMap_congr
  intro i _
  rw [List.map_map]
  apply List.map_congr_left
  intro j _
  simp only [Function.comp_apply, seriesAt_scale, covariance_scale]

theorem upperAt_scale (xs : List ℝ) (level : ℝ) (rows i j : ℕ) :
    upperAt (xs.map (level * ·)) rows i j = level * upperAt xs rows i j := by
  unfold upperAt
  have mapped := List.getD_map (f := (level * ·)) (l := xs) (n := min i j * rows + max i j) (d := 0)
  rw [mul_zero] at mapped
  exact mapped

/-- `level`: unit. -/
theorem correlationMatrix_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    correlationMatrix (xs.map (level * ·)) = correlationMatrix xs := by
  unfold correlationMatrix
  rw [List.length_map]
  apply List.map_congr_left
  intro n _
  unfold correlationAt
  split_ifs
  · rfl
  · rw [upperAt_scale, upperAt_scale, upperAt_scale, Real.sqrt_mul h.le, Real.sqrt_mul h.le,
      show Real.sqrt level * Real.sqrt (upperAt xs (Nat.sqrt xs.length) (n / Nat.sqrt xs.length)
          (n / Nat.sqrt xs.length)) * (Real.sqrt level * Real.sqrt (upperAt xs (Nat.sqrt xs.length)
          (n % Nat.sqrt xs.length) (n % Nat.sqrt xs.length))) =
        (Real.sqrt level * Real.sqrt level) * (Real.sqrt (upperAt xs (Nat.sqrt xs.length)
          (n / Nat.sqrt xs.length) (n / Nat.sqrt xs.length)) * Real.sqrt (upperAt xs
          (Nat.sqrt xs.length) (n % Nat.sqrt xs.length) (n % Nat.sqrt xs.length))) by ring,
      Real.mul_self_sqrt h.le, mul_div_mul_left _ _ h.ne']

end XtractSpec
