/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib

/-!
# The flatness of a spectrum

The definitions in `src/features.json` of `flatness_db` and `tonality`. Each
takes its argument and no data: the flatness of a spectrum, and that flatness
in decibels.

`tonality` is stated over any ordered field: over ℝ it is the specification,
and over ℚ it computes, which gives its value at a double exactly.
`flatness_db` is a logarithm, which has no rational value to compute. A
theorem about a record places it between two rationals that LeanCert proves
it lies between, by interval arithmetic that the kernel checks, and compares
those with the expected value.
-/

namespace XtractSpec

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The flatness in decibels given over -60, and at most 1. -/
def tonality (flatnessDb : α) : α :=
  min (flatnessDb / -60) 1

end Ordered

/-! ## Evaluation over ℚ -/

theorem tonality_cast (flatnessDb : ℚ) :
    tonality (flatnessDb : ℝ) = ((tonality flatnessDb : ℚ) : ℝ) := by
  simp [tonality]

/-!
## Range

The range that `src/features.json` states for the result, from 0 to 1, for a
flatness in decibels in the range that it states for the argument, which is
at most 0.
-/

theorem tonality_le_one (flatnessDb : ℝ) : tonality flatnessDb ≤ 1 :=
  min_le_right _ _

theorem tonality_nonneg {flatnessDb : ℝ} (h : flatnessDb ≤ 0) : 0 ≤ tonality flatnessDb :=
  le_min (div_nonneg_of_nonpos h (by norm_num)) zero_le_one

/-- A flatness at or below -60 decibels has a tonality of 1. -/
theorem tonality_eq_one {flatnessDb : ℝ} (h : flatnessDb ≤ -60) : tonality flatnessDb = 1 := by
  apply min_eq_right
  rw [le_div_iff_of_neg (by norm_num)]
  linarith

/-!
## The flatness in decibels
-/

/-- Ten times the logarithm to base 10 of the flatness, with a flatness of 0 taken as
`2e-42`. -/
noncomputable def flatnessDb (flatness : ℝ) : ℝ :=
  10 * Real.logb 10 (if flatness = 0 then 2 / 10 ^ 42 else flatness)

/-- The range that `src/features.json` states for the result: a flatness from 0 to 1 is at
most 0 decibels. -/
theorem flatnessDb_nonpos {flatness : ℝ} (h₀ : 0 ≤ flatness) (h₁ : flatness ≤ 1) :
    flatnessDb flatness ≤ 0 := by
  unfold flatnessDb
  have level : Real.logb 10 (if flatness = 0 then 2 / 10 ^ 42 else flatness) ≤ 0 := by
    split_ifs
    · exact Real.logb_nonpos (by norm_num) (by norm_num) (by norm_num)
    · exact Real.logb_nonpos (by norm_num) h₀ h₁
  linarith

/-! ### In natural logarithms, which LeanCert takes -/

theorem flatnessDb_of_pos {flatness : ℝ} (h : 0 < flatness) :
    flatnessDb flatness = 10 * Real.log flatness * (Real.log 10)⁻¹ := by
  simp only [flatnessDb, h.ne', ↓reduceIte, Real.logb, div_eq_mul_inv, mul_assoc]

theorem flatnessDb_zero : flatnessDb 0 = 10 * Real.log 2 * (Real.log 10)⁻¹ - 420 := by
  have ten : Real.log 10 ≠ 0 := (Real.log_pos (by norm_num)).ne'
  simp only [flatnessDb, ↓reduceIte, Real.logb]
  rw [Real.log_div (by norm_num) (by positivity), Real.log_pow]
  field_simp
  ring

/-- A value between two rationals is within a bound of an expected value that the two are
within the bound of. -/
theorem within_of_between {x : ℝ} {d ε lo hi : ℚ} (lower : (lo : ℝ) ≤ x) (upper : x ≤ (hi : ℝ))
    (hd : d - ε ≤ lo ∧ hi ≤ d + ε) : |x - (d : ℝ)| ≤ (ε : ℝ) := by
  have low : (d : ℝ) - ε ≤ lo := by exact_mod_cast hd.1
  have high : (hi : ℝ) ≤ d + ε := by exact_mod_cast hd.2
  rw [abs_le]
  constructor <;> linarith

/-- A flatness above 0 is within a bound of an expected value when two rationals that have
its level in decibels between them are. -/
theorem flatnessDb_within {q d ε lo hi : ℚ} (hq : 0 < q)
    (lower : (lo : ℝ) ≤ 10 * Real.log (q : ℝ) * (Real.log 10)⁻¹)
    (upper : 10 * Real.log (q : ℝ) * (Real.log 10)⁻¹ ≤ (hi : ℝ))
    (hd : d - ε ≤ lo ∧ hi ≤ d + ε) : |flatnessDb (q : ℝ) - (d : ℝ)| ≤ (ε : ℝ) := by
  rw [flatnessDb_of_pos (by exact_mod_cast hq)]
  exact within_of_between lower upper hd

/-- The same for a flatness of 0. -/
theorem flatnessDb_zero_within {d ε lo hi : ℚ}
    (lower : (lo : ℝ) ≤ 10 * Real.log 2 * (Real.log 10)⁻¹ - 420)
    (upper : 10 * Real.log 2 * (Real.log 10)⁻¹ - 420 ≤ (hi : ℝ))
    (hd : d - ε ≤ lo ∧ hi ≤ d + ε) : |flatnessDb 0 - (d : ℝ)| ≤ (ε : ℝ) := by
  rw [flatnessDb_zero]
  exact within_of_between lower upper hd

end XtractSpec
