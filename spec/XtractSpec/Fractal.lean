/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Hjorth

/-!
# Fractal dimensions

The definition in `src/features.json` of `katz_fractal_dimension`: the
logarithm of the count of the steps of a series over the logarithm of its
diameter over the mean length of a step.

The diameter and the length compute over ℚ, so the kernel has those of a
record's series. The dimension is then the logarithm of a whole number over
the logarithm of a rational, and a theorem about a record places it by two
comparisons that LeanCert proves, by interval arithmetic that the kernel
checks: the logarithm of the whole number is between two rationals, each
times the logarithm of that rational. A series whose diameter is the length
of its path has a dimension of 1.

The definition is the feature's only where the library gives a result, which
is where the diameter is above the mean length of a step, and the generator
of the records asserts that the library's rounded values compare as the
exact ones do for the stored series.
-/

namespace XtractSpec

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

/-- The dimension is within a bound of an expected value when the logarithm of the count of
the steps is between two rationals that are within the bound, each times the logarithm of
`r`, the diameter over the mean length of a step. -/
theorem katzFractalDimension_within {xs : List ℚ} {r d ε lo hi : ℚ} {m : ℕ}
    (hm : xs.length = m + 1) (hr : pathDiameter xs / (pathLength xs / m) = r) (h1 : 1 < r)
    (lower : (lo : ℝ) * Real.log (r : ℝ) ≤ Real.log (m : ℝ))
    (upper : Real.log (m : ℝ) ≤ (hi : ℝ) * Real.log (r : ℝ))
    (hd : d - ε ≤ lo ∧ hi ≤ d + ε) :
    |katzFractalDimension (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  have above : 0 < Real.log (r : ℝ) := Real.log_pos (by exact_mod_cast h1)
  have steps : ((m + 1 : ℕ) : ℝ) - 1 = (m : ℝ) := by push_cast; ring
  have ratio : ((pathDiameter xs : ℚ) : ℝ) / (((pathLength xs : ℚ) : ℝ) / (m : ℝ)) = (r : ℝ) := by
    rw [← hr]
    push_cast
    rfl
  unfold katzFractalDimension
  rw [pathLength_cast, pathDiameter_cast, List.length_map, hm, steps, ratio]
  exact within_of_between ((le_div_iff₀ above).mpr lower) ((div_le_iff₀ above).mpr upper) hd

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

end XtractSpec
